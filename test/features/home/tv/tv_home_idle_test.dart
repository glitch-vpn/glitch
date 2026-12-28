// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart' show Text;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/tv_running_text.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/home/presentation/shelf_tiles.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/fixtures.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

const _longServer = 'Office in Frankfurt behind the second router';

// A golden cannot see the frames Home draws after focus has settled.
Future<int> _framesDrawnInASecond(WidgetTester tester) async {
  final scheduler = SchedulerBinding.instance;
  var drawn = 0;
  for (var step = 0; step < 60; step++) {
    final lastFrame = scheduler.currentSystemFrameTimeStamp;
    await tester.pump(const Duration(microseconds: 16667));
    if (scheduler.currentSystemFrameTimeStamp != lastFrame) drawn++;
  }
  return drawn;
}

void main() {
  setUpAll(loadAppFonts);

  for (final (state, lines) in [
    (
      SubscriptionState.paymentRequired,
      [AppLocale.en.translations.serverSelection.meta.paymentRequired],
    ),
    (SubscriptionState.ended, ['The provider rejected the', 'update']),
  ]) {
    testWidgets('the tile says $lines while servers remain', (tester) async {
      await pumpHomeOver(
        tester,
        subscriptions: {
          2: subscriptionWithProvider(providerId: 2, state: state),
        },
      );
      for (final words in lines) {
        final caption = find.descendant(
          of: find.byType(ShelfTileContent),
          matching: find.text(words),
        );
        expect(caption, findsOneWidget);
        final text = tester.widget<Text>(caption);
        expect(text.maxLines, 1);
        expect(
          tester.renderObject<RenderParagraph>(caption).didExceedMaxLines,
          isFalse,
        );
        expect(
          text.style?.color,
          tester.element(caption).tokens.colors.dangerFg,
        );
        expect(tester.getSemantics(caption).label, contains(words));
      }
    });
  }

  testWidgets('only the wordmark steps at rest while a tile has the focus', (
    tester,
  ) async {
    await pumpHomeOver(tester);
    await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
    await tester.pump(const Duration(seconds: 2));

    expect(await _framesDrawnInASecond(tester), 20);
    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });

  testWidgets('the tile and the head turn an end over together', (
    tester,
  ) async {
    var now = tvMoment;
    await pumpHomeOver(
      tester,
      clock: () => now,
      subscriptions: {
        2: subscriptionWithProvider(
          providerId: 2,
          expiresAt: tvMoment.add(const Duration(minutes: 2)),
        ),
      },
    );
    final words = AppLocale.en.translations.subscription;
    expect(find.text(words.expiresIn.minutes(n: 2)), findsNWidgets(2));

    Future<void> aMinute() async {
      now = now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
    }

    await aMinute();
    expect(find.text(words.expiresIn.minutes(n: 1)), findsNWidgets(2));
    await aMinute();
    expect(find.text(words.expired), findsNWidgets(2));
  });

  testWidgets('the focused mascot runs only its visor ticker', (tester) async {
    await pumpHomeOver(tester);
    await tester.pump(const Duration(seconds: 2));

    expect(SchedulerBinding.instance.transientCallbackCount, 1);
  });

  testWidgets('a running name adds no ticker while it waits for its slide', (
    tester,
  ) async {
    await pumpHomeOver(
      tester,
      groups: [...homeGroups().take(2), ownServersGroup(longName: _longServer)],
    );
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
    ]);
    expect(focusedSpot(), TvSpot(TvZone.server, 32).toString());
    final name = find.byWidgetPredicate(
      (widget) =>
          widget is TvRunningText &&
          widget.text == _longServer &&
          widget.running,
    );
    expect(name, findsOneWidget);

    await tester.pump(const Duration(milliseconds: 500));

    expect(SchedulerBinding.instance.transientCallbackCount, 0);
  });
}
