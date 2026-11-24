// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'tv_harness.dart';

/// What the D-pad stands on after each frame of a held arrow.
typedef HeldArrowSpots = List<String?>;

/// Holds [key] down for [repeats] key repeats the way Android sends them, with
/// [perFrame] of them between one frame and the next (every one before the
/// first frame when it is null), then lets the focus and the scroll settle.
/// [spot] reads where the D-pad stands after each frame; the result is every
/// reading, so a test can say where the D-pad never stood.
Future<HeldArrowSpots> holdArrow(
  WidgetTester tester,
  LogicalKeyboardKey key,
  int repeats, {
  required String? Function() spot,
  int? perFrame,
  Duration frame = const Duration(milliseconds: 16),
}) async {
  final seen = <String?>[];
  await tester.sendKeyDownEvent(key);
  for (var sent = 1; sent <= repeats; sent++) {
    await tester.sendKeyRepeatEvent(key);
    if (perFrame != null && sent % perFrame == 0) {
      await tester.pump(frame);
      seen.add(spot());
    }
  }
  await tester.sendKeyUpEvent(key);
  for (var frames = 0; frames < 12; frames++) {
    await tester.pump(frame);
    seen.add(spot());
  }
  await settleTv(tester);
  seen.add(spot());
  return seen;
}

/// The element holding the D-pad stands whole in the scroll view it is in, its
/// foot above the fade the list ends in.
void expectFocusInView(WidgetTester tester) {
  final focus = FocusManager.instance.primaryFocus!;
  final scrollable = Scrollable.of(focus.context!).context.findRenderObject()!;
  final view =
      (scrollable as RenderBox).localToGlobal(Offset.zero) & scrollable.size;
  expect(focus.rect.top, greaterThanOrEqualTo(view.top - 0.5));
  expectFocusAboveFade(tester);
}
