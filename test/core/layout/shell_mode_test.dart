// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_metrics.dart';

void main() {
  test('each shell carries the frame the design draws it at', () {
    expect(ShellMode.mobile.frame, const Size(390, 844));
    expect(ShellMode.tablet.frame, const Size(1280, 800));
    expect(ShellMode.desktopSimple.frame, const Size(744, 730));
    expect(ShellMode.desktopAdvanced.frame, const Size(1180, 730));
    expect(ShellMode.television.frame, const Size(960, 540));
  });

  test('the television draws the desktop scope at a fixed 1.25', () {
    expect(ShellMode.television.isDesktopScope, isTrue);
    expect(ShellMode.television.isTelevision, isTrue);
    expect(ShellMode.television.density, GlitchDensity.television);
    expect(ShellMode.television.scaleFor(2), 1.25);
    expect(ShellMode.desktopSimple.scaleFor(2), 2);
    expect(ShellMode.mobile.density, GlitchDensity.touch);
  });

  test('the television rings a focus flush and as thick as the others', () {
    const desktop = GlitchMetrics(density: GlitchDensity.desktop);
    const television = GlitchMetrics(
      density: GlitchDensity.television,
      scale: 1.25,
    );
    expect(desktop.focusWidth, 2);
    expect(desktop.focusOffset, 2);
    expect(television.focusWidth, 2.5);
    expect(television.focusOffset, 0);
    expect(television.focusOffsetRound, 2.5);
  });

  test('the rail and the window controls belong to the desktop shells', () {
    expect(ShellMode.mobile.isDesktopScope, isFalse);
    expect(ShellMode.desktopSimple.isDesktopScope, isTrue);
    expect(ShellMode.desktopAdvanced.isDesktopScope, isTrue);
  });

  test('the tablet is touch, and wide like the desktop', () {
    expect(ShellMode.tablet.density, GlitchDensity.touch);
    expect(ShellMode.tablet.isDesktopScope, isFalse);
    expect(ShellMode.tablet.isWide, isTrue);
    expect(ShellMode.mobile.isWide, isFalse);
    expect(ShellMode.desktopSimple.isWide, isTrue);
    expect(ShellMode.television.isWide, isTrue);
    expect(ShellMode.tablet.scaleFor(2), 2);
  });

  group('the shell a window holds', () {
    ShellMode held(ShellMode device, double width, double height) =>
        ShellMode.forWindow(device, Size(width, height));

    test('a touch window from 840 by 480 takes the tablet layout', () {
      expect(held(ShellMode.mobile, 1280, 800), ShellMode.tablet);
      expect(held(ShellMode.mobile, 960, 600), ShellMode.tablet);
      expect(held(ShellMode.mobile, 840, 480), ShellMode.tablet);
    });

    test('a phone on its side, a tablet in portrait and a split keep the '
        'phone', () {
      expect(held(ShellMode.mobile, 840, 390), ShellMode.mobile);
      expect(held(ShellMode.mobile, 800, 1280), ShellMode.mobile);
      expect(held(ShellMode.mobile, 839, 800), ShellMode.mobile);
      expect(held(ShellMode.mobile, 640, 800), ShellMode.mobile);
      expect(held(ShellMode.mobile, 390, 844), ShellMode.mobile);
    });

    test('a desktop and a television keep their own at any size', () {
      for (final device in [
        ShellMode.desktopSimple,
        ShellMode.desktopAdvanced,
        ShellMode.television,
      ]) {
        expect(held(device, 1920, 1080), device);
        expect(held(device, 400, 300), device);
      }
    });
  });

  testWidgets('a widget reads the mode the scope above it holds', (
    tester,
  ) async {
    ShellMode? read;
    final reader = Builder(
      builder: (context) {
        read = context.shellMode;
        return const SizedBox.shrink();
      },
    );

    await tester.pumpWidget(
      ShellModeScope(mode: ShellMode.desktopSimple, child: reader),
    );
    expect(read, ShellMode.desktopSimple);

    await tester.pumpWidget(
      ShellModeScope(mode: ShellMode.desktopAdvanced, child: reader),
    );
    expect(read, ShellMode.desktopAdvanced);
  });
}
