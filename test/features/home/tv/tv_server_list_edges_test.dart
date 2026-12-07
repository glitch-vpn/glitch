// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/badges/ping_badge.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';
import 'package:glitch_vpn/core/ui/tv_more_below.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_server_list.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import 'package:glitch_vpn/features/home/presentation/country_server_list.dart';

// K33, TV73-TV75. A golden shows how the list looks, not where a ping stands
// in either state.

const _right = LogicalKeyboardKey.arrowRight;
const _left = LogicalKeyboardKey.arrowLeft;
const _down = LogicalKeyboardKey.arrowDown;
const _up = LogicalKeyboardKey.arrowUp;
const _select = LogicalKeyboardKey.select;

const _countries = ['nl', 'de', 'fi'];

Future<void> _open(
  WidgetTester tester, {
  int servers = 12,
  List<String> countries = _countries,
}) async {
  await pumpHomeOver(
    tester,
    groups: glitchWithServers(
      servers,
      perCountry: servers ~/ countries.length,
      countries: countries,
    ),
    subscriptions: const {},
  );
}

Finder _row(int index) => find.byType(TvServerRow).at(index);

Rect _starOf(WidgetTester tester, int index) => tester.getRect(
  find.descendant(of: _row(index), matching: find.byType(GlitchButton)).first,
);

Rect _pingOf(WidgetTester tester, int index) => tester.getRect(
  find.descendant(of: _row(index), matching: find.byType(PingBadge)),
);

void main() {
  setUpAll(loadAppFonts);

  group('the ping button slot', () {
    testWidgets('opens with the list holding the D-pad and shuts without it', (
      tester,
    ) async {
      await _open(tester);
      final starAtRest = _starOf(tester, 0);
      final pingAtRest = _pingOf(tester, 0);

      await pressKeys(tester, [_right, _down, _down]);
      await settleTv(tester);
      final starHeld = _starOf(tester, 0);
      final metrics = _listContext(tester).tokens.metrics;

      expect(
        starAtRest.left - starHeld.left,
        closeTo(metrics.iconButton + metrics.spacingXs, 0.5),
        reason: 'the name gives up one button and its gap to the slot',
      );
      expect(
        pingAtRest.right - _pingOf(tester, 0).right,
        closeTo(starAtRest.left - starHeld.left, 0.5),
        reason: 'the ping follows the right edge of the text block',
      );

      await pressKeys(tester, [_left]);
      await settleTv(tester);
      expect(_starOf(tester, 0).left, starAtRest.left);
      expect(_pingOf(tester, 0).right, pingAtRest.right);
    });

    testWidgets('every row changes at once and server pings stay in line', (
      tester,
    ) async {
      await _open(tester);
      final lefts = [for (var i = 0; i < 3; i++) _starOf(tester, i).left];
      final pingColumn = _pingOf(tester, 0).right;
      for (var i = 1; i < 3; i++) {
        expect(_pingOf(tester, i).right, pingColumn);
      }

      await pressKeys(tester, [_right, _down, _down]);
      await settleTv(tester);
      final heldPingColumn = _pingOf(tester, 0).right;
      expect(heldPingColumn, lessThan(pingColumn));

      for (var i = 0; i < 3; i++) {
        expect(
          _starOf(tester, i).left,
          lessThan(lefts[i] - _listContext(tester).tokens.metrics.iconButton),
        );
        expect(_pingOf(tester, i).right, heldPingColumn);
      }
    });
  });

  testWidgets("a row's own run shows its loader at the ping once the list "
      'loses the D-pad', (tester) async {
    final service = await pumpHomeOver(
      tester,
      groups: glitchWithServers(12, perCountry: 4, countries: _countries),
      subscriptions: const {},
    );
    service.pingGate = Completer<void>();
    await pressKeys(tester, [_right, _down, _down, _right, _right, _select]);
    await settleTv(tester);

    expect(
      find.descendant(of: _row(0), matching: find.byType(PingBadge)),
      findsOneWidget,
      reason: 'the list holds the D-pad: the button carries the loader',
    );

    for (var step = 0; step < 6; step++) {
      if (!tester.widget<TvServerRow>(_row(0)).listHeld) break;
      await pressKeys(tester, [_left]);
    }
    await settleTv(tester);

    expect(tester.widget<TvServerRow>(_row(0)).listHeld, isFalse);
    expect(tester.widget<TvServerRow>(_row(0)).pinging, isTrue);
    expect(
      find.descendant(of: _row(0), matching: find.byType(PingBadge)),
      findsNothing,
      reason: 'the loader stands where the number does',
    );
    service.pingGate!.complete();
    await settleTv(tester);
  });

  group('the fade under the list', () {
    testWidgets('stands short of the end and goes when the last row is in '
        'view', (tester) async {
      await _open(tester);
      expect(moreBelowShown(tester), isTrue);

      await pressKeys(tester, [_right, _down, _down]);
      for (var step = 0; step < 11; step++) {
        await pressKeys(tester, [_down]);
      }
      await settleTv(tester);
      expect(
        FocusManager.instance.primaryFocus!.rect.bottom,
        greaterThan(tester.getRect(find.byType(TvMoreBelow)).top),
        reason: 'the last row stands where the fade was',
      );
      expect(moreBelowShown(tester), isFalse);

      await pressKeys(tester, [_up, _up, _up]);
      await settleTv(tester);
      expect(moreBelowShown(tester), isTrue);
    });

    testWidgets('a list that fits has none', (tester) async {
      await _open(tester, servers: 2, countries: const ['nl']);
      await settleTv(tester);

      expect(moreBelowShown(tester), isFalse);
    });
  });

  testWidgets('a focused row above the end stands clear of the fade', (
    tester,
  ) async {
    await _open(tester);
    await pressKeys(tester, [_right, _down, _down]);
    for (var step = 0; step < 11; step++) {
      await settleTv(tester);
      expectFocusAboveFade(tester);
      await pressKeys(tester, [_down]);
    }
  });

  testWidgets('the last row stands on the list foot, with no gap under it', (
    tester,
  ) async {
    await _open(tester);
    await pressKeys(tester, [_right, _down, _down]);
    for (var step = 0; step < 11; step++) {
      await pressKeys(tester, [_down]);
    }
    await settleTv(tester);

    expect(
      tester
          .getRect(
            find.byWidgetPredicate(
              (widget) => widget is TvServerRow && widget.server.id == 12,
            ),
          )
          .bottom,
      closeTo(tester.getRect(find.byType(TvMoreBelow)).bottom, 0.5),
    );
  });

  testWidgets('the first row under a head keeps the pages gap and its ring '
      'whole above the head', (tester) async {
    await _open(tester);
    await pressKeys(tester, [_right, _down, _down]);
    for (var step = 0; step < 4; step++) {
      await pressKeys(tester, [_down]);
    }
    await settleTv(tester);

    final row = tester.getRect(
      find.ancestor(
        of: find.text('Node 5'),
        matching: find.byType(TvServerRow),
      ),
    );
    final head = tester.getRect(
      find.ancestor(
        of: find.text('GERMANY'),
        matching: find.byType(CountryHead),
      ),
    );
    final ring = tester.getRect(find.byType(GlitchFocusRing));

    // The head carries the page's 8 under its name, so the row starts where
    // the head ends.
    expect(row.top, closeTo(head.bottom, 0.5));
    expect(
      ring.top,
      lessThan(row.top),
      reason: 'the ring reaches over the row',
    );
  });
}

BuildContext _listContext(WidgetTester tester) =>
    tester.element(find.byType(CountryServerList));
