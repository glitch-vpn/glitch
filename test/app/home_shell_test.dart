// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_update_listener.dart';
import 'package:glitch/app/app_update_window.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/app/shell/glitch_wordmark.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/cause_notice.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/failure_reporter.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/data/updates/app_update.dart';
import 'package:glitch/data/updates/release_manifest.dart';
import 'package:glitch/data/updates/self_update_platform.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch/data/vpn/service_resume.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/data/vpn/session_geo.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_system_kill_switch.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';
import '../support/window_manager_channel.dart';

final _labels = AppLocale.en.translations;

Future<FakeVpnService> _pumpShell(
  WidgetTester tester, {
  FakeVpnService? vpn,
  ShellMode mode = ShellMode.mobile,
  FakeSystemKillSwitch? killSwitch,
}) async {
  final service = vpn ?? FakeVpnService();

  await pumpHome(
    tester,
    mode: mode,
    overrides:
        homeOverrides(
          db: inMemoryStore(),
          vpn: service,
          groups: [
            ProviderWithServers(
              provider: manualProvider,
              servers: [savedServer(1, 'A')],
            ),
          ],
        ) +
        [
          if (killSwitch != null)
            systemKillSwitchProvider.overrideWithValue(killSwitch),
        ],
  );
  return service;
}

/// Home says [words] under the state, and nothing beside it does.
void _expectCause(String words) {
  expect(find.widgetWithText(CauseNotice, words), findsOneWidget);
  expect(find.text(words), findsOneWidget);
  expect(find.byType(GlitchToast), findsNothing);
}

final _redactor = RecordRedactor(
  serverHosts: {},
  subscriptionHosts: {},
  proxyNames: {},
  poolProxyNames: {},
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets(
    'the header drags, minimises and closes the window',
    (tester) async {
      final asked = <String>[];
      mockWindowManager((call) async {
        if (call.method == 'isFullScreen') return false;
        asked.add(call.method);
        return null;
      });
      await _pumpShell(tester, mode: ShellMode.desktopSimple);
      asked.clear();

      await tester.drag(find.byType(GlitchWordmark), const Offset(60, 20));
      await tester.tap(find.bySemanticsLabel(_labels.accessibility.minimize));
      await tester.tap(find.bySemanticsLabel(_labels.accessibility.close));
      await pumpFrames(tester);

      expect(asked, ['startDragging', 'minimize', 'close']);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  group('the mascot through a transition', () {
    /// The core answers `connect()` from `disconnecting` by tearing the tunnel
    /// down and bringing a new one up, so a tap that reaches `connect()` leaves
    /// the user connected after pressing stop.
    testWidgets('takes no tap while the tunnel is coming down', (tester) async {
      final vpn = await _pumpShell(tester);

      vpn.emit(VpnStatus.disconnecting);
      await pumpFrames(tester);

      await tester.tap(find.byType(ConnectButton));
      await pumpFrames(tester);

      expect(vpn.connected, isNull);
    });

    /// A tap while the tunnel is coming up ends the attempt (B-0610), and
    /// connects nothing.
    testWidgets('stops the attempt while the tunnel is coming up', (
      tester,
    ) async {
      final vpn = await _pumpShell(tester);

      vpn.emit(VpnStatus.connecting);
      await pumpFrames(tester);

      await tester.tap(find.byType(ConnectButton));
      await pumpFrames(tester);

      expect(vpn.connected, isNull);
      expect(vpn.disconnects, 1);
    });

    testWidgets('stops the tunnel it offers to stop', (tester) async {
      final vpn = await _pumpShell(tester);

      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      await tester.tap(find.byType(ConnectButton));
      await pumpFrames(tester);

      expect(vpn.disconnects, 1);
      expect(vpn.connected, isNull);
    });
  });

  testWidgets('a core that will not load says so', (tester) async {
    await _pumpShell(tester, vpn: FakeVpnService()..unavailable = true);

    _expectCause(_labels.connectFailure.other);
  });

  testWidgets('a core that loads says nothing', (tester) async {
    await _pumpShell(tester);

    expect(find.byType(GlitchToast), findsNothing);
  });

  /// A connect whose geo files will not build still connects, so the failure
  /// never reaches the connect reporter; it rides its own signal, which the
  /// shell toasts from wherever the connect was pressed.
  for (final (warning, text) in [
    (GeoWarning.notEnoughStorage, _labels.connectFailure.notEnoughStorage),
    (GeoWarning.filesDamaged, _labels.geo.filesDamaged),
    (GeoWarning.preparationFailed, _labels.geo.prepFailed),
  ]) {
    testWidgets('${warning.name} surfaces as a warning', (tester) async {
      await _pumpShell(tester);
      expect(find.byType(GlitchToast), findsNothing);

      final signal = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
        listen: false,
      ).read(sessionGeoWarningProvider.notifier);
      signal.raise(warning);
      await pumpFrames(tester);

      expect(find.text(text), findsOneWidget);
      expect(
        tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
        GlitchToastType.warning,
      );

      signal.withdraw();
      await pumpFrames(tester);

      expect(find.byType(GlitchToast), findsNothing);
    });
  }

  group('a start the core refuses after the connect returned Ok', () {
    testWidgets('is shown by its kind', (tester) async {
      final vpn = await _pumpShell(tester);

      vpn.emitEngineRefused(
        EngineRefused(
          kind: EngineRefusalKind.invalidConfig,
          detail: _redactor.text('invalid config'),
        ),
      );
      await pumpFrames(tester);

      _expectCause(_labels.connectFailure.serverNotSupported);
    });

    testWidgets('says a session lost its tunnel', (tester) async {
      final vpn = await _pumpShell(tester);
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      vpn.loseTunnel();
      await pumpFrames(tester);

      _expectCause(_labels.connectFailure.tunnelLost);
    });

    testWidgets('is said until a session is connected', (tester) async {
      final vpn = await _pumpShell(tester);
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);
      vpn.loseTunnel();
      await pumpFrames(tester);
      _expectCause(_labels.connectFailure.tunnelLost);

      vpn.emit(VpnStatus.connecting);
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);
      expect(find.byType(CauseNotice), findsNothing);
    });

    testWidgets('is toasted to a person who is not on Home', (tester) async {
      final vpn = await _pumpShell(tester);
      ProviderScope.containerOf(tester.element(find.byType(HomeShell)))
          .read(shellControllerProvider.notifier)
          .select(ShellDestination.settings);
      await pumpFrames(tester);

      vpn.emitEngineRefused(const SystemProxyRefused());
      await pumpFrames(tester);

      expect(
        tester.widget<GlitchToast>(find.byType(GlitchToast)).message,
        _labels.connectFailure.systemProxyRefused,
      );
    });

    for (final failure in const [
      SwitchFailed('A'),
      SwitchUnconfirmed(),
      SelectionNotSaved(),
    ]) {
      testWidgets('${failure.runtimeType} still stands over a session', (
        tester,
      ) async {
        final vpn = await _pumpShell(tester);
        connectFailureReporter(tester.element(find.byType(HomeScreen)))(
          Err(failure),
        );
        await pumpFrames(tester);

        vpn.emit(VpnStatus.connected);
        await pumpFrames(tester);

        expect(find.byType(GlitchToast), findsOneWidget);
      });
    }

    const refusedForRule = RuleUnbuildable(1);

    testWidgets('a Connect refused for a rule is untold once a session '
        'is connected', (tester) async {
      final vpn = await _pumpShell(tester);
      connectFailureReporter(tester.element(find.byType(HomeScreen)))(
        const Err(refusedForRule),
      );
      await pumpFrames(tester);
      expect(find.byType(GlitchToast), findsOneWidget);

      vpn.emit(VpnStatus.connecting);
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      expect(find.byType(GlitchToast), findsNothing);
    });

    testWidgets('a change refused for a rule is still told over the '
        'session it left', (tester) async {
      final vpn = await _pumpShell(tester);
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);
      final starts = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      ).read(sessionStartProvider.notifier);
      final refused = starts.begin(replaces: true);
      await pumpFrames(tester);

      connectFailureReporter(tester.element(find.byType(HomeScreen)))(
        const Err(refusedForRule),
      );
      starts.end(refused);
      await pumpFrames(tester);

      expect(find.byType(GlitchToast), findsOneWidget);
    });

    testWidgets('names Windows where it refused the system proxy', (
      tester,
    ) async {
      final vpn = await _pumpShell(tester);

      vpn.emitEngineRefused(const SystemProxyRefused());
      await pumpFrames(tester);

      _expectCause(_labels.connectFailure.systemProxyRefused);
    });

    testWidgets('logs the kind and never the detail', (tester) async {
      final vpn = await _pumpShell(tester);
      final printed = <String?>[];
      final original = debugPrint;
      debugPrint = (message, {wrapWidth}) => printed.add(message);
      try {
        vpn.emitEngineRefused(
          EngineRefused(
            kind: EngineRefusalKind.coreConflict,
            detail: _redactor.text('conflict with the-detail-marker'),
          ),
        );
        await pumpFrames(tester);
      } finally {
        debugPrint = original;
      }

      expect(printed.join(), contains('coreConflict'));
      expect(printed.join(), isNot(contains('the-detail-marker')));
    });
  });

  testWidgets('a service that did not come back is told by its name', (
    tester,
  ) async {
    await _pumpShell(tester);

    ProviderScope.containerOf(tester.element(find.byType(HomeScreen)))
        .read(serviceResumeFailureProvider.notifier)
        .tell(const ServiceNotRunning());
    await pumpFrames(tester);

    _expectCause(_labels.connectFailure.serviceNotRunning);
  });

  testWidgets('a proxy the kill switch blocks is told once', (tester) async {
    await _pumpShell(tester, killSwitch: FakeSystemKillSwitch(true));
    final home = tester.element(find.byType(HomeScreen));
    final report = connectFailureReporter(home);

    ProviderScope.containerOf(home)
        .read(standingConnectFailureProvider.notifier)
        .tell(const AlwaysOnRequiresTunnel());
    report(const Err(AlwaysOnRequiresTunnel()));
    await pumpFrames(tester);

    _expectCause(_labels.proxy.warning.killSwitch);
  });

  testWidgets('a declined administrator prompt is told once', (tester) async {
    final vpn = await _pumpShell(tester);
    final report = connectFailureReporter(
      tester.element(find.byType(HomeScreen)),
    );

    vpn.emitEngineRefused(
      EngineRefused(
        kind: EngineRefusalKind.administratorRightsNeeded,
        detail: _redactor.text('Admin rights are required'),
      ),
    );
    await pumpFrames(tester);
    report(const Err(AdministratorRightsNeeded()));
    await pumpFrames(tester);

    _expectCause(_labels.hotspot.reason.needsAdmin);
  });

  testWidgets('an engine that does not start is told once', (tester) async {
    final vpn = await _pumpShell(tester);
    final report = connectFailureReporter(
      tester.element(find.byType(HomeScreen)),
    );

    vpn.emitEngineRefused(
      EngineRefused(
        kind: EngineRefusalKind.startFailed,
        detail: _redactor.text('EngineStart=-3'),
      ),
    );
    await pumpFrames(tester);
    report(const Err(EngineStartFailed()));
    await pumpFrames(tester);

    _expectCause(_labels.connectFailure.other);
  });

  testWidgets('a code the app does not map is told once, by the status', (
    tester,
  ) async {
    final vpn = await _pumpShell(tester);
    final report = connectFailureReporter(
      tester.element(find.byType(HomeScreen)),
    );

    vpn.emitEngineRefused(
      EngineRefused(
        kind: EngineRefusalKind.tunnelNotPrepared,
        detail: _redactor.text('prepareTunnel failed'),
      ),
    );
    await pumpFrames(tester);
    report(const Err(CoreRefusedStart()));
    await pumpFrames(tester);

    _expectCause(_labels.connectFailure.other);
  });

  testWidgets('a busy connect sets no status and is still told', (
    tester,
  ) async {
    await _pumpShell(tester);
    final report = connectFailureReporter(
      tester.element(find.byType(HomeScreen)),
    );

    report(const Err(TunnelSetupFailed()));
    await pumpFrames(tester);

    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).message,
      _labels.connectFailure.other,
    );
  });

  for (final entry in goldenShells.entries) {
    testWidgets('the window controls follow the shell on ${entry.key}', (
      tester,
    ) async {
      await _pumpShell(tester, mode: entry.value);

      expect(
        find.descendant(
          of: find.byType(GlitchTopBar),
          matching: find.byType(GlitchSurface),
        ),
        entry.value.isDesktopScope ? findsNWidgets(2) : findsNothing,
      );
    });
  }

  testWidgets(
    'Update in the phone notification centre opens the self-update window',
    (tester) async {
      await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
      await pumpHome(
        tester,
        mode: ShellMode.mobile,
        overrides: [
          ...homeOverrides(
            db: inMemoryStore(),
            vpn: FakeVpnService(),
            groups: [
              ProviderWithServers(
                provider: manualProvider,
                servers: [savedServer(1, 'A')],
              ),
            ],
            notices: [
              NoticeItem(
                id: 1,
                kind: NoticeKind.newVersion,
                arrivedAt: DateTime(2026, 12, 4, 12),
                version: '1.4.0',
                releaseNotes:
                    const ReleaseManifest(
                      version: '1.4.0',
                      security: false,
                      play: false,
                      notes: {'en': 'Faster reconnect on Wi-Fi.'},
                    ).storedNotes,
              ),
            ],
          ),
          installedFromPlayProvider.overrideWith((_) async => false),
          selfUpdateSupportedProvider.overrideWithValue(true),
          selfUpdatePlatformProvider.overrideWithValue(
            _FakeSelfUpdatePlatform(),
          ),
        ],
      );

      final icons = tester.element(find.byType(HomeShell)).tokens.icons;
      await tester.tap(find.byIcon(icons.notifications));
      await pumpFrames(tester);

      await tester.tap(find.text('Update'));
      await pumpFrames(tester);

      expect(find.byType(SelfUpdateDialog), findsOneWidget);
      expect(find.text('Glitch 1.4.0'), findsOneWidget);
      expect(find.text('Faster reconnect on Wi-Fi.'), findsOneWidget);
    },
  );

  testWidgets(
    'opening the update window from the centre marks the version shown and '
    'does not reopen when the drawer closes',
    (tester) async {
      await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
      final db = inMemoryStore();
      await tester.runAsync(
        () => NoticeRepository(db).recordNewVersion(
          '1.4.0',
          storedNotes:
              const ReleaseManifest(
                version: '1.4.0',
                security: false,
                play: false,
                notes: {'en': 'Faster reconnect on Wi-Fi.'},
              ).storedNotes,
          at: DateTime(2026, 12, 4, 12),
        ),
      );
      await pumpHome(
        tester,
        mode: ShellMode.mobile,
        root: const AppUpdateListener(child: HomeShell(animate: false)),
        overrides: [
          ...homeOverrides(
            db: db,
            vpn: FakeVpnService(),
            groups: [
              ProviderWithServers(
                provider: manualProvider,
                servers: [savedServer(1, 'A')],
              ),
            ],
            notices: [
              NoticeItem(
                id: 1,
                kind: NoticeKind.newVersion,
                arrivedAt: DateTime(2026, 12, 4, 12),
                version: '1.4.0',
                releaseNotes:
                    const ReleaseManifest(
                      version: '1.4.0',
                      security: false,
                      play: false,
                      notes: {'en': 'Faster reconnect on Wi-Fi.'},
                    ).storedNotes,
              ),
            ],
          ),
          installedFromPlayProvider.overrideWith((_) async => false),
          selfUpdateSupportedProvider.overrideWithValue(true),
          selfUpdatePlatformProvider.overrideWithValue(
            _FakeSelfUpdatePlatform(),
          ),
        ],
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      );
      final icons = tester.element(find.byType(HomeShell)).tokens.icons;
      await tester.tap(find.byIcon(icons.notifications));
      await pumpFrames(tester);

      // Queue an offer while the centre is open; opening the window from the
      // card marks it shown so closing the drawer does not reopen it.
      await tester.runAsync(
        () => container.read(appUpdateProvider.notifier).offerWaiting(),
      );
      expect(container.read(appUpdateProvider).offer?.version, '1.4.0');

      await tester.tap(find.text('Update'));
      await pumpFrames(tester);
      expect(find.byType(SelfUpdateDialog), findsOneWidget);

      await tester.tap(find.text('Later'));
      await pumpFrames(tester);
      expect(find.byType(SelfUpdateDialog), findsNothing);

      // Closing the centre must not reopen the window.
      await tester.tap(find.byIcon(icons.close).first);
      await pumpFrames(tester);
      expect(find.byType(SelfUpdateDialog), findsNothing);
      final prefs = await tester.runAsync(
        () => container.read(settingsRepositoryProvider).read(),
      );
      expect(prefs!.appUpdateShownVersion, '1.4.0');
    },
  );

  for (final mode in [ShellMode.tablet, ShellMode.desktopSimple]) {
    testWidgets(
      'Update in the ${mode.name} notification centre opens the release window',
      (tester) async {
        await GlobalMaterialLocalizations.delegate.load(const Locale('en'));
        final launches = <String>[];
        const launcher = MethodChannel('plugins.flutter.io/url_launcher');
        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        messenger.setMockMethodCallHandler(launcher, (call) async {
          launches.add((call.arguments as Map)['url'] as String);
          return true;
        });
        addTearDown(() => messenger.setMockMethodCallHandler(launcher, null));

        await pumpHome(
          tester,
          mode: mode,
          overrides: [
            ...homeOverrides(
              db: inMemoryStore(),
              vpn: FakeVpnService(),
              groups: [
                ProviderWithServers(
                  provider: manualProvider,
                  servers: [savedServer(1, 'A')],
                ),
              ],
              notices: [
                NoticeItem(
                  id: 1,
                  kind: NoticeKind.newVersion,
                  arrivedAt: DateTime(2026, 12, 4, 12),
                  version: '1.4.0',
                  releaseNotes:
                      const ReleaseManifest(
                        version: '1.4.0',
                        security: false,
                        play: false,
                        notes: {'en': 'Faster reconnect on Wi-Fi.'},
                      ).storedNotes,
                ),
              ],
            ),
            installedFromPlayProvider.overrideWith((_) async => false),
            selfUpdateSupportedProvider.overrideWithValue(false),
          ],
        );

        final icons = tester.element(find.byType(HomeShell)).tokens.icons;
        await tester.tap(find.byIcon(icons.notifications));
        await pumpFrames(tester);

        await tester.tap(find.text('Update'));
        await pumpFrames(tester);

        expect(find.text('Glitch 1.4.0'), findsOneWidget);
        expect(find.text('Opens the release on GitHub.'), findsOneWidget);

        await tester.tap(find.text('Update').last);
        await pumpFrames(tester);
        expect(launches, [releasePageUrl('1.4.0')]);
      },
    );
  }
}

class _FakeSelfUpdatePlatform implements SelfUpdatePlatform {
  @override
  Future<List<String>> supportedAbis() async => const ['arm64-v8a'];

  @override
  Future<bool> canRequestPackageInstalls() async => true;

  @override
  Future<bool> openInstallSettings() async => true;

  @override
  Future<ApkInstallOutcome> installApk(String filePath) async =>
      ApkInstallOutcome.installed;
}
