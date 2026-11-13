// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/net/check_client.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch_vpn/data/vpn/diagnostics.dart';
import 'package:glitch_vpn/data/vpn/diagnostics_run.dart';
import 'package:glitch_vpn/data/vpn/server_relay.dart';
import 'package:glitch_vpn/data/vpn/session_records.dart';
import 'package:glitch_vpn/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';

const _addresses = ['https://one.example/ok', 'https://two.example/ip'];
const _geoAssetsDir = '/geo/assets';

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
  _Harness({int servers = 2, this.addresses = _addresses})
    : vpn = FakeVpnService(),
      client = _FakeCheckClient(),
      provider = ProviderWithServers(
        provider: manualProvider,
        servers: [for (var i = 1; i <= servers; i++) savedServer(i, 's$i')],
      );

  final FakeVpnService vpn;
  final _FakeCheckClient client;
  final List<String> addresses;
  final ProviderWithServers provider;
  int restores = 0;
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
      geoAssetsDir: _geoAssetsDir,
      restore: () async => restores++,
      notification: testNotificationTexts,
    );
    run.progress.listen(states.add, onDone: () => streamClosed = true);
  }

  String linkOf(int id) => provider.servers[id - 1].rawLink;
}

void _settle(FakeAsync async) => async.elapse(const Duration(milliseconds: 1));

/// Connects every server the run asks for, as the core would.
void _connectAll(FakeAsync async, _Harness harness, {int times = 1}) {
  for (var i = 0; i < times; i++) {
    _settle(async);
    harness.vpn.emit(VpnStatus.connected);
    _settle(async);
  }
}

void main() {
  test('an empty server list ends at once', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 0)..start();
      _settle(async);
      expect(harness.latest.servers, isEmpty);
      expect(harness.latest.ended, isTrue);
      expect(harness.streamClosed, isTrue);
      expect(harness.restores, 0);
      expect(harness.vpn.diagnosticsConnects, isEmpty);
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
        geoAssetsDir: _geoAssetsDir,
        restore: () async {},
        notification: testNotificationTexts,
      ),
      throwsArgumentError,
    );
  });

  test('servers are checked in order, each answered after its checks', () {
    fakeAsync((async) {
      final harness = _Harness()..start();
      _settle(async);
      expect(
        harness.states.first.servers.every((s) => s is ServerWaiting),
        isTrue,
      );
      expect(harness.latest.servers[0], isA<ServerChecking>());
      expect(harness.latest.servers[1], isA<ServerWaiting>());

      harness.vpn.emit(VpnStatus.connected);
      _settle(async);
      expect(harness.latest.servers[0], isA<ServerAnswered>());
      expect(harness.latest.servers[1], isA<ServerChecking>());

      harness.vpn.emit(VpnStatus.connected);
      _settle(async);
      expect(harness.latest.servers.every((s) => s is ServerAnswered), isTrue);
      expect(harness.latest.stopped, isFalse);
      expect(harness.streamClosed, isTrue);

      expect(harness.vpn.diagnosticsConnects.map((c) => c.server.rawLink), [
        harness.linkOf(1),
        harness.linkOf(2),
      ]);
      expect(harness.vpn.diagnosticsConnects.first.probeUrl, _addresses.first);
      expect(harness.vpn.diagnosticsConnects.first.fingerprint, 'chrome');
      expect(
        harness.vpn.diagnosticsConnects.map((connect) => connect.geoAssetsDir),
        [_geoAssetsDir, _geoAssetsDir],
      );
      expect(harness.client.requested, [..._addresses, ..._addresses]);
      final first = harness.latest.servers[0] as ServerAnswered;
      expect(first.server.name, 's1');
      expect(first.checks.map((c) => c.address), _addresses);
      expect(first.checks.every((c) => c.passed), isTrue);
      expect(harness.vpn.pingedLinks, [
        [harness.linkOf(1)],
        [harness.linkOf(2)],
      ]);
      expect(harness.vpn.pingedProbeUrls, [_addresses.first, _addresses.first]);
    });
  });

  test('a failed ping is recorded and the server is still connected', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.pingDelays = {};
      harness.start();
      _connectAll(async, harness);
      final answered = harness.latest.servers.single as ServerAnswered;
      expect(answered.pingMilliseconds, isNull);
      expect(answered.pingFailure, isNotNull);
      expect(harness.vpn.diagnosticsConnects, hasLength(1));
    });
  });

  test('a ping that answers gives its delay', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.pingDelays = {'vless://uuid@s1.example.com:443#s1': 42};
      harness.start();
      _connectAll(async, harness);
      final answered = harness.latest.servers.single as ServerAnswered;
      expect(answered.pingMilliseconds, 42);
      expect(answered.pingFailure, isNull);
    });
  });

  test('a connect the core refuses fails the server and the run goes on', () {
    fakeAsync((async) {
      final harness = _Harness();
      harness.vpn.diagnosticsFailures[harness.linkOf(1)] =
          const VpnPermissionDenied();
      harness.start();
      _settle(async);
      final failed = harness.latest.servers[0] as ServerFailed;
      expect(failed.failure.kind, DiagnosticFailureKind.permissionDenied);
      expect(harness.latest.servers[1], isA<ServerChecking>());
    });
  });

  test('a refusal after the start fails the server with the core reason', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1)..start();
      _settle(async);
      harness.vpn.emitDiagnosticsRefused(
        EngineRefused(
          kind: EngineRefusalKind.invalidConfig,
          detail: harness.vpn.recordRedactor.text('bad config'),
        ),
      );
      _settle(async);
      final failed = harness.latest.servers.single as ServerFailed;
      expect(failed.failure.kind, DiagnosticFailureKind.engineRefused);
      expect(failed.failure.code, 'invalidConfig');
      expect(failed.engine, isNotNull);
      expect(harness.client.requested, isEmpty);
    });
  });

  test('a refusal reason reads as the same text does in a log line', () {
    fakeAsync((async) {
      const message =
          'Failed to start: reset geoip lists for '
          '"/data/user/0/app.glitch.vpn.debug/no_backup/glitch_vpn_core": '
          'failed to open geoip.dat';
      final harness = _Harness(servers: 1)..start();
      _settle(async);
      harness.vpn.emitDiagnosticsRefused(
        EngineRefused(
          kind: EngineRefusalKind.invalidConfig,
          detail: harness.vpn.recordRedactor.text(message),
        ),
      );
      _settle(async);

      final failed = harness.latest.servers.single as ServerFailed;
      final asLogLine = harness.vpn.recordRedactor.reportLog(
        VpnLog(
          at: DateTime.utc(2026),
          level: VpnLogLevel.error,
          component: 'core',
          message: message,
        ),
        keepHosts: {
          harness.provider.servers.single.host,
          'one.example',
          'two.example',
        },
      );
      expect(failed.failure.reason, asLogLine.message);
      expect(failed.failure.reason!.value, isNot(contains('app.glitch.vpn')));
    });
  });

  for (final (status, code) in [
    (VpnStatus.error, 'error'),
    (VpnStatus.disconnected, 'disconnected'),
  ]) {
    test('a $code status before connected fails the server at once', () {
      fakeAsync((async) {
        final harness = _Harness(servers: 1)..start();
        _settle(async);
        if (status == VpnStatus.disconnected) {
          harness.vpn.emit(VpnStatus.connecting);
        }
        harness.vpn.emit(status);
        _settle(async);
        final failed = harness.latest.servers.single as ServerFailed;
        expect(failed.failure.kind, DiagnosticFailureKind.other);
        expect(failed.failure.code, code);
      });
    });
  }

  test('a stale disconnected before this connect is ignored', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1)..start();
      _settle(async);
      harness.vpn.emit(VpnStatus.disconnected);
      harness.vpn.emit(VpnStatus.connecting);
      harness.vpn.emit(VpnStatus.connected);
      _settle(async);
      expect(harness.latest.servers.single, isA<ServerAnswered>());
    });
  });

  test('a session that never connects times out after twenty seconds', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1)..start();
      async.elapse(const Duration(seconds: 19));
      expect(harness.latest.servers.single, isA<ServerChecking>());
      async.elapse(const Duration(seconds: 2));
      final failed = harness.latest.servers.single as ServerFailed;
      expect(failed.failure.kind, DiagnosticFailureKind.timedOut);
      expect(harness.vpn.disconnects, greaterThan(0));
    });
  });

  test('the relay is closed after each server', () {
    fakeAsync((async) {
      final harness = _Harness()..start();
      _connectAll(async, harness, times: 2);
      expect(harness.vpn.relayLinks, [harness.linkOf(1), harness.linkOf(2)]);
      expect(
        harness.vpn.relayEngines.every((e) => e == VpnEngine.xray),
        isTrue,
      );
      expect(harness.vpn.openRelays, isEmpty);
      expect(harness.client.relays.toSet(), hasLength(2));
    });
  });

  test('a relay the core refuses fails every check with the relay code', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.relayRefusals[harness.linkOf(1)] = const RelayRefused();
      harness.start();
      _connectAll(async, harness);
      final answered = harness.latest.servers.single as ServerAnswered;
      expect(answered.checks, hasLength(2));
      for (final check in answered.checks) {
        expect(check.failure?.kind, DiagnosticFailureKind.other);
        expect(check.failure?.code, DiagnosticFailureCode.relay);
      }
      expect(harness.client.requested, isEmpty);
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
      _connectAll(async, harness);
      final answered = harness.latest.servers.single as ServerAnswered;
      expect(answered.exitIpv4, '203.0.113.7');
      expect(answered.exitIpv6, '2001:db8::7');
    });
  });

  test('log lines are redacted and kept per server', () {
    fakeAsync((async) {
      final harness = _Harness()..start();
      _settle(async);
      VpnLog line(String message) => VpnLog(
        at: DateTime.utc(2026),
        level: VpnLogLevel.info,
        component: 'core',
        message: message,
      );
      harness.vpn.emitLog(
        line('dial uuid 0b1e8d52-2d4c-4f6e-9a3b-1c2d3e4f5a6b'),
      );
      _settle(async);
      harness.vpn.emit(VpnStatus.connected);
      _settle(async);
      harness.vpn.emitLog(line('second server line'));
      _settle(async);
      harness.vpn.emit(VpnStatus.connected);
      _settle(async);

      final first = (harness.latest.servers[0] as ServerAnswered).log;
      final second = (harness.latest.servers[1] as ServerAnswered).log;
      expect(first, hasLength(1));
      expect(first.single.message.value, isNot(contains('0b1e8d52')));
      expect(second.map((l) => l.message.value), ['second server line']);
    });
  });

  test(
    'a log line masks hosts other apps visited and keeps those the run asked for',
    () {
      fakeAsync((async) {
        final harness = _Harness(servers: 1)..start();
        _settle(async);
        VpnLog line(String message) => VpnLog(
          at: DateTime.utc(2026),
          level: VpnLogLevel.info,
          component: 'xray',
          message: message,
        );
        harness.vpn.emitLog(line('accepted tcp:bank.foreign-example.com:443'));
        harness.vpn.emitLog(line('dial tcp:one.example:443'));
        _settle(async);
        harness.vpn.emit(VpnStatus.connected);
        _settle(async);
        final log = (harness.latest.servers.single as ServerAnswered).log;
        expect(log.map((l) => l.message.value), [
          'accepted tcp:<host>:443',
          'dial tcp:one.example:443',
        ]);
      });
    },
  );

  test('a server log keeps the last three hundred lines', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1)..start();
      _settle(async);
      for (var i = 0; i < 350; i++) {
        harness.vpn.emitLog(
          VpnLog(
            at: DateTime.utc(2026),
            level: VpnLogLevel.info,
            component: 'core',
            message: 'line $i',
          ),
        );
      }
      _settle(async);
      harness.vpn.emit(VpnStatus.connected);
      _settle(async);
      final log = (harness.latest.servers.single as ServerAnswered).log;
      expect(log, hasLength(300));
      expect(log.first.message.value, 'line 50');
      expect(log.last.message.value, 'line 349');
    });
  });

  test('the log level is Debug during the run and put back after', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.setLogLevel(LogLevelChoice.info);
      harness.vpn.logLevelsSet.clear();
      harness.start();
      _connectAll(async, harness);
      expect(harness.vpn.logLevelsSet, [
        LogLevelChoice.debug,
        LogLevelChoice.info,
      ]);
    });
  });

  test('a user session is dropped for the run and restored once after', () {
    fakeAsync((async) {
      final harness = _Harness();
      harness.vpn.emit(VpnStatus.connected);
      async.flushMicrotasks();
      harness.start();
      _settle(async);
      expect(harness.vpn.disconnects, 1);
      expect(harness.restores, 0);
      _connectAll(async, harness, times: 2);
      expect(harness.restores, 1);
    });
  });

  test('restore is never called when nothing was up', () {
    fakeAsync((async) {
      final harness = _Harness()..start();
      _connectAll(async, harness, times: 2);
      expect(harness.restores, 0);
    });
  });

  test('stop in the middle of a check ends the run and tidies up', () {
    fakeAsync((async) {
      final harness = _Harness();
      harness.vpn.emit(VpnStatus.connected);
      async.flushMicrotasks();
      harness.client.holding = Completer<void>();
      harness.vpn.setLogLevel(LogLevelChoice.info);
      harness.vpn.logLevelsSet.clear();
      harness.start();
      _connectAll(async, harness);
      expect(harness.client.requested, hasLength(1));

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
      expect(harness.restores, 1);
      expect(harness.vpn.logLevelsSet.last, LogLevelChoice.info);
      expect(harness.streamClosed, isTrue);
      expect(harness.vpn.diagnosticsConnects, hasLength(1));

      var late = false;
      harness.run.stop().then((_) => late = true);
      _settle(async);
      expect(late, isTrue);
      expect(harness.restores, 1);
    });
  });

  test('a stop while connecting does not restore when nothing was up', () {
    fakeAsync((async) {
      final harness = _Harness()..start();
      _settle(async);
      harness.run.stop();
      _settle(async);
      expect(harness.latest.stopped, isTrue);
      expect(harness.restores, 0);
      expect(harness.client.closed, isTrue);
    });
  });

  test(
    'a stop before the core connects waits for it and drops the session',
    () {
      fakeAsync((async) {
        final harness = _Harness(servers: 1);
        harness.vpn.diagnosticsConnecting = Completer<void>();
        harness.vpn.emit(VpnStatus.connected);
        async.flushMicrotasks();
        harness.start();
        _settle(async);
        var stopped = false;
        harness.run.stop().then((_) => stopped = true);
        _settle(async);
        expect(stopped, isFalse);

        harness.vpn.diagnosticsConnecting!.complete();
        _settle(async);
        expect(stopped, isTrue);
        expect(harness.vpn.diagnosticsSessionUp, isFalse);
        expect(harness.restores, 1);
        expect(harness.client.requested, isEmpty);
      });
    },
  );

  test('a stop before the relay opens closes the relay that opens', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1);
      harness.vpn.relayOpening = Completer<void>();
      harness.start();
      _connectAll(async, harness);
      harness.run.stop();
      _settle(async);
      harness.vpn.relayOpening!.complete();
      _settle(async);
      expect(harness.streamClosed, isTrue);
      expect(harness.vpn.openRelays, isEmpty);
      expect(harness.client.requested, isEmpty);
      expect(harness.vpn.diagnosticsSessionUp, isFalse);
    });
  });

  for (final phase in ['connecting', 'checking']) {
    test('the user turning the VPN off while $phase ends the run for good', () {
      fakeAsync((async) {
        final harness = _Harness();
        harness.vpn.emit(VpnStatus.connected);
        async.flushMicrotasks();
        if (phase == 'checking') harness.client.holding = Completer<void>();
        harness.start();
        _settle(async);
        if (phase == 'checking') _connectAll(async, harness);

        harness.vpn.emitDisconnectRequested();
        harness.vpn.emit(VpnStatus.disconnected);
        _settle(async);

        expect(harness.latest.stopped, isTrue);
        expect(harness.streamClosed, isTrue);
        expect(harness.vpn.diagnosticsConnects, hasLength(1));
        expect(harness.restores, 0);
        expect(harness.vpn.openRelays, isEmpty);
      });
    });
  }

  test('a late listener gets the latest state, then the end', () {
    fakeAsync((async) {
      final harness = _Harness(servers: 1)..start();
      _connectAll(async, harness);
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
      harness.client.answers.clear();
      final throwing = _ThrowingOnce(harness.client);
      final run = startDiagnostics(
        vpn: harness.vpn,
        client: throwing,
        provider: harness.provider,
        checkAddresses: _addresses,
        preferences: preferences(),
        geoAssetsDir: _geoAssetsDir,
        restore: () async {},
        notification: testNotificationTexts,
      );
      final states = <DiagnosticsProgress>[];
      run.progress.listen(states.add);
      _connectAll(async, harness, times: 2);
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
