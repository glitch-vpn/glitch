// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/app_update_window.dart';
import 'package:glitch_vpn/app/autostart_update_line.dart';
import 'package:glitch_vpn/app/shell/shell_controller.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/system_start_readiness.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/app/self_update_flow.dart';
import 'package:glitch_vpn/features/settings/application/autostart_row_found.dart';
import 'package:glitch_vpn/features/settings/application/settings_section.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/pump_screen.dart';

final _words = AppLocale.en.buildSync();

const _ready = SystemStartReadiness(
  startRestoresTunnel: true,
  everyStartConnects: true,
);
const _restoresOnly = SystemStartReadiness(
  startRestoresTunnel: true,
  everyStartConnects: false,
);
const _notReady = SystemStartReadiness(
  startRestoresTunnel: false,
  everyStartConnects: false,
);

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpLine(
    WidgetTester tester, {
    required ShellMode mode,
    required bool vpnConnected,
    SystemStartReadiness readiness = _notReady,
    bool directNull = false,
  }) async {
    await pumpScreen(
      tester,
      Consumer(
        builder: (context, ref, _) {
          if (directNull) {
            return autostartInstallStatus(
                  context,
                  ref,
                  vpnConnected: vpnConnected,
                  readiness: null,
                ) ??
                const Text('none');
          }
          return selfUpdateStatusWidget(
                context,
                ref,
                SelfUpdateState(
                  step: SelfUpdateStep.install,
                  vpnConnected: vpnConnected,
                ),
              ) ??
              const Text('none');
        },
      ),
      mode: mode,
      settle: false,
      tickersEnabled: true,
      overrides: [
        systemStartReadinessProvider.overrideWith((ref) async => readiness),
      ],
    );
    await pumpFrames(tester);
  }

  testWidgets('a ready tunnel reuses the reconnect line', (tester) async {
    await pumpLine(
      tester,
      mode: ShellMode.mobile,
      vpnConnected: true,
      readiness: _ready,
    );

    expect(find.text(_words.appUpdate.disconnects), findsOneWidget);
    expect(find.text(_words.appUpdate.stopsDuringInstall), findsNothing);
    expect(find.byType(GlitchButton), findsNothing);
  });

  testWidgets('a tunnel that would not return names the setting', (
    tester,
  ) async {
    await pumpLine(tester, mode: ShellMode.tablet, vpnConnected: true);

    expect(find.text(_words.appUpdate.stopsDuringInstall), findsOneWidget);
    expect(find.text(_words.settings.autostart.title), findsOneWidget);
    expect(find.text(_words.appUpdate.autostartPath), findsNothing);
  });

  testWidgets('the television prints the path and does not focus it', (
    tester,
  ) async {
    await pumpLine(tester, mode: ShellMode.television, vpnConnected: true);

    expect(find.text(_words.appUpdate.stopsDuringInstall), findsOneWidget);
    expect(find.text(_words.appUpdate.autostartPath), findsOneWidget);
    expect(find.byType(GlitchButton), findsNothing);
  });

  testWidgets('a down tunnel that would connect says so', (tester) async {
    await pumpLine(
      tester,
      mode: ShellMode.mobile,
      vpnConnected: false,
      readiness: _ready,
    );

    expect(find.text(_words.appUpdate.connectsAfterInstall), findsOneWidget);
  });

  testWidgets('a down tunnel that would not connect says nothing', (
    tester,
  ) async {
    await pumpLine(
      tester,
      mode: ShellMode.mobile,
      vpnConnected: false,
      readiness: _restoresOnly,
    );

    expect(find.text('none'), findsOneWidget);
  });

  testWidgets('a readiness still loading counts as not ready', (tester) async {
    await pumpLine(
      tester,
      mode: ShellMode.mobile,
      vpnConnected: true,
      directNull: true,
    );

    expect(find.text(_words.appUpdate.stopsDuringInstall), findsOneWidget);
  });

  testWidgets('the desktop window keeps its own line', (tester) async {
    await pumpLine(
      tester,
      mode: ShellMode.desktopSimple,
      vpnConnected: true,
      readiness: _notReady,
    );
    expect(find.text(_words.appUpdate.disconnects), findsOneWidget);
    expect(find.text(_words.appUpdate.stopsDuringInstall), findsNothing);

    await pumpLine(
      tester,
      mode: ShellMode.desktopAdvanced,
      vpnConnected: false,
      readiness: _ready,
    );
    expect(find.text('none'), findsOneWidget);
  });

  testWidgets(
    'the link opens Settings on the found row and closes the window',
    (tester) async {
      await pumpScreen(
        tester,
        Consumer(
          builder: (context, ref, _) {
            ref.watch(shellControllerProvider);
            ref.watch(requestedSettingsSectionProvider);
            ref.watch(autostartRowFoundProvider);
            return TextButton(
              onPressed:
                  () => showDialog<void>(
                    context: context,
                    builder:
                        (context) => Consumer(
                          builder:
                              (context, ref, _) => Material(
                                child:
                                    selfUpdateStatusWidget(
                                      context,
                                      ref,
                                      const SelfUpdateState(
                                        step: SelfUpdateStep.install,
                                        vpnConnected: true,
                                      ),
                                    )!,
                              ),
                        ),
                  ),
              child: const Text('open'),
            );
          },
        ),
        mode: ShellMode.mobile,
        overrides: [
          systemStartReadinessProvider.overrideWith((ref) async => _notReady),
        ],
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(_words.settings.autostart.title));
      await tester.pumpAndSettle();

      expect(find.text(_words.appUpdate.stopsDuringInstall), findsNothing);
      final container = ProviderScope.containerOf(
        tester.element(find.text('open')),
      );
      expect(
        container.read(shellControllerProvider).destination,
        ShellDestination.settings,
      );
      expect(
        container.read(requestedSettingsSectionProvider),
        SettingsSection.connection,
      );
      expect(container.read(autostartRowFoundProvider).visible, isTrue);
    },
  );
}
