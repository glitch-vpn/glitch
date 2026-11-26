// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_typography.dart';

import '../../support/pump_screen.dart';

// A role names weight 500, but Flutter silently draws the nearest bundled face
// when none is declared at that weight. With the real fonts loaded, a glyph run
// of each Medium role must differ from the same run at 400: in advance width for
// Tektur and Fira Sans, whose Medium faces are wider, and in ink for JetBrains
// Mono, whose faces share one advance.

const _sample = 'Connect Settings 0123 Routing';

TextPainter _layout(TextStyle style) => TextPainter(
  text: TextSpan(text: _sample, style: style),
  textDirection: TextDirection.ltr,
)..layout();

Future<int> _ink(TextStyle style) async {
  final painter = _layout(style.copyWith(color: const Color(0xFF000000)));
  final width = painter.width.ceil() + 4;
  final height = painter.height.ceil() + 4;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(
    recorder,
    Rect.fromLTWH(0, 0, width * 1.0, height * 1.0),
  )..drawColor(const Color(0xFFFFFFFF), BlendMode.src);
  painter.paint(canvas, const Offset(2, 2));
  final image = await recorder.endRecording().toImage(width, height);
  final bytes = (await image.toByteData())!;
  var ink = 0;
  for (var i = 0; i < bytes.lengthInBytes; i += 4) {
    ink += 255 - bytes.getUint8(i);
  }
  return ink;
}

void main() {
  setUpAll(loadAppFonts);

  const typography = GlitchTypography();
  final proportionalRoles = <String, TextStyle>{
    'label': typography.label,
    'labelS': typography.labelS,
    'overline': typography.overline,
    'rowTitle': typography.rowTitle,
    'micro': typography.micro,
    'display': typography.display,
  };
  final monoRoles = <String, TextStyle>{
    'codeL': typography.codeL,
    'connectLabel': typography.connectLabel,
  };

  for (final MapEntry(:key, :value) in proportionalRoles.entries) {
    test('$key draws a bundled 500 face, wider than 400', () {
      expect(value.fontWeight, FontWeight.w500);
      final medium = _layout(value).width;
      final regular =
          _layout(value.copyWith(fontWeight: FontWeight.w400)).width;
      expect(medium, greaterThan(regular));
    });
  }

  for (final MapEntry(:key, :value) in monoRoles.entries) {
    testWidgets('$key draws a bundled 500 face, with more ink than 400', (
      tester,
    ) async {
      expect(value.fontWeight, FontWeight.w500);
      await tester.runAsync(() async {
        final medium = await _ink(value);
        final regular = await _ink(value.copyWith(fontWeight: FontWeight.w400));
        expect(medium, greaterThan(regular));
      });
    });
  }
}
