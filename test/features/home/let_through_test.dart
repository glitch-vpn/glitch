// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode, StandardDns;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/let_through_offer.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/ended_leave.dart';
import '../../support/fake_transport.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fake_windows_kill_switch.dart';
import '../../support/fixtures.dart';
import '../../support/provider_container.dart';
import '../../support/results.dart';

const _url = 'https://panel.example.com/sub/token';
const _on = WindowsKillSwitchState(on: true, reported: true);

class _AnsweringTransport extends FakeSubscriptionTransport {
  _AnsweringTransport(this.totalTimeout, this._answer) : super(const []);

  @override
  final Duration totalTimeout;
  final Future<FetchResponse> Function(Uri url, FetchLeave? letThrough) _answer;

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    Duration within = subscriptionTimeout,
  }) => _answer(url, letThrough);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late FakeVpnService vpn;
  late List<Duration> waits;

  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    db = AppDatabase.inMemory();
    vpn = FakeVpnService()..supportsFetchPass = true;
    waits = [];
  });
  tearDown(() async {
    debugDefaultTargetPlatformOverride = null;
    await db.close();
  });

  ProviderContainer over(
    List<FetchResponse> responses, {
    SubscriptionTransport? transport,
    WindowsKillSwitchState killSwitch = _on,
    bool proxied = false,
  }) => makeContainer(
    db,
    overrides: [
      vpnServiceProvider.overrideWithValue(vpn),
      subscriptionTransportProvider.overrideWithValue(
        transport ?? FakeSubscriptionTransport(responses),
      ),
      windowsKillSwitchProvider.overrideWith(
        () => FakeWindowsKillSwitch(killSwitch),
      ),
      if (proxied)
        runningProxyProvider.overrideWithValue(
          const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
        ),
      firstFetchWaitProvider.overrideWithValue(
        (delay) async => waits.add(delay),
      ),
    ],
  );

  FetchLeave leave() => FetchLeave({letThroughOriginOf(_url)!});

  FetchResponse cutBy(LetThroughEnd end) => endedBy(
    FetchResponse.failed(const TransportFailed(TransportFailure.unreachable)),
    end,
  );

  Future<int> stored(ProviderContainer container) async =>
      valueOf(
        await container
            .read(subscriptionRepositoryProvider)
            .createSubscription(_url),
      ).providerId;

  test(
    'one leave follows the new address, and the next update needs another',
    () async {
      const target = 'https://new.example.com/list';
      final transport = FakeSubscriptionTransport([
        fetchResponse(410, headers: const {'new-url': target}),
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final home = container.read(homeControllerProvider.notifier);
      final given = leave();

      final landed = valueOf(
        await home.addSubscription(_url, letThrough: given),
      );

      expect(landed, isA<FirstFetchLanded>());
      expect(given.end, isNull);
      expect(transport.calls.map((call) => '${call.url}'), [_url, target]);
      final row = await db.select(db.subscriptions).getSingle();
      expect(row.url, target);
      expect(
        failureOf(await home.refreshSubscription(row.providerId)),
        isA<KillSwitchHolding>(),
      );
      expect(transport.calls, hasLength(2));
    },
  );

  group('an add while the kill switch holds', () {
    test('stores and asks nothing until it is let through', () async {
      final transport = FakeSubscriptionTransport([
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final home = container.read(homeControllerProvider.notifier);
      final created = <int>[];

      expect(
        failureOf(await home.addSubscription(_url, onCreated: created.add)),
        isA<KillSwitchHolding>(),
      );
      expect(created, isEmpty);
      expect(
        await container.read(subscriptionRepositoryProvider).watchAll().first,
        isEmpty,
      );
      expect(transport.calls, isEmpty);

      final given = leave();
      final fetched = valueOf(
        await home.addSubscription(
          _url,
          onCreated: created.add,
          letThrough: given,
        ),
      );

      expect((fetched as FirstFetchLanded).added.serverCount, 1);
      expect(created, hasLength(1));
      expect(transport.calls.single.letThrough, same(given));
      await pumpEventQueue();
      expect(vpn.pingedLinks, isEmpty);
    });

    test('is made once, whatever it came to', () async {
      final transport = FakeSubscriptionTransport([fetchResponse(503)]);
      final container = over(const [], transport: transport);

      final fetched = valueOf(
        await container
            .read(homeControllerProvider.notifier)
            .addSubscription(_url, letThrough: leave()),
      );

      final failed = fetched as FirstFetchFailed;
      expect(failed.noServers.failure?.status, 503);
      expect(transport.calls, hasLength(1));
      expect(waits, isEmpty);
    });

    test('keeps the subscription whatever its leave ended on', () async {
      final container = over([
        cutBy(NeedsOrigin(letThroughOriginOf('http://cdn.example.com/')!)),
      ]);

      final fetched = valueOf(
        await container
            .read(homeControllerProvider.notifier)
            .addSubscription(_url, letThrough: leave()),
      );

      final failed = fetched as FirstFetchFailed;
      expect(
        await container
            .read(subscriptionRepositoryProvider)
            .read(failed.providerId),
        isNotNull,
      );
    });
  });

  group('an update while the kill switch holds', () {
    test(
      'a second leave during the same update sends no second request',
      () async {
        final transport = HeldSubscriptionTransport([
          fetchResponse(200, body: oneServerLink),
        ]);
        final container = over(const [], transport: transport);
        final id = await stored(container);
        final home = container.read(homeControllerProvider.notifier);
        final first = home.refreshSubscription(id, letThrough: leave());
        await transport.entered.future;
        final second = home.refreshSubscription(id, letThrough: leave());
        transport.release();
        await Future.wait([first, second]);
        expect(transport.calls, hasLength(1));
      },
    );

    test('goes with a leave alone', () async {
      final transport = FakeSubscriptionTransport([
        cutBy(const BrokenOff()),
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final id = await stored(container);
      final home = container.read(homeControllerProvider.notifier);

      expect(
        failureOf(await home.refreshSubscription(id)),
        isA<KillSwitchHolding>(),
      );
      expect(transport.calls, isEmpty);

      final broken = valueOf(
        await home.refreshSubscription(id, letThrough: leave()),
      );
      expect(broken.fetchFailed, isTrue);

      final landed = valueOf(
        await home.refreshSubscription(id, letThrough: leave()),
      );
      expect(landed.fetchFailed, isFalse);
    });

    test('is not joined to a fetch that is open without its leave', () async {
      final transport = HeldSubscriptionTransport([
        fetchResponse(503),
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final id = await stored(container);
      final scheduler = container.read(refreshSchedulerProvider);
      final ordinary = scheduler.refreshNow(id);
      await transport.entered.future;

      final given = leave();
      final letThrough = scheduler.refreshNow(id, letThrough: given);
      transport.release();

      expect(valueOf(await ordinary).failure?.status, 503);
      expect(valueOf(await letThrough).failure, isNull);
      expect(transport.calls.map((call) => call.letThrough), [null, given]);
    });

    test('is not joined to another that waited for the same fetch', () async {
      final transport = HeldSubscriptionTransport([
        fetchResponse(503),
        fetchResponse(200, body: oneServerLink),
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final id = await stored(container);
      final scheduler = container.read(refreshSchedulerProvider);
      final ordinary = scheduler.refreshNow(id);
      await transport.entered.future;

      final leaves = [leave(), leave()];
      final letThrough = [
        for (final given in leaves) scheduler.refreshNow(id, letThrough: given),
      ];
      transport.release();
      await Future.wait([ordinary, ...letThrough]);

      expect(transport.calls.map((call) => call.letThrough), [null, ...leaves]);
    });
  });

  group('Update all past the kill switch', () {
    const urls = [
      'https://one.example.com/sub',
      'http://two.example.com/sub',
      'https://three.example.com/sub',
    ];

    Future<List<int>> storedAll(ProviderContainer container) async => [
      for (final url in urls)
        valueOf(
          await container
              .read(subscriptionRepositoryProvider)
              .createSubscription(url),
        ).providerId,
    ];

    Map<int, FetchLeave> leavesFor(List<int> ids) => {
      for (final (index, id) in ids.indexed)
        id: FetchLeave({letThroughOriginOf(urls[index])!}),
    };

    /// As Home does while the question stands over it.
    Future<HomeController> home(ProviderContainer container) async {
      container.listen(letThroughOfferedProvider, (_, _) {});
      await container.read(fetchPassSupportedProvider.future);
      return container.read(homeControllerProvider.notifier);
    }

    test('goes one after another, each with its own leave', () async {
      final transport = HeldSubscriptionTransport([
        fetchResponse(200, body: oneServerLink),
        fetchResponse(403),
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final ids = await storedAll(container);
      final leaves = leavesFor(ids);
      final controller = await home(container);

      final update = controller.refreshEverySubscription(letThrough: leaves);
      await transport.entered.future;
      await pumpEventQueue();
      expect(
        container.read(homeControllerProvider).refreshing,
        ids.toSet(),
        reason: 'the button shows the whole round',
      );
      transport.release();
      final answers = valueOf(await update);

      expect(transport.calls.map((call) => call.letThrough), leaves.values);
      expect(
        [for (final id in ids) answers[id]!.fetchFailed],
        [false, true, false],
      );
      expect(container.read(homeControllerProvider).refreshing, isEmpty);
    });

    for (final (name, end) in <(String, LetThroughEnd?)>[
      ('after the first', null),
      ('and cuts the first', const BrokenOff()),
      ('and the service refuses the first', const NotLetThrough()),
    ]) {
      test(
        'a VPN that comes up $name takes the rest the ordinary way',
        () async {
          final connecting = Completer<void>();
          final transport = InterceptingSubscriptionTransport(
            [
              if (end == null)
                fetchResponse(200, body: oneServerLink)
              else
                cutBy(end),
              fetchResponse(200, body: oneServerLink),
            ],
            host: 'one.example.com',
            onRequest: () async {
              if (connecting.isCompleted) return;
              vpn.emit(VpnStatus.connecting);
              await pumpEventQueue();
              connecting.complete();
            },
          );
          final container = over(const [], transport: transport);
          final ids = await storedAll(container);
          final controller = await home(container);

          final update = controller.refreshEverySubscription(
            letThrough: leavesFor(ids),
          );
          await connecting.future;
          await pumpEventQueue(times: 200);
          expect(
            transport.calls,
            hasLength(1),
            reason: 'the connect is awaited',
          );
          vpn.emit(VpnStatus.connected);
          final answers = valueOf(await update);
          await container.read(geoGroupFetcherProvider).idle;

          final [first, ...rest] = transport.calls;
          expect(first.letThrough, isNotNull);
          expect(rest.map((call) => call.letThrough), everyElement(isNull));
          expect(rest, hasLength(end == null ? 2 : 3));
          expect(answers.values.map((answer) => answer.fetchFailed), [
            false,
            false,
            false,
          ]);
        },
      );
    }

    group('a connect that cuts the first', () {
      const first = 'https://one.example.com/sub';
      final unreachable = FetchResponse.failed(
        const TransportFailed(TransportFailure.unreachable),
      );
      final list = fetchResponse(200, body: oneServerLink);

      late ProviderContainer container;
      late List<int> ids;
      late List<Uri> askedThroughVpn;

      Future<void> report({required bool linkUp}) async {
        vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: linkUp));
        await pumpEventQueue();
      }

      /// [throughVpn] answers what goes the ordinary way, [nth] of that address.
      Future<EveryRefresh> updateAll(
        Future<FetchResponse> Function(Uri url, int nth) throughVpn, {
        Duration totalTimeout = subscriptionTimeout,
        Duration? letOutWait,
        bool Function()? stillWanted,
        bool isKnownToCarry = true,
      }) async {
        askedThroughVpn = [];
        final cut = Completer<void>();
        final transport = _AnsweringTransport(totalTimeout, (url, leave) async {
          if (leave == null) {
            askedThroughVpn.add(url);
            return throughVpn(
              url,
              askedThroughVpn.where((asked) => asked == url).length,
            );
          }
          vpn.emit(VpnStatus.connecting);
          await pumpEventQueue();
          leave.end = const BrokenOff();
          cut.complete();
          return unreachable;
        });
        container = over(const [], transport: transport);
        ids = await storedAll(container);
        final controller = await home(container);
        // Built later, it would miss the report that comes with the session.
        container.listen(reportedStatsProvider, (_, _) {});
        if (letOutWait != null) controller.letOutWait = letOutWait;
        final update = controller.refreshEverySubscription(
          letThrough: leavesFor(ids),
          stillWanted: stillWanted ?? () => true,
        );
        await cut.future;
        await pumpEventQueue();
        vpn.emit(VpnStatus.connected);
        if (isKnownToCarry) await report(linkUp: true);
        final answers = valueOf(await update);
        await container.read(geoGroupFetcherProvider).idle;
        return answers;
      }

      List<bool> failuresIn(EveryRefresh answers) => [
        for (final id in ids) answers[id]!.fetchFailed,
      ];

      int timesAsked(String url) =>
          askedThroughVpn.where((asked) => '$asked' == url).length;

      test('and its next try has it asked once more when the VPN carries '
          'it', () async {
        final answers = await updateAll((url, nth) async {
          if ('$url' != first || nth > 1) return list;
          await report(linkUp: false);
          Timer.run(() {
            expect(
              container.read(homeControllerProvider).refreshing,
              contains(ids.first),
              reason: 'the row does not say that it failed',
            );
            expect(timesAsked(first), 1, reason: 'the link is awaited');
            report(linkUp: true).ignore();
          });
          return unreachable;
        });

        expect(timesAsked(first), 2);
        expect(askedThroughVpn, hasLength(4));
        expect(failuresIn(answers), [false, false, false]);
        final rows =
            await container
                .read(subscriptionRepositoryProvider)
                .watchAll()
                .first;
        expect(rows.map((row) => row.noServers), everyElement(isNull));
        expect(container.read(homeControllerProvider).refreshing, isEmpty);
      });

      test('and every try after it has it asked twice at the most', () async {
        final answers = await updateAll((url, nth) async {
          if ('$url' != first) return list;
          await report(linkUp: false);
          await report(linkUp: true);
          return unreachable;
        });

        expect(timesAsked(first), 2);
        expect(failuresIn(answers), [true, false, false]);
      });

      test('and whose next try is lost before the VPN is known to carry has '
          'it asked once more when it is', () async {
        var isUp = false;
        final answers = await updateAll(isKnownToCarry: false, (
          url,
          nth,
        ) async {
          if ('$url' != first || isUp) return list;
          Timer(const Duration(milliseconds: 50), () {
            expect(timesAsked(first), 1, reason: 'the link is awaited');
            expect(
              container.read(homeControllerProvider).refreshing,
              contains(ids.first),
              reason: 'the row does not say that it failed',
            );
            isUp = true;
            report(linkUp: true).ignore();
          });
          return unreachable;
        });

        expect(timesAsked(first), 2);
        expect(askedThroughVpn, hasLength(4));
        expect(failuresIn(answers), [false, false, false]);
      });

      test('has a 503 told at once before the VPN is known to carry', () async {
        final answers = await updateAll(
          isKnownToCarry: false,
          (_, _) async => fetchResponse(503),
        );

        expect(askedThroughVpn, hasLength(3));
        expect(failuresIn(answers), [true, true, true]);
      });

      for (final (name, failure) in [
        ('an address that is silent', unreachable),
        (
          'a refused certificate',
          FetchResponse.failed(const TransportFailed(TransportFailure.tls)),
        ),
        ('a 429', fetchResponse(429)),
        ('a 503', fetchResponse(503)),
      ]) {
        test('has $name told at once', () async {
          final answers = await updateAll((_, _) async => failure);

          expect(askedThroughVpn, hasLength(3));
          expect(failuresIn(answers), [true, true, true]);
        });
      }

      for (final status in [429, 503]) {
        test(
          'has a $status told at once while the link comes and goes',
          () async {
            final answers = await updateAll((url, _) async {
              if ('$url' != first) return list;
              await report(linkUp: false);
              await report(linkUp: true);
              return fetchResponse(status);
            });

            expect(timesAsked(first), 1);
            expect(failuresIn(answers), [true, false, false]);
          },
        );
      }

      Future<FetchResponse> cutOnce(Uri url, int nth) async {
        if (nth > 1) return list;
        await report(linkUp: false);
        await report(linkUp: true);
        return unreachable;
      }

      test('asks for nothing again once the page is closed', () async {
        final answers = await updateAll(cutOnce, stillWanted: () => false);

        expect(askedThroughVpn, hasLength(3));
        expect(failuresIn(answers), [true, true, true]);
        expect(container.read(homeControllerProvider).refreshing, isEmpty);
      });

      test('waits for no address past the time of one download', () async {
        final hangs = Completer<FetchResponse>();
        final answers = await updateAll(
          (url, nth) => nth > 1 ? hangs.future : cutOnce(url, nth),
          totalTimeout: const Duration(seconds: 1),
        );

        expect(askedThroughVpn, hasLength(6));
        expect(failuresIn(answers), [true, true, true]);
        expect(container.read(homeControllerProvider).refreshing, isEmpty);
        hangs.complete(unreachable);
        while (container
            .read(refreshSchedulerProvider)
            .trying
            .value
            .isNotEmpty) {
          await pumpEventQueue();
        }
      });

      test('does not wait for ever for a VPN that carries nothing', () async {
        final answers = await updateAll((url, _) async {
          if ('$url' != first) return list;
          await report(linkUp: false);
          return unreachable;
        }, letOutWait: const Duration(milliseconds: 10));

        expect(timesAsked(first), 1);
        expect(failuresIn(answers).first, isTrue);
      });
    });

    test('without a service nobody is asked after the first', () async {
      final transport = FakeSubscriptionTransport([
        cutBy(const NoServiceAnswer()),
      ]);
      final container = over(const [], transport: transport);
      final ids = await storedAll(container);
      final leaves = leavesFor(ids);
      final controller = await home(container);

      final answers = valueOf(
        await controller.refreshEverySubscription(letThrough: leaves),
      );

      expect(transport.calls, hasLength(1));
      expect(answers, isEmpty);
      expect(leaves.values.first.end, isA<NoServiceAnswer>());
    });

    test('one that has no leave is told as not updated', () async {
      final transport = FakeSubscriptionTransport([
        fetchResponse(200, body: oneServerLink),
      ]);
      final container = over(const [], transport: transport);
      final ids = await storedAll(container);
      final controller = await home(container);

      final answers = valueOf(
        await controller.refreshEverySubscription(
          letThrough: leavesFor(ids)..remove(ids.last),
        ),
      );

      expect(transport.calls, hasLength(2));
      expect(
        [for (final id in ids) answers[id]!.fetchFailed],
        [false, false, true],
      );
    });
  });

  test('a pass is asked for with the DNS servers somebody chose', () async {
    final container = makeContainer(
      db,
      overrides: [vpnServiceProvider.overrideWithValue(vpn)],
    );
    final settings = container.read(settingsRepositoryProvider);
    Future<void> download() async {
      final given = leave();
      await container
          .read(subscriptionTransportProvider)
          .getForUser(Uri.parse(_url), letThrough: given);
      given.cancel();
    }

    await download();
    valueOf(await settings.setStandardDns(StandardDns.quad9));
    await download();

    expect(vpn.fetchPassServers, [
      isEmpty,
      ['9.9.9.9'],
    ]);
  });

  group('a DNS server is never taken for none chosen:', () {
    late ProviderContainer container;
    late RuleRepository rules;
    setUp(() {
      container = makeContainer(
        db,
        overrides: [vpnServiceProvider.overrideWithValue(vpn)],
      );
      rules = container.read(ruleRepositoryProvider);
    });

    Future<List<String>> sent([UpdateOwner owner = const UserOwner()]) async {
      final given = leave();
      await container
          .read(subscriptionTransportProvider)
          .get(Uri.parse(_url), owner: owner, letThrough: given);
      given.cancel();
      return vpn.fetchPassServers.last;
    }

    Future<int> ownGroup() async =>
        (await rules.loadGroups())
            .singleWhere((entry) => entry.group.isDefault)
            .group
            .id;

    for (final server in [
      'h3://9.9.9.9/dns-query',
      'udp://9.9.9.9',
      'https+local://9.9.9.9/dns-query',
      '9.9.9.9#DIRECT',
    ]) {
      test('$server, which the core may not read', () async {
        final settings = container.read(settingsRepositoryProvider);
        valueOf(await settings.setStandardDns(StandardDns.custom));
        valueOf(
          await rules.setGroupDnsServers(await ownGroup(), '["$server"]'),
        );

        expect(await sent(), [server]);
      });
    }

    test('one set for direct traffic alone', () async {
      valueOf(
        await rules.setGroupDnsDirectServers(await ownGroup(), '["9.9.9.9"]'),
      );

      expect(await sent(), ['9.9.9.9']);
    });

    test('a provider\'s, for its own subscription alone', () async {
      const server = 'h3://9.9.9.9/dns-query';
      final settings = container.read(settingsRepositoryProvider);
      valueOf(await settings.setStandardDns(StandardDns.provider));
      final id = await stored(container);
      await db
          .into(db.ruleGroups)
          .insert(
            RuleGroupsCompanion.insert(
              providerId: Value(id),
              position: const Value(1),
              dnsServers: const Value('["$server"]'),
            ),
          );

      expect(await sent(ProviderOwner(id)), [server]);
      expect(await sent(), isEmpty);
    });
  });

  group('the offer', () {
    Future<bool> offered({
      WindowsKillSwitchState killSwitch = _on,
      bool connected = false,
      bool proxied = false,
      bool? linkUp,
    }) async {
      final container = over(
        const [],
        killSwitch: killSwitch,
        proxied: proxied,
      );
      final provider = letThroughOfferedProvider;
      container.listen(provider, (_, _) {});
      await pumpEventQueue();
      if (connected) {
        vpn.emit(VpnStatus.connected);
        await pumpEventQueue();
      }
      if (linkUp != null) {
        vpn.emitStats(VpnStats.now(0, 0, 0, linkUp: linkUp));
        await pumpEventQueue();
      }
      return container.read(provider);
    }

    test('stands while the switch holds with no VPN', () async {
      expect(await offered(), isTrue);
    });

    test('needs a switch that is on and kept', () async {
      expect(
        await offered(killSwitch: const WindowsKillSwitchState(reported: true)),
        isFalse,
      );
      expect(
        await offered(
          killSwitch: const WindowsKillSwitchState(
            on: true,
            reported: true,
            awaitingKeep: 9,
            trial: 1,
          ),
        ),
        isFalse,
      );
    });

    test('needs a core that opens passes, and Windows', () async {
      vpn.supportsFetchPass = false;
      expect(await offered(), isFalse);

      vpn.supportsFetchPass = true;
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      expect(await offered(), isFalse);
    });

    test('under a connected VPN needs a lost link', () async {
      expect(await offered(connected: true, linkUp: false), isTrue);
      expect(await offered(connected: true, linkUp: true), isFalse);
    });

    test('under a connected proxy needs a lost link', () async {
      Future<bool> underProxy(bool? linkUp) =>
          offered(connected: true, proxied: true, linkUp: linkUp);

      expect(await underProxy(null), isFalse);
      expect(await underProxy(true), isFalse);
      expect(await underProxy(false), isTrue);
    });
  });
}
