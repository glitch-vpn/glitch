// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_icons.g.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';

void main() {
  const icons = AppIcons();

  test('no glyph is reused for two different meanings', () {
    expect(
      icons.all.map((i) => i.codePoint).toSet(),
      hasLength(icons.all.length),
    );
  });

  test('every glyph comes from the project font', () {
    for (final icon in icons.all) {
      expect(icon.fontFamily, GlitchIcons.iconFontFamily);
    }
  });
}
