// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/tv_running_text.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_group.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch_vpn/features/home/presentation/home_hero.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/fixtures.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _right = LogicalKeyboardKey.arrowRight;

const _longServer = 'Office in Frankfurt behind the second router';
const _longProvider =
    'Northern Lights Secure Network behind the second router and its long '
    'cable across the sea to Helsinki and back again to the office';
const _longProviderKey = ProviderGroupKey(9);

String _at(TvZone zone, [Object? key]) => TvSpot(zone, key).toString();

List<ProviderWithServers> _withLongProvider() => [
  homeGroups().first,
  ProviderWithServers(
    provider: subscriptionProvider(
      9,
      _longProvider,
      lastUsedAt: DateTime(2026, 7, 10),
    ),
    servers: [savedServer(91, 'Node 91', providerId: 9)],
  ),
];

Finder _text(bool Function(String text) test) => find.byWidgetPredicate(
  (widget) => widget is TvRunningText && test(widget.text),
);

/// Whether the running text found by [finder] is in its run, which draws the
/// name in a `Transform` and a name at rest does not.
bool _isRunning(WidgetTester tester, Finder finder) {
  expect(finder, findsOneWidget);
  return find
      .descendant(of: finder, matching: find.byType(Transform))
      .evaluate()
      .isNotEmpty;
}

Future<void> _walkTo(WidgetTester tester, TvSpot spot) async {
  for (var step = 0; step < 12 && focusedSpot() != spot.toString(); step++) {
    await pressKeys(tester, [_right]);
  }
  expect(focusedSpot(), spot.toString());
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a long row name runs under the D-pad and stops when it leaves', (
    tester,
  ) async {
    await pumpHomeOver(
      tester,
      groups: [...homeGroups().take(2), ownServersGroup(longName: _longServer)],
    );
    await pressKeys(tester, [_right, _right, _right, _down, _down, _down]);
    expect(focusedSpot(), _at(TvZone.server, 32));
    await tester.pump(const Duration(seconds: 2));

    final name = _text((text) => text == _longServer);
    expect(_isRunning(tester, name), isTrue);

    await pressKeys(tester, [_down]);
    await tester.pump(const Duration(seconds: 2));
    expect(focusedSpot(), _at(TvZone.server, 33));
    expect(_isRunning(tester, name), isFalse);
  });

  testWidgets('the name under Connect runs while the D-pad is on the mascot', (
    tester,
  ) async {
    await pumpHomeOver(
      tester,
      groups: [...homeGroups().take(2), ownServersGroup(longName: _longServer)],
      selection: const SelectedServer(32),
    );
    expect(focusedSpot(), _at(TvZone.connect));
    await tester.pump(const Duration(seconds: 2));

    // The open tile's row carries the same name, so the hero's own is meant.
    final name = find.descendant(
      of: find.byType(HomeHero),
      matching: _text((text) => text == _longServer),
    );
    expect(_isRunning(tester, name), isTrue);

    await pressKeys(tester, [_right]);
    await tester.pump(const Duration(seconds: 2));
    expect(focusedSpot(), isNot(_at(TvZone.connect)));
    expect(_isRunning(tester, name), isFalse, reason: 'the D-pad left');
  });

  testWidgets('an own name stops while its menu or dialog has the focus', (
    tester,
  ) async {
    final t = AppLocale.en.translations;
    await pumpTvOwnServers(
      tester,
      servers: const [('Home router', null), (_longServer, null)],
    );
    await focusOwnRow(tester, 2);
    await tester.pump(const Duration(seconds: 2));
    final name = _text((text) => text == _longServer);
    expect(_isRunning(tester, name), isTrue);

    await holdOk(tester);
    await releaseOk(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byType(GlitchMenuPanel), findsOneWidget);
    expect(_isRunning(tester, name), isFalse, reason: 'the menu has the focus');

    await chooseInMenu(tester, t.home.delete);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(t.home.confirmDelete.serverTitle), findsOneWidget);
    expect(_isRunning(tester, name), isFalse, reason: 'the dialog has it');

    await pressKeys(tester, [LogicalKeyboardKey.select]);
    await settleTv(tester);
    await tester.pump(const Duration(seconds: 2));
    expect(focusedSpot(), TvSpot(TvZone.server, 2).toString());
    expect(_isRunning(tester, name), isTrue, reason: 'the focus came back');
  });

  testWidgets('a long tile name runs while the D-pad is on the tile', (
    tester,
  ) async {
    await pumpHomeOver(tester, groups: _withLongProvider());
    final name = _text((text) => text == _longProvider);

    await pressKeys(tester, [_right]);
    await tester.pump(const Duration(seconds: 2));
    expect(
      _isRunning(tester, name),
      isFalse,
      reason: 'another tile has the D-pad',
    );

    await _walkTo(tester, const TvSpot(TvZone.tile, _longProviderKey));
    await tester.pump(const Duration(seconds: 2));
    expect(_isRunning(tester, name), isTrue);

    await pressKeys(tester, [_right]);
    await tester.pump(const Duration(seconds: 2));
    expect(_isRunning(tester, name), isFalse);
  });

  testWidgets(
    'the head runs the second line of a name past two lines on its buttons',
    (tester) async {
      await pumpHomeOver(
        tester,
        groups: _withLongProvider(),
        subscriptions: {
          ...homeSubscriptions(),
          9: subscriptionWithProvider(
            providerId: 9,
            providerName: _longProvider,
            expiresAt: DateTime(2026, 9, 14),
          ),
        },
      );
      await _walkTo(tester, const TvSpot(TvZone.tile, _longProviderKey));

      // The head's own text, not the tile's.
      final second = _text(
        (text) => text != _longProvider && _longProvider.endsWith(text),
      );
      expect(
        find.descendant(of: second, matching: find.byType(Transform)),
        findsNothing,
        reason: 'the D-pad is on the tile',
      );

      await pressKeys(tester, [_down, _up]);
      expect(focusedSpot(), _at(TvZone.update));
      await tester.pump(const Duration(seconds: 2));
      expect(_isRunning(tester, second), isTrue);

      final rest = tester.widget<TvRunningText>(second).text;
      final firstLine = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.data != null &&
            widget.data != _longProvider &&
            _longProvider.startsWith(widget.data!),
      );
      expect(firstLine, findsOneWidget);
      expect(
        '${tester.widget<Text>(firstLine).data} $rest',
        _longProvider,
        reason: 'the first line ends where the second begins',
      );

      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _at(TvZone.ping));
      await tester.pump(const Duration(seconds: 2));
      expect(
        _isRunning(tester, second),
        isTrue,
        reason: 'Ping all keeps it running',
      );

      await pressKeys(tester, [_up]);
      await tester.pump(const Duration(seconds: 2));
      expect(focusedSpot(), _at(TvZone.tile, _longProviderKey));
      expect(
        find.descendant(of: second, matching: find.byType(Transform)),
        findsNothing,
      );
    },
  );
}
