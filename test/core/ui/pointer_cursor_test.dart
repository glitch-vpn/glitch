// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/connect_button.dart';
import 'package:glitch_vpn/core/ui/glitch_surface.dart';
import 'package:glitch_vpn/core/ui/glitch_tap_target.dart';
import 'package:glitch_vpn/data/live_session.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  /// The device id `TestPointer` gives a simulated mouse.
  const mouseDevice = 1;

  /// The cursor the platform shows with the mouse over [finder]'s centre.
  Future<MouseCursor> cursorOver(WidgetTester tester, Finder finder) async {
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(finder));
    await tester.pumpAndSettle();
    return RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(
          mouseDevice,
        ) ??
        MouseCursor.defer;
  }

  Widget surface({VoidCallback? onTap, bool enabled = true}) => Center(
    child: GlitchSurface(
      calm: colors.surface2,
      onTap: onTap,
      enabled: enabled,
      decoration: (fill, state) => BoxDecoration(color: fill),
      child: const SizedBox(width: 120, height: 60, child: Text('label')),
    ),
  );

  testWidgets('an enabled surface shows the click cursor', (tester) async {
    await pumpScreen(tester, surface(onTap: () {}));

    expect(
      await cursorOver(tester, find.byType(GlitchSurface)),
      SystemMouseCursors.click,
    );
  });

  testWidgets('a disabled surface shows the arrow', (tester) async {
    await pumpScreen(tester, surface(onTap: () {}, enabled: false));

    expect(
      await cursorOver(tester, find.byType(GlitchSurface)),
      SystemMouseCursors.basic,
    );
  });

  testWidgets('a surface target inside a surface shows the click cursor', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Center(
        child: GlitchSurface(
          calm: colors.surface2,
          decoration: (fill, state) => BoxDecoration(color: fill),
          child: GlitchSurfaceTarget(
            onTap: () {},
            child: const SizedBox(width: 120, height: 60, child: Text('label')),
          ),
        ),
      ),
    );

    expect(
      await cursorOver(tester, find.byType(GlitchSurfaceTarget)),
      SystemMouseCursors.click,
    );
  });

  testWidgets('a tap target shows the click cursor', (tester) async {
    await pumpScreen(
      tester,
      Center(
        child: GlitchTapTarget(
          onTap: () {},
          child: const SizedBox(width: 120, height: 60, child: Text('label')),
        ),
      ),
    );

    expect(
      await cursorOver(tester, find.byType(GlitchTapTarget)),
      SystemMouseCursors.click,
    );
  });

  testWidgets('the connect button shows the click cursor', (tester) async {
    await pumpScreen(
      tester,
      Center(
        child: ConnectButton(
          phase: ConnectionPhase.disconnected,
          label: 'Connect',
          animate: false,
          onPressed: () {},
        ),
      ),
    );

    expect(
      await cursorOver(tester, find.byType(ConnectButton)),
      SystemMouseCursors.click,
    );
  });
}
