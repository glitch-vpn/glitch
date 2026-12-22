// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/system_proxy.dart';
import 'package:glitch/data/vpn/system_proxy_session.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_system_proxy.dart';
import '../../support/fake_vpn_service.dart' show testNotificationTexts;
import '../../support/fixtures.dart';
import '../../support/link_verdicts.dart';
import '../../support/reporting_core.dart';
import '../../support/results.dart';

const _port = 2080;
const _otherPort = 2090;

const _servers = [
  ParsedServer(
    rawLink: 'vless://uuid@vless.example.com:443?security=tls',
    protocol: ServerProtocol.vless,
    name: 'vless',
    host: 'vless.example.com',
    port: 443,
  ),
];

const _refusals = [
  SystemProxyPolicyForbids(),
  SystemProxyAnotherAccount(),
  SystemProxyFailed(5),
  SystemProxyUnsupported(),
];

void main() {
  late FakeSystemProxy setting;
  late ReportingCore core;
  late VpnService service;
  late List<VpnStatus> reported;

  void build() {
    setting = FakeSystemProxy();
    core = ReportingCore(setting);
    service = VpnService(
      core: core,
      isWindows: true,
      systemProxy: setting,
      initializeCore: () async {},
      readLinkedEngines: () async => const {VpnEngine.xray},
    );
    reported = [];
    service.onStatusChanged.listen((update) => reported.add(update.status));
  }

  setUp(() {
    build();
    GlitchVpnCore.debugCheckLinksJsonProvider = stubCheckLinksJson(
      (link, _) => defaultStubVerdict(link),
    );
  });

  tearDown(() => GlitchVpnCore.debugCheckLinksJsonProvider = null);

  Future<Result<void, ConnectFailure>> connect({
    ConnectionMode mode = ConnectionMode.systemProxy,
    int port = _port,
    String? login,
    bool replace = false,
  }) => service.connect(
    servers: _servers,
    notification: testNotificationTexts,
    preferences: preferences(
      connectionMode: mode,
      proxy: ProxySettings(
        port: port,
        login: login ?? 'example-user1',
        password: 'example-password',
      ),
    ),
    replace: replace,
  );

  Future<void> comeUp() async {
    core.report(VpnStatus.connected);
    await pumpEventQueue();
  }

  Future<void> connected() async {
    expect(await connect(), isA<Ok<void, ConnectFailure>>());
    await comeUp();
    expect(service.status.status, VpnStatus.connected);
    expect(setting.pointedAt, _port);
  }

  /// [connected] by a service whose timers and callbacks are [clock]'s.
  void connectedUnder(FakeAsync clock) {
    build();
    unawaited(connected());
    clock.elapse(const Duration(milliseconds: 1));
    expect(setting.pointedAt, _port);
  }

  group('a start in System proxy', () {
    test('points once the listener is up, and then reads connected', () async {
      setting.gate = Completer();
      await connect();
      expect(setting.calls, isEmpty);

      await comeUp();
      expect(setting.calls, [_port]);
      expect(service.status.status, VpnStatus.connecting);
      expect(reported, [VpnStatus.connecting]);

      setting.gate!.complete();
      await pumpEventQueue();
      expect(reported, [VpnStatus.connecting, VpnStatus.connected]);
    });

    test('points when the core is up before it answers the start', () async {
      final answer = Completer<void>();
      core.onStart = () {
        core.report(VpnStatus.connecting);
        core.report(VpnStatus.connected);
        return answer.future;
      };
      final start = connect();
      await pumpEventQueue();
      expect(service.status.status, VpnStatus.connecting);

      answer.complete();
      await start;
      await pumpEventQueue();
      expect(setting.calls, [_port]);
      expect(service.status.status, VpnStatus.connected);
    });

    for (final refusal in _refusals) {
      test('ends in its own words after ${refusal.runtimeType}', () async {
        setting.pointOutcome = refusal;
        final told = <ConnectFailure>[];
        service.onEngineRefused.listen(told.add);

        await connect();
        await comeUp();

        expect(setting.calls, [_port, null]);
        expect(core.pointedAtStops, [null]);
        expect(reported, [VpnStatus.connecting, VpnStatus.error]);
        expect(service.status.reason, systemProxyRefusedReason);
        expect(told, [isA<SystemProxyRefused>()]);
      });
    }

    test('ends in an error when the call or the stop throws', () async {
      setting.pointThrows = true;
      core.stopThrows = true;
      await connect();
      await comeUp();
      expect(reported, [VpnStatus.connecting, VpnStatus.error]);
      expect(service.status.reason, systemProxyRefusedReason);
    });

    test('asks a stop that hangs again after a refusal', () {
      fakeAsync((clock) {
        build();
        setting.pointOutcome = const SystemProxyFailed(5);
        core.stopHangs = true;
        unawaited(connect());
        clock.flushMicrotasks();
        core.report(VpnStatus.connected);
        clock.elapse(GlitchVpnCore.stopReportLimit);
        expect(core.pointedAtStops, hasLength(2));
      });
    });

    test('reads disconnecting once a disconnect joins the refusal', () async {
      setting.pointOutcome = const SystemProxyFailed(5);
      core.stopHangs = true;
      await connect();
      await comeUp();
      expect(service.status.status, VpnStatus.connecting);
      await service.disconnect();
      expect(service.status.status, VpnStatus.disconnecting);
    });

    test('can be made again after a refusal', () async {
      setting.pointOutcome = const SystemProxyPolicyForbids();
      await connect();
      await comeUp();

      setting.pointOutcome = const SystemProxyDone();
      // The plugin clears the ended session away before it starts another.
      core.onStart = () async {
        core.report(VpnStatus.disconnected);
        core.report(VpnStatus.connecting);
      };
      await connected();
    });

    test('points nothing when the engine refuses it', () async {
      await connect();
      core.report(VpnStatus.error, reason: 'Port in use');
      await pumpEventQueue();

      expect(setting.calls, isEmpty);
      expect(service.status.reason, 'Port in use');
    });

    test('points nothing later when the core threw', () async {
      core.onStart = () async => throw PlatformException(code: 'BUSY');
      expect(failureOf(await connect()), isA<TunnelSetupFailed>());

      await comeUp();
      expect(setting.calls, isEmpty);
    });
  });

  for (final mode in [ConnectionMode.vpn, ConnectionMode.proxy]) {
    test('a session in $mode leaves the setting alone', () async {
      await connect(mode: mode);
      await comeUp();
      expect(service.status.status, VpnStatus.connected);
      await service.disconnect();
      expect(setting.calls, isEmpty);
      expect(reported.last, VpnStatus.disconnected);
    });
  }

  test('a session the service brings back leaves the setting alone', () async {
    await connected();
    core.report(VpnStatus.error, reason: 'service stopped');
    await pumpEventQueue();
    setting.calls.clear();

    core.report(VpnStatus.connecting);
    await comeUp();

    expect(service.status.status, VpnStatus.connected);
    expect(setting.calls, isEmpty);
  });

  group('the end of a session restores', () {
    test('before the core stops, on a disconnect', () async {
      await connected();
      await service.disconnect();
      expect(core.pointedAtStops, [null]);
      expect(setting.calls, [_port, null]);
    });

    for (final end in [VpnStatus.disconnected, VpnStatus.error]) {
      test('when the core reports $end by itself', () async {
        await connected();
        core.report(end);
        await pumpEventQueue();
        expect(setting.calls, [_port, null]);
        expect(setting.pointedAt, isNull);
      });
    }

    test('before the core stops, on a quit', () async {
      await connected();
      await service.stopForQuit(Future.value(const Ok(null)));
      expect(core.pointedAtStops, [null]);
      expect(setting.pointedAt, isNull);
    });

    test('at a sign-out, whether or not the core answers', () async {
      await connected();
      unawaited(
        service
            .stopForEndSession(Completer<Never>().future)
            .catchError((Object _) {}),
      );
      await pumpEventQueue();
      expect(setting.pointedAt, isNull);
    });

    test('and tries again at the next end where it failed', () async {
      await connected();
      setting.restoreOutcome = const SystemProxyFailed(5);
      await service.disconnect();
      await pumpEventQueue();
      expect(setting.pointedAt, _port);

      setting.restoreOutcome = const SystemProxyDone();
      await connect(mode: ConnectionMode.vpn);
      expect(setting.pointedAt, isNull);
    });

    test('and stops the core though Windows does not answer', () {
      fakeAsync((clock) {
        connectedUnder(clock);
        setting.gate = Completer();
        unawaited(service.disconnect());
        clock.elapse(
          SystemProxySession.restoreLimit - const Duration(milliseconds: 1),
        );
        expect(core.pointedAtStops, isEmpty);
        clock.elapse(const Duration(milliseconds: 1));
        expect(core.pointedAtStops, hasLength(1));
        expect(service.status.status, VpnStatus.disconnected);

        setting.gate!.complete();
        clock.flushMicrotasks();
        expect(setting.pointedAt, isNull);
      });
    });

    test('and the next end waits again after one that got no answer', () {
      fakeAsync((clock) {
        connectedUnder(clock);
        setting.gate = Completer();
        unawaited(service.disconnect());
        clock.elapse(SystemProxySession.restoreLimit);
        expect(core.pointedAtStops, hasLength(1));

        unawaited(service.disconnect());
        clock.flushMicrotasks();
        expect(core.pointedAtStops, hasLength(1));
        setting.gate!.complete();
        clock.flushMicrotasks();
        expect(core.pointedAtStops, [_port, null]);
      });
    });

    test('and a quit still asks the core to stop', () {
      fakeAsync((clock) {
        connectedUnder(clock);
        setting.gate = Completer();
        unawaited(service.stopForQuit(Future.value(const Ok(null))));
        clock.elapse(SystemProxySession.restoreLimit);
        expect(core.pointedAtStops, hasLength(1));
        setting.gate!.complete();
        clock.flushMicrotasks();
        expect(setting.pointedAt, isNull);
      });
    });

    test('once for a quit, though it failed', () async {
      await connected();
      setting.restoreOutcome = const SystemProxyFailed(5);
      final restoring = setting.gate = Completer();
      final quit = service.stopForQuit(Future.value(const Ok(null)));
      setting.gate = Completer();
      restoring.complete();
      await pumpEventQueue();
      expect(core.pointedAtStops, hasLength(1));
      await quit;
    });
  });

  group('a session that replaces a System proxy one', () {
    test('keeps the setting at the same port', () async {
      await connected();
      await connect(replace: true);
      expect(core.pointedAtStarts, [null, _port]);
      expect(service.status.status, VpnStatus.connecting);
      await comeUp();

      expect(setting.calls, isNot(contains(null)));
      expect(service.status.status, VpnStatus.connected);
    });

    test('keeps the setting when only the login changed', () async {
      await connected();
      await connect(replace: true, login: 'example-user2');
      await comeUp();
      expect(setting.calls, isNot(contains(null)));
      expect(setting.pointedAt, _port);
    });

    test(
      'reads connecting from the moment it gives the old port back',
      () async {
        await connected();
        setting.gate = Completer();
        final replace = connect(replace: true, port: _otherPort);
        await pumpEventQueue();
        expect(core.pointedAtStarts, hasLength(1));
        expect(service.status.status, VpnStatus.connecting);
        setting.gate!.complete();
        await replace;
      },
    );

    test('gives the old port back first, and points at the new one', () async {
      await connected();
      await connect(replace: true, port: _otherPort);
      expect(core.pointedAtStarts.last, isNull);
      await comeUp();
      expect(setting.calls, [_port, null, _otherPort]);
      expect(service.status.status, VpnStatus.connected);
    });

    for (final mode in [ConnectionMode.vpn, ConnectionMode.proxy]) {
      test('gives the setting back before $mode starts', () async {
        await connected();
        await connect(replace: true, mode: mode);
        expect(core.pointedAtStarts.last, isNull);
        await comeUp();
        expect(setting.calls, [_port, null]);
        expect(service.status.status, VpnStatus.connected);
      });
    }

    test('restores when it fails at the same port', () async {
      await connected();
      await connect(replace: true);
      core.report(VpnStatus.error, reason: 'refused');
      await pumpEventQueue();
      expect(setting.pointedAt, isNull);
    });

    test('points at the old port again when it is refused', () async {
      await connected();
      reported.clear();
      core.onStart = () async {
        setting.gate = Completer();
        throw PlatformException(code: 'REFUSED');
      };
      expect(
        failureOf(await connect(replace: true, port: _otherPort)),
        isA<ReplaceRefused>(),
      );
      await pumpEventQueue();

      expect(setting.calls, [_port, null, _port]);
      expect(reported, [VpnStatus.connecting]);

      setting.gate!.complete();
      await pumpEventQueue();
      expect(setting.pointedAt, _port);
      expect(reported, [VpnStatus.connecting, VpnStatus.connected]);
    });

    test('stays connected when it is refused at the same port', () async {
      await connected();
      reported.clear();
      core.onStart = () async => throw PlatformException(code: 'REFUSED');
      await connect(replace: true);
      await pumpEventQueue();
      expect(setting.calls, [_port]);
      expect(reported, isEmpty);
    });

    for (final noticed in [true, false]) {
      test('takes back no setting another program took when it is refused, '
          'noticed before: $noticed', () async {
        await connected();
        setting.takeOver(tells: noticed);
        await pumpEventQueue();
        core.onStart = () async => throw PlatformException(code: 'REFUSED');
        await connect(replace: true, port: _otherPort);
        await pumpEventQueue();

        expect(setting.calls, [_port, null]);
        expect(service.status.status, VpnStatus.connected);
        expect(service.systemProxyTaken, isTrue);

        core.onStart = null;
        await connect(replace: true);
        await comeUp();
        expect(setting.calls, [_port, null]);
        expect(service.status.status, VpnStatus.connected);
      });
    }

    test('is not answered for by a start that never took over', () async {
      await connected();
      final answer = Completer<void>();
      core.onStart = () {
        core.report(VpnStatus.connecting);
        return answer.future;
      };
      final replace = connect(replace: true, port: _otherPort);
      await pumpEventQueue();
      expect(setting.calls, [_port, null]);

      final declined = await service.connect(
        servers: _servers,
        notification: testNotificationTexts,
        preferences: preferences(connectionMode: ConnectionMode.systemProxy),
        replace: true,
        confirmStart: () async => false,
      );
      expect(declined, isA<Ok<void, ConnectFailure>>());
      await pumpEventQueue();
      expect(setting.calls, [_port, null]);

      answer.complete();
      await replace;
      await comeUp();
      expect(setting.calls, [_port, null, _otherPort]);
    });

    test('is not answered for by the start it took over from', () async {
      await connected();
      final answers = [Completer<void>(), Completer<void>()];
      var asked = 0;
      core.onStart = () => answers[asked++].future;
      final first = connect(replace: true, port: _otherPort);
      await pumpEventQueue();
      final second = connect(replace: true, mode: ConnectionMode.vpn);
      await pumpEventQueue();

      answers[0].completeError(PlatformException(code: 'REPLACE_CANCELLED'));
      await first;
      await pumpEventQueue();
      expect(setting.calls, [_port, null]);

      answers[1].completeError(PlatformException(code: 'REFUSED'));
      await second;
      await pumpEventQueue();
      expect(setting.calls, [_port, null, _port]);
      expect(service.status.status, VpnStatus.connected);
    });

    test('takes over from one that was still coming up', () async {
      await connect();
      // The status already reads connecting, so the replace reports nothing
      // until the new session is up.
      core.onStart = () async => core.report(VpnStatus.connected);
      await connect(replace: true, port: _otherPort);
      await pumpEventQueue();
      expect(setting.calls, [_otherPort]);
      expect(service.status.status, VpnStatus.connected);
    });

    test('is not started once a quit came during the restore', () async {
      await connected();
      setting.gate = Completer();
      final replace = connect(replace: true, mode: ConnectionMode.vpn);
      await pumpEventQueue();
      final quit = service.stopForQuit(Future.value(const Ok(null)));
      setting.gate!.complete();
      expect(failureOf(await replace), isA<TunnelSetupFailed>());
      await quit;
      expect(core.pointedAtStarts, hasLength(1));
      expect(setting.pointedAt, isNull);
    });
  });

  test('System proxy after another mode points once it serves', () async {
    await connect(mode: ConnectionMode.vpn);
    await comeUp();
    await connect(replace: true);
    expect(setting.calls, isEmpty);
    await comeUp();
    expect(setting.calls, [_port]);
  });

  test('System proxy after another mode reads connected only once pointed, '
      'where the core never said connecting', () async {
    await connect(mode: ConnectionMode.vpn);
    await comeUp();
    core.onStart = () async {
      core.report(VpnStatus.connected);
      setting.gate = Completer();
    };
    await connect(replace: true);
    await pumpEventQueue();
    expect(setting.calls, [_port]);
    expect(service.status.status, VpnStatus.connecting);
    setting.gate!.complete();
    await pumpEventQueue();
    expect(service.status.status, VpnStatus.connected);
  });

  group('a point answered late', () {
    setUp(() async {
      setting.gate = Completer();
      await connect();
      await comeUp();
      expect(setting.calls, [_port]);
    });

    Future<void> answer() async {
      setting.gate!.complete();
      setting.gate = null;
      await pumpEventQueue();
    }

    for (final outcome in [const SystemProxyDone(), ..._refusals]) {
      test('after a disconnect is undone, ${outcome.runtimeType}', () async {
        setting.pointOutcome = outcome;
        final stop = service.disconnect();
        await answer();
        await stop;
        expect(setting.calls, [_port, null, null]);
        expect(setting.pointedAt, isNull);
        expect(reported, isNot(contains(VpnStatus.connected)));
        expect(service.status.status, VpnStatus.disconnected);
      });
    }

    test('after the engine died is undone', () async {
      core.report(VpnStatus.error, reason: 'gone');
      await answer();
      expect(setting.pointedAt, isNull);
      expect(service.status.reason, 'gone');
    });

    test('after a quit is undone, and nothing points again', () async {
      final quit = service.stopForQuit(Future.value(const Ok(null)));
      await answer();
      await quit;
      expect(setting.calls.first, _port);
      expect(setting.calls.skip(1), everyElement(isNull));
      expect(setting.pointedAt, isNull);
    });

    test('after a change of server at the port stands', () async {
      await connect(replace: true);
      await answer();
      expect(setting.calls, [_port]);
      expect(service.status.status, VpnStatus.connecting);
      await comeUp();
      expect(setting.calls, isNot(contains(null)));
      expect(service.status.status, VpnStatus.connected);
    });

    test('refused after a change of server ends only the old one', () async {
      setting.pointOutcome = const SystemProxyFailed(5);
      await connect(replace: true);
      await answer();
      expect(setting.calls, [_port, null]);
      expect(core.pointedAtStops, isEmpty);

      setting.pointOutcome = const SystemProxyDone();
      await comeUp();
      expect(setting.pointedAt, _port);
      expect(service.status.status, VpnStatus.connected);
    });

    test('does not undo the point of the next session', () async {
      core.report(VpnStatus.disconnected);
      await connect();
      await comeUp();
      expect(setting.calls, [_port, null, _port]);
      await answer();
      expect(setting.calls, [_port, null, _port]);
      expect(setting.pointedAt, _port);
      expect(service.status.status, VpnStatus.connected);
    });

    test('is undone while the start after its session comes up', () async {
      core.report(VpnStatus.disconnected);
      await connect();
      await answer();
      expect(setting.calls, [_port, null, null]);
      await comeUp();
      expect(setting.pointedAt, _port);
      expect(service.status.status, VpnStatus.connected);
    });

    test('after a change of port points at the new one', () async {
      final replace = connect(replace: true, port: _otherPort);
      await answer();
      await replace;
      await comeUp();
      expect(setting.pointedAt, _otherPort);
      expect(service.status.status, VpnStatus.connected);
    });
  });

  test('a disconnect during a refusal is no error', () async {
    setting.pointOutcome = const SystemProxyFailed(5);
    setting.gate = Completer();
    await connect();
    await comeUp();
    final restoring = Completer<void>();
    final pointing = setting.gate!;
    setting.gate = restoring;
    pointing.complete();
    await pumpEventQueue();
    expect(setting.calls, [_port, null]);

    final stop = service.disconnect();
    restoring.complete();
    await stop;
    await pumpEventQueue();
    expect(service.status.status, VpnStatus.disconnected);
    expect(reported, isNot(contains(VpnStatus.error)));
    expect(core.pointedAtStops, hasLength(1));
  });

  test('a setting another copy took leaves the session running', () async {
    await connected();
    setting
      ..pointOutcome = const SystemProxyNotOurs()
      ..restoreOutcome = const SystemProxyNotOurs();
    final taken = <bool>[];
    service.onSystemProxyTakenChanged.listen((_) {
      expect(service.status.status, isNot(VpnStatus.connected));
      taken.add(service.systemProxyTaken);
    });
    await connect(replace: true);
    await comeUp();
    expect(service.status.status, VpnStatus.connected);
    expect(taken, [true]);

    await service.disconnect();
    expect(service.status.status, VpnStatus.disconnected);
    expect(setting.calls.last, isNull);

    setting.pointOutcome = const SystemProxyDone();
    await connect();
    expect(taken, [true, false]);
  });

  group('a setting taken while connected', () {
    test('leaves the session running, and is told once', () async {
      await connected();
      reported.clear();
      final taken = <bool>[];
      service.onSystemProxyTakenChanged.listen(taken.add);
      setting.takeOver();
      await pumpEventQueue();
      expect(taken, [true]);
      expect(service.systemProxyTaken, isTrue);
      expect(reported, isEmpty);
      expect(setting.calls, [_port]);

      await connect(replace: true);
      await comeUp();
      expect(taken, [true]);
      expect(service.status.status, VpnStatus.connected);
    });

    test('during a change of server stays so when that is refused', () async {
      await connected();
      core.onStart = () async {
        setting.takeOver();
        await pumpEventQueue();
        throw PlatformException(code: 'REFUSED');
      };
      await connect(replace: true);
      await pumpEventQueue();
      expect(service.systemProxyTaken, isTrue);
      expect(service.status.status, VpnStatus.connected);
    });

    test('is nothing to a session that has given it back', () async {
      await connected();
      await connect(replace: true, mode: ConnectionMode.vpn);
      await comeUp();
      setting.takeOver();
      await pumpEventQueue();
      expect(service.systemProxyTaken, isFalse);
    });

    test('is nothing to a later point still under way', () async {
      await connected();
      await connect(replace: true, port: _otherPort);
      setting.gate = Completer();
      await comeUp();
      setting.takeOver();
      await pumpEventQueue();
      expect(service.systemProxyTaken, isFalse);
    });
  });

  test(
    'a service that is disposed hears neither the core nor the runner',
    () async {
      await connected();
      service.dispose();
      expect(core.isHeard, isFalse);
      expect(setting.isHeard, isFalse);
      core.report(VpnStatus.disconnected);
      await service.disconnect();
    },
  );
}
