// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tablet_shell.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_drawer.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/features/settings/application/announcement_switches.dart';
import 'package:glitch_vpn/features/settings/application/settings_section.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_blocks.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/features/settings/presentation/tablet_settings.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn/features/settings/presentation/about_tab.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/tablet_harness.dart';

// K36: Settings is a list and its detail. A golden shows the frame, not what a
// tap on a section or a row does.

final _labels = AppLocale.en.translations;

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpSettings(
    WidgetTester tester, {
    List<Override> extraOverrides = const [],
  }) => pumpTabletPage(
    tester,
    ThemeVariant.dark,
    ShellDestination.settings,
    const TabletPage(
      lead: TabletSettingsSections(),
      main: TabletSettingsDetail(),
    ),
    extraOverrides: extraOverrides,
  );

  testWidgets('a tap on a section shows its blocks in the detail', (
    tester,
  ) async {
    await pumpSettings(tester);
    expect(find.byType(InterfaceBlock), findsOneWidget);
    expect(find.byType(ConnectionBlock), findsNothing);

    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);

    expect(find.byType(InterfaceBlock), findsNothing);
    expect(find.byType(ConnectionBlock), findsOneWidget);

    await tester.tap(find.text(_labels.settings.aboutSection));
    await pumpFrames(tester);

    expect(find.byType(AboutTab), findsOneWidget);
  });

  testWidgets('the section chosen stays when Settings leaves and returns', (
    tester,
  ) async {
    await pumpSettings(tester);
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);

    await pumpTabletPage(
      tester,
      ThemeVariant.dark,
      ShellDestination.info,
      const SizedBox.expand(),
    );
    await pumpSettings(tester);

    expect(find.byType(ConnectionBlock), findsOneWidget);
    expect(find.byType(InterfaceBlock), findsNothing);
  });

  testWidgets(
    'the phone opening Routing asks for it, and back asks for the first',
    (tester) async {
      await pumpScreen(
        tester,
        const SettingsScreen(),
        overrides: [
          subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
          preferencesProvider.overrideWith(
            (ref) => Stream.value(preferences()),
          ),
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(SettingsScreen)),
      );
      SettingsSection asked() =>
          container.read(requestedSettingsSectionProvider);

      // The General section pushes the Routing row below the first screen.
      await tester.ensureVisible(find.text(_labels.settings.routing.title));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.settings.routing.title));
      await pumpFrames(tester);
      expect(asked(), SettingsSection.routing);

      await tester.tap(find.bySemanticsLabel(_labels.accessibility.back));
      await pumpFrames(tester);
      expect(asked(), SettingsSection.interface);
    },
  );

  testWidgets('Announcements has no overline over its block', (tester) async {
    await pumpSettings(
      tester,
      extraOverrides: [
        announcementSwitchesProvider.overrideWithValue(const [
          AnnouncementSwitch(
            providerId: 2,
            providerName: 'Glitch VPN',
            enabled: true,
          ),
        ]),
      ],
    );

    await tester.tap(
      find.descendant(
        of: find.byType(TabletSettingsSections),
        matching: find.text(_labels.settings.announcementsSection),
      ),
    );
    await pumpFrames(tester);

    expect(find.text('Glitch VPN'), findsOneWidget);
    expect(
      find.text(_labels.settings.announcementsSection.toUpperCase()),
      findsNothing,
    );
  });

  testWidgets('Routing is a section, with no screen pushed over the list', (
    tester,
  ) async {
    await pumpSettings(tester);

    await tester.tap(find.text(_labels.settings.routing.title));
    await pumpFrames(tester);

    expect(find.byType(TabletSettingsSections), findsOneWidget);
    expect(find.byType(InterfaceBlock), findsNothing);
  });

  testWidgets('a choice such as Language opens in the right drawer', (
    tester,
  ) async {
    await pumpSettings(tester);

    await tester.tap(find.text(_labels.settings.language.title));
    await pumpFrames(tester, frames: 20);

    expect(find.byType(GlitchDrawer), findsOneWidget);
  });
}
