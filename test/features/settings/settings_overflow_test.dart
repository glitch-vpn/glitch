// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_tab_strip.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch/features/connection_info/presentation/connection_info_page.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/overflow_collector.dart';
import '../../support/pump_screen.dart';
import '../../support/settings_host.dart';
import '../../support/standard_routing_host.dart';

// Every pump here passes `settle: false` and `tickersEnabled: true`: the pages
// hold looping animations that `pumpAndSettle` never outlasts, and the drawer
// and tab changes under test need their tickers to land.
void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  late FakeVpnService vpn;
  late OverflowCollector collector;

  setUp(() {
    db = AppDatabase.inMemory();
    vpn = FakeVpnService();
    collector = OverflowCollector();
  });
  tearDown(() => db.close());

  Future<void> tapTab(WidgetTester tester, String label) async {
    // A strip too narrow for its labels shows icons alone, the label a tooltip.
    final labelled = find.text(label);
    await tester.tap(
      (labelled.evaluate().isNotEmpty ? labelled : find.byTooltip(label)).first,
    );
    await pumpFrames(tester);
  }

  Future<void> walkTabs(WidgetTester tester) async {
    final strip = tester.widget<GlitchTabStrip<Object?>>(
      find.byWidgetPredicate((widget) => widget is GlitchTabStrip),
    );
    for (final tab in strip.tabs) {
      await tapTab(tester, tab.label);
    }
  }

  for (final locale in AppLocale.values) {
    for (final mode in [ShellMode.desktopSimple, ShellMode.desktopAdvanced]) {
      testWidgets('every settings tab fits at ${mode.name} in ${locale.name}', (
        tester,
      ) async {
        await collector.collecting(() async {
          await pumpScreen(
            tester,
            const SettingsScreen(),
            mode: mode,
            locale: locale,
            overrides: settingsOverrides(
              db,
              advanced: mode == ShellMode.desktopAdvanced,
            ),
            settle: false,
            tickersEnabled: true,
          );
          await pumpFrames(tester);
          await walkTabs(tester);
        });

        expect(collector.overflows, isEmpty);
      });
    }

    testWidgets('standard routing fits at ${ShellMode.desktopSimple.name} in '
        '${locale.name}', (tester) async {
      await collector.collecting(() async {
        await pumpScreen(
          tester,
          const SettingsScreen(),
          mode: ShellMode.desktopSimple,
          locale: locale,
          size: Size(ShellMode.desktopSimple.frame.width, 2000),
          overrides: [
            ...settingsOverrides(db, advanced: false),
            ...standardRoutingOverrides(),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        await tester.tap(find.text(locale.buildSync().settings.routing.title));
        await pumpFrames(tester);
      });

      expect(collector.overflows, isEmpty);
    });

    for (final advanced in [false, true]) {
      testWidgets('every settings page fits at the simple window with '
          '${advanced ? 'advanced' : 'standard'} routing in ${locale.name}', (
        tester,
      ) async {
        await collector.collecting(() async {
          await pumpScreen(
            tester,
            const SettingsScreen(),
            mode: ShellMode.desktopSimple,
            locale: locale,
            size: ShellMode.desktopSimple.frame,
            overrides:
                advanced
                    ? [
                      ...advancedRoutingOverrides(
                        repository: recordingRuleRepository(),
                      ),
                      ...settingsStoreOverrides(db),
                    ]
                    : [
                      ...settingsOverrides(db, advanced: false),
                      ...standardRoutingOverrides(),
                    ],
            settle: false,
            tickersEnabled: true,
          );
          await pumpFrames(tester, frames: 12);
          await walkTabs(tester);
          await pumpFrames(tester, frames: 12);
        });

        expect(collector.overflows, isEmpty);
      });
    }

    testWidgets('the simple desktop body fits whole under an open drawer in '
        '${locale.name}', (tester) async {
      final frame = ShellMode.desktopSimple.frame;
      await collector.collecting(() async {
        await pumpScreen(
          tester,
          const SettingsScreen(),
          mode: ShellMode.desktopSimple,
          locale: locale,
          size: Size(frame.width, 2000),
          overrides: [
            ...settingsOverrides(db, advanced: false),
            ...standardRoutingOverrides(),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        await walkTabs(tester);
        await tapTab(tester, locale.buildSync().settings.routing.title);

        expect(
          OverflowCollector.cutLabels(),
          isEmpty,
          reason: 'a label is never cut',
        );
      });

      expect(collector.overflows, isEmpty);
    });

    testWidgets('advanced routing fits in ${locale.name}', (tester) async {
      await collector.collecting(() async {
        await pumpScreen(
          tester,
          advancedRoutingPage(),
          mode: ShellMode.desktopAdvanced,
          locale: locale,
          overrides: advancedRoutingOverrides(
            repository: recordingRuleRepository(),
          ),
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester, frames: 12);
      });

      expect(collector.overflows, isEmpty);
    });

    testWidgets('the language and mode panels fit in ${locale.name}', (
      tester,
    ) async {
      await collector.collecting(() async {
        await pumpScreen(
          tester,
          const SettingsScreen(),
          mode: ShellMode.desktopAdvanced,
          locale: locale,
          overrides: settingsOverrides(db, advanced: true),
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        final labels = locale.buildSync().settings;
        for (final title in [
          labels.language.title,
          labels.homeStyle.title,
          labels.connectButton.title,
        ]) {
          await tester.tap(find.text(title).first);
          await pumpFrames(tester, frames: 12);
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await pumpFrames(tester, frames: 12);
        }
      });

      expect(collector.overflows, isEmpty);
    });

    testWidgets('the Info tab strip fits in ${locale.name}', (tester) async {
      await collector.collecting(() async {
        await pumpScreen(
          tester,
          const ConnectionInfoPage(),
          mode: ShellMode.desktopAdvanced,
          locale: locale,
          overrides: [
            ...inspectorOverrides(vpn),
            connectionInfoProvider(ConnectionSelection.none).overrideWithValue(
              const ConnectionInfo(
                phase: ConnectionPhase.disconnected,
                node: null,
                stats: null,
                ipv4: AddressUnavailable(AddressPhrase.pending),
                ipv6: AddressUnavailable(AddressPhrase.pending),
              ),
            ),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester);
        await walkTabs(tester);
      });

      expect(collector.overflows, isEmpty);
    });
  }
}
