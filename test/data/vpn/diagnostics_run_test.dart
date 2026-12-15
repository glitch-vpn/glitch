// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/net/check_client.dart';
import 'package:glitch/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/data/vpn/diagnostics_run.dart';
import 'package:glitch/data/vpn/server_relay.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/link_verdicts.dart';

const _addresses = ['https://one.example/ok', 'https://two.example/ip'];

class _FakeCheckClient implements CheckClient {
  final requested = <String>[];
  final relays = <String>[];
  final answers = <String, CheckOutcome>{};
  Completer<void>? holding;
  bool closed = false;

  @override
  Future<CheckOutcome> get(
    String address, {
    required ServerRelay through,
  }) async {
    requested.add(address);
    relays.add(through.address);
    await holding?.future;
    return answers[address] ??
        CheckOutcome(
          result: CheckResult(address: address, status: 204, milliseconds: 5),
        );
  }

  @override
  void close() => closed = true;
}

class _Harness {
  _Harness({
    int servers = 2,
    this.addresses = _addresses,
    Set<VpnEngine> engines = const {VpnEngine.xray, VpnEngine.mihomo},
  }) : vpn = FakeVpnService(engines: engines)
         ..verdictAnswer =
             ((_, _) => linkVerdictResult(xray: false, mihomo: true)),
       client = _FakeCheckClient(),
       provider = ProviderWithServers(
         provider: manualProvider,
         servers: [
           for (var i = 1; i <= servers; i++)
             savedServer(i, 's$i').copyWith(
               rawLink: 'vless://uuid@s$i.example.com:443?security=none#s$i',
             ),
         ],
       );

  final FakeVpnService vpn;
  final _FakeCheckClient client;
  final List<String> addresses;
  final ProviderWithServers provider;
  final states = <DiagnosticsProgress>[];
  late final DiagnosticsRun run;
  bool streamClosed = false;

  DiagnosticsProgress get latest => states.last;

  void start() {
    run = startDiagnostics(
      vpn: vpn,
      client: client,
      provider: provider,
      checkAddresses: addresses,
      preferences: preferences(tlsFingerprint: 'chrome'),
    );
    run.progress.listen(states.add, onDone: () => streamClosed = true);
  }

  String linkOf(int id) => provider.servers[id - 1].rawLink;
}

void _settle(FakeAsync async) => async.elapse(const Duration(milliseconds: 1));

VpnLog _line(String message) => VpnLog(
  at: DateTime.utc(2026),
  level: VpnLogLevel.info,
  component: 'core',
  message: message,
);

void main() {
  test('an empty server list ends at once', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 0)..start();
      _settle(async);
      expect(harness.latest.servers, isEmpty);
      expect(harness.latest.ended, isTrue);
      expect(harness.streamClosed, isTrue);
      expect(harness.vpn.relayLinks, isEmpty);
    });
  });

  test('a run with no check address is refused', () {
    expect(
      () => startDiagnostics(
        vpn: FakeVpnService(),
        client: _FakeCheckClient(),
        provider: ProviderWithServers(provider: manualProvider, servers: []),
        checkAddresses: const [],
        preferences: preferences(),
      ),
      throwsArgumentError,
    );
  });

  test('servers are checked in order, each answered after its checks', () {
    fakeAsync((async) {
      final harness = _Harness();
      harness.client.holding = Completer<void>();
      harness.start();
      _settle(async);
      expect(
        harness.states.first.servers.every((s) => s is ServerWaiting),
        isTrue,
      );
      expect(harness.latest.servers[0], isA<ServerChecking>());
      expect(harness.latest.servers[1], isA<ServerWaiting>());

      harness.client.holding!.complete();
      _settle(async);
      expect(harness.latest.servers.every((s) => s is ServerAnswered), isTrue);
      expect(harness.latest.stopped, isFalse);
      expect(harness.streamClosed, isTrue);

      expect(harness.vpn.relayLinks, [harness.linkOf(1), harness.linkOf(2)]);
      expect(harness.client.requested, [..._addresses, ..._addresses]);
      final first = harness.latest.servers[0] as ServerAnswered;
      expect(first.server.name, 's1');
      expect(first.engine, VpnEngine.mihomo);
      expect(first.checks.map((c) => c.address), _addresses);
      expect(first.checks.every((c) => c.passed), isTrue);
      expect(harness.vpn.pingedLinks, [
        [harness.linkOf(1)],
        [harness.linkOf(2)],
      ]);
      expect(harness.vpn.pingedProbeUrls, [_addresses.first, _addresses.first]);
    });
  });

  test(
    'the relay is opened on the engine that carries the server, not xray',
    () {
      fakeAsync((async) {
        final harness = _Harness(servers: 1)..start();
        _settle(async);
        expect(harness.vpn.relayEngines, [VpnEngine.mihomo]);
        expect(
          (harness.latest.servers.single as ServerAnswered).engine,
          VpnEngine.mihomo,
        );
      });
    },
  );

  test('a failed ping is recorded and the server is still checked', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.pingDelays = {};
      harness.start();
      _settle(async);
      final answered = harness.latest.servers.single as ServerAnswered;
      expect(answered.pingMilliseconds, isNull);
      expect(answered.pingFailure, isNotNull);
      expect(harness.vpn.relayLinks, hasLength(1));
    });
  });

  test('a ping that answers gives its delay', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.pingDelays = {harness.linkOf(1): 42};
      harness.start();
      _settle(async);
      final answered = harness.latest.servers.single as ServerAnswered;
      expect(answered.pingMilliseconds, 42);
      expect(answered.pingFailure, isNull);
    });
  });

  test('a server no engine carries fails as not carried, the run goes on', () {
    fakeAsync((async) {
      final harness = _Harness(engines: const {VpnEngine.xray})..start();
      _settle(async);
      for (final check in harness.latest.servers) {
        final failed = check as ServerFailed;
        expect(failed.failure.kind, DiagnosticFailureKind.notCarried);
        expect(failed.engine, isNull);
      }
      expect(harness.vpn.relayLinks, isEmpty);
      expect(harness.client.requested, isEmpty);
    });
  });

  test('a failed link check fails the server rather than falling back', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.linkCheckFailed = true;
      harness.start();
      _settle(async);
      final failed = harness.latest.servers.single as ServerFailed;
      expect(failed.failure.kind, DiagnosticFailureKind.other);
      expect(failed.engine, isNull);
      expect(harness.vpn.relayLinks, isEmpty);
    });
  });

  test('a build with no relays fails the server as not carried', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.relayRefusals[harness.linkOf(1)] = const RelaysNotInBuild();
      harness.start();
      _settle(async);
      final failed = harness.latest.servers.single as ServerFailed;
      expect(failed.failure.kind, DiagnosticFailureKind.notCarried);
      expect(harness.client.requested, isEmpty);
    });
  });

  test('a relay the core refuses fails the server as engine refused', () {
    fakeAsync((async) {
      final harness = _Harness();
      harness.vpn.relayRefusals[harness.linkOf(1)] = const RelayRefused();
      harness.start();
      _settle(async);
      final failed = harness.latest.servers[0] as ServerFailed;
      expect(failed.failure.kind, DiagnosticFailureKind.engineRefused);
      expect(failed.engine, VpnEngine.mihomo);
      expect(harness.latest.servers[1], isA<ServerAnswered>());
      expect(harness.client.requested, _addresses);
    });
  });

  test(
    'every check failing before a status fails the server with the first',
    () {
      fakeAsync((async) {
        final harness = _Harness(servers: 1);
        for (final (index, address) in _addresses.indexed) {
          harness.client.answers[address] = CheckOutcome(
            result: CheckResult(
              address: address,
              failure: DiagnosticFailure(
                kind:
                    index == 0
                        ? DiagnosticFailureKind.refused
                        : DiagnosticFailureKind.timedOut,
              ),
            ),
          );
        }
        harness.start();
        _settle(async);
        final failed = harness.latest.servers.single as ServerFailed;
        expect(failed.failure.kind, DiagnosticFailureKind.refused);
        expect(failed.engine, VpnEngine.mihomo);
        expect(harness.client.requested, _addresses);
      });
    },
  );

  test('one HTTP status makes the server answered, a failed check kept', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.client.answers[_addresses.first] = const CheckOutcome(
        result: CheckResult(
          address: 'https://one.example/ok',
          failure: DiagnosticFailure(kind: DiagnosticFailureKind.timedOut),
        ),
      );
      harness.client.answers[_addresses.last] = const CheckOutcome(
        result: CheckResult(address: 'https://two.example/ip', status: 503),
      );
      harness.start();
      _settle(async);
      final answered = harness.latest.servers.single as ServerAnswered;
      expect(
        answered.checks.first.failure?.kind,
        DiagnosticFailureKind.timedOut,
      );
      expect(answered.checks.last.status, 503);
      expect(answered.checks.last.passed, isFalse);
    });
  });

  test("the connect time is the first check's", () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.client.answers[_addresses.first] = const CheckOutcome(
        result: CheckResult(address: 'https://one.example/ok', status: 204),
        connectMilliseconds: 17,
      );
      harness.client.answers[_addresses.last] = const CheckOutcome(
        result: CheckResult(address: 'https://two.example/ip', status: 204),
        connectMilliseconds: 90,
      );
      harness.start();
      _settle(async);
      expect(
        (harness.latest.servers.single as ServerAnswered).connectMilliseconds,
        17,
      );
    });
  });

  test('the relay is closed after each server', () {
    fakeAsync((async) {
      final harness = _Harness();
      harness.client.holding = Completer<void>();
      harness.start();
      _settle(async);
      expect(harness.vpn.openRelays, hasLength(1));
      harness.client.holding!.complete();
      _settle(async);
      expect(harness.vpn.relayLinks, [harness.linkOf(1), harness.linkOf(2)]);
      expect(harness.vpn.openRelays, isEmpty);
      expect(harness.client.relays.toSet(), hasLength(2));
    });
  });

  test('the exit address is split by family', () {
    fakeAsync((async) {
      final harness = _Harness(
        servers: 1,
        addresses: const ['https://a.example/ip4', 'https://b.example/ip6'],
      );
      harness.client.answers['https://a.example/ip4'] = const CheckOutcome(
        result: CheckResult(address: 'https://a.example/ip4', status: 200),
        exitAddress: '203.0.113.7',
      );
      harness.client.answers['https://b.example/ip6'] = const CheckOutcome(
        result: CheckResult(address: 'https://b.example/ip6', status: 200),
        exitAddress: '2001:db8::7',
      );
      harness.start();
      _settle(async);
      final answered = harness.latest.servers.single as ServerAnswered;
      expect(answered.exitIpv4, '203.0.113.7');
      expect(answered.exitIpv6, '2001:db8::7');
    });
  });

  test('only lines naming the server or a check host are kept, per server', () {
    fakeAsync((async) {
      final harness = _Harness();
      harness.client.holding = Completer<void>();
      harness.start();
      _settle(async);
      harness.vpn.emitLog(
        _line('dial uuid 0b1e8d52-2d4c-4f6e-9a3b-1c2d3e4f5a6b'),
      );
      harness.vpn.emitLog(
        _line(
          'dial tcp:s1.example.com:443 id 0b1e8d52-2d4c-4f6e-9a3b-1c2d3e4f5a6b',
        ),
      );
      harness.vpn.emitLog(_line('accepted tcp:bank.foreign-example.com:443'));
      _settle(async);
      harness.client.holding!.complete();
      _settle(async);
      expect(harness.latest.servers.every((s) => s is ServerAnswered), isTrue);

      final first = (harness.latest.servers[0] as ServerAnswered).log;
      final second = (harness.latest.servers[1] as ServerAnswered).log;
      expect(first, hasLength(1));
      expect(first.single.messageText, contains('s1.example.com'));
      expect(first.single.messageText, isNot(contains('0b1e8d52')));
      expect(second, isEmpty);
    });
  });

  test('a kept line keeps the check host and masks any other host', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.client.holding = Completer<void>();
      harness.start();
      _settle(async);
      harness.vpn.emitLog(
        _line('route one.example:443 via bank.foreign-example.com'),
      );
      _settle(async);
      harness.client.holding!.complete();
      _settle(async);
      final log = (harness.latest.servers.single as ServerAnswered).log;
      expect(log.map((l) => l.messageText), [
        'route one.example:443 via <host>',
      ]);
    });
  });

  test('a server log keeps the last three hundred lines', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.client.holding = Completer<void>();
      harness.start();
      _settle(async);
      for (var i = 0; i < 350; i++) {
        harness.vpn.emitLog(_line('s1.example.com line $i'));
      }
      _settle(async);
      harness.client.holding!.complete();
      _settle(async);
      final log = (harness.latest.servers.single as ServerAnswered).log;
      expect(log, hasLength(300));
      expect(log.first.messageText, 's1.example.com line 50');
      expect(log.last.messageText, 's1.example.com line 349');
    });
  });

  test('the log level is Debug during the run and put back after', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.setLogLevel(LogLevelChoice.info);
      harness.vpn.logLevelsSet.clear();
      harness.start();
      _settle(async);
      expect(harness.vpn.logLevelsSet, [
        LogLevelChoice.debug,
        LogLevelChoice.info,
      ]);
    });
  });

  test("the user's session is never connected or disconnected", () {
    fakeAsync((async) {
      final harness = _Harness();
      harness.vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);
      harness.client.holding = Completer<void>();
      harness.start();
      _settle(async);
      harness.run.stop();
      _settle(async);
      expect(harness.vpn.connected, isNull);
      expect(harness.vpn.disconnects, 0);
    });
  });

  test('stopping during the ping cancels that ping', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.pingGate = Completer<void>();
      harness.start();
      _settle(async);
      expect(harness.vpn.pingedLinks, hasLength(1));
      expect(harness.vpn.pingSubscriptionCancelled, isFalse);

      var stopped = false;
      harness.run.stop().then((_) => stopped = true);
      _settle(async);

      expect(stopped, isTrue);
      expect(harness.vpn.pingSubscriptionCancelled, isTrue);
      harness.vpn.pingGate!.complete();
      _settle(async);
    });
  });

  test('stop in the middle of a check ends the run and tidies up', () {
    fakeAsync((async) {
      final harness = _Harness();
      harness.client.holding = Completer<void>();
      harness.vpn.setLogLevel(LogLevelChoice.info);
      harness.vpn.logLevelsSet.clear();
      harness.start();
      _settle(async);
      expect(harness.client.requested, hasLength(1));
      expect(harness.vpn.openRelays, hasLength(1));

      var stopped = false;
      harness.run.stop().then((_) => stopped = true);
      var again = false;
      harness.run.stop().then((_) => again = true);
      _settle(async);

      expect(stopped, isTrue);
      expect(again, isTrue);
      expect(harness.latest.stopped, isTrue);
      expect(harness.latest.servers[0], isA<ServerChecking>());
      expect(harness.latest.servers[1], isA<ServerWaiting>());
      expect(harness.client.closed, isTrue);
      expect(harness.vpn.openRelays, isEmpty);
      expect(harness.vpn.logLevelsSet.last, LogLevelChoice.info);
      expect(harness.streamClosed, isTrue);
      expect(harness.vpn.relayLinks, hasLength(1));

      var late = false;
      harness.run.stop().then((_) => late = true);
      _settle(async);
      expect(late, isTrue);
    });
  });

  test('a stop before the relay opens closes the relay that opens', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.relayOpening = Completer<void>();
      harness.start();
      _settle(async);
      var stopped = false;
      harness.run.stop().then((_) => stopped = true);
      _settle(async);
      expect(stopped, isFalse);
      harness.vpn.relayOpening!.complete();
      _settle(async);
      expect(stopped, isTrue);
      expect(harness.streamClosed, isTrue);
      expect(harness.vpn.openRelays, isEmpty);
      expect(harness.client.requested, isEmpty);
    });
  });

  test('a late listener gets the latest state, then the end', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1)..start();
      _settle(async);
      final seen = <DiagnosticsProgress>[];
      var done = false;
      harness.run.progress.listen(seen.add, onDone: () => done = true);
      _settle(async);
      expect(seen, hasLength(1));
      expect(seen.single.ended, isTrue);
      expect(done, isTrue);
    });
  });

  test('a throw inside a server fails that server and the run goes on', () {
    fakeAsync((async) {
      final harness = _Harness();
      final run = startDiagnostics(
        vpn: harness.vpn,
        client: _ThrowingOnce(harness.client),
        provider: harness.provider,
        checkAddresses: _addresses,
        preferences: preferences(),
      );
      final states = <DiagnosticsProgress>[];
      run.progress.listen(states.add);
      _settle(async);
      final failed = states.last.servers[0] as ServerFailed;
      expect(failed.failure.kind, DiagnosticFailureKind.other);
      expect(failed.failure.code, 'StateError');
      expect(states.last.servers[1], isA<ServerAnswered>());
    });
  });
}

class _ThrowingOnce implements CheckClient {
  _ThrowingOnce(this._inner);

  final _FakeCheckClient _inner;
  bool _thrown = false;

  @override
  Future<CheckOutcome> get(String address, {required ServerRelay through}) {
    if (!_thrown) {
      _thrown = true;
      throw StateError('boom');
    }
    return _inner.get(address, through: through);
  }

  @override
  void close() => _inner.close();
}
