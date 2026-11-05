// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/bottom_bar_motion.dart';

void main() {
  // The F17 card's own four tabs and label widths, so the anatomy row's
  // numbers (Home to Settings) apply as they stand.
  const geometry = BottomBarGeometry(
    labelWidths: [50.03125, 53.171875, 66.125, 54.6875],
  );
  const home = 0, servers = 1, settings = 2;

  BottomBarPass pass(int from, int to, {BottomBarFrame? start}) =>
      BottomBarPass(
        geometry: geometry,
        from: start ?? BottomBarFrame.rest(geometry, from),
        source: from,
        target: to,
      );

  void expectPill(
    BottomBarPill pill,
    double left,
    double right,
    double height,
  ) {
    expect(pill.left, closeTo(left, 1));
    expect(pill.right, closeTo(right, 1));
    expect(pill.height, closeTo(height, 1));
  }

  group('Home to Settings', () {
    final tap = pass(home, settings);
    BottomBarPill at(double milliseconds) =>
        tap.at(milliseconds / 1000).pills.single;

    test('rests as pill A', () {
      expectPill(at(0), 8, 114, 40);
    });

    test('closes into a circle on icon A', () {
      expectPill(at(60), 11.7, 57.1, 40);
    });

    test('flows as a drop at its longest', () {
      expectPill(at(120), 12, 191, 32);
    });

    test('is a circle on icon B', () {
      expectPill(at(315), 182, 223.1, 39.9);
    });

    test('opens into pill B with the spring overshoot', () {
      expectPill(at(545), 127.8, 257.4, 40);
    });

    test('ends on tab B, open', () {
      final frame = tap.at(tap.duration);
      final rest = BottomBarFrame.rest(geometry, settings);
      expect(frame.pills.single.left, rest.pills.single.left);
      expect(frame.pills.single.right, rest.pills.single.right);
      expect(frame.widths, rest.widths);
      expect(frame.labelOpacities, rest.labelOpacities);
    });

    test('keeps the layout still while the drop flows', () {
      expect(tap.at(0.29).widths, BottomBarFrame.rest(geometry, home).widths);
    });

    test('fades label A out first and label B in last', () {
      expect(tap.at(0.10).labelOpacities[home], 0);
      expect(tap.at(0.05).labelOpacities[home], inInclusiveRange(0.01, 0.99));
      expect(tap.at(0.32).labelOpacities[settings], 0);
      expect(tap.at(0.47).labelOpacities[settings], 1);
    });

    test('holds the pill height below the circle only while stretched', () {
      expect(at(0).height, 40);
      expect(at(120).height, lessThan(40));
      expect(at(800).height, 40);
    });
  });

  group('a middle tab', () {
    test('lets the drop pass over its icon', () {
      final tap = pass(home, 3);
      final middle = BottomBarFrame.rest(geometry, home);
      final iconLeft = geometry.lefts(middle.widths)[servers] + 12;
      final covering = [
        for (var ms = 0; ms <= 400; ms += 10) tap.at(ms / 1000).pills.single,
      ].where((pill) => pill.left <= iconLeft && pill.right >= iconLeft + 24);
      expect(covering, isNotEmpty);
    });
  });

  group('a tap in the middle of a pass', () {
    test('retargets from the current edges, with no jump', () {
      final first = pass(home, settings);
      const interruptedAt = 0.150;
      final reached = first.at(interruptedAt);
      final second = pass(settings, home, start: reached);

      final before = reached.pills.single;
      final after = second.at(0).pills.single;
      expect(after.left, closeTo(before.left, 0.01));
      expect(after.right, closeTo(before.right, 0.01));
      expect(after.height, closeTo(before.height, 0.01));
      expect(second.at(0).widths, reached.widths);
      expect(second.at(0).labelOpacities, reached.labelOpacities);
    });

    test('settles on the new target', () {
      final first = pass(home, settings);
      final reached = first.at(0.200);
      final second = pass(settings, servers, start: reached);
      final end = second.at(second.duration);
      final rest = BottomBarFrame.rest(geometry, servers);
      expect(end.pills.single.left, closeTo(rest.pills.single.left, 0.001));
      expect(end.pills.single.right, closeTo(rest.pills.single.right, 0.001));
    });

    test('continues from the layout it interrupted', () {
      final first = pass(home, settings);
      final reached = first.at(0.450);
      final second = pass(settings, home, start: reached);
      for (var ms = 0; ms <= 800; ms += 25) {
        final frame = second.at(ms / 1000);
        final pill = frame.pills.single;
        expect(pill.right, greaterThan(pill.left));
        expect(pill.height, inInclusiveRange(32, 40.001));
      }
    });
  });

  group('reduced motion', () {
    final tap = BottomBarPass(
      geometry: geometry,
      from: BottomBarFrame.rest(geometry, home),
      source: home,
      target: settings,
      reducedMotion: true,
    );

    test('takes 150ms', () {
      expect(tap.duration, 0.15);
    });

    test('jumps the widths at the tap and flows nothing', () {
      final frame = tap.at(0.001);
      expect(frame.widths, BottomBarFrame.rest(geometry, settings).widths);
      for (final pill in frame.pills) {
        expect(pill.height, 40);
      }
    });

    test('crossfades the old pill into the new in place', () {
      final middle = tap.at(0.075);
      expect(middle.pills[home].opacity, inExclusiveRange(0.2, 0.9));
      expect(middle.pills[settings].opacity, inExclusiveRange(0.2, 0.9));
      expect(
        middle.pills[home].opacity + middle.pills[settings].opacity,
        closeTo(1, 1e-9),
      );
      expect(middle.labelOpacities[home], inExclusiveRange(0, 1));
      expect(middle.labelOpacities[settings], inExclusiveRange(0, 1));
    });

    test('ends as the rest frame', () {
      final end = tap.at(0.15);
      expect(
        end.labelOpacities,
        BottomBarFrame.rest(geometry, settings).labelOpacities,
      );
      expect(end.pills.single.opacity, 1);
    });
  });
}
