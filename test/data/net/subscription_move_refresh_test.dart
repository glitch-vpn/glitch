// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/refresh_scheduler.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/subscription_refresher.dart';
import 'package:glitch/data/pending_removal_sweeper.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/carried_servers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fake_transport.dart';
import '../../support/fixtures.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';
import '../../support/routing_fixtures.dart';
import '../../support/scripted_server.dart';
import '../../support/subscription_harness.dart';

void main() {
  final provider = SubscriptionHarness(secure: true);
  late RefreshScheduler scheduler;
  late FakeVpnService vpn;
  setUp(() {
    vpn = FakeVpnService();
    provider.active = ActiveConnection(vpn, provider.settings);
    provider.configs = ConfigRepository(provider.db, provider.active);
    scheduler = RefreshScheduler(
      subscriptions: provider.subscriptions,
      refresher: provider.refresher(),
      nowUtc: () => provider.now,
    );
  });
  tearDown(() => scheduler.stop());

  for (final header in ['new-url', 'new-domain']) {
    test(
      '$header keeps the chosen server and updates only at the new address',
      () async {
        final original = provider.server.url('/plan').replace(query: 'slot=1');
        final changesHostOnly = header == 'new-domain';
        final destination =
            changesHostOnly ? provider.server : await provider.extraServer();
        final address =
            changesHostOnly
                ? original.replace(host: 'localhost')
                : destination.url('/next');
        final id = await provider.create(original);
        valueOf(await provider.settings.setShareHwid(true));
        provider.server.script(
          ScriptedResponse.text(
            200,
            oneServerLink,
            headers: {
              header: changesHostOnly ? address.host : address.toString(),
              'profile-title': 'North',
              'routing': routingProfile(
                '{"name":"Plan","proxy":["one.example.com"]}',
              ),
              'etag': '"old"',
              'fallback-url': provider.server.url('/spare').toString(),
            },
          ),
        );
        destination.script(ScriptedResponse.empty(503));
        await scheduler.refreshDueNow();
        expect((await provider.rowOf(id)).url, original.toString());
        expect((await provider.rowOf(id)).moveUrl, address.toString());
        final server = (await provider.serversOf(id)).single;
        final selection = SelectedServer(server.id);
        valueOf(await provider.settings.setSelection(selection));
        expect(
          valueOf(await provider.configs.toggleServerFavourite(server.id)),
          isTrue,
        );
        valueOf(
          await provider.active.started([server.id], selection: selection),
        );
        vpn.emit(VpnStatus.connected);
        provider.active.settled();
        final rules = await provider.db.select(provider.db.rules).get();
        expect(rules, isNotEmpty);

        provider.server.script(ScriptedResponse.empty(304));
        destination.whenExhausted = ScriptedResponse.text(200, oneServerLink);
        valueOf(await scheduler.refreshNow(id));
        final moved = await provider.rowOf(id);
        expect(moved.url, address.toString());
        expect(moved.etag, isNull);
        expect(moved.fallbackUrl, isNull);
        provider.now = provider.now.add(const Duration(days: 1));
        await scheduler.refreshDueNow();

        final requests =
            destination == provider.server
                ? provider.server.requests
                : [
                  provider.server.requests.first,
                  destination.requests.first,
                  provider.server.requests.last,
                  ...destination.requests.skip(1),
                ];
        expect(requests.map((request) => request.header('host')), [
          original.authority,
          address.authority,
          original.authority,
          address.authority,
          address.authority,
        ]);
        final nextPath = changesHostOnly ? '/plan?slot=1' : '/next';
        expect(requests.map((request) => request.uri.toString()), [
          '/plan?slot=1',
          nextPath,
          '/plan?slot=1',
          nextPath,
          nextPath,
        ]);
        final device = await provider.settings.hwid();
        expect(
          requests.map((request) => request.header('x-hwid')),
          everyElement(device),
        );
        expect(requests[1].header('if-none-match'), isNull);
        expect(await provider.nameOf(id), 'North');
        final saved = (await provider.serversOf(id)).single;
        expect(saved.id, server.id);
        expect(saved.favourite, isTrue);
        expect(await provider.settings.readSelection(), selection);
        expect(provider.active.handedOver, [server.id]);
        expect(await provider.db.select(provider.db.rules).get(), rules);
      },
    );
  }
  group('the pending address', () {
    late Uri original;
    late Uri next;
    late Uri third;
    late int id;
    setUp(() async {
      original = provider.server.url();
      next = provider.server.url('/next').replace(host: 'localhost');
      third = provider.server.url('/third');
      id = await provider.create(original);
    });

    ScriptedResponse names(Uri target, {int status = 410, String body = ''}) =>
        ScriptedResponse.text(
          status,
          body,
          headers: {'new-url': target.toString()},
        );
    final list = ScriptedResponse.text(200, oneServerLink);
    final unavailable = ScriptedResponse.empty(503);
    Future<Subscription> update(List<ScriptedResponse> responses) async {
      provider.server.scriptAll(responses);
      valueOf(await scheduler.refreshNow(id));
      return provider.rowOf(id);
    }

    for (final code in [503, 404, 410, 402, 200]) {
      test('a pending $code cannot undo a validated list', () async {
        await update([list]);
        await provider.setColumns(
          id,
          SubscriptionsCompanion(
            moveUrl: Value(next.toString()),
            autoroutingUrl: Value(third.toString()),
          ),
        );
        provider.server.scriptAll([
          ScriptedResponse.empty(304),
          ScriptedResponse.text(code, 'stub', headers: {'retry-after': '60'}),
          ScriptedResponse.text(
            200,
            routingProfile('{"name":"Plan","proxy":["one.example.com"]}'),
          ),
        ]);
        final outcome = valueOf(await scheduler.refreshNow(id));
        expect(outcome.failure, isNull);
        expect(outcome.noServers, isNull);
        expect(outcome.held, isNull);
        expect(outcome.createdRefusalNotice, isFalse);
        expect((await provider.rowOf(id)).moveUrl, next.toString());
        expect(await provider.db.select(provider.db.rules).get(), isNotEmpty);
      });
    }
    test(
      'an unavailable destination keeps the primary payment status',
      () async {
        await update([list]);
        final row = await update([names(next, status: 402), unavailable]);
        expect(row.state, SubscriptionState.paymentRequired);
        expect(await provider.serversOf(id), isNotEmpty);
      },
    );

    for (final code in [301, 308]) {
      test('$code moves once through a temporary final hop', () async {
        final row = await update([
          ScriptedResponse.redirect(code, next.toString()),
          ScriptedResponse.redirect(302, '/temporary'),
          list,
        ]);
        expect(row.url, next.toString());
        expect(provider.server.requests.map((r) => r.path), [
          '/sub',
          '/next',
          '/temporary',
        ]);
      });
      test(
        '$code remembers a silent last hop before a backup answers',
        () async {
          await provider.setColumns(
            id,
            SubscriptionsCompanion(fallbackUrl: Value(third.toString())),
          );
          final row = await update([
            ScriptedResponse.redirect(code, next.toString()),
            ScriptedResponse.stalled(),
            list,
          ]);
          expect(row.moveUrl, next.toString());
          expect(provider.server.requests.map((r) => r.path), [
            '/sub',
            '/next',
            '/third',
          ]);
        },
      );
    }
    test('the total timeout preserves the permanent destination', () async {
      final client = HttpSubscriptionTransport(
        version: 'test',
        totalTimeout: const Duration(seconds: 1),
      );
      addTearDown(client.close);
      provider.server.scriptAll([
        ScriptedResponse.redirect(308, next.toString()),
        ScriptedResponse.stalled(),
      ]);
      valueOf(await provider.refresher(over: client).refresh(id));
      expect((await provider.rowOf(id)).moveUrl, next.toString());
      expect(provider.server.requests, hasLength(2));
    });
    test('a closed destination survives for the next update', () async {
      final closed = await ScriptedServer.secure();
      final missing = closed.url().replace(host: 'localhost');
      await closed.close();
      final row = await update([
        ScriptedResponse.redirect(301, missing.toString()),
      ]);
      expect(row.moveUrl, missing.toString());
      expect(row.url, original.toString());
    });
    test(
      'a chain of permanent redirects remembers the last host change',
      () async {
        final last = next.replace(path: '/last');
        final row = await update([
          ScriptedResponse.redirect(301, next.toString()),
          ScriptedResponse.redirect(308, last.toString()),
          list,
        ]);
        expect(row.url, last.toString());
        expect(provider.server.requests, hasLength(3));
      },
    );
    test('the first redirect can name a different address', () async {
      final row = await update([
        ScriptedResponse.empty(
          301,
          headers: {'location': next.toString(), 'new-url': third.toString()},
        ),
        unavailable,
        list,
      ]);
      expect(row.url, third.toString());
    });
    test('a backup survives silence while a move waits', () async {
      await provider.setColumns(
        id,
        SubscriptionsCompanion(fallbackUrl: Value(third.toString())),
      );
      final row = await update([
        names(next, status: 200, body: oneServerLink),
        unavailable,
      ]);
      expect(row.fallbackUrl, third.toString());
      expect((await update([unavailable, list, list])).url, next.toString());
      expect(provider.server.requests.map((r) => r.path), [
        '/sub',
        '/next',
        '/sub',
        '/third',
        '/next',
      ]);
    });
    for (final code in [204, 402, 410]) {
      test('$code keeps a list while the new address waits', () async {
        await update([
          names(next, status: 200, body: oneServerLink),
          unavailable,
        ]);
        final row = await update([
          ScriptedResponse.empty(code, headers: {'profile-title': 'North'}),
          unavailable,
        ]);
        expect(await provider.serversOf(id), isNotEmpty);
        expect(row.moveUrl, next.toString());
        expect(row.state, isNot(SubscriptionState.ended));
      });
    }
    test('a full primary list alone can withdraw a pending move', () async {
      await update([names(next), unavailable]);
      expect((await provider.rowOf(id)).moveUrl, next.toString());
      expect((await update([list])).moveUrl, isNull);
      expect(provider.server.requests, hasLength(3));
    });
    test(
      'a later redirect to a dead page cannot replace a remembered address',
      () async {
        await update([names(third), unavailable]);
        final row = await update([
          ScriptedResponse.redirect(301, next.toString()),
          unavailable,
          list,
        ]);
        expect(row.url, third.toString());
      },
    );
    test('the first destination with servers can name the next move', () async {
      final row = await update([
        names(next),
        names(third, status: 200, body: oneServerLink),
      ]);
      expect(row.url, next.toString());
      expect(row.moveUrl, third.toString());
      expect(
        (await update([ScriptedResponse.empty(304), list])).url,
        third.toString(),
      );
    });
    test(
      'downloading a profile after moving leaves no pending move back to itself',
      () async {
        final row = await update([
          names(next),
          ScriptedResponse.text(
            200,
            oneServerLink,
            headers: {'routing': 'incy://autorouting/add/$third'},
          ),
          ScriptedResponse.text(
            200,
            routingProfile(
              '{"name":"Current","proxy":["current.example.com"]}',
            ),
          ),
        ]);
        expect(row.url, next.toString());
        expect(row.moveUrl, isNull);
        expect(row.autoroutingUrl, third.toString());
        expect(await provider.db.select(provider.db.rules).get(), isNotEmpty);
      },
    );

    test('follows names through a closed address', () async {
      expect(
        (await update([names(next), names(third), list])).url,
        third.toString(),
      );
    });
    test('a loop stops without ending the subscription', () async {
      final row = await update([names(next), names(original)]);
      expect(provider.server.requests, hasLength(2));
      expect(row.state, SubscriptionState.transient);
    });
    test('a move takes at most five addresses', () async {
      await update([
        for (var i = 1; i <= 6; i++) names(provider.server.url('/$i')),
      ]);
      expect(provider.server.requests, hasLength(5));
      expect(
        (await provider.rowOf(id)).moveUrl,
        provider.server.url('/5').toString(),
      );
    });
    test(
      'a destination that needs payment supplies support but no list',
      () async {
        final row = await update([
          names(next),
          ScriptedResponse.empty(
            402,
            headers: {'support-url': 'https://help.test/'},
          ),
        ]);
        expect(row.url, original.toString());
        expect(row.state, SubscriptionState.paymentRequired);
        expect(row.supportUrl, 'https://help.test/');
      },
    );
    for (final answered in [true, false]) {
      test(
        'an allowed redirect that ${answered ? 'answers 503' : 'gets no answer'} asks for no second Allow',
        () async {
          final transport = FakeSubscriptionTransport([
            FetchResponse(
              status:
                  answered
                      ? const StatusCode(503)
                      : const TransportFailed(TransportFailure.unreachable),
              everyHopOnUsersNetwork: true,
              anyHopHttps: true,
              redirected: true,
              movedTo: next,
            ),
          ]);
          final leave = FetchLeave({
            fetchOriginOf(original),
            fetchOriginOf(next),
          });
          final outcome = valueOf(
            await provider
                .refresher(over: transport)
                .refresh(id, letThrough: leave),
          );
          expect(leave.end, isNull);
          expect(outcome.failure, isNotNull);
          expect((await provider.rowOf(id)).moveUrl, next.toString());
        },
      );
    }
    for (final (name, empty) in [
      ('402', ScriptedResponse.empty(402)),
      (
        'signed list',
        ScriptedResponse.empty(200, headers: {'profile-title': 'North'}),
      ),
    ]) {
      test(
        'an empty $name at the new address keeps the wait asked for',
        () async {
          await provider.setColumns(
            id,
            SubscriptionsCompanion(moveUrl: Value(next.toString())),
          );
          provider.server.scriptAll([
            ScriptedResponse.empty(429, headers: {'retry-after': '3600'}),
            empty,
          ]);
          final outcome = valueOf(await scheduler.refreshNow(id));
          expect(provider.server.requests, hasLength(2));
          expect(
            outcome.held?.until,
            provider.now.add(const Duration(hours: 1)),
          );
        },
      );
    }
    test(
      'an occupied destination joins only after delivering servers',
      () async {
        final other = await provider.create(next);
        await update([names(next), unavailable]);
        expect(await provider.subscriptions.read(other), isNotNull);
        expect((await update([unavailable, list])).url, next.toString());
        expect(await provider.subscriptions.read(other), isNull);
      },
    );
    for (final delivery in [
      'silent',
      'resident',
      'Allow',
      'unreachable profile',
    ]) {
      test(
        'a move keeps only routing from the shared address ($delivery)',
        () async {
          final other = await provider.create(next);
          String profile(String name) => routingProfile(
            '{"name":"$name","direct":["$name.example.com"],"dns":{"servers":["https://$name.example.com/q"]}}',
          );
          Future<void> deliver(int owner, String name) async {
            provider.server.script(
              ScriptedResponse.text(
                200,
                oneServerLink,
                headers: {'routing': profile(name)},
              ),
            );
            valueOf(await scheduler.refreshNow(owner));
          }

          if (delivery != 'silent') await deliver(other, 'resident');
          await deliver(id, 'old');
          provider.now = provider.now.add(const Duration(minutes: 1));
          if (delivery == 'Allow') {
            await provider.setColumns(
              id,
              SubscriptionsCompanion(moveUrl: Value(next.toString())),
            );
            final transport = FakeSubscriptionTransport([
              fetchResponse(
                200,
                body: oneServerLink,
                headers: {'routing': profile('later')},
              ),
            ]);
            valueOf(
              await provider
                  .refresher(over: transport)
                  .refresh(
                    id,
                    letThrough: FetchLeave({
                      fetchOriginOf(next),
                    }, forMove: true),
                  ),
            );
          } else {
            await update([
              names(next),
              if (delivery == 'unreachable profile') ...[
                ScriptedResponse.text(
                  200,
                  oneServerLink,
                  headers: {'routing': 'incy://autorouting/add/$third'},
                ),
                unavailable,
              ] else
                list,
            ]);
          }
          expect(await provider.subscriptions.read(other), isNull);
          final groups = (await provider.rules.loadGroups()).where(
            (entry) => entry.group.providerId == id,
          );
          final resident = delivery != 'silent';
          expect(
            groups.expand((entry) => entry.rules).map((rule) => rule.value),
            [if (resident) 'resident.example.com'],
          );
          expect(
            groups.firstOrNull?.group.dnsServers,
            resident ? '["https://resident.example.com/q"]' : null,
          );
        },
      );
    }

    group('the rules of a server after a move', () {
      late int other;
      setUp(() async => other = await provider.create(next));

      String profile(String name) => routingProfile(
        '{"name":"$name","direct":["$name.example.com"],"dns":{"servers":["https://$name.example.com/q"]}}',
      );
      ScriptedResponse delivers(String name) => ScriptedResponse.text(
        200,
        oneServerLink,
        headers: {'routing': profile(name)},
      );
      Future<int> refresh(int owner, List<ScriptedResponse> responses) async {
        provider.now = provider.now.add(const Duration(minutes: 1));
        provider.server.scriptAll(responses);
        return valueOf(await scheduler.refreshNow(owner)).providerId;
      }

      Future<RuleGroupWithRules?> groupOf(int owner) async =>
          (await provider.rules.loadGroups())
              .where((entry) => entry.group.providerId == owner)
              .firstOrNull;
      Future<List<String>> rulesOf(int owner) async => [
        for (final rule in (await groupOf(owner))?.rules ?? <RoutingRule>[])
          rule.value,
      ];
      Future<String?> dnsOf(int owner) async =>
          (await groupOf(owner))?.group.dnsServers;
      String dns(String name) => '["https://$name.example.com/q"]';
      Future<void> addRule(int owner, String value) async => valueOf(
        await provider.rules.addRule(
          groupId: (await groupOf(owner))!.group.id,
          kind: RuleKind.domain,
          value: value,
          outcome: RuleOutcome.reject,
        ),
      );
      Future<bool> stand(int owner) async =>
          await provider.subscriptions.read(owner) != null;

      test(
        'two that arrive at a silent address keep neither profile',
        () async {
          final arriving = await provider.create(third);
          await provider.configs.deleteProvider(other);
          await refresh(id, [delivers('x')]);
          await refresh(arriving, [delivers('y')]);
          await refresh(id, [names(next), list]);
          expect(await rulesOf(id), ['x.example.com']);
          expect(await dnsOf(id), dns('x'));

          expect(await refresh(arriving, [names(next), list]), id);
          expect(await stand(arriving), isFalse);
          expect(await rulesOf(id), isEmpty);
          expect(await dnsOf(id), isNull);
        },
      );

      for (final resident in [false, true]) {
        for (final answer in ['silent', 'Allow', 'unreachable profile']) {
          test(
            'an edited profile stays with its own servers '
            '($answer, resident ${resident ? "has rules" : "has none"})',
            () async {
              await refresh(other, [
                if (resident) delivers('resident') else list,
              ]);
              await refresh(id, [delivers('old')]);
              await addRule(id, 'mine.example.com');
              if (answer == 'Allow') {
                await provider.setColumns(
                  id,
                  SubscriptionsCompanion(moveUrl: Value(next.toString())),
                );
                final transport = FakeSubscriptionTransport([
                  fetchResponse(
                    200,
                    body: oneServerLink,
                    headers: {'routing': profile('later')},
                  ),
                ]);
                valueOf(
                  await provider
                      .refresher(over: transport)
                      .refresh(
                        id,
                        letThrough: FetchLeave({
                          fetchOriginOf(next),
                        }, forMove: true),
                      ),
                );
              } else {
                await refresh(id, [
                  names(next),
                  if (answer == 'silent')
                    list
                  else ...[
                    ScriptedResponse.text(
                      200,
                      oneServerLink,
                      headers: {'routing': 'incy://autorouting/add/$third'},
                    ),
                    unavailable,
                  ],
                ]);
              }
              expect((await provider.rowOf(id)).url, next.toString());
              expect(await stand(other), isTrue);
              expect(await rulesOf(id), [
                'old.example.com',
                'mine.example.com',
              ]);
              expect(await dnsOf(id), dns('old'));
              expect(await rulesOf(other), [
                if (resident) 'resident.example.com',
              ]);
              expect(await dnsOf(other), resident ? dns('resident') : null);
            },
          );
        }
      }

      test(
        'the new address resolves an edit by delivering a profile',
        () async {
          await refresh(id, [delivers('old')]);
          await addRule(id, 'mine.example.com');
          await refresh(id, [names(next), list]);
          expect(await stand(other), isTrue);
          await refresh(id, [delivers('new')]);
          expect(await stand(other), isFalse);
          expect(await rulesOf(id), ['new.example.com']);
          expect(await dnsOf(id), dns('new'));
        },
      );

      test('an edit of the resident survives with its profile', () async {
        await refresh(other, [delivers('resident')]);
        await addRule(other, 'mine.example.com');
        await refresh(id, [delivers('old')]);
        await refresh(id, [names(next), list]);
        expect(await stand(other), isFalse);
        expect(await rulesOf(id), ['resident.example.com', 'mine.example.com']);
        expect(await dnsOf(id), dns('resident'));
      });

      test('edits on both sides keep the two apart', () async {
        await refresh(other, [delivers('resident')]);
        await addRule(other, 'theirs.example.com');
        await refresh(id, [delivers('old')]);
        await addRule(id, 'mine.example.com');
        await refresh(id, [names(next), list]);
        expect(await stand(other), isTrue);
        expect(await rulesOf(id), ['old.example.com', 'mine.example.com']);
        expect(await rulesOf(other), [
          'resident.example.com',
          'theirs.example.com',
        ]);
      });

      for (final edited in [false, true]) {
        test('a session delays the join of ${edited ? "an edited" : "a"} '
            'profile without changing its outcome', () async {
          await refresh(other, [delivers('resident')]);
          await refresh(id, [delivers('old')]);
          if (edited) await addRule(id, 'mine.example.com');
          final server = (await provider.serversOf(id)).single;
          valueOf(await provider.active.started([server.id]));
          await refresh(id, [names(next), list]);
          expect(await stand(other), isTrue);
          expect(await rulesOf(id), [
            'old.example.com',
            if (edited) 'mine.example.com',
          ]);

          provider.active.ended();
          await provider.active.recorded;
          valueOf(await provider.configs.joinSameAddress());
          expect(await stand(other), edited);
          expect(await rulesOf(id), [
            if (edited) ...[
              'old.example.com',
              'mine.example.com',
            ] else
              'resident.example.com',
          ]);
        });
      }

      for (final edited in [false, true]) {
        test('a profile is a former one after a second and a third move '
            '(${edited ? "edited" : "unedited"})', () async {
          final second = next.replace(path: '/second');
          final last = next.replace(path: '/last');
          final resident = await provider.create(last);
          await refresh(id, [delivers('old')]);
          await provider.configs.deleteProvider(other);
          await refresh(id, [names(next), delivers('first')]);
          if (edited) await addRule(id, 'mine.example.com');
          await refresh(id, [names(second), list]);
          expect(await rulesOf(id), [
            'first.example.com',
            if (edited) 'mine.example.com',
          ]);
          await refresh(id, [names(last), list]);
          expect((await provider.rowOf(id)).url, last.toString());
          expect(await stand(resident), edited);
          expect(await rulesOf(id), [
            if (edited) ...['first.example.com', 'mine.example.com'],
          ]);
          expect(await dnsOf(id), edited ? dns('first') : null);
        });
      }

      group('with an app list', () {
        ScriptedResponse lists(String app, {String? routing}) =>
            ScriptedResponse.text(
              200,
              oneServerLink,
              headers: {
                'per-app-proxy-mode': 'bypass',
                'per-app-proxy-list': app,
                if (routing != null) 'routing': routing,
              },
            );

        test('only the former profile goes', () async {
          await refresh(id, [lists('com.old', routing: profile('old'))]);
          await refresh(id, [names(next), lists('com.fresh')]);
          expect(await stand(other), isFalse);
          expect(await rulesOf(id), ['com.fresh']);
          expect(await dnsOf(id), isNull);
        });

        test('a stop after the move leaves no app of the former list', () async {
          await refresh(id, [lists('com.old')]);
          await provider.db.customStatement(
            "CREATE TRIGGER fail_answer BEFORE UPDATE OF traffic_up ON subscriptions BEGIN SELECT RAISE(ABORT, 'test'); END",
          );
          provider.server.scriptAll([names(next), lists('com.fresh')]);
          expect(await scheduler.refreshNow(id), isA<Err>());
          await provider.db.customStatement('DROP TRIGGER fail_answer');
          expect(await stand(other), isTrue);
          valueOf(await provider.configs.settleUnseenSessionEnd());
          expect(await stand(other), isFalse);
          expect(await rulesOf(id), ['com.fresh']);
        });

        test('rules of the user alone follow the join', () async {
          await refresh(id, [lists('com.old')]);
          await addRule(id, 'mine.example.com');
          await refresh(id, [names(next), lists('com.fresh')]);
          expect(await stand(other), isFalse);
          expect(
            await rulesOf(id),
            unorderedEquals(['mine.example.com', 'com.fresh']),
          );
        });

        test('a delivered profile outranks a later list without one', () async {
          await refresh(other, [delivers('resident')]);
          await refresh(id, [lists('com.old')]);
          await refresh(id, [names(next), lists('com.fresh')]);
          expect(await stand(other), isFalse);
          expect(await rulesOf(id), contains('resident.example.com'));
          expect(await dnsOf(id), dns('resident'));
        });
      });

      test('a withdrawal at the new address counts as its word', () async {
        await refresh(other, [delivers('resident')]);
        await refresh(id, [delivers('old')]);
        await refresh(id, [
          names(next),
          ScriptedResponse.text(
            200,
            oneServerLink,
            headers: {'routing-enable': '0'},
          ),
        ]);
        expect(await stand(other), isFalse);
        expect(await rulesOf(id), isEmpty);
        expect(await dnsOf(id), isNull);
      });
    });

    test(
      'a refused join leaves the committed update and its refusals visible',
      () async {
        final other = await provider.create(next);
        await provider.db.customStatement(
          "CREATE TRIGGER refuse BEFORE DELETE ON providers BEGIN SELECT RAISE(ABORT, 'test'); END",
        );
        provider.server.scriptAll([
          names(next),
          ScriptedResponse.text(200, '$oneServerLink\nvless://bad'),
        ]);
        final outcome = valueOf(await scheduler.refreshNow(id));
        expect(outcome.providerId, id);
        expect(scheduler.refusedOf(id), isNotEmpty);
        expect(await provider.serversOf(id), hasLength(1));
        expect(await provider.subscriptions.read(other), isNotNull);
      },
    );

    test('a later profile resolves a join held for an edited rule', () async {
      final other = await provider.create(next);
      final profile = ScriptedResponse.text(
        200,
        oneServerLink,
        headers: {
          'routing': routingProfile(
            '{"name":"Plan","proxy":["one.example.com"]}',
          ),
        },
      );
      provider.server.script(profile);
      valueOf(await scheduler.refreshNow(other));
      final rule = await provider.db.select(provider.db.rules).getSingle();
      valueOf(
        await provider.rules.updateRule(rule.id, value: 'edited.example.com'),
      );
      await update([names(next), profile]);
      expect(await provider.subscriptions.read(other), isNotNull);
      provider.server.script(profile);
      final outcome = valueOf(await scheduler.refreshNow(other));
      expect(outcome.providerId, id);
      expect(await provider.subscriptions.read(other), isNull);
      expect(
        (await provider.db.select(provider.db.rules).getSingle()).value,
        'one.example.com',
      );
    });

    test(
      'a failed server write leaves the old address and pending move',
      () async {
        await provider.db.customStatement(
          "CREATE TRIGGER refuse BEFORE INSERT ON servers BEGIN SELECT RAISE(ABORT, 'test'); END",
        );
        provider.server.scriptAll([names(next), list]);
        expect(await scheduler.refreshNow(id), isA<Err>());
        final row = await provider.rowOf(id);
        expect(row.url, original.toString());
        expect(row.moveUrl, next.toString());
        expect(await provider.serversOf(id), isEmpty);
      },
    );
    test(
      'the pending host is redacted and an ended subscription retries',
      () async {
        await provider.setColumns(
          id,
          const SubscriptionsCompanion(state: Value(SubscriptionState.ended)),
        );
        final row = await update([names(next), unavailable]);
        expect(row.state, SubscriptionState.transient);
        expect(
          await provider.subscriptions.watchHosts().first,
          contains(next.host),
        );
      },
    );

    test('a backup can name the next address on a refusal', () async {
      await provider.setColumns(
        id,
        SubscriptionsCompanion(fallbackUrl: Value(third.toString())),
      );
      final row = await update([unavailable, names(next), list]);
      expect(row.url, next.toString());
      expect(row.fallbackUrl, isNull);
    });

    test('a backup that is also the destination is asked once', () async {
      await provider.setColumns(
        id,
        SubscriptionsCompanion(fallbackUrl: Value(next.toString())),
      );
      final row = await update([names(next), list]);
      expect(row.url, next.toString());
      expect(provider.server.requests, hasLength(2));
    });

    test(
      'a pasted link stops an earlier answer before the next dial',
      () async {
        provider.server.beforeReply = (_) async {
          valueOf(
            await provider.subscriptions.replaceAddress(id, third.toString()),
          );
        };
        provider.server.script(names(next));
        expect(valueOf(await scheduler.refreshNow(id)).isOvertaken, isTrue);
        expect(provider.server.requests, hasLength(1));
        expect((await provider.rowOf(id)).url, third.toString());
      },
    );
    for (final joined in [false, true]) {
      test(
        joined
            ? 'a second join within one second overtakes an empty answer'
            : 'a successful move overtakes a late empty answer at the surviving address',
        () async {
          if (joined) {
            await update([list]);
            await provider.setColumns(
              id,
              const SubscriptionsCompanion(lastFetchAt: Value(null)),
            );
          }
          final fresh = await provider.create(next);
          final waiting = Completer<void>();
          final deliver = Completer<void>();
          provider.server.beforeReply = (path) async {
            if (path != '/sub' || waiting.isCompleted) return;
            waiting.complete();
            await deliver.future;
          };
          provider.server.scriptAll([
            ScriptedResponse.empty(204, headers: {'profile-title': 'Empty'}),
            names(original),
            list,
          ]);
          final old = provider.refresher().refresh(id);
          await waiting.future;
          final moved = valueOf(await scheduler.refreshNow(fresh));
          deliver.complete();
          expect(moved.providerId, id);
          final late = valueOf(await old);
          expect(await provider.serversOf(id), isNotEmpty);
          expect(late.isOvertaken, isTrue);
        },
      );
    }

    for (final confirm in [false, true]) {
      test(
        'a ${confirm ? "304" : "list write"} in the same second overtakes an empty answer',
        () async {
          await update([list]);
          provider.server.beforeReply = (_) async {
            if (confirm) {
              valueOf(
                await provider.subscriptions.touchFetched(id, provider.now),
              );
            } else {
              valueOf(
                await provider.configs.refreshServers(id, [
                  vlessServer(
                    oneServerLink,
                    name: 'One',
                    host: 'one.example.com',
                  ),
                ], isConnected: (_) => false),
              );
            }
          };
          provider.server.script(ScriptedResponse.empty(204));
          expect(valueOf(await scheduler.refreshNow(id)).isOvertaken, isTrue);
          expect(await provider.serversOf(id), isNotEmpty);
        },
      );
    }

    test('a backup redirect alone cannot replace the primary', () async {
      await provider.setColumns(
        id,
        SubscriptionsCompanion(fallbackUrl: Value(third.toString())),
      );
      final row = await update([
        unavailable,
        ScriptedResponse.redirect(308, next.toString()),
        list,
      ]);
      expect(row.url, original.toString());
      expect(row.moveUrl, isNull);
    });

    for (final code in [302, 303, 307]) {
      test('a $code before a permanent redirect keeps the address', () async {
        final row = await update([
          ScriptedResponse.redirect(code, third.toString()),
          ScriptedResponse.redirect(301, next.toString()),
          list,
        ]);
        expect(row.url, original.toString());
        expect(row.moveUrl, isNull);
      });
    }
    test('a permanent redirect within a host keeps the address', () async {
      final row = await update([
        ScriptedResponse.redirect(301, third.toString()),
        list,
      ]);
      expect(row.url, original.toString());
      expect(row.moveUrl, isNull);
    });
    test('a list rolled back with its metadata announces no change', () async {
      var announced = false;
      final listener = provider.configs.selectionInputChanges.listen(
        (_) => announced = true,
      );
      addTearDown(listener.cancel);
      await provider.db.customStatement(
        "CREATE TRIGGER fail_answer BEFORE UPDATE OF last_fetch_at ON subscriptions BEGIN SELECT RAISE(ABORT, 'test'); END",
      );
      provider.server.script(list);
      expect(await scheduler.refreshNow(id), isA<Err>());
      await pumpEventQueue();
      expect(await provider.serversOf(id), isEmpty);
      expect(announced, isFalse);
    });

    test(
      'a stop after the move leaves a complete list due immediately',
      () async {
        await provider.db.customStatement(
          "CREATE TRIGGER fail_answer BEFORE UPDATE OF traffic_up ON subscriptions BEGIN SELECT RAISE(ABORT, 'test'); END",
        );
        provider.server.scriptAll([names(next), list]);
        expect(await scheduler.refreshNow(id), isA<Err>());
        final row = await provider.rowOf(id);
        expect(row.url, next.toString());
        expect(row.lastFetchAt, isNull);
        expect(row.etag, isNull);
        expect(row.moveUrl, isNull);
        expect(await provider.serversOf(id), hasLength(1));
      },
    );

    test('a live session keeps both subscriptions after a move', () async {
      final other = await provider.create(next);
      await update([list]);
      final server = (await provider.serversOf(id)).single;
      valueOf(
        await provider.active.started([
          server.id,
        ], selection: SelectedServer(server.id)),
      );
      vpn.emit(VpnStatus.connected);
      provider.active.settled();
      expect((await update([names(next), list])).url, next.toString());
      expect(await provider.subscriptions.read(other), isNotNull);
      expect(provider.active.handedOver, [server.id]);
    });

    group('two engines', () {
      setUp(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
      tearDown(
        () => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false,
      );
      late AppDatabase app;
      late AppDatabase job;
      late SubscriptionRepository subscriptions;
      late int groupId;
      late Completer<void> waiting;
      late Completer<void> deliver;
      void hold(String path) {
        provider.server.beforeReply = (requested) async {
          if (requested != path || waiting.isCompleted) return;
          waiting.complete();
          await deliver.future;
        };
      }

      SubscriptionRefresher engine(AppDatabase store) {
        final settings = SettingsRepository(store);
        final active = StoredCarriedServers(settings);
        return SubscriptionRefresher(
          transport: provider.transport,
          subscriptions: SubscriptionRepository(store),
          configs: ConfigRepository(store, active),
          settings: settings,
          active: active,
          rules: RuleRepository(store),
          nowUtc: () => provider.now,
          recordsNoAnswer: store == app,
        );
      }

      setUp(() async {
        final folder = await Directory.systemTemp.createTemp('glitch_moves');
        final file = File('${folder.path}${Platform.pathSeparator}glitch.db');
        app = AppDatabase(NativeDatabase(file));
        job = AppDatabase(NativeDatabase(file));
        subscriptions = SubscriptionRepository(app);
        groupId =
            valueOf(
              await subscriptions.createSubscription(original.toString()),
            ).providerId;
        waiting = Completer<void>();
        deliver = Completer<void>();
        addTearDown(() async {
          if (!deliver.isCompleted) deliver.complete();
          await app.close();
          await job.close();
          await folder.delete(recursive: true);
        });
      });

      test(
        'Auto connects with both favourites and the edited rule after a background move',
        () async {
          vpn.reportsSteps = true;
          final container = makeContainer(
            app,
            overrides: [
              vpnServiceProvider.overrideWithValue(vpn),
              subscriptionTransportProvider.overrideWithValue(
                provider.transport,
              ),
            ],
          );
          container.read(pendingRemovalSweeperProvider);
          final home = container.read(homeControllerProvider.notifier);
          await home.selectionRestored;
          const second = 'vless://uuid@two.example.com:443#Two';
          provider.server.scriptAll([
            list,
            ScriptedResponse.text(
              200,
              second,
              headers: {
                'routing': routingProfile(
                  '{"name":"Plan","proxy":["one.example.com"]}',
                ),
              },
            ),
            names(next),
            ScriptedResponse.text(200, '$oneServerLink\n$second'),
          ]);
          valueOf(await home.refreshSubscription(groupId));
          final added =
              valueOf(await home.addSubscription(next.toString()))
                  as FirstFetchLanded;
          final younger = added.added.providerId;
          final configs = container.read(configRepositoryProvider);
          for (final server in await app.select(app.servers).get()) {
            valueOf(await configs.toggleServerFavourite(server.id));
          }
          final rules = container.read(ruleRepositoryProvider);
          final rule = await app.select(app.rules).getSingle();
          valueOf(await rules.updateRule(rule.id, value: 'edited.example.com'));
          valueOf(await home.selectGroupAuto(ProviderGroupKey(younger)));
          valueOf(await home.connect());
          final active = container.read(activeConnectionProvider);
          await active.recorded;
          expect(vpn.status.status, VpnStatus.connected);
          valueOf(await engine(job).refresh(groupId, background: true));
          expect((await subscriptions.read(groupId))!.url, next.toString());
          expect(await subscriptions.read(younger), isNotNull);
          final joined = configs.subscriptionJoins.first.timeout(
            const Duration(seconds: 3),
          );
          await home.disconnect();
          expect((await joined).kept, groupId);
          expect(
            (await app.select(app.subscriptions).getSingle()).providerId,
            groupId,
          );
          final servers = await app.select(app.servers).get();
          expect(servers.where((server) => server.favourite), hasLength(2));
          final group = (await rules.loadGroups()).singleWhere(
            (group) => group.group.providerId == groupId,
          );
          expect(group.rules.single.value, 'edited.example.com');
          expect(
            await container.read(settingsRepositoryProvider).readSelection(),
            SelectedBalancer.ofProvider(groupId),
          );
          valueOf(await home.connect());
          expect(vpn.status.status, VpnStatus.connected);
          expect(
            active.handedOver,
            unorderedEquals(servers.map((server) => server.id)),
          );
          await active.recorded;
        },
      );

      test(
        'a late result follows a group joined by the other engine',
        () async {
          final younger =
              valueOf(
                await subscriptions.createSubscription(next.toString()),
              ).providerId;
          hold('/next');
          provider.server.scriptAll([
            ScriptedResponse.empty(204),
            names(next),
            list,
          ]);
          final late = engine(app).refresh(younger);
          await waiting.future;
          valueOf(await engine(job).refresh(groupId, background: true));
          deliver.complete();
          final outcome = valueOf(await late);
          expect(outcome.isOvertaken, isTrue);
          expect(outcome.providerId, groupId);
          expect(await subscriptions.read(younger), isNull);
          expect(await app.select(app.servers).get(), hasLength(1));
        },
      );

      for (final status in [204, 304, 410]) {
        test(
          'a late $status cannot undo a move from the other engine',
          () async {
            hold('/sub');
            provider.server.scriptAll([
              ScriptedResponse.empty(status, headers: {'profile-title': 'old'}),
              names(next),
              list,
            ]);
            final old = engine(app).refresh(groupId);
            await waiting.future;
            valueOf(await engine(job).refresh(groupId, background: true));
            deliver.complete();
            expect(valueOf(await old).isOvertaken, isTrue);
            expect((await subscriptions.read(groupId))!.url, next.toString());
            expect(await app.select(app.servers).get(), hasLength(1));
            expect(await app.select(app.notices).get(), isEmpty);
          },
        );
      }
      test('a late new list cannot replace a newer pending name', () async {
        hold('/next');
        provider.server.scriptAll([
          names(next),
          list,
          names(third),
          unavailable,
        ]);
        final old = engine(app).refresh(groupId);
        await waiting.future;
        valueOf(await engine(job).refresh(groupId, background: true));
        deliver.complete();
        expect(valueOf(await old).isOvertaken, isTrue);
        expect((await subscriptions.read(groupId))!.moveUrl, third.toString());
        expect(await app.select(app.servers).get(), isEmpty);
      });
      test('a late profile cannot restore the old rules', () async {
        hold('/third');
        provider.server.scriptAll([
          ScriptedResponse.text(
            200,
            oneServerLink,
            headers: {'routing': 'incy://autorouting/add/$third'},
          ),
          ScriptedResponse.text(
            200,
            routingProfile('{"name":"Old","proxy":["old.example.com"]}'),
          ),
          names(next),
          list,
        ]);
        final old = engine(app).refresh(groupId);
        await waiting.future.timeout(const Duration(seconds: 3));
        valueOf(await engine(job).refresh(groupId, background: true));
        deliver.complete();
        expect(valueOf(await old).isOvertaken, isTrue);
        expect(await app.select(app.rules).get(), isEmpty);
      });
      test('a headless answer saves a name alongside its validators', () async {
        provider.server.scriptAll([
          ScriptedResponse.text(
            200,
            oneServerLink,
            headers: {'new-url': next.toString(), 'etag': 'old'},
          ),
          unavailable,
          ScriptedResponse.empty(304),
          list,
        ]);
        valueOf(await engine(job).refresh(groupId, background: true));
        expect((await subscriptions.read(groupId))!.moveUrl, next.toString());
        valueOf(await engine(app).refresh(groupId));
        expect(provider.server.requests[2].header('if-none-match'), 'old');
        expect((await subscriptions.read(groupId))!.url, next.toString());
      });
      test('deletion stops the next request', () async {
        hold('/sub');
        provider.server.script(names(next));
        final old = engine(app).refresh(groupId);
        await waiting.future;
        await job.delete(job.providers).go();
        deliver.complete();
        expect(failureOf(await old), isA<ProviderMissing>());
        expect(provider.server.requests, hasLength(1));
      });
    });
  });
}
