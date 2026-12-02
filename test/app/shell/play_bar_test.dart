// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/bottom_bar.dart';
import 'package:glitch_vpn/app/shell/play_bar.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/play_button.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

// K42's bar: the pill and Play stand in one row where they fit between the 16
// sides, and the button floats over the page where they do not. The fit is
// measured from the pill's own width, so the language moves it.
void main() {
  setUpAll(loadAppFonts);

  final destinations = ShellDestination.of(ShellMode.mobile);
  final screenWidth = ShellMode.mobile.frame.width;

  /// What [PlayBar.fits] answers in a screen [width] under the app's context.
  Future<bool> fitsIn(
    WidgetTester tester,
    double width, {
    AppLocale locale = AppLocale.en,
  }) async {
    late bool fits;
    await pumpScreen(
      tester,
      Builder(
        builder: (context) {
          fits = PlayBar.fits(
            context,
            width: width,
            destinations: destinations,
          );
          return const SizedBox.shrink();
        },
      ),
      locale: locale,
    );
    return fits;
  }

  testWidgets('English at 100 percent fits a 360 phone and not a 300 one', (
    tester,
  ) async {
    expect(await fitsIn(tester, screenWidth), isTrue);
    expect(await fitsIn(tester, 360), isTrue);
    expect(await fitsIn(tester, 300), isFalse);
  });

  testWidgets('a longer language needs more room than a shorter one', (
    tester,
  ) async {
    final widths = <AppLocale, double>{};
    for (final locale in [AppLocale.en, AppLocale.tr]) {
      var low = 200.0;
      var high = 500.0;
      while (high - low > 1) {
        final middle = (low + high) / 2;
        if (await fitsIn(tester, middle, locale: locale)) {
          high = middle;
        } else {
          low = middle;
        }
      }
      widths[locale] = high;
    }

    expect(widths[AppLocale.tr], greaterThan(widths[AppLocale.en]!));
  });

  testWidgets('the floating button is touchable over the bar', (tester) async {
    var taps = 0;
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: PlayBar(
          destinations: destinations,
          selected: ShellDestination.home,
          onSelected: (_) {},
          floats: true,
          play: PlayButton(
            phase: ConnectionPhase.disconnected,
            onPressed: () => taps++,
          ),
        ),
      ),
    );

    final bar = tester.getRect(find.byType(GlitchBottomBar));
    final play = tester.getRect(find.byType(PlayButton));
    final metrics = tester.element(find.byType(PlayButton)).tokens.metrics;
    expect(play.bottom, bar.top - metrics.spacingMd);
    expect(play.right, screenWidth - metrics.spacingMd);
    await tester.tap(find.byType(PlayButton));
    expect(taps, 1);
  });

  testWidgets(
    'beside the pill, the two stand 12 apart and centred on the widest pill',
    (tester) async {
      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: PlayBar(
            destinations: destinations,
            selected: ShellDestination.home,
            onSelected: (_) {},
            floats: false,
            play: const PlayButton(phase: ConnectionPhase.disconnected),
          ),
        ),
      );

      final bar = tester.getRect(find.byType(GlitchBottomBar));
      final play = tester.getRect(find.byType(PlayButton));
      final metrics = tester.element(find.byType(PlayButton)).tokens.metrics;
      expect(play.left - bar.right, metrics.spacingSm);
      final widest = PlayBar.widestPill(
        tester.element(find.byType(PlayBar)),
        destinations,
      );
      expect(
        play.left - metrics.spacingSm - widest,
        closeTo(screenWidth - play.right, 1),
      );
      expect(play.center.dy, bar.center.dy);
    },
  );
}
