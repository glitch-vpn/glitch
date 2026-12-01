// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/layout/tv_layout.dart';
import 'package:glitch_vpn/core/theme/glitch_motion.dart';
import 'package:glitch_vpn/core/ui/tv_focus.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_providers_harness.dart';

// A transform is not in a golden's reach as a number, and a scale that drifted
// would only move pixels.

const _right = LogicalKeyboardKey.arrowRight;

void main() {
  setUpAll(loadAppFonts);

  final tileWidth = TvLayout.tileWidth * ShellMode.televisionScale;
  final addTileWidth = TvLayout.tileHeight * ShellMode.televisionScale;
  final ringed = find.byWidgetPredicate(
    (widget) => widget is TvFocusFrame && widget.ringed,
  );
  final unringed = find.byWidgetPredicate(
    (widget) => widget is TvFocusFrame && !widget.ringed,
  );
  final addTile = TvSpot(TvZone.addTile).toString();

  testWidgets('the focused tile grows and its neighbour stays', (tester) async {
    await pumpHomeOver(tester);
    await pressKeys(tester, [_right]);
    await settleTv(tester);

    expect(
      tester.getRect(ringed).width,
      closeTo(tileWidth * TvLayout.tileFocusScale, 0.1),
    );
    expect(tester.getRect(unringed.first).width, closeTo(tileWidth, 0.1));
  });

  testWidgets('the Add tile grows on focus', (tester) async {
    await pumpHomeOver(tester);
    await focusTile(tester, addTile);

    expect(
      tester.getRect(ringed).width,
      closeTo(addTileWidth * TvLayout.tileFocusScale, 0.1),
    );
  });

  testWidgets('the grow runs the state duration', (tester) async {
    await pumpHomeOver(tester);
    await tester.sendKeyEvent(_right);
    await tester.pump();
    await tester.pump(GlitchMotion.stateDuration ~/ 2);

    final width = tester.getRect(ringed).width;
    expect(width, greaterThan(tileWidth + 0.1));
    expect(width, lessThan(tileWidth * TvLayout.tileFocusScale - 0.1));
  });

  testWidgets('Reduce motion keeps the focused tile its own size', (
    tester,
  ) async {
    await pumpHomeOver(tester, reduceMotion: true);
    await pressKeys(tester, [_right]);
    await settleTv(tester);

    expect(tester.getRect(ringed).width, closeTo(tileWidth, 0.1));
  });
}
