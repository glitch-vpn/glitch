// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/tablet_shell.dart';
import 'package:glitch/app/window_shell.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/open_provider_tile.dart';
import 'package:glitch/features/settings/presentation/notifications_section.dart';
import 'package:glitch/features/settings/presentation/settings_blocks.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart' show announcementNotice;
import '../support/home_harness.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';

// K36: a touch device's window chooses between the phone's shell
// and the tablet's, and follows it as it turns, splits or unfolds, with the
// person's place kept. Nothing a golden draws shows the switch itself.

final _labels = AppLocale.en.translations;

Future<void> _pump(WidgetTester tester, Size size) => pumpHome(
  tester,
  // The harness puts a `WindowShell` above its `MaterialApp`, as `GlitchApp`
  // does, so a route's overlay sees the shell the window holds.
  windowDevice: ShellMode.mobile,
  size: size,
  overrides: homeOverrides(
    db: inMemoryStore(),
    vpn: FakeVpnService(),
    groups: homeGroups(),
    subscriptions: homeSubscriptions(),
  ),
);

Future<void> _resize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  await pumpFrames(tester);
}

/// A server in the list rather than in the hero's name.
Finder _listed(String name) => find.descendant(
  of: find.byType(ServerChoiceRow),
  matching: find.text(name),
);

ShellMode _held(WidgetTester tester) =>
    tester.element(find.byType(HomeShell)).shellMode;

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await initializeDateFormatting();
  });

  for (final (size, mode, layout) in [
    (const Size(1280, 800), ShellMode.tablet, 'a tablet in landscape'),
    (const Size(960, 600), ShellMode.tablet, 'the smallest landscape'),
    (const Size(840, 480), ShellMode.tablet, 'the window class\'s corner'),
    (const Size(800, 1280), ShellMode.mobile, 'a tablet in portrait'),
    (const Size(840, 390), ShellMode.mobile, 'a phone on its side'),
    (const Size(640, 800), ShellMode.mobile, 'half a split screen'),
    (const Size(390, 844), ShellMode.mobile, 'a phone'),
  ]) {
    testWidgets('$layout (${size.width.toInt()} by ${size.height.toInt()}) '
        'is drawn in the ${mode.name} shell', (tester) async {
      await _pump(tester, size);

      expect(_held(tester), mode);
      expect(
        find.byType(TabletShell),
        mode == ShellMode.tablet ? findsOneWidget : findsNothing,
      );
      expect(
        find.byType(GlitchShell),
        mode == ShellMode.mobile ? findsOneWidget : findsNothing,
      );
    });
  }

  testWidgets(
    'phone and tablet keep the open settings section through resize',
    (tester) async {
      await _pump(tester, ShellMode.mobile.frame);
      tester
          .widget<GlitchShell>(find.byType(GlitchShell))
          .onSelected(ShellDestination.settings);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);
      await _resize(tester, ShellMode.tablet.frame);
      expect(_held(tester), ShellMode.tablet);
      expect(find.byType(ConnectionBlock), findsOneWidget);
      await _resize(tester, ShellMode.mobile.frame);
      expect(find.byType(ConnectionBlock), findsOneWidget);
      await _resize(tester, ShellMode.tablet.frame);
      await tester.tap(find.text(_labels.settings.interfaceSection));
      await pumpFrames(tester);
      await _resize(tester, ShellMode.mobile.frame);
      expect(_held(tester), ShellMode.mobile);
      expect(find.byType(InterfaceBlock), findsOneWidget);
      expect(find.byType(GeneralBlock), findsNothing);
    },
  );

  testWidgets('on the desktop «Notification settings» shows the section, over '
      'another tab and from another page', (tester) async {
    await pumpHome(
      tester,
      mode: ShellMode.desktopSimple,
      overrides: homeOverrides(
        db: inMemoryStore(),
        vpn: FakeVpnService(),
        groups: homeGroups(),
        subscriptions: homeSubscriptions(),
        // The centre's menu stands only over a history.
        notices: [
          announcementNotice(
            text: 'Maintenance',
            arrivedAt: DateTime.utc(2026),
          ),
        ],
      ),
    );
    GlitchShell shell() => tester.widget(find.byType(GlitchShell));
    Future<void> follow() async {
      shell().onNotifications!();
      await pumpFrames(tester);
      await tester.tap(find.byType(GlitchOptionsMenu));
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.notificationCentre.settings));
      await pumpFrames(tester);
    }

    shell().onSelected(ShellDestination.settings);
    await pumpFrames(tester);
    await tester.tap(find.text(_labels.settings.tab.connection));
    await pumpFrames(tester);

    await follow();
    expect(find.byType(NotificationsBlock).hitTestable(), findsOne);

    shell().onSelected(ShellDestination.home);
    await pumpFrames(tester);
    await follow();
    expect(find.byType(NotificationsBlock).hitTestable(), findsOne);
  });

  // TB16: the select button fills the column of 500, where on a phone it holds
  // to its own width.
  testWidgets('in portrait the select button is the column wide', (
    tester,
  ) async {
    await _pump(tester, const Size(800, 1280));
    expect(tester.getSize(find.byType(SelectServerButton)).width, 500);

    await _resize(tester, const Size(390, 844));
    expect(
      tester.getSize(find.byType(SelectServerButton)).width,
      SelectServerButton.maxWidth,
    );
  });

  testWidgets('turning the tablet switches the shell live and keeps the open '
      'tile and the choice', (tester) async {
    await _pump(tester, const Size(1280, 800));
    await tester.tap(find.text(_labels.serverSelection.myOwnServers).first);
    await pumpFrames(tester);
    await tester.tap(find.text('Home router'));
    await pumpFrames(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    );
    final choice = container.read(homeControllerProvider).selection;
    final open = container.read(openProviderTileProvider);
    expect(_listed('Home router'), findsOneWidget);
    expect(open, isA<GroupKey>());

    await _resize(tester, const Size(800, 1280));
    expect(_held(tester), ShellMode.mobile);
    expect(find.byType(TabletShell), findsNothing);
    expect(container.read(homeControllerProvider).selection, choice);

    await _resize(tester, const Size(1280, 800));
    expect(_held(tester), ShellMode.tablet);
    expect(_listed('Home router'), findsOneWidget);
    expect(container.read(openProviderTileProvider), open);
    expect(container.read(homeControllerProvider).selection, choice);
  });

  testWidgets('a split screen narrows the tablet to the phone and the unfolded '
      'screen takes it back', (tester) async {
    await _pump(tester, const Size(1280, 800));

    await _resize(tester, const Size(639, 800));
    expect(_held(tester), ShellMode.mobile);

    await _resize(tester, const Size(1280, 800));
    expect(_held(tester), ShellMode.tablet);
  });

  // Each pass of the builder rebuilds the app's `MaterialApp` with a theme that
  // is new, though equal in what it says: only a change of shell may cost it.
  group('the builder runs again', () {
    Future<int> passesAfterResizes(
      WidgetTester tester,
      ShellMode device,
      List<Size> sizes,
    ) async {
      var passes = 0;
      tester.view.physicalSize = sizes.first;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        WindowShell(
          device: device,
          builder: (context, mode) {
            passes++;
            return const SizedBox.shrink();
          },
        ),
      );
      final first = passes;
      for (final size in sizes.skip(1)) {
        tester.view.physicalSize = size;
        await tester.pump();
      }
      return passes - first;
    }

    testWidgets('on a touch window only where the shell changes', (
      tester,
    ) async {
      expect(
        await passesAfterResizes(tester, ShellMode.mobile, const [
          Size(390, 844),
          Size(400, 850),
          Size(420, 880),
        ]),
        0,
      );
      expect(
        await passesAfterResizes(tester, ShellMode.mobile, const [
          Size(390, 844),
          Size(1280, 800),
          Size(1300, 820),
        ]),
        1,
      );
    });

    testWidgets('never on a desktop or a television window', (tester) async {
      for (final device in [
        ShellMode.desktopSimple,
        ShellMode.desktopAdvanced,
        ShellMode.television,
      ]) {
        expect(
          await passesAfterResizes(tester, device, const [
            Size(744, 730),
            Size(1280, 800),
            Size(900, 900),
          ]),
          0,
          reason: device.name,
        );
      }
    });
  });
}
