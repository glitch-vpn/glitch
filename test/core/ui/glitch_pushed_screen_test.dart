// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_pushed_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  // K21's header holds the title 8 from the actions whatever its length: it
  // ellipsizes before it reaches them.
  for (final scale in [1.0, 1.3]) {
    testWidgets('a long title ends a gap before the actions at scale $scale', (
      tester,
    ) async {
      const title =
          'Инспектор маршрутов и очень длинное название экрана для проверки';
      await pumpScreen(
        tester,
        Builder(
          builder:
              (context) => GlitchPushedScreen(
                title: title,
                onBack: () {},
                actions: [
                  for (final icon in [
                    context.tokens.icons.pauseStream,
                    context.tokens.icons.delete,
                    context.tokens.icons.share,
                  ])
                    GlitchButton.icon(
                      icon: icon,
                      semanticLabel: 'action',
                      onPressed: () {},
                    ),
                ],
                body: const SizedBox.expand(),
              ),
        ),
        locale: AppLocale.ru,
        scale: scale,
      );

      final titleRight = tester.getRect(find.text(title)).right;
      final firstActionLeft =
          tester.getRect(find.byType(GlitchButton).at(1)).left;
      final spacingXs =
          tester.element(find.text(title)).tokens.metrics.spacingXs;

      expect(firstActionLeft - titleRight, greaterThanOrEqualTo(spacingXs));
    });
  }
}
