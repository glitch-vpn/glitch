// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/window_seen.dart';
import 'package:glitch/app/windows_tray_settings.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/app/kill_switch_not_kept.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_step_bars.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/traffic_block.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/features/settings/application/kill_switch_launch.dart';
import 'package:glitch/features/settings/presentation/kill_switch_on_dialog.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/features/settings/presentation/windows_kill_switch_row.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:glitch_vpn_core/vpn_traffic_block_channel.dart';

import '../../support/fake_windows_service_presence.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

TrafficBlockEvent _event({
  bool on = false,
  bool localNetworks = true,
  String? error,
  int? awaitingKeep,
  int? trial,
  bool notKept = false,
}) => TrafficBlockEvent(
  on: on,
  localNetworks: localNetworks,
  error: error,
  awaitingKeep: awaitingKeep,
  trial: trial,
  notKept: notKept,
);

final _startupUnfinished = vpnInitializationProvider.overrideWith(
  (ref) => Completer<Result<void, ConnectFailure>>().future,
);

/// A service-manager answer the test changes between reads.
class _MutablePresence implements WindowsServicePresenceSource {
  _MutablePresence(this.value);

  WindowsServicePresence value;
  bool? holds = false;
  Future<bool?>? answer;
  var reads = 0;
  var asked = 0;

  @override
  Future<WindowsServicePresence> read() async {
    reads++;
    return value;
  }

  @override
  Future<bool> ensureRunning() async => false;

  @override
  Future<bool> enableDisabled() async => false;

  @override
  Future<bool?> blockHolds() async {
    asked++;
    return answer ?? Future.value(holds);
  }
}

/// Each read stays open until the test completes it, in the order they started.
class _HeldPresence implements WindowsServicePresenceSource {
  final pending = <Completer<WindowsServicePresence>>[];

  @override
  Future<WindowsServicePresence> read() {
    final gate = Completer<WindowsServicePresence>();
    pending.add(gate);
    return gate.future;
  }

  @override
  Future<bool> ensureRunning() async => false;

  @override
  Future<bool> enableDisabled() async => false;

  @override
  Future<bool?> blockHolds() async => false;
}

void main() {
  setUpAll(loadAppFonts);

  final requests = <String>[];
  var code = TrafficBlockResult.applied.code;
  var launches = 0;

  setUp(() {
    requests.clear();
    code = TrafficBlockResult.applied.code;
    launches = 0;
    GlitchVpnCore.debugTrafficBlockPlatform = () => true;
    GlitchVpnCore.debugSetTrafficBlock = (json) async {
      requests.add(json);
      return code;
    };
    VpnTrafficBlockChannel.instance.debugClear();
  });

  tearDown(() {
    GlitchVpnCore.debugSetTrafficBlock = null;
    GlitchVpnCore.debugTrafficBlockPlatform = null;
    VpnTrafficBlockChannel.instance.debugClear();
  });

  /// Startup left unfinished, so a test does not treat a missing 601 as "the
  /// switch is not holding" unless it passes [initialization].
  ProviderContainer container({
    WindowsServicePresenceSource? presence,
    Future<Result<void, ConnectFailure>>? initialization,
    ConnectionPhase? phase,
    bool connectedTunnel = false,
  }) {
    final box = ProviderContainer(
      overrides: [
        windowsServicePresenceProvider.overrideWithValue(
          presence ??
              FakeWindowsServicePresence(WindowsServicePresence.running),
        ),
        killSwitchLaunchAtSignInProvider.overrideWithValue(() async {
          launches++;
          return const Ok(null);
        }),
        vpnInitializationProvider.overrideWith(
          (ref) =>
              initialization ??
              Completer<Result<void, ConnectFailure>>().future,
        ),
        if (phase != null) connectionPhaseProvider.overrideWithValue(phase),
        if (connectedTunnel) connectedTunnelProvider.overrideWithValue(true),
      ],
    );
    addTearDown(box.dispose);
    return box;
  }

  WindowsKillSwitchState stateOf(ProviderContainer box) =>
      box.read(windowsKillSwitchProvider);

  test('only Windows shows a reported block with no tunnel up', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in [TargetPlatform.windows, TargetPlatform.android]) {
      debugDefaultTargetPlatformOverride = platform;
      for (final phase in ConnectionPhase.values) {
        for (final on in [false, true]) {
          final box = ProviderContainer.test(
            overrides: [
              connectionPhaseProvider.overrideWithValue(phase),
              reportedConnectedProvider.overrideWithValue(
                phase == ConnectionPhase.connected,
              ),
              windowsKillSwitchProvider.overrideWithValue(
                WindowsKillSwitchState(on: on, reported: true),
              ),
            ],
          );
          expect(
            box.read(windowsKillSwitchHoldsProvider),
            platform == TargetPlatform.windows &&
                on &&
                (phase == ConnectionPhase.disconnected ||
                    phase == ConnectionPhase.error),
            reason: '$platform, $phase, on=$on',
          );
        }
      }
    }
  });

  test(
    'a reported block holds a connected proxy and its automatic traffic',
    () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      for (final proxyRuns in [false, true]) {
        final box = ProviderContainer.test(
          overrides: [
            connectionPhaseProvider.overrideWithValue(
              ConnectionPhase.connected,
            ),
            reportedConnectedProvider.overrideWithValue(true),
            runningProxyProvider.overrideWithValue(
              proxyRuns
                  ? const SessionProxy(mode: ConnectionMode.proxy, port: 10808)
                  : null,
            ),
            windowsKillSwitchProvider.overrideWithValue(
              const WindowsKillSwitchState(on: true, reported: true),
            ),
          ],
        );
        expect(box.read(windowsKillSwitchHoldsProvider), proxyRuns);
        expect(box.read(windowsAutomaticTrafficAllowedProvider), !proxyRuns);
      }
    },
  );

  test(
    'automatic traffic waits for the tunnel during a fallback switch',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final reports = VpnStatusChannel.instance;
      addTearDown(() => reports.emit(VpnStatus.disconnected));
      final box = container(phase: ConnectionPhase.switching);
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      expect(box.read(windowsAutomaticTrafficAllowedProvider), isFalse);

      reports.emit(VpnStatus.connected);
      await pumpEventQueue();
      expect(box.read(windowsAutomaticTrafficAllowedProvider), isTrue);

      reports.emit(VpnStatus.connecting);
      await pumpEventQueue();
      expect(box.read(windowsAutomaticTrafficAllowedProvider), isFalse);

      reports.emit(VpnStatus.connected);
      await pumpEventQueue();
      expect(box.read(windowsAutomaticTrafficAllowedProvider), isTrue);
    },
  );

  group('event 601', () {
    for (final presence in WindowsServicePresence.values) {
      test(
        'automatic traffic waits for the service manager to report ${presence.name}',
        () async {
          debugDefaultTargetPlatformOverride = TargetPlatform.windows;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          final box = container(presence: FakeWindowsServicePresence(presence));
          expect(box.read(windowsAutomaticTrafficAllowedProvider), isFalse);

          await pumpEventQueue();
          expect(
            box.read(windowsAutomaticTrafficAllowedProvider),
            presence != WindowsServicePresence.running,
          );
        },
      );
    }

    for (final (name, initialization) in [
      (
        'a finished start with no report is not holding',
        Future<Result<void, ConnectFailure>>.value(const Ok(null)),
      ),
      (
        'a failed start with no report is not holding',
        Future<Result<void, ConnectFailure>>.value(
          const Err(CoreUnavailable()),
        ),
      ),
    ]) {
      test(name, () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final box = container(
          presence: FakeWindowsServicePresence(WindowsServicePresence.running),
          initialization: initialization,
        );

        expect(box.read(windowsAutomaticTrafficAllowedProvider), isFalse);

        await pumpEventQueue();

        expect(stateOf(box).known, isTrue);
        expect(stateOf(box).on, isFalse);
        expect(stateOf(box).reported, isFalse);
        expect(box.read(windowsAutomaticTrafficAllowedProvider), isTrue);
      });
    }

    test(
      'a running service is still shown after a start that held no report',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final presence = Completer<WindowsServicePresence>();
        final box = container(
          presence: FakeWindowsServicePresence.held(presence),
          initialization: Future.value(const Ok(null)),
        );
        box.read(windowsKillSwitchProvider);
        await pumpEventQueue();
        expect(stateOf(box).known, isFalse);
        expect(stateOf(box).shown, isFalse);

        presence.complete(WindowsServicePresence.running);
        await pumpEventQueue();

        expect(stateOf(box).service, WindowsServicePresence.running);
        expect(stateOf(box).shown, isTrue);
        expect(stateOf(box).on, isFalse);
        expect(stateOf(box).known, isTrue);
        expect(box.read(windowsAutomaticTrafficAllowedProvider), isTrue);
      },
    );

    test('a later report replaces a start that held none', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final box = container(
        initialization: Future.value(const Ok(null)),
        phase: ConnectionPhase.disconnected,
      );
      expect(box.read(windowsAutomaticTrafficAllowedProvider), isFalse);
      await pumpEventQueue();
      expect(box.read(windowsAutomaticTrafficAllowedProvider), isTrue);

      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      await pumpEventQueue();

      expect(stateOf(box).on, isTrue);
      expect(stateOf(box).reported, isTrue);
      expect(box.read(windowsAutomaticTrafficAllowedProvider), isFalse);
    });

    test('other platforms do not wait on the kill switch', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final box = container(
        presence: FakeWindowsServicePresence(WindowsServicePresence.running),
      );

      expect(box.read(windowsAutomaticTrafficAllowedProvider), isTrue);
    });

    test('a block reported at startup is available on the first read', () {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      final box = container();
      expect(box.read(windowsKillSwitchHoldsProvider), isTrue);
      expect(stateOf(box).reported, isTrue);
    });

    test('every field is the state, and the service is running', () async {
      final box = container();
      box.read(windowsKillSwitchProvider);
      VpnTrafficBlockChannel.instance.emit(
        _event(on: true, error: 'filters', awaitingKeep: 15, trial: 4),
      );
      await pumpEventQueue();

      expect(
        stateOf(box),
        const WindowsKillSwitchState(
          service: WindowsServicePresence.running,
          on: true,
          localNetworks: true,
          error: 'filters',
          awaitingKeep: 15,
          trial: 4,
          reported: true,
        ),
      );
    });

    test(
      'a report already held is applied once listeners can see it',
      () async {
        VpnTrafficBlockChannel.instance.emit(_event(on: false, notKept: true));
        final box = container();
        expect(stateOf(box).notKept, isFalse);

        await pumpEventQueue();

        expect(stateOf(box).notKept, isTrue);
        expect(stateOf(box).on, isFalse);
      },
    );

    test('notKept is this report only', () async {
      final box = container();
      box.read(windowsKillSwitchProvider);
      VpnTrafficBlockChannel.instance.emit(_event(notKept: true));
      await pumpEventQueue();
      expect(stateOf(box).notKept, isTrue);

      VpnTrafficBlockChannel.instance.emit(_event(on: false));
      await pumpEventQueue();
      expect(stateOf(box).notKept, isFalse);
    });

    test('the user turning it off is not a revert to announce', () async {
      final box = container();
      box.read(windowsKillSwitchProvider);
      VpnTrafficBlockChannel.instance.emit(
        _event(on: true, awaitingKeep: 15, trial: 2),
      );
      await pumpEventQueue();

      await box.read(windowsKillSwitchProvider.notifier).turnOff();
      VpnTrafficBlockChannel.instance.emit(_event(notKept: true));
      await pumpEventQueue();

      expect(stateOf(box).notKept, isFalse);
      expect(stateOf(box).on, isFalse);
    });

    test('a later turn-on can be reverted again', () async {
      final box = container();
      final notifier = box.read(windowsKillSwitchProvider.notifier);
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      await pumpEventQueue();
      await notifier.turnOff();
      VpnTrafficBlockChannel.instance.emit(_event(notKept: true));
      await pumpEventQueue();

      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      VpnTrafficBlockChannel.instance.emit(_event(notKept: true));
      await pumpEventQueue();

      expect(stateOf(box).notKept, isTrue);
    });

    test('a 601 wins over a slower read that says stopped', () async {
      final gate = Completer<WindowsServicePresence>();
      final box = container(presence: FakeWindowsServicePresence.held(gate));
      box.read(windowsKillSwitchProvider);
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      await pumpEventQueue();

      gate.complete(WindowsServicePresence.stopped);
      await pumpEventQueue();

      expect(stateOf(box).service, WindowsServicePresence.running);
      expect(stateOf(box).on, isTrue);
    });

    test('a slower service read cannot overwrite a newer one', () async {
      final presence = _HeldPresence();
      final box = container(presence: presence);
      box.read(windowsKillSwitchProvider);
      await pumpEventQueue();
      expect(presence.pending, hasLength(1));

      final first =
          box.read(windowsKillSwitchProvider.notifier).refreshServicePresence();
      final second =
          box.read(windowsKillSwitchProvider.notifier).refreshServicePresence();
      expect(presence.pending, hasLength(1));

      presence.pending[0].complete(WindowsServicePresence.running);
      await pumpEventQueue();
      expect(presence.pending, hasLength(2));
      expect(stateOf(box).service, isNull);

      presence.pending[1].complete(WindowsServicePresence.stopped);
      await first;
      await second;

      expect(stateOf(box).service, WindowsServicePresence.stopped);
    });

    test(
      'a later read shows the service stopped, and starting it shows it running',
      () async {
        final presence = _MutablePresence(WindowsServicePresence.running);
        final box = container(presence: presence);
        box.read(windowsKillSwitchProvider);
        VpnTrafficBlockChannel.instance.emit(_event(on: true));
        await pumpEventQueue();

        presence
          ..value = WindowsServicePresence.stopped
          ..holds = true;
        await box
            .read(windowsKillSwitchProvider.notifier)
            .refreshServicePresence();

        expect(stateOf(box).service, WindowsServicePresence.stopped);
        expect(stateOf(box).on, isTrue);
        expect(stateOf(box).shown, isTrue);

        presence.value = WindowsServicePresence.running;
        await box
            .read(windowsKillSwitchProvider.notifier)
            .refreshServicePresence();

        expect(stateOf(box).service, WindowsServicePresence.running);
        expect(stateOf(box).on, isTrue);
      },
    );
  });

  group('with no service running', () {
    for (final service in [
      WindowsServicePresence.stopped,
      WindowsServicePresence.absent,
    ]) {
      test('a block the ${service.name} service left holds', () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.windows;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        final startup = Completer<Result<void, ConnectFailure>>();
        final box = container(
          presence: _MutablePresence(service)..holds = true,
          initialization: startup.future,
          phase: ConnectionPhase.disconnected,
        );
        box.read(windowsKillSwitchProvider);
        await pumpEventQueue();
        startup.complete(const Err(CoreUnavailable()));
        await pumpEventQueue();

        expect(stateOf(box).on, isTrue);
        expect(stateOf(box).shown, isTrue);
        expect(box.read(windowsKillSwitchHoldsProvider), isTrue);
        expect(box.read(windowsAutomaticTrafficAllowedProvider), isFalse);
      });
    }

    test('a start that ends before Windows answers waits for it', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final answer = Completer<bool?>();
      final box = container(
        presence: _MutablePresence(WindowsServicePresence.stopped)
          ..answer = answer.future,
        initialization: Future.value(const Err(CoreUnavailable())),
        phase: ConnectionPhase.disconnected,
      );
      final states = <WindowsKillSwitchState>[];
      box.listen(windowsKillSwitchProvider, (_, next) => states.add(next));
      await pumpEventQueue();
      expect(states.where((state) => state.known), isEmpty);
      expect(box.read(windowsAutomaticTrafficAllowedProvider), isFalse);

      answer.complete(true);
      await pumpEventQueue();
      expect(states.firstWhere((state) => state.known).on, isTrue);
      expect(stateOf(box).on, isTrue);
      expect(box.read(windowsAutomaticTrafficAllowedProvider), isFalse);
    });

    test('a block nothing shows is what the service last reported', () async {
      for (final reported in [true, false]) {
        final presence = _MutablePresence(WindowsServicePresence.stopped)
          ..holds = null;
        final box = container(presence: presence);
        box.read(windowsKillSwitchProvider);
        VpnTrafficBlockChannel.instance.emit(_event(on: reported));
        await pumpEventQueue();

        await box
            .read(windowsKillSwitchProvider.notifier)
            .refreshServicePresence();

        expect(stateOf(box).service, WindowsServicePresence.stopped);
        expect(stateOf(box).on, reported);
      }
    });

    for (final (scene, noticed) in [
      ('a press found gone', true),
      ('nobody saw stop', false),
    ]) {
      testWidgets('a block taken off with a service $scene is off here soon', (
        tester,
      ) async {
        final presence = _MutablePresence(WindowsServicePresence.running)
          ..holds = true;
        final box = container(presence: presence);
        box.read(windowsKillSwitchProvider);
        VpnTrafficBlockChannel.instance.emit(_event(on: true));
        await tester.pump();

        presence.value = WindowsServicePresence.stopped;
        if (noticed) {
          code = TrafficBlockResult.noService.code;
          await box.read(windowsKillSwitchProvider.notifier).turnOff();
        }
        expect(stateOf(box).on, isTrue);
        await tester.pump(const Duration(seconds: 5));
        await tester.pump();
        expect(stateOf(box).on, isTrue);

        presence.holds = false;
        await tester.pump(const Duration(seconds: 5));
        await tester.pump();
        expect(stateOf(box).on, isFalse);
      });
    }

    for (final ends in [true, false]) {
      testWidgets(
        'a filtering engine that hangs is '
        '${ends ? 'left with who asked' : 'given up and leaves the last word'}',
        (tester) async {
          final presence = _MutablePresence(WindowsServicePresence.stopped)
            ..answer = Completer<bool?>().future;
          final box = container(presence: presence);
          box.read(windowsKillSwitchProvider);
          VpnTrafficBlockChannel.instance.emit(_event(on: true));
          await tester.pump();
          await tester.pump(const Duration(seconds: 5));
          expect(stateOf(box).service, WindowsServicePresence.running);

          if (!ends) {
            await tester.pump(const Duration(seconds: 3));
            await tester.pump();
            expect(stateOf(box).service, WindowsServicePresence.stopped);
            expect(stateOf(box).on, isTrue);
          }
          // A wait that outlived it would be a pending timer here.
          box.dispose();
        },
      );
    }

    testWidgets('Windows is asked only until the service runs again', (
      tester,
    ) async {
      final presence = _MutablePresence(WindowsServicePresence.stopped)
        ..holds = true;
      final box = container(presence: presence);
      box.read(windowsKillSwitchProvider);
      await tester.pump();
      expect(stateOf(box).on, isTrue);

      presence
        ..value = WindowsServicePresence.running
        ..holds = false;
      final asked = presence.asked;
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(stateOf(box).service, WindowsServicePresence.running);
      expect(stateOf(box).on, isTrue);
      expect(presence.asked, asked);

      VpnTrafficBlockChannel.instance.emit(_event());
      await tester.pump();
      expect(stateOf(box).on, isFalse);
    });

    testWidgets('a request the running service did not answer leaves the '
        'switch on', (tester) async {
      final presence = _MutablePresence(WindowsServicePresence.running);
      final box = container(presence: presence);
      box.read(windowsKillSwitchProvider);
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      await tester.pump();

      code = TrafficBlockResult.noService.code;
      await box.read(windowsKillSwitchProvider.notifier).turnOff();
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();

      expect(stateOf(box).service, WindowsServicePresence.running);
      expect(stateOf(box).on, isTrue);
      expect(presence.asked, 0);
      box.dispose();
    });

    testWidgets('Windows is not asked while a VPN is up without the service', (
      tester,
    ) async {
      final presence = _MutablePresence(WindowsServicePresence.stopped)
        ..holds = true;
      final box = container(presence: presence, connectedTunnel: true);
      box.read(windowsKillSwitchProvider);
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();

      expect(stateOf(box).service, WindowsServicePresence.stopped);
      expect(stateOf(box).on, isTrue);
      expect(presence.asked, 0);
      box.dispose();
    });

    testWidgets('a block the Start menu takes off is off here soon', (
      tester,
    ) async {
      final presence = _MutablePresence(WindowsServicePresence.stopped)
        ..holds = true;
      final box = container(presence: presence);
      box.read(windowsKillSwitchProvider);
      await tester.pump();
      expect(stateOf(box).on, isTrue);

      presence.holds = false;
      await tester.pump(const Duration(seconds: 5));
      await tester.pump();
      expect(stateOf(box).on, isFalse);

      final reads = presence.reads;
      await tester.pump(const Duration(minutes: 1));
      expect(presence.reads, reads);
    });
  });

  group('requests', () {
    test('turning on asks to be kept and launches at sign-in', () async {
      final box = container();
      final turnedOn = await turnOnKillSwitch(box);

      expect(turnedOn.answer, TrafficBlockAnswer.applied);
      expect(turnedOn.launchAtSignIn, isA<Ok<void, RepositoryFailure>>());
      expect(requests, [
        '{"on":true,"localNetworks":true,"keepWithinSeconds":15}',
      ]);
      expect(launches, 1);
    });

    test('turning on turns Launch at sign-in on', () async {
      final stored = <String, bool>{
        'minimizeOnClose': true,
        'launchAtSignIn': false,
        'firstCloseNotified': false,
      };
      final firstRead = Completer<Map<String, bool>>();
      var reads = 0;
      final messenger =
          TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(windowsTrayChannel, (call) async {
        switch (call.method) {
          case 'readSettings':
            reads++;
            if (reads == 1) return firstRead.future;
            return Map<String, bool>.from(stored);
          case 'setLaunchAtSignIn':
            stored['launchAtSignIn'] = call.arguments as bool;
            return null;
          default:
            throw MissingPluginException();
        }
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(windowsTrayChannel, null),
      );

      final database = AppDatabase.inMemory();
      addTearDown(database.close);
      final box = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          windowsServicePresenceProvider.overrideWithValue(
            const FakeWindowsServicePresence(WindowsServicePresence.running),
          ),
          vpnInitializationProvider.overrideWith(
            (ref) => Completer<Result<void, ConnectFailure>>().future,
          ),
        ],
      );
      addTearDown(box.dispose);

      // The General row's read is already in flight. The write waits for it,
      // so this read cannot put Launch at sign-in back to off afterwards.
      final openingRead = box.read(windowsTrayPreferencesProvider.future);
      final turningOn = turnOnKillSwitch(box);
      await pumpEventQueue();
      expect(stored['launchAtSignIn'], isFalse);

      firstRead.complete({
        'minimizeOnClose': true,
        'launchAtSignIn': false,
        'firstCloseNotified': false,
      });
      final turnedOn = await turningOn;
      await openingRead;

      expect(turnedOn.answer, TrafficBlockAnswer.applied);
      expect(turnedOn.launchAtSignIn, isA<Ok<void, RepositoryFailure>>());
      expect(
        (await box.read(windowsTrayPreferencesProvider.future)).launchAtSignIn,
        isTrue,
      );
      expect(stored['launchAtSignIn'], isTrue);
    });

    test('a refused turn-on does not launch at sign-in', () async {
      code = TrafficBlockResult.needsRestart.code;
      final box = container();
      final turnedOn = await turnOnKillSwitch(box);

      expect(turnedOn.answer, TrafficBlockAnswer.needsRestart);
      expect(turnedOn.launchAtSignIn, isNull);
      expect(launches, 0);
    });

    test(
      'a failed Launch at sign-in write is returned and the switch is not turned back off',
      () async {
        final box = ProviderContainer(
          overrides: [
            windowsServicePresenceProvider.overrideWithValue(
              const FakeWindowsServicePresence(WindowsServicePresence.running),
            ),
            killSwitchLaunchAtSignInProvider.overrideWithValue(
              () async => const Err(StoreUnavailable(StoreUnwritable())),
            ),
            vpnInitializationProvider.overrideWith(
              (ref) => Completer<Result<void, ConnectFailure>>().future,
            ),
          ],
        );
        addTearDown(box.dispose);

        final turnedOn = await turnOnKillSwitch(box);

        expect(turnedOn.answer, TrafficBlockAnswer.applied);
        expect(
          turnedOn.launchAtSignIn,
          const Err<void, RepositoryFailure>(
            StoreUnavailable(StoreUnwritable()),
          ),
        );
        expect(requests, [
          '{"on":true,"localNetworks":true,"keepWithinSeconds":15}',
        ]);
        expect(stateOf(box).on, isFalse);
      },
    );

    test('no service leaves the row unavailable and the switch as it '
        'was', () async {
      code = TrafficBlockResult.noService.code;
      final box = container();
      box.read(windowsKillSwitchProvider);
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      await pumpEventQueue();

      final answer =
          await box.read(windowsKillSwitchProvider.notifier).turnOff();

      expect(answer, TrafficBlockAnswer.noService);
      expect(stateOf(box).service, WindowsServicePresence.stopped);
      expect(stateOf(box).on, isTrue);
      expect(stateOf(box).shown, isTrue);
    });

    test('keep sends the trial the service named', () async {
      final box = container();
      box.read(windowsKillSwitchProvider);
      VpnTrafficBlockChannel.instance.emit(
        _event(on: true, awaitingKeep: 9, trial: 7),
      );
      await pumpEventQueue();

      final answer = await box.read(windowsKillSwitchProvider.notifier).keep();

      expect(answer, TrafficBlockAnswer.applied);
      expect(requests, [
        '{"on":true,"localNetworks":true,"keep":true,"trial":7}',
      ]);
      expect(launches, 0);
    });

    test('keep with no trial is refused here', () async {
      final box = container();
      final answer = await box.read(windowsKillSwitchProvider.notifier).keep();

      expect(answer, TrafficBlockAnswer.badRequest);
      expect(requests, isEmpty);
    });

    test('turning off sends on false and does not launch', () async {
      final box = container();
      final answer =
          await box.read(windowsKillSwitchProvider.notifier).turnOff();

      expect(answer, TrafficBlockAnswer.applied);
      expect(requests, ['{"on":false,"localNetworks":true}']);
      expect(launches, 0);
    });

    test('an installed service that is not running shows the row', () async {
      final box = container(
        presence: FakeWindowsServicePresence(WindowsServicePresence.stopped),
      );
      box.read(windowsKillSwitchProvider);
      await pumpEventQueue();

      expect(stateOf(box).service, WindowsServicePresence.stopped);
      expect(stateOf(box).shown, isTrue);
      expect(stateOf(box).on, isFalse);
    });

    test('a copy without the service has no row', () async {
      final box = container(
        presence: FakeWindowsServicePresence(WindowsServicePresence.absent),
      );
      box.read(windowsKillSwitchProvider);
      await pumpEventQueue();

      expect(stateOf(box).shown, isFalse);
    });
  });

  // The goldens show the row. These pin what a picture cannot: which request
  // a button sends, and that the switch is 601 rather than the tap.
  group('row', () {
    Future<void> pumpRow(
      WidgetTester tester, {
      required WindowsServicePresence presence,
      WindowsServicePresenceSource? source,
      bool simple = true,
      bool portable = false,
    }) => pumpScreen(
      tester,
      WindowsKillSwitchRow(simple: simple),
      mode: ShellMode.desktopSimple,
      overrides: [
        if (portable)
          portableDataDirectoryProvider.overrideWithValue(
            Directory('userdata'),
          ),
        windowsServicePresenceProvider.overrideWithValue(
          source ?? FakeWindowsServicePresence(presence),
        ),
        killSwitchLaunchAtSignInProvider.overrideWithValue(
          () async => const Ok(null),
        ),
        _startupUnfinished,
      ],
      settle: false,
      tickersEnabled: true,
    );

    Future<void> onWindows(
      WidgetTester tester,
      Future<void> Function() body,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      try {
        await body();
        await tester.pumpWidget(const SizedBox());
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    }

    testWidgets('off names the consequence and opens the confirmation', (
      tester,
    ) async {
      await pumpRow(tester, presence: WindowsServicePresence.running);
      await pumpFrames(tester);

      expect(find.text(_labels.settings.killSwitch.title), findsOneWidget);
      expect(
        find.text(_labels.settings.killSwitch.windowsDescription),
        findsOneWidget,
      );
      expect(
        tester.widget<GlitchToggle>(find.byType(GlitchToggle)).value,
        isFalse,
      );

      await tester.tap(find.text(_labels.settings.killSwitch.title));
      await pumpFrames(tester);

      expect(
        find.text(_labels.settings.killSwitch.confirm.title),
        findsOneWidget,
      );
      expect(requests, isEmpty);
    });

    testWidgets('on follows 601 and turns off at once', (tester) async {
      await pumpRow(tester, presence: WindowsServicePresence.running);
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      await pumpFrames(tester);

      expect(
        tester.widget<GlitchToggle>(find.byType(GlitchToggle)).value,
        isTrue,
      );

      await tester.tap(find.text(_labels.settings.killSwitch.title));
      await pumpFrames(tester);

      expect(requests, ['{"on":false,"localNetworks":true}']);
      expect(
        find.text(_labels.settings.killSwitch.confirm.title),
        findsNothing,
      );
    });

    testWidgets('advanced on has no second line', (tester) async {
      await pumpRow(
        tester,
        presence: WindowsServicePresence.running,
        simple: false,
      );
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      await pumpFrames(tester);

      expect(
        find.text(_labels.settings.killSwitch.windowsDescription),
        findsNothing,
      );
      expect(
        tester.widget<GlitchToggle>(find.byType(GlitchToggle)).value,
        isTrue,
      );
    });

    testWidgets('a stopped service locks the switch off', (tester) async {
      await pumpRow(tester, presence: WindowsServicePresence.stopped);
      await pumpFrames(tester);

      final toggle = tester.widget<GlitchToggle>(find.byType(GlitchToggle));
      expect(toggle.value, isFalse);
      expect(toggle.enabled, isFalse);
      expect(
        find.text(_labels.settings.killSwitch.unavailable),
        findsOneWidget,
      );

      await tester.tap(find.text(_labels.settings.killSwitch.title));
      await pumpFrames(tester);

      expect(
        find.text(_labels.settings.killSwitch.confirm.title),
        findsNothing,
      );
      expect(requests, isEmpty);
    });

    for (final service in [
      WindowsServicePresence.stopped,
      WindowsServicePresence.absent,
    ]) {
      testWidgets('a block the ${service.name} service left reads on', (
        tester,
      ) async {
        await pumpRow(
          tester,
          presence: service,
          source: _MutablePresence(service)..holds = true,
        );
        await pumpFrames(tester);

        final toggle = tester.widget<GlitchToggle>(find.byType(GlitchToggle));
        expect(toggle.value, isTrue);
        expect(toggle.enabled, isFalse);
        expect(
          find.text(_labels.settings.killSwitch.unavailable),
          findsOneWidget,
        );
        await tester.pumpWidget(const SizedBox());
      });
    }

    testWidgets(
      'a service that stops while Connection is open disables the row',
      (tester) async {
        await onWindows(tester, () async {
          final presence = _MutablePresence(WindowsServicePresence.running);
          await pumpRow(
            tester,
            presence: WindowsServicePresence.running,
            source: presence,
          );
          await pumpFrames(tester);
          VpnTrafficBlockChannel.instance.emit(_event(on: true));
          await pumpFrames(tester);
          expect(
            tester.widget<GlitchToggle>(find.byType(GlitchToggle)).enabled,
            isTrue,
          );

          presence.value = WindowsServicePresence.stopped;
          await tester.pump(WindowsKillSwitchRow.serviceCheckInterval);
          await pumpFrames(tester);

          expect(
            tester.widget<GlitchToggle>(find.byType(GlitchToggle)).enabled,
            isFalse,
          );
          expect(
            find.text(_labels.settings.killSwitch.unavailable),
            findsOneWidget,
          );
        });
      },
    );

    testWidgets(
      'the row of a switch that is off stays as it was while the window is behind, and updates when it comes back',
      (tester) async {
        await onWindows(tester, () async {
          final presence = _MutablePresence(WindowsServicePresence.running);
          await pumpRow(
            tester,
            presence: WindowsServicePresence.running,
            source: presence,
          );
          await pumpFrames(tester);
          VpnTrafficBlockChannel.instance.emit(_event(on: false));
          await pumpFrames(tester);

          final window = ProviderScope.containerOf(
            tester.element(find.byType(WindowsKillSwitchRow)),
          );
          window.read(windowInFrontProvider.notifier).onWindowEvent('blur');
          await pumpFrames(tester);

          final readsWhileBehind = presence.reads;
          presence.value = WindowsServicePresence.stopped;
          await tester.pump(WindowsKillSwitchRow.serviceCheckInterval * 3);

          expect(presence.reads, readsWhileBehind);
          expect(
            tester.widget<GlitchToggle>(find.byType(GlitchToggle)).enabled,
            isTrue,
          );

          window.read(windowInFrontProvider.notifier).onWindowEvent('focus');
          await pumpFrames(tester);

          expect(presence.reads, greaterThan(readsWhileBehind));
          expect(
            tester.widget<GlitchToggle>(find.byType(GlitchToggle)).enabled,
            isFalse,
          );
          expect(
            find.text(_labels.settings.killSwitch.unavailable),
            findsOneWidget,
          );
        });
      },
    );

    testWidgets('a service that starts again enables the row', (tester) async {
      await onWindows(tester, () async {
        final presence = _MutablePresence(WindowsServicePresence.stopped);
        await pumpRow(
          tester,
          presence: WindowsServicePresence.stopped,
          source: presence,
        );
        await pumpFrames(tester);
        expect(
          find.text(_labels.settings.killSwitch.unavailable),
          findsOneWidget,
        );

        presence.value = WindowsServicePresence.running;
        await tester.pump(WindowsKillSwitchRow.serviceCheckInterval);
        await pumpFrames(tester);

        expect(
          find.text(_labels.settings.killSwitch.unavailable),
          findsNothing,
        );
        expect(
          find.text(_labels.settings.killSwitch.windowsDescription),
          findsOneWidget,
        );
        expect(
          tester.widget<GlitchToggle>(find.byType(GlitchToggle)).enabled,
          isTrue,
        );
      });
    });

    testWidgets('a copy without the service draws no row', (tester) async {
      await pumpRow(tester, presence: WindowsServicePresence.absent);
      await pumpFrames(tester);

      expect(find.text(_labels.settings.killSwitch.title), findsNothing);
      expect(find.byType(GlitchToggle), findsNothing);
    });

    testWidgets('a portable copy hides the row with a service running', (
      tester,
    ) async {
      await onWindows(tester, () async {
        final source = _MutablePresence(WindowsServicePresence.running);
        VpnTrafficBlockChannel.instance.emit(_event(on: true));
        await pumpRow(
          tester,
          presence: source.value,
          source: source,
          portable: true,
        );
        await pumpFrames(tester);

        expect(find.text(_labels.settings.killSwitch.title), findsNothing);
        expect(find.byType(GlitchToggle), findsNothing);
        expect(source.reads, 0);
      });
    });
  });

  group('dialog', () {
    Future<void> open(
      WidgetTester tester, {
      Future<Result<void, RepositoryFailure>> Function()? launch,
    }) async {
      await pumpScreen(
        tester,
        const WindowsKillSwitchRow(simple: true),
        mode: ShellMode.desktopSimple,
        overrides: [
          windowsServicePresenceProvider.overrideWithValue(
            FakeWindowsServicePresence(WindowsServicePresence.running),
          ),
          killSwitchLaunchAtSignInProvider.overrideWithValue(
            launch ??
                () async {
                  launches++;
                  return const Ok(null);
                },
          ),
          _startupUnfinished,
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.title));
      await pumpFrames(tester);
    }

    Future<void> hold(WidgetTester tester) async {
      VpnTrafficBlockChannel.instance.emit(
        _event(on: true, awaitingKeep: 15, trial: 3),
      );
      await pumpFrames(tester);
    }

    testWidgets('Turn on sends the keep window and the card becomes the keep', (
      tester,
    ) async {
      await open(tester);
      expect(
        find.text(_labels.settings.killSwitch.confirm.body),
        findsOneWidget,
      );
      final first = tester.widget<GlitchStepBars>(find.byType(GlitchStepBars));
      expect(first.step, 1);
      expect(
        first.semanticLabel,
        _labels.settings.routing.wizard.step(step: 1, steps: 2),
      );

      await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
      await pumpFrames(tester);
      expect(requests, [
        '{"on":true,"localNetworks":true,"keepWithinSeconds":15}',
      ]);
      expect(launches, 1);
      expect(
        find.text(_labels.settings.killSwitch.confirm.title),
        findsOneWidget,
      );

      await hold(tester);

      expect(find.text(_labels.settings.killSwitch.keep.title), findsOneWidget);
      expect(find.textContaining('15'), findsWidgets);
      final second = tester.widget<GlitchStepBars>(find.byType(GlitchStepBars));
      expect(second.step, 2);
      expect(
        second.semanticLabel,
        _labels.settings.routing.wizard.step(step: 2, steps: 2),
      );
      final turnOff = tester.element(
        find.text(_labels.settings.killSwitch.keep.turnOff),
      );
      expect(Focus.of(turnOff).hasFocus, isTrue);
    });

    testWidgets(
      'a failed Launch at sign-in write is reported and the switch stays',
      (tester) async {
        await open(
          tester,
          launch: () async => const Err(StoreUnavailable(StoreUnwritable())),
        );
        await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
        await pumpFrames(tester);

        expect(find.text(_labels.storeFailure.notSaved), findsOneWidget);
        expect(
          find.text(_labels.settings.killSwitch.confirm.title),
          findsOneWidget,
        );
        expect(requests, [
          '{"on":true,"localNetworks":true,"keepWithinSeconds":15}',
        ]);

        VpnTrafficBlockChannel.instance.emit(_event(on: true));
        await pumpFrames(tester);
        expect(
          tester.widget<GlitchToggle>(find.byType(GlitchToggle)).value,
          isTrue,
        );
      },
    );

    testWidgets('the count steps once a second with no other motion', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
      await hold(tester);

      await tester.pump(const Duration(seconds: 1));

      expect(find.textContaining('14'), findsWidgets);
      expect(find.textContaining('15'), findsNothing);
    });

    testWidgets('Keep sends the trial', (tester) async {
      await open(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
      await hold(tester);
      requests.clear();

      await tester.tap(find.text(_labels.settings.killSwitch.keep.keep));
      await pumpFrames(tester);

      expect(requests, [
        '{"on":true,"localNetworks":true,"keep":true,"trial":3}',
      ]);
      expect(find.text(_labels.settings.killSwitch.keep.title), findsNothing);
    });

    testWidgets('Turn off sends on false', (tester) async {
      await open(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
      await hold(tester);
      requests.clear();

      await tester.tap(find.text(_labels.settings.killSwitch.keep.turnOff));
      await pumpFrames(tester);

      expect(requests, ['{"on":false,"localNetworks":true}']);
      expect(find.text(_labels.settings.killSwitch.keep.title), findsNothing);
    });

    testWidgets('Esc on the keep turns it off', (tester) async {
      await open(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
      await hold(tester);
      requests.clear();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpFrames(tester);

      expect(requests, ['{"on":false,"localNetworks":true}']);
    });

    testWidgets('Cancel on the first step sends nothing', (tester) async {
      await open(tester);
      await tester.tap(find.text(_labels.common.cancel));
      await pumpFrames(tester);

      expect(requests, isEmpty);
      expect(
        find.text(_labels.settings.killSwitch.confirm.title),
        findsNothing,
      );
    });

    testWidgets('a keep the service ends closes without a second turn-off', (
      tester,
    ) async {
      await open(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
      await hold(tester);
      requests.clear();

      VpnTrafficBlockChannel.instance.emit(_event(notKept: true));
      await pumpFrames(tester);

      expect(find.text(_labels.settings.killSwitch.keep.title), findsNothing);
      expect(requests, isEmpty);
    });

    testWidgets('a keep the service ends under a panel goes alone, and Turn on '
        'works again', (tester) async {
      await open(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
      await hold(tester);
      requests.clear();
      unawaited(
        showGlitchPanel<void>(
          tester.element(find.byType(WindowsKillSwitchRow)),
          mode: ShellMode.desktopSimple,
          builder:
              (_) => const GlitchPanelContent(
                title: 'From a link',
                body: Text('Panel body'),
              ),
        ),
      );
      await pumpFrames(tester);
      expect(find.text(_labels.settings.killSwitch.keep.title), findsOneWidget);

      VpnTrafficBlockChannel.instance.emit(_event(notKept: true));
      await pumpFrames(tester);

      expect(find.text('Panel body'), findsOneWidget);
      expect(find.byType(KillSwitchOnDialog), findsNothing);
      expect(requests, isEmpty);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpFrames(tester);
      expect(find.text('Panel body'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text(_labels.settings.killSwitch.title));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
      await pumpFrames(tester);

      expect(requests, [
        '{"on":true,"localNetworks":true,"keepWithinSeconds":15}',
      ]);
    });

    for (final (result, message) in <(TrafficBlockResult, String)>[
      (
        TrafficBlockResult.needsRestart,
        _labels.settings.killSwitch.needsRestart,
      ),
      (
        TrafficBlockResult.notAutomatic,
        _labels.settings.killSwitch.serviceNotAutomatic,
      ),
      (TrafficBlockResult.failed, _labels.storeFailure.notSaved),
      (TrafficBlockResult.badRequest, _labels.storeFailure.notSaved),
      (TrafficBlockResult.unsupported, _labels.storeFailure.notSaved),
    ]) {
      testWidgets('${result.name} toasts and closes', (tester) async {
        code = result.code;
        await open(tester);
        await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
        await pumpFrames(tester);

        expect(find.text(message), findsOneWidget);
        expect(
          find.text(_labels.settings.killSwitch.confirm.title),
          findsNothing,
        );
        expect(launches, 0);
      });
    }

    testWidgets('no service toasts nothing and the switch stays off', (
      tester,
    ) async {
      code = TrafficBlockResult.noService.code;
      await open(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.confirm.action));
      await pumpFrames(tester);

      expect(find.text(_labels.settings.killSwitch.needsRestart), findsNothing);
      expect(find.text(_labels.storeFailure.notSaved), findsNothing);
      expect(
        find.text(_labels.settings.killSwitch.confirm.title),
        findsNothing,
      );
      expect(
        tester.widget<GlitchToggle>(find.byType(GlitchToggle)).value,
        isFalse,
      );
      expect(
        find.text(_labels.settings.killSwitch.unavailable),
        findsOneWidget,
      );
    });
  });

  group('not kept', () {
    testWidgets('the toast is the one report, including one already held', (
      tester,
    ) async {
      VpnTrafficBlockChannel.instance.emit(_event(notKept: true));
      await pumpScreen(
        tester,
        const KillSwitchNotKeptListener(child: SizedBox.shrink()),
        mode: ShellMode.desktopSimple,
        overrides: [
          windowsServicePresenceProvider.overrideWithValue(
            FakeWindowsServicePresence(WindowsServicePresence.absent),
          ),
          killSwitchLaunchAtSignInProvider.overrideWithValue(
            () async => const Ok(null),
          ),
          _startupUnfinished,
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      expect(find.text(_labels.settings.killSwitch.notKept), findsOneWidget);
    });

    testWidgets('turning off does not toast', (tester) async {
      await pumpScreen(
        tester,
        const KillSwitchNotKeptListener(
          child: WindowsKillSwitchRow(simple: true),
        ),
        mode: ShellMode.desktopSimple,
        overrides: [
          windowsServicePresenceProvider.overrideWithValue(
            FakeWindowsServicePresence(WindowsServicePresence.running),
          ),
          killSwitchLaunchAtSignInProvider.overrideWithValue(
            () async => const Ok(null),
          ),
          _startupUnfinished,
        ],
        settle: false,
        tickersEnabled: true,
      );
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.settings.killSwitch.title));
      VpnTrafficBlockChannel.instance.emit(_event(notKept: true));
      await pumpFrames(tester);

      expect(find.text(_labels.settings.killSwitch.notKept), findsNothing);
    });
  });

  group('settings tab', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase.inMemory());
    tearDown(() => db.close());

    Future<void> pumpSettings(WidgetTester tester, {required bool advanced}) =>
        pumpScreen(
          tester,
          const SettingsScreen(),
          mode: advanced ? ShellMode.desktopAdvanced : ShellMode.desktopSimple,
          overrides: [
            subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
            configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
            preferencesProvider.overrideWith(
              (ref) => Stream.value(preferences(desktopAdvanced: advanced)),
            ),
            appDatabaseProvider.overrideWithValue(db),
            settingsRepositoryProvider.overrideWithValue(
              SettingsRepository(db),
            ),
            availableEnginesProvider.overrideWith(
              (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
            ),
            windowsServicePresenceProvider.overrideWithValue(
              FakeWindowsServicePresence(WindowsServicePresence.running),
            ),
            killSwitchLaunchAtSignInProvider.overrideWithValue(
              () async => const Ok(null),
            ),
            _startupUnfinished,
          ],
          settle: false,
          tickersEnabled: true,
        );

    testWidgets('simple gains Connection when the service is installed', (
      tester,
    ) async {
      await pumpSettings(tester, advanced: false);
      await pumpFrames(tester);

      expect(find.text(_labels.settings.tab.connection), findsOneWidget);
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);
      expect(
        find.text(_labels.settings.killSwitch.windowsDescription),
        findsOneWidget,
      );
    });

    testWidgets('advanced puts the switch first, with no second line', (
      tester,
    ) async {
      await pumpSettings(tester, advanced: true);
      VpnTrafficBlockChannel.instance.emit(_event(on: true));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);

      expect(
        find.text(_labels.settings.killSwitch.windowsDescription),
        findsNothing,
      );
      final kill = tester.getTopLeft(
        find.text(_labels.settings.killSwitch.title),
      );
      final hwid = tester.getTopLeft(find.text(_labels.settings.hwid.title));
      expect(kill.dy, lessThan(hwid.dy));
    });
  });
}
