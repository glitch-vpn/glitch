// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_update_window.dart';
import 'package:glitch/app/autostart_update_line.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/system_start_readiness.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/active_connection.dart'
    show HeldSession;
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/app/self_update_flow.dart';
import 'package:glitch/features/notifications/application/notice_centre.dart';
import 'package:glitch/features/settings/application/autostart_row_found.dart';
import 'package:glitch/features/settings/application/settings_section.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fixtures.dart';
import '../support/pump_screen.dart';

final _words = AppLocale.en.buildSync();

const _ready = SystemStartReadiness(connectsOnSystemStart: true);
const _notReady = SystemStartReadiness(connectsOnSystemStart: false);

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpLine(
    WidgetTester tester, {
    required ShellMode mode,
    required bool vpnConnected,
    SystemStartReadiness readiness = _notReady,
    bool directNull = false,
    ConnectionMode? connectionMode,
    HeldSession? held,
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
        if (held != null)
          heldSessionKindProvider.overrideWithBuild((_, _) => held),
        if (connectionMode != null)
          preferencesProvider.overrideWith(
            (ref) => Stream.value(preferences(connectionMode: connectionMode)),
          ),
      ],
    );
    await pumpFrames(tester);
  }

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    for (final readiness in [_ready, _notReady]) {
      testWidgets('a running VPN with a proxy chosen has no line on '
          '${mode.name}, ready: ${readiness.connectsOnSystemStart}', (
        tester,
      ) async {
        await pumpLine(
          tester,
          mode: mode,
          vpnConnected: true,
          readiness: readiness,
          connectionMode: ConnectionMode.proxy,
        );

        expect(find.text('none'), findsOneWidget);
      });
    }
  }

  testWidgets('a session of unknown kind keeps the warning: it can be a VPN', (
    tester,
  ) async {
    await pumpLine(
      tester,
      mode: ShellMode.mobile,
      vpnConnected: true,
      held: HeldSession.unknown,
    );

    expect(find.text(_words.appUpdate.stopsDuringInstall), findsOneWidget);
  });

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
      readiness: _notReady,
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

  testWidgets('a reload keeps the reconnect line', (tester) async {
    final step = NotifierProvider<_ReadinessStep, int>(_ReadinessStep.new);
    final pending = Completer<SystemStartReadiness>();
    addTearDown(() {
      if (!pending.isCompleted) pending.complete(_ready);
    });
    await pumpScreen(
      tester,
      Consumer(
        builder: (context, ref, _) {
          return selfUpdateStatusWidget(
                context,
                ref,
                const SelfUpdateState(
                  step: SelfUpdateStep.install,
                  vpnConnected: true,
                ),
              ) ??
              const Text('none');
        },
      ),
      mode: ShellMode.mobile,
      settle: false,
      tickersEnabled: true,
      overrides: [
        systemStartReadinessProvider.overrideWith((ref) {
          if (ref.watch(step) == 0) return Future.value(_ready);
          return pending.future;
        }),
      ],
    );
    await pumpFrames(tester);
    expect(find.text(_words.appUpdate.disconnects), findsOneWidget);

    final container = ProviderScope.containerOf(
      tester.element(find.text(_words.appUpdate.disconnects)),
    );
    container.read(step.notifier).reload();
    await tester.pump();

    expect(find.text(_words.appUpdate.disconnects), findsOneWidget);
    expect(find.text(_words.appUpdate.stopsDuringInstall), findsNothing);
  });

  testWidgets('the link from the centre closes the centre too', (tester) async {
    await pumpScreen(
      tester,
      Consumer(
        builder: (context, ref, _) {
          ref.watch(shellControllerProvider);
          ref.watch(requestedSettingsSectionProvider);
          ref.watch(autostartRowFoundProvider);
          ref.watch(noticeCentreOpenProvider);
          return TextButton(
            onPressed: () {
              ref.read(noticeCentreOpenProvider.notifier).opened();
              unawaited(
                showGlitchDrawer<void>(
                  context,
                  builder:
                      (_) => const GlitchPanelContent(
                        title: 'centre',
                        body: SizedBox.shrink(),
                      ),
                ).whenComplete(() {
                  ref.read(noticeCentreOpenProvider.notifier).closed();
                }),
              );
            },
            child: const Text('open centre'),
          );
        },
      ),
      mode: ShellMode.mobile,
      overrides: [
        systemStartReadinessProvider.overrideWith((ref) async => _notReady),
      ],
    );
    await tester.tap(find.text('open centre'));
    await tester.pumpAndSettle();
    expect(find.text('centre'), findsOneWidget);

    final host = tester.element(find.text('open centre'));
    unawaited(
      showGlitchDialogWidget<void>(
        host,
        mode: ShellMode.mobile,
        child: Consumer(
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
    );
    await tester.pumpAndSettle();
    expect(find.text(_words.appUpdate.stopsDuringInstall), findsOneWidget);

    await tester.tap(find.text(_words.settings.autostart.title));
    await tester.pumpAndSettle();

    expect(find.text('centre'), findsNothing);
    expect(find.text(_words.appUpdate.stopsDuringInstall), findsNothing);
    final container = ProviderScope.containerOf(
      tester.element(find.text('open centre')),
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
  });

  for (final fromRouting in [false, true]) {
    testWidgets(
      'the update link reveals and focuses Start automatically from ${fromRouting ? "Routing" : "the settings list"}',
      (tester) async {
        late WidgetRef link;
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await pumpScreen(
          tester,
          Consumer(
            builder: (context, ref, _) {
              link = ref;
              return const SettingsScreen();
            },
          ),
          mode: ShellMode.mobile,
          settle: false,
          tickersEnabled: true,
          overrides: [
            subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
            configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
            preferencesProvider.overrideWith(
              (ref) => Stream.value(preferences(desktopAdvanced: false)),
            ),
            appDatabaseProvider.overrideWithValue(db),
            settingsRepositoryProvider.overrideWithValue(
              SettingsRepository(db),
            ),
            availableEnginesProvider.overrideWith(
              (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
            ),
          ],
        );
        await pumpFrames(tester);
        if (fromRouting) {
          await tester.tap(find.text(_words.settings.routing.title));
          await pumpFrames(tester);
          expect(find.text(_words.settings.title), findsNothing);
        }
        openAutostartSetting(link);
        await pumpFrames(tester);

        expect(find.text(_words.settings.title), findsNothing);
        expect(find.text(_words.settings.tab.connection), findsOneWidget);
        expect(
          find.text(_words.settings.autostart.title).hitTestable(),
          findsOneWidget,
        );
        expect(
          FocusManager.instance.primaryFocus?.debugLabel,
          'Start automatically',
        );
        expect(link.read(autostartRowFoundProvider).visible, isTrue);
        await tester.binding.handlePopRoute();
        await pumpFrames(tester);
        await tester.tap(find.text(_words.settings.tab.connection));
        await pumpFrames(tester);
        expect(link.read(autostartRowFoundProvider).visible, isFalse);
        expect(
          FocusManager.instance.primaryFocus?.debugLabel,
          isNot('Start automatically'),
        );
      },
    );
  }
}

class _ReadinessStep extends Notifier<int> {
  @override
  int build() => 0;

  void reload() => state = 1;
}
