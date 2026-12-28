// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/net/routed_http_client.dart' show maximumRedirects;
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/net/subscription_refresher.dart';
import 'package:glitch/data/net/update_route.dart';
import 'package:glitch/data/net/update_routes.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show FetchPassReply;

import '../../support/fake_fetch_passes.dart';
import '../../support/fixtures.dart';
import '../../support/results.dart';
import '../../support/scripted_server.dart';
import '../../support/subscription_harness.dart';

/// The way any other download takes, which none here may.
class _OrdinaryRoutes extends UpdateRoutes {
  final asked = <Uri>[];

  @override
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url) {
    asked.add(url);
    return Stream.value(const DirectUpdates());
  }
}

/// One download of a subscription past the kill switch, over the real transport.
/// Every server is `provider.test` on a port of its own, so each is an origin.
void main() {
  final harness = SubscriptionHarness();
  late FakeFetchPasses passes;
  late List<UpdateOwner> owners;
  late _OrdinaryRoutes ordinary;
  late HttpSubscriptionTransport transport;
  late ScriptedServer shown;
  late ScriptedServer next;
  late ScriptedServer third;

  Future<ScriptedServer> server() async {
    final server = await ScriptedServer.provider();
    addTearDown(server.close);
    return server;
  }

  HttpSubscriptionTransport transportWithin(Duration total) {
    final transport = HttpSubscriptionTransport(
      version: 'test',
      routes: ordinary,
      stallTimeout: const Duration(seconds: 2),
      totalTimeout: total,
      openFetchPass: (address, owner) {
        owners.add(owner);
        return passes.openPass(address, owner);
      },
    );
    addTearDown(transport.close);
    return transport;
  }

  setUp(() async {
    passes = FakeFetchPasses();
    owners = [];
    ordinary = _OrdinaryRoutes();
    transport = transportWithin(const Duration(seconds: 10));
    shown = await server();
    next = await server();
    third = await server();
  });
  tearDown(() => passes.close());

  FetchLeave leaveFor(Uri address) => FetchLeave({fetchOriginOf(address)});

  Future<RefreshOutcome> download(int id, FetchLeave leave) async => valueOf(
    await harness.refresher(over: transport).refresh(id, letThrough: leave),
  );

  Future<void> remember(int id, Uri address) => harness.setColumns(
    id,
    SubscriptionsCompanion(moveUrl: Value('$address')),
  );

  ScriptedResponse list([Map<String, String> headers = const {}]) =>
      ScriptedResponse.text(200, oneServerLink, headers: headers);
  ScriptedResponse gone(Uri address) =>
      ScriptedResponse.empty(410, headers: {'new-url': '$address'});

  String at(ScriptedServer server) => 'provider.test:${server.port}';

  test('one leave reaches the redirect and the new address', () async {
    final id = await harness.create(shown.url());
    shown.script(ScriptedResponse.redirect(302, '${next.url('/cdn')}'));
    next.script(gone(third.url('/new')));
    third.script(list());
    final leave = leaveFor(shown.url());

    final outcome = await download(id, leave);

    expect(leave.end, isNull);
    expect(outcome.failure, isNull);
    expect(passes.asked, [at(shown), at(next), at(third)]);
    expect(owners, everyElement(ProviderOwner(id)));
    expect((await harness.rowOf(id)).url, '${third.url('/new')}');
    expect(await harness.serversOf(id), hasLength(1));
  });

  test('a new address named beside a list is asked for its own', () async {
    final id = await harness.create(shown.url());
    shown.script(list({'new-url': '${next.url('/new')}'}));
    next.script(list());

    await download(id, leaveFor(shown.url()));

    expect((await harness.rowOf(id)).url, '${next.url('/new')}');
  });

  test('one leave reaches the address the store remembers', () async {
    final id = await harness.create(shown.url());
    await remember(id, next.url('/new'));
    shown.script(ScriptedResponse.empty(404));
    next.script(list());

    await download(id, leaveFor(shown.url()));

    expect(passes.asked, [at(shown), at(next)]);
    expect((await harness.rowOf(id)).url, '${next.url('/new')}');
  });

  test('an old host that cuts its connections hides no new address', () async {
    final cutting = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(cutting.close);
    cutting.listen((client) => client.destroy());
    final old = shown.url().replace(port: cutting.port);
    final id = await harness.create(old);
    await remember(id, next.url('/new'));
    next.script(list());
    final leave = leaveFor(old);

    await download(id, leave);

    expect(leave.end, isNull);
    expect((await harness.rowOf(id)).url, '${next.url('/new')}');
  });

  test(
    'a service that goes after an old host cut the connection leaves nothing '
    'to try again unasked',
    () async {
      final cutting = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(cutting.close);
      cutting.listen((client) => client.destroy());
      final old = shown.url().replace(port: cutting.port);
      final id = await harness.create(old);
      await remember(id, next.url('/new'));
      passes.replies.addAll([FetchPassReply.carried, FetchPassReply.noService]);
      final leave = leaveFor(old);

      await download(id, leave);

      expect(leave.end, isA<NotLetThrough>());
    },
  );

  test('an http address asks before another http one and goes on to https '
      'by itself', () async {
    final plain = harness.server;
    final address = plain.url().replace(host: 'plain.test');
    final other = address.replace(host: 'other.test');
    final id = await harness.create(address);
    plain.script(ScriptedResponse.redirect(302, '$other'));
    final first = leaveFor(address);

    await download(id, first);

    expect((first.end! as NeedsOrigin).origin, fetchOriginOf(other));
    expect(passes.asked, ['plain.test:${plain.port}']);

    plain.script(ScriptedResponse.redirect(302, '${next.url()}'));
    next.script(list());
    final second = leaveFor(address);
    await download(id, second);
    expect(second.end, isNull);
    expect(await harness.serversOf(id), hasLength(1));
  });

  for (final (what, refused, kind) in [
    (
      'over http',
      'http://provider.test/new',
      FetchFailureKind.insecureRedirect,
    ),
    (
      'on the network at home',
      'https://192.168.1.1/new',
      FetchFailureKind.other,
    ),
  ]) {
    test('a new address or a redirect $what is refused', () async {
      final id = await harness.create(shown.url());
      shown
        ..script(gone(Uri.parse(refused)))
        ..script(ScriptedResponse.redirect(302, refused));
      final failures = <FetchFailureKind?>[];
      for (var press = 0; press < 2; press++) {
        final leave = leaveFor(shown.url());
        failures.add((await download(id, leave)).failure?.kind);
        expect(leave.end, isNull);
      }
      expect(failures, [FetchFailureKind.rejected, kind]);
      expect(passes.asked, [at(shown), at(shown)]);
    });
  }

  for (final lands in [true, false]) {
    test('the leave ends with a download that '
        '${lands ? 'landed' : 'failed'}', () async {
      final id = await harness.create(shown.url());
      final other = await harness.create(next.url());
      shown.script(lands ? list() : ScriptedResponse.empty(503));
      final leave = leaveFor(shown.url());
      await download(id, leave);

      await download(id, leave);
      await download(other, leave);

      expect(passes.asked, [at(shown)]);
      expect(leave.end, isA<BrokenOff>());
    });
  }

  test('neither a backup nor a routing profile goes with it', () async {
    final id = await harness.create(shown.url());
    await harness.setColumns(
      id,
      SubscriptionsCompanion(fallbackUrl: Value('${next.url('/backup')}')),
    );
    shown
      ..script(ScriptedResponse.empty(503))
      ..script(
        list({'routing': 'incy://autorouting/add/${third.url('/profile')}'}),
      );

    await download(id, leaveFor(shown.url()));
    await download(id, leaveFor(shown.url()));

    expect(await harness.serversOf(id), hasLength(1));
    expect(passes.asked, [at(shown), at(shown)]);
    expect(ordinary.asked, isEmpty);
  });

  test(
    'servers that came stay when the new address is not let through',
    () async {
      final id = await harness.create(shown.url());
      shown.script(list({'new-url': '${next.url('/new')}'}));
      passes.replies.addAll([
        FetchPassReply.carried,
        FetchPassReply.refused,
        FetchPassReply.refused,
      ]);
      final leave = leaveFor(shown.url());

      final outcome = await download(id, leave);

      expect(leave.end, isNull);
      expect(outcome.failure, isNull);
      expect(await harness.serversOf(id), hasLength(1));
      expect((await harness.rowOf(id)).moveUrl, '${next.url('/new')}');
    },
  );

  test(
    'a service that goes before the new address asks for a new leave',
    () async {
      final id = await harness.create(shown.url());
      shown.script(gone(next.url('/new')));
      passes.replies.addAll([FetchPassReply.carried, FetchPassReply.noService]);
      final leave = leaveFor(shown.url());

      await download(id, leave);

      expect(leave.end, isA<NotLetThrough>());
    },
  );

  test('a cancel at the new address ends the whole download', () async {
    final id = await harness.create(shown.url());
    shown.script(list({'new-url': '${next.url('/new')}'}));
    final leave = leaveFor(shown.url());
    next
      ..script(gone(third.url()))
      ..beforeReply = (_) async => leave.cancel();

    await download(id, leave);

    expect(leave.end, isA<BrokenOff>());
    expect(passes.asked, [at(shown), at(next)]);
    expect(await harness.serversOf(id), isEmpty);
  });

  test('new addresses without end stop at the limit of any update', () async {
    final id = await harness.create(shown.url('/0'));
    for (var step = 1; step <= maximumRedirects * 2; step++) {
      shown.script(gone(shown.url('/$step')));
    }

    await download(id, leaveFor(shown.url()));

    expect(shown.requests, hasLength(maximumRedirects));
  });

  test('all its addresses share the time of one update', () async {
    transport = transportWithin(const Duration(milliseconds: 1200));
    final id = await harness.create(shown.url());
    await remember(id, next.url());
    shown.script(ScriptedResponse.stalled());
    next.script(ScriptedResponse.stalled());
    final leave = leaveFor(shown.url());
    final elapsed = Stopwatch()..start();

    final outcome = await download(id, leave);

    expect(elapsed.elapsed, lessThan(const Duration(milliseconds: 1900)));
    expect(outcome.failure?.kind, FetchFailureKind.timeout);
    expect(passes.asked, [at(shown), at(next)]);
  });

  test('the wait for a turn takes none of its time', () async {
    transport = transportWithin(const Duration(seconds: 1));
    final waiting = await harness.create(shown.url());
    final open = await harness.create(third.url());
    shown.script(gone(next.url()));
    next.script(list());
    third.script(ScriptedResponse.stalled());

    final before = download(open, leaveFor(third.url()));
    await passes.connectArrived.future;
    await download(waiting, leaveFor(shown.url()));
    await before;

    expect(await harness.serversOf(waiting), hasLength(1));
  });
}
