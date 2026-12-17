// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/ui/app_icons.dart';

void main() {
  const icons = AppIcons();

  test('only the approved disguise, masked-address, hide-app-names, send, '
      'address and notice roles share a glyph', () {
    expect(
      icons.all
          .where((icon) => icon != icons.disguise)
          .where((icon) => icon != icons.sendToDevice)
          .map((icon) => icon.codePoint)
          .toSet(),
      // The notice kinds, provider filter, Clear all and Notification settings
      // draw glyphs other roles also draw (K46).
      hasLength(icons.all.length - 12),
    );
  });

  test(
    'the notice roles draw the glyphs of the roles they share with (K46)',
    () {
      expect(icons.noticeEnding, icons.sessionTime);
      expect(icons.noticeEnded, icons.linkClosed);
      expect(icons.noticeRefused, icons.blocked);
      expect(icons.noticeProviderFilter, icons.inspector);
      expect(icons.clearAll, icons.discardPending);
      expect(icons.notificationSettings, icons.mode);
      expect(
        icons.markAllAsRead,
        isNot(anyOf(icons.notifications, icons.check)),
      );
    },
  );

  test('disguise uses the existing visibility-off glyph', () {
    expect(icons.disguise, GlitchIcons.visibilityOff);
    expect(icons.disguise, icons.addressMasked);
    expect(icons.disguise, icons.hideAppNames);
  });

  test('Send on the television draws the glyph of Send to TV', () {
    expect(icons.sendToDevice, icons.sendToTv);
  });

  test('a TV that is not reached draws the glyph of an IP address', () {
    expect(icons.tvNotReached, icons.ipAddress);
  });

  test('the connection mode draws the glyph of an address', () {
    expect(icons.connectionMode, icons.ipAddress);
  });

  test('the proxy login draws the key', () {
    expect(icons.proxyLogin, GlitchIcons.key);
  });

  test('Edit config draws the edit-note glyph of a typed link', () {
    expect(icons.editConfig, GlitchIcons.editNote);
    expect(icons.editConfig, icons.typeLink);
  });

  test('every glyph comes from the project font', () {
    for (final icon in icons.all) {
      expect(icon.fontFamily, GlitchIcons.iconFontFamily);
    }
  });
}
