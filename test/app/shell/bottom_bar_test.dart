// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/bottom_bar.dart';
import 'package:glitch_vpn/app/shell/bottom_bar_motion.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/semantics_expectations.dart';

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();
  final colors = GlitchColors.of(ThemeVariant.dark);

  final selected = ValueNotifier(ShellDestination.home);

  Future<void> pump(
    WidgetTester tester, {
    bool reducedMotion = false,
    ShellDestination start = ShellDestination.home,
  }) async {
    selected.value = start;
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: ValueListenableBuilder(
          valueListenable: selected,
          builder:
              (context, destination, _) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(disableAnimations: reducedMotion),
                child: GlitchBottomBar(
                  destinations: ShellDestination.of(ShellMode.mobile),
                  selected: destination,
                  onSelected: (next) => selected.value = next,
                ),
              ),
        ),
      ),
      // The tests drive the bar's ticker and need the surfaces' fills to land.
      tickersEnabled: true,
    );
  }

  Color fillOf(WidgetTester tester, IconData icon) =>
      decorationAroundIcon(tester, icon).color!;

  BottomBarFrame frameOf(WidgetTester tester) {
    final indicator = tester.widget<CustomPaint>(
      find.descendant(
        of: find.byType(GlitchBottomBar),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is CustomPaint &&
              widget.painter is BottomBarIndicatorPainter,
        ),
      ),
    );
    return (indicator.painter! as BottomBarIndicatorPainter).frame;
  }

  Future<void> tap(WidgetTester tester, IconData icon) async {
    await tester.tap(find.byIcon(icon));
    await tester.pump();
    // The pass's clock starts at its first painted frame.
    await tester.pump();
  }

  Future<void> after(WidgetTester tester, int milliseconds) =>
      tester.pump(Duration(milliseconds: milliseconds));

  // The names and the selected state a screen reader gets, which no golden
  // shows.
  testWidgets('each destination is a button named by its destination', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    final labels = AppLocale.en.buildSync();

    for (final destination in ShellDestination.of(ShellMode.mobile)) {
      expectSelectableButton(
        tester,
        destination.label(labels),
        selected: destination == ShellDestination.home,
      );
    }
    handle.dispose();
  });

  testWidgets('an unselected destination climbs the surface ladder', (
    tester,
  ) async {
    await pump(tester);
    final settings = find.byIcon(icons.settings);
    expect(fillOf(tester, icons.settings).a, 0);

    await hoverOver(tester, settings);
    expect(fillOf(tester, icons.settings), colors.surface);

    final press = await tester.startGesture(tester.getCenter(settings));
    await tester.pumpAndSettle();
    expect(fillOf(tester, icons.settings), colors.surface2);

    await press.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the selected destination keeps its indicator in every state', (
    tester,
  ) async {
    await pump(tester);
    final home = find.byIcon(icons.home);
    final indicator = frameOf(tester).pills.single;

    await hoverOver(tester, home);
    expect(fillOf(tester, icons.home).a, 0);
    expect(frameOf(tester).pills.single.opacity, 1);

    final press = await tester.startGesture(tester.getCenter(home));
    await tester.pumpAndSettle();
    expect(fillOf(tester, icons.home).a, 0);
    expect(frameOf(tester).pills.single.left, indicator.left);
    expect(frameOf(tester).pills.single.right, indicator.right);

    await press.up();
    await tester.pumpAndSettle();
  });

  testWidgets('the icon takes its design box and overflows the glyph', (
    tester,
  ) async {
    await pump(tester);
    final metrics = tester.element(find.byType(GlitchBottomBar)).tokens.metrics;

    expect(
      tester.getSize(find.byType(OverflowBox).first),
      const Size(BottomBarGeometry.iconSize, BottomBarGeometry.iconSize),
    );
    expect(
      tester.getSize(find.byIcon(icons.home)).width,
      metrics.icon(BottomBarGeometry.iconSize),
    );
  });

  group('the indicator', () {
    testWidgets('rests open on the selected tab', (tester) async {
      await pump(tester);
      final frame = frameOf(tester);

      final pill = frame.pills.single;
      expect(pill.height, 40);
      expect(pill.width, frame.widths[0]);
      expect(frame.labelOpacities, [1, 0, 0]);
    });

    testWidgets('flows to the tapped tab, thins, and opens on it', (
      tester,
    ) async {
      await pump(tester);
      await tap(tester, icons.settings);
      expect(selected.value, ShellDestination.settings);

      await after(tester, 60);
      final closed = frameOf(tester).pills.single;
      expect(closed.height, 40);
      expect(closed.width, lessThan(48));

      await after(tester, 60);
      final flowing = frameOf(tester).pills.single;
      expect(flowing.height, lessThan(36));
      expect(flowing.width, greaterThan(closed.width * 2));

      await after(tester, 195);
      final landed = frameOf(tester).pills.single;
      expect(landed.width, lessThan(48));
      expect(landed.left, greaterThan(flowing.left));

      await tester.pumpAndSettle();
      final end = frameOf(tester);
      expect(end.labelOpacities, [0, 0, 1]);
      expect(end.pills.single.width, end.widths[2]);
      expect(end.pills.single.height, 40);
    });

    testWidgets('starts its drop at the first frame after a slow one', (
      tester,
    ) async {
      await pump(tester);
      await tester.tap(find.byIcon(icons.settings));
      await tester.pump();
      final atTap = frameOf(tester).pills.single;

      // The destination's first build can hold a frame for longer than the
      // whole drop; the drop still shows its path from the start.
      await after(tester, 400);
      final first = frameOf(tester).pills.single;
      expect(first.left, closeTo(atTap.left, 1));
      expect(first.right, closeTo(atTap.right, 1));

      await after(tester, 60);
      expect(frameOf(tester).pills.single.width, lessThan(first.width));
    });

    testWidgets('retargets from where it is when a new tap comes', (
      tester,
    ) async {
      await pump(tester);
      await tap(tester, icons.settings);
      await after(tester, 150);
      final before = frameOf(tester);

      await tap(tester, icons.home);
      final retargeted = frameOf(tester);
      expect(selected.value, ShellDestination.home);
      expect(
        retargeted.pills.single.left,
        closeTo(before.pills.single.left, 0.5),
      );
      expect(
        retargeted.pills.single.right,
        closeTo(before.pills.single.right, 0.5),
      );
      expect(retargeted.widths, before.widths);

      await tester.pumpAndSettle();
      final end = frameOf(tester);
      expect(end.labelOpacities, [1, 0, 0]);
      expect(end.pills.single.left, 8);
    });

    testWidgets('crossfades in place under reduced motion', (tester) async {
      await pump(tester, reducedMotion: true);
      await tap(tester, icons.settings);

      await after(tester, 75);
      final middle = frameOf(tester);
      expect(middle.pills, hasLength(3));
      expect(middle.pills[0].opacity, inExclusiveRange(0.1, 0.95));
      expect(middle.pills[2].opacity, inExclusiveRange(0.1, 0.95));
      expect(middle.pills.every((pill) => pill.height == 40), isTrue);
      expect(middle.widths[2], greaterThan(48));

      await after(tester, 100);
      final end = frameOf(tester);
      expect(end.pills.single.opacity, 1);
      expect(end.labelOpacities, [0, 0, 1]);
    });
  });
}
