// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

/// The rail keeps the design's 140 in every language, so the only thing that can
/// give is the type size. Russian fills the label slot to the pixel and German
/// overruns it, which is what this measures: one line per label, one size for
/// the column.
void main() {
  setUpAll(loadAppFonts);

  for (final locale in AppLocale.values) {
    testWidgets(
      'the expanded rail fits every label in ${locale.languageCode}',
      (tester) async {
        await pumpScreen(
          tester,
          GlitchShell(
            selected: ShellDestination.home,
            onSelected: (_) {},
            railExpanded: true,
            onToggleRail: () {},
            onToggleTheme: () {},
            body: const SizedBox.shrink(),
          ),
          mode: ShellMode.desktopSimple,
          locale: locale,
        );

        final sizes = <double>{};
        for (final destination in ShellDestination.values) {
          final label = destination.label(locale.translations);
          final paragraph = tester.renderObject<RenderParagraph>(
            find.text(label),
          );

          expect(
            paragraph.getMaxIntrinsicWidth(double.infinity),
            lessThanOrEqualTo(paragraph.size.width),
            reason: '"$label" does not fit the rail on one line',
          );
          sizes.add(paragraph.text.style!.fontSize!);
        }

        expect(sizes, hasLength(1));
      },
    );
  }
}
