// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/route_target_line.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/inspector_host.dart' show reduceMotion;
import '../../support/pump_screen.dart';

/// Choosing «Server» in Add rule's Action asks for a server next; on a phone at
/// a large text size that field starts below the form's fold.
void main() {
  setUpAll(loadAppFonts);

  Future<void> openForm(
    WidgetTester tester, {
    required AppLocale locale,
    required double textScale,
    bool reducedMotion = false,
    double height = 640,
  }) async {
    if (reducedMotion) reduceMotion(tester);
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpScreen(
      tester,
      advancedRoutingPage(),
      size: const Size(360, 2600),
      locale: locale,
      overrides: [
        ...advancedRoutingOverrides(
          repository: recordingRuleRepository(),
          state: routeRoutingState(),
          providers: routeProviders(),
        ),
        offerableKindsProvider.overrideWithValue(const [RuleKind.domain]),
      ],
      // The page holds animations that never settle; the providers need tickers.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester, frames: 12);
    await tester.tap(
      find.widgetWithText(
        GlitchButton,
        locale.translations.settings.routing.addRule,
      ),
    );
    await pumpFrames(tester, frames: 12);
    // The page's button is under the fold of a phone-sized window, so the form
    // opens in a tall one and is then drawn in the phone's.
    tester.view.physicalSize = Size(360, height);
    await pumpFrames(tester, frames: 12);
  }

  Finder scrollable() =>
      find
          .ancestor(
            of: find.byType(RouteTargetField),
            matching: find.byType(Scrollable),
          )
          .first;

  bool targetShown(WidgetTester tester) {
    final field = tester.getRect(find.byType(RouteTargetField));
    final viewport = tester.getRect(scrollable());
    return field.top >= viewport.top && field.bottom <= viewport.bottom;
  }

  Future<void> chooseServer(WidgetTester tester, AppLocale locale) async {
    final option = find.text(
      locale.translations.settings.routing.ruleOutcome.route,
    );
    await tester.ensureVisible(option.last);
    await pumpFrames(tester, frames: 12);
    await tester.tap(option.last);
    await pumpFrames(tester, frames: 24);
  }

  for (final locale in [AppLocale.ru, AppLocale.de]) {
    for (final textScale in [1.0, 1.4, 2.0]) {
      for (final reduced in [false, true]) {
        testWidgets(
          'choosing Server shows the server field in ${locale.languageCode} '
          'at text ×$textScale${reduced ? ' with reduced motion' : ''}',
          (tester) async {
            await openForm(
              tester,
              locale: locale,
              textScale: textScale,
              reducedMotion: reduced,
            );

            await chooseServer(tester, locale);

            expect(find.byType(RouteTargetField), findsOneWidget);
            expect(targetShown(tester), isTrue);
          },
        );
      }
    }
  }

  testWidgets(
    'choosing Server leaves a form that already shows it where it is',
    (tester) async {
      await openForm(tester, locale: AppLocale.en, textScale: 1);
      tester.view.physicalSize = const Size(360, 1600);
      await pumpFrames(tester, frames: 12);
      final before = find.byType(RouteTargetField);
      expect(before, findsNothing);
      final position =
          Scrollable.of(
            tester.element(find.byType(EditableText).last),
          ).position.pixels;

      await chooseServer(tester, AppLocale.en);

      expect(targetShown(tester), isTrue);
      expect(
        Scrollable.of(
          tester.element(find.byType(RouteTargetField)),
        ).position.pixels,
        position,
      );
    },
  );
}
