// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/settings/presentation/standard_routing_rows.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a long hint is cut and the label keeps its whole text', (
    tester,
  ) async {
    const label = 'A rather long choice label';
    const hint = 'https://connectivitycheck.example.com/generate_204_long';
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 300,
          child: StandardChoiceRow(
            label: label,
            hint: hint,
            selected: false,
            onTap: () {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);

    RenderParagraph paragraph(String text) =>
        tester.renderObject<RenderParagraph>(find.text(text));
    expect(paragraph(label).didExceedMaxLines, isFalse);
    expect(
      tester.getSize(find.text(label)).width,
      closeTo(paragraph(label).getMaxIntrinsicWidth(double.infinity), 0.5),
    );
    expect(paragraph(hint).didExceedMaxLines, isTrue);
  });
}
