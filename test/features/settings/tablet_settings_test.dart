// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/tablet_shell.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/core/launcher_identity.dart';
import 'package:glitch/core/ui/glitch_sheet.dart';
import 'package:glitch/core/ui/thumbnails/thumbnail_tile.dart';
import 'package:glitch/features/settings/application/settings_section.dart';
import 'package:glitch/features/settings/presentation/settings_blocks.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/features/settings/presentation/tablet_settings.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/features/settings/presentation/about_tab.dart';

import '../../support/fake_system_consents.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/tab_order.dart';
import '../../support/tablet_harness.dart';

// K36: Settings is a list and its detail. A golden shows the frame, not what a
// tap on a section or a row does.

final _labels = AppLocale.en.translations;

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpSettings(
    WidgetTester tester, {
    List<Override> extraOverrides = const [],
    Widget detail = const TabletSettingsDetail(),
  }) => pumpTabletPage(
    tester,
    ThemeVariant.dark,
    ShellDestination.settings,
    TabletPage(lead: const TabletSettingsSections(), main: detail),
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

  testWidgets('the phone opens Routing and Back returns to the list', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      overrides: [
        subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(SettingsScreen)),
    );
    SettingsSection? asked() =>
        container.read(requestedSettingsSectionProvider);

    expect(asked(), isNull);
    await tester.ensureVisible(find.text(_labels.settings.routing.title));
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.routing.title));
    await pumpFrames(tester);
    expect(asked(), SettingsSection.routing);

    await tester.tap(find.bySemanticsLabel(_labels.accessibility.back));
    await pumpFrames(tester);
    expect(asked(), isNull);
  });

  testWidgets('Notifications is a section with its block and the channels', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      extraOverrides: [
        systemConsentsProvider.overrideWithValue(FakeSystemConsents()),
      ],
    );

    await tester.tap(
      find.descendant(
        of: find.byType(TabletSettingsSections),
        matching: find.text(_labels.notificationCentre.title),
      ),
    );
    await pumpFrames(tester);

    expect(find.text(_labels.notification.channelUpdates), findsNWidgets(2));
    expect(find.text(_labels.notification.channel), findsOneWidget);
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

  testWidgets('Tab finishes the sections before it enters the detail', (
    tester,
  ) async {
    await pumpSettings(tester);

    final stops = await tabRound(tester);

    expectEachOwnerFinished([
      for (final stop in stops)
        stop.elementOf<TabletPage>() == null
            ? 'band'
            : stop.elementOf<TabletSettingsSections>() == null
            ? 'detail'
            : 'sections',
    ]);
  });

  testWidgets('the detail fades at its foot while more remains', (
    tester,
  ) async {
    await pumpSettings(
      tester,
      detail: TabletSettingsDetail(
        readLauncherIdentity: () async => LauncherIdentity.glitch,
        selectLauncherIdentity: (identity) async => identity,
      ),
    );
    await pumpFrames(tester);
    final fade = find.descendant(
      of: find.byType(GlitchFadeOverMore),
      matching: find.byType(IgnorePointer),
    );
    Finder foot() =>
        find.descendant(of: fade, matching: find.byType(DecoratedBox));
    final position =
        tester
            .state<ScrollableState>(
              find
                  .ancestor(
                    of: find.byType(InterfaceBlock),
                    matching: find.byType(Scrollable),
                  )
                  .first,
            )
            .position;
    expect(position.maxScrollExtent, greaterThan(0));
    final faded = tester.widgetList(foot()).length;

    position.jumpTo(position.maxScrollExtent);
    await pumpFrames(tester);

    expect(tester.widgetList(foot()).length, lessThan(faded));
  });

  testWidgets(
    'a tile the keyboard reaches at the end stands clear of the fade',
    (tester) async {
      await pumpSettings(
        tester,
        detail: TabletSettingsDetail(
          readLauncherIdentity: () async => LauncherIdentity.glitch,
          selectLauncherIdentity: (identity) async => identity,
        ),
      );
      await pumpFrames(tester);
      final tile = find.widgetWithText(
        ThumbnailTile,
        _labels.settings.mimic.glitch,
      );

      for (var press = 0; press < 40; press++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await pumpFrames(tester, frames: 12);
        final focused = FocusManager.instance.primaryFocus!.context!;
        if (focused.findAncestorWidgetOfExactType<ThumbnailTile>() ==
            tester.widget(tile)) {
          break;
        }
      }
      await pumpFrames(tester, frames: 12);

      final position = Scrollable.of(tester.element(tile)).position;
      expect(position.pixels, position.maxScrollExtent);
    },
  );
}
