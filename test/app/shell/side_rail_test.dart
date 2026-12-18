// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/side_rail.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/semantics_expectations.dart';

Widget _rail(
  ShellMode mode, {
  ValueChanged<ShellDestination>? onSelected,
  VoidCallback? onToggleTheme,
}) => Row(
  children: [
    GlitchSideRail(
      destinations: ShellDestination.of(mode, hotspotShown: true),
      selected: ShellDestination.home,
      onSelected: onSelected ?? (_) {},
      onToggleTheme: onToggleTheme ?? () {},
    ),
  ],
);

/// A tooltip shows only while the pointer hovers, so a golden never sees where
/// the rail's opens: this holds that it opens beside the rail, not over it.
void main() {
  setUpAll(loadAppFonts);

  testWidgets('the rail is 56 wide with 40 square items', (tester) async {
    await pumpScreen(
      tester,
      _rail(ShellMode.desktopAdvanced),
      mode: ShellMode.desktopAdvanced,
    );

    expect(tester.getSize(find.byType(GlitchSideRail)).width, 56);
    for (final destination in ShellDestination.values) {
      final item = find.ancestor(
        of: find.byIcon(
          destination.icon(
            tester.element(find.byType(GlitchSideRail)).tokens.icons,
          ),
        ),
        matching: find.byType(InkWell),
      );
      expect(tester.getSize(item), const Size.square(40));
    }
  });

  // The names and the selected state a screen reader gets, which no golden
  // shows.
  testWidgets('each item is a button named by its destination', (tester) async {
    final handle = tester.ensureSemantics();
    ShellDestination? chosen;
    var themeChanges = 0;
    await pumpScreen(
      tester,
      _rail(
        ShellMode.desktopAdvanced,
        onSelected: (destination) => chosen = destination,
        onToggleTheme: () => themeChanges++,
      ),
      mode: ShellMode.desktopAdvanced,
    );
    final labels = AppLocale.en.buildSync();

    for (final destination in ShellDestination.values) {
      expectSelectableButton(
        tester,
        destination.label(labels),
        selected: destination == ShellDestination.home,
      );
    }
    final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
    final settings = tester.getSemantics(
      find.bySemanticsLabel(ShellDestination.settings.label(labels)),
    );
    expect(settings.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    owner.performAction(settings.id, SemanticsAction.tap);
    expect(chosen, ShellDestination.settings);

    final theme = tester.getSemantics(
      find.bySemanticsLabel(labels.settings.theme.title),
    );
    expect(theme.flagsCollection.isButton, isTrue);
    expect(theme.getSemanticsData().tooltip, isEmpty);
    expect(theme.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    owner.performAction(theme.id, SemanticsAction.tap);
    expect(themeChanges, 1);
    handle.dispose();
  });

  test('both desktop rails have Info', () {
    expect(ShellDestination.of(ShellMode.desktopSimple), [
      ShellDestination.home,
      ShellDestination.info,
      ShellDestination.settings,
    ]);
    expect(ShellDestination.of(ShellMode.desktopAdvanced), [
      ShellDestination.home,
      ShellDestination.info,
      ShellDestination.settings,
    ]);
    expect(ShellDestination.of(ShellMode.mobile), [
      ShellDestination.home,
      ShellDestination.info,
      ShellDestination.settings,
    ]);
  });

  test('the hotspot stands before settings on the desktop rail alone', () {
    expect(ShellDestination.of(ShellMode.desktopSimple, hotspotShown: true), [
      ShellDestination.home,
      ShellDestination.info,
      ShellDestination.hotspot,
      ShellDestination.settings,
    ]);
    expect(ShellDestination.of(ShellMode.desktopAdvanced, hotspotShown: true), [
      ShellDestination.home,
      ShellDestination.info,
      ShellDestination.hotspot,
      ShellDestination.settings,
    ]);
    expect(
      ShellDestination.of(ShellMode.mobile, hotspotShown: true),
      isNot(contains(ShellDestination.hotspot)),
    );
    expect(
      ShellDestination.of(ShellMode.television, hotspotShown: true),
      isNot(contains(ShellDestination.hotspot)),
    );
  });

  for (final destination in ShellDestination.values) {
    final name = destination.label(AppLocale.en.translations);

    testWidgets('$name names itself in a tooltip beside its item', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        _rail(ShellMode.desktopAdvanced),
        mode: ShellMode.desktopAdvanced,
      );

      await hoverOver(tester, find.byTooltip(name));
      await tester.pump(const Duration(seconds: 1));

      expect(
        tester.getRect(find.text(name)).left,
        greaterThanOrEqualTo(tester.getRect(find.byType(GlitchSideRail)).right),
      );
    });
  }
}
