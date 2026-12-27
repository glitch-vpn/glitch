// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';

import '../support/golden_frames.dart';
import '../support/long_list_groups.dart';
import '../support/play_home_harness.dart';
import '../support/pump_screen.dart';

// Home with Play scrolled deep into a long list: K42's Back to top over the
// list's foot, wherever the list stands.

void _frames(
  String name,
  String label, {
  Size? size,
  ShellMode mode = ShellMode.mobile,
  double textScale = 1,
}) => goldenFrames(
  file: 'long_list',
  name: name,
  label: label,
  variants: goldenVariants,
  pump: (tester, variant) async {
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpPlayHome(
      tester,
      variant: variant,
      connected: true,
      groups: longListGroups(),
      size: size,
      mode: mode,
    );
    final list = longListPosition(tester);
    await scrollLongList(tester, list, 1600);
  },
);

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  // Design golden: LM70 goldens/long_list_lm70
  _frames('lm70', 'phone', size: playPhone360);
  // Design golden: LM72 goldens/long_list_lm72
  _frames('lm72', 'small phone', size: const Size(360, 640));
  // Design golden: LM73 goldens/long_list_lm73
  _frames('lm73', 'narrow phone', size: playPhoneNarrow);
  // Design golden: LM74 goldens/long_list_lm74
  _frames('lm74', 'phone on its side', size: const Size(780, 360));
  // Design golden: LM75 goldens/long_list_lm75
  _frames(
    'lm75',
    'small phone, large text',
    size: const Size(320, 640),
    textScale: 1.5,
  );
  // Design golden: LB10 goldens/long_list_lb10
  _frames('lb10', 'tablet upright', size: playTabletPortrait);
  // Design golden: LS30 goldens/long_list_ls30
  _frames('ls30', 'desktop List', mode: ShellMode.desktopSimple);
}
