// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart' show Icon;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_exit.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/features/home/presentation/tv/tv_no_servers_body.dart';
import 'package:glitch/features/home/presentation/tv/tv_server_list.dart';
import 'package:glitch/features/home/presentation/tv/tv_shelf.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// K32 and K33 write the order of the D-pad on Home, and the Back chain that
// climbs it. A golden shows where the focus is, not where an arrow leads, so
// each hop is tested here with the keys a remote sends.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;

final _labels = AppLocale.en.translations;

String _at(TvZone zone, [Object? key]) => TvSpot(zone, key).toString();

// Example VPN is provider 2 and the tile the choice in force opens; its servers
// are Amsterdam 1 to 3 and Rotterdam 1 (nl), Frankfurt 1 and 2 and Berlin 1
// (de), Helsinki 1 and 2 (fi), ids 11 to 19.
const _example = ProviderGroupKey(2);

Future<void> _back(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await pumpFrames(tester, frames: 3);
}

void main() {
  setUpAll(loadAppFonts);

  group('the shelf', () {
    testWidgets('the mascot goes right to the open tile', (tester) async {
      await pumpHomeOver(tester);

      await pressKeys(tester, [_right]);

      expect(focusedSpot(), _at(TvZone.tile, _example));
    });

    testWidgets('walks along the tiles, and Add is last', (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _right, _right]);
      expect(focusedSpot(), _at(TvZone.tile, const ProviderGroupKey(1)));

      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _at(TvZone.addTile));
      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _at(TvZone.addTile));
    });

    testWidgets('down from Add enters the list under the shelf', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _right, _right, _right]);
      expect(focusedSpot(), _at(TvZone.addTile));

      await pressKeys(tester, [_down]);

      expect(focusedSpot(), _at(TvZone.auto));
    });

    testWidgets('left from the first tile goes to the mascot', (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _left, _left]);
      expect(focusedSpot(), _at(TvZone.tile, 'auto'));

      await pressKeys(tester, [_left]);
      expect(focusedSpot(), _at(TvZone.connect));
    });

    testWidgets('up goes to the navigation, on the active item', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _up]);

      expect(focusedSpot(), _at(TvZone.pill, ShellDestination.home));
    });

    testWidgets('the navigation goes right into the open tile', (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_up, _right, _right, _right]);

      expect(focusedSpot(), _at(TvZone.tile, _example));
    });

    testWidgets('a tile the D-pad rests on lists its servers after 300 ms', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _right]);
      expect(find.text('Amsterdam 1'), findsOneWidget);

      await settleTv(tester);

      expect(find.text('Amsterdam 1'), findsNothing);
      expect(find.text('Home router'), findsNothing);
      // SecureNet VPN has no servers: its head stays, its list says so.
      expect(
        find.descendant(
          of: find.byType(TvNoServersBody),
          matching: find.text(_labels.home.empty.title),
        ),
        findsOneWidget,
      );
    });
  });

  group('down into the list', () {
    testWidgets('lands on Auto while Auto is the choice', (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down]);

      expect(focusedSpot(), _at(TvZone.auto));
    });

    testWidgets('lands on the server in force, from the shelf or the mascot', (
      tester,
    ) async {
      await pumpHomeOver(tester, selection: const SelectedServer(15));
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _at(TvZone.server, 15));

      // Back to the shelf, and down again from there.
      await _back(tester);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _at(TvZone.server, 15));
    });

    testWidgets('goes from Auto to the first row of the country in view', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down]);

      expect(focusedSpot(), _at(TvZone.server, 11));
    });

    testWidgets('walks the rows across countries and stops at the end', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _down, _down, _down]);
      expect(focusedSpot(), _at(TvZone.server, 14));

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _at(TvZone.server, 15));
      for (var row = 0; row < 8; row++) {
        await pressKeys(tester, [_down]);
      }
      expect(focusedSpot(), _at(TvZone.server, 19));
    });

    testWidgets('Auto and its actions have independent stops on one line', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _up]);
      expect(focusedSpot(), _at(TvZone.auto));
      expect(find.byType(TvShelf), findsOneWidget);

      final auto = tester.getRect(find.byType(TvAutoRow));
      final actions = [
        for (final label in [
          _labels.serverSelection.update,
          _labels.serverSelection.pingAll,
        ])
          find.byWidgetPredicate(
            (widget) => widget is GlitchButton && widget.semanticLabel == label,
          ),
      ];
      final buttons = actions.map(tester.getRect).toList();
      expect(buttons.first.left, greaterThan(auto.right));
      expect(buttons.last.left, greaterThan(buttons.first.right));
      for (final button in buttons) {
        expect(button.center.dy, auto.center.dy);
        expect(button.height, auto.height);
      }

      for (final (action, zone) in [
        (actions.first, TvZone.update),
        (actions.last, TvZone.ping),
      ]) {
        await pressKeys(tester, [_right]);
        expect(focusedSpot(), _at(zone));
        final icon = find.descendant(of: action, matching: find.byType(Icon));
        final ring = find.descendant(
          of: action,
          matching: find.byType(GlitchFocusRing),
        );
        final center = tester.getCenter(action);
        expect((tester.getCenter(icon) - center).distance, lessThan(0.01));
        expect((tester.getCenter(ring) - center).distance, lessThan(0.01));
      }
      expect(find.byType(TvShelf), findsOneWidget);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _at(TvZone.server, 11));
      expect(find.byType(TvShelfStrip), findsOneWidget);
      await pressKeys(tester, [_up, _right, _right, _left, _left]);
      expect(focusedSpot(), _at(TvZone.auto));
      await pressKeys(tester, [_up]);
      expect(focusedSpot(), _at(TvZone.tile, _example));
    });
  });

  group('a server row', () {
    testWidgets('right reaches the favourite, then the ping, and left walks '
        'back', (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _right]);
      expect(focusedSpot(), _at(TvZone.favourite, 11));

      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _at(TvZone.serverPing, 11));
      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _at(TvZone.serverPing, 11));

      await pressKeys(tester, [_left, _left]);
      expect(focusedSpot(), _at(TvZone.server, 11));
    });

    testWidgets('up and down on a button move along the same button', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _right, _down]);

      expect(focusedSpot(), _at(TvZone.favourite, 12));
    });

    testWidgets('left goes to the country the row is in', (tester) async {
      await pumpHomeOver(tester, selection: const SelectedServer(16));
      await pressKeys(tester, [_down, _left]);

      expect(focusedSpot(), _at(TvZone.country, 'de'));
    });

    testWidgets('the countries fold to flags while the D-pad is in the rows', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      double columnWidth() =>
          tester.getSize(find.byType(TvCountryColumn)).width;
      await pressKeys(tester, [_right, _down]);
      await settleTv(tester);
      // 148 and 40 in the pages' pixels, times the stage's 1.25.
      expect(columnWidth(), 148 * 1.25);

      await pressKeys(tester, [_down]);
      await settleTv(tester);
      expect(columnWidth(), 40 * 1.25);

      await pressKeys(tester, [_left]);
      await settleTv(tester);
      expect(focusedSpot(), _at(TvZone.country, 'nl'));
      expect(columnWidth(), 148 * 1.25);
    });
  });

  group('the countries column', () {
    testWidgets('down walks the countries, and right enters the first row', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _left]);
      expect(focusedSpot(), _at(TvZone.country, 'nl'));

      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _at(TvZone.country, 'de'));
      await pressKeys(tester, [_right]);
      expect(focusedSpot(), _at(TvZone.server, 15));
    });

    testWidgets('up from the first country goes to Auto', (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _left, _up]);

      expect(focusedSpot(), _at(TvZone.auto));
    });

    testWidgets('left goes to the mascot', (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _left, _left]);

      expect(focusedSpot(), _at(TvZone.connect));
    });

    testWidgets('the channel keys step to the next and previous country', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _left]);

      await pressKeys(tester, [LogicalKeyboardKey.channelUp]);
      expect(focusedSpot(), _at(TvZone.country, 'de'));
      await pressKeys(tester, [LogicalKeyboardKey.channelDown]);
      expect(focusedSpot(), _at(TvZone.country, 'nl'));
    });

    testWidgets('fast forward and rewind step them like CH+ and CH-', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _left]);

      await pressKeys(tester, [LogicalKeyboardKey.mediaFastForward]);
      expect(focusedSpot(), _at(TvZone.country, 'de'));
      await pressKeys(tester, [LogicalKeyboardKey.mediaRewind]);
      expect(focusedSpot(), _at(TvZone.country, 'nl'));
    });
  });

  group('Back', () {
    testWidgets(
      'climbs from a row to the shelf, to the mascot, to the dialog',
      (tester) async {
        await pumpHomeOver(tester);
        await pressKeys(tester, [_right, _down, _down, _down]);
        expect(focusedSpot(), _at(TvZone.server, 12));

        await _back(tester);
        expect(focusedSpot(), _at(TvZone.tile, _example));

        await _back(tester);
        expect(focusedSpot(), _at(TvZone.connect));
        expect(find.text(_labels.home.exit.title), findsNothing);

        await _back(tester);
        expect(find.text(_labels.home.exit.title), findsOneWidget);
      },
    );

    testWidgets('Exit in the dialog leaves through the app\'s exit', (
      tester,
    ) async {
      var exits = 0;
      await pumpHomeOver(
        tester,
        extraOverrides: [
          appExitProvider.overrideWithValue(() async => exits++),
        ],
      );
      await pressKeys(tester, [_right, _down, _down, _down]);
      await _back(tester);
      await _back(tester);
      await _back(tester);
      expect(find.text(_labels.home.exit.title), findsOneWidget);

      await tester.tap(find.text(_labels.home.exit.verb));
      await pumpFrames(tester);

      expect(exits, 1);
    });

    testWidgets('from a country or a pool action, it unfolds the shelf too', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _left, _down]);
      await _back(tester);
      expect(focusedSpot(), _at(TvZone.tile, _example));

      await pressKeys(tester, [_down, _right]);
      expect(focusedSpot(), _at(TvZone.update));
      await _back(tester);
      expect(focusedSpot(), _at(TvZone.tile, _example));
    });

    testWidgets('the list starts again from its first country', (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down, _left, _down]);
      await _back(tester);
      await pressKeys(tester, [_down, _down]);

      expect(focusedSpot(), _at(TvZone.server, 11));
    });
  });

  group('the shelf folds while the D-pad is in the list', () {
    testWidgets('the strip names the tiles and takes no focus', (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _down, _down]);
      await settleTv(tester);

      // The shelf's tiles carry two lines; the strip's tab is the name alone.
      expect(find.text('All providers'), findsNothing);
      expect(find.text('Example VPN'), findsWidgets);
      await pressKeys(tester, [_up]);
      expect(focusedSpot(), _at(TvZone.auto));
      await pressKeys(tester, [_up]);
      expect(find.text('All providers'), findsOneWidget);
    });
  });

  group('Favourites and Auto', () {
    testWidgets('Favourites lists the marked servers with their provider', (
      tester,
    ) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _left]);
      await settleTv(tester);

      expect(find.text('Amsterdam 2'), findsOneWidget);
      expect(find.text('Frankfurt 1'), findsOneWidget);
      expect(find.text('Amsterdam 1'), findsNothing);
      expect(find.text('Example VPN'), findsWidgets);
      expect(find.text(_labels.accessibility.pingServer), findsNothing);
    });

    testWidgets('Auto lists the one row of the pool', (tester) async {
      await pumpHomeOver(tester);
      await pressKeys(tester, [_right, _left, _left]);
      await settleTv(tester);

      expect(focusedSpot(), _at(TvZone.tile, 'auto'));
      expect(find.text('Amsterdam 1'), findsNothing);
      await pressKeys(tester, [_down]);
      expect(focusedSpot(), _at(TvZone.auto));
    });
  });

  testWidgets(
    'with one provider of one server and no choice, down lands on Auto',
    (tester) async {
      await pumpHomeOver(
        tester,
        selection: null,
        groups: [
          ProviderWithServers(
            provider: homeGroups().last.provider,
            servers: [homeGroups().last.servers.first],
          ),
        ],
        subscriptions: const {},
      );
      expect(focusedSpot(), _at(TvZone.connect));

      await pressKeys(tester, [_down]);

      // With no choice yet Auto is the default that is about to settle, so
      // its tile is the open one and its row the one ↓ lands on.
      expect(focusedSpot(), _at(TvZone.auto));
    },
  );

  testWidgets('the dimmed mascot of an empty Home is not a stop', (
    tester,
  ) async {
    await pumpHomeOver(tester, groups: const <ProviderWithServers>[]);

    expect(focusedSpot(), _at(TvZone.addConfig));
  });

  group('a store that cannot be read', () {
    Future<void> pumpFailed(WidgetTester tester) => pumpHomeOver(
      tester,
      groupsStream: Stream<List<ProviderWithServers>>.error(StateError('gone')),
    );

    testWidgets(
      'down from the mascot reaches Retry, left returns, up reaches the bar',
      (tester) async {
        await pumpFailed(tester);
        expect(focusedSpot(), _at(TvZone.connect));

        await pressKeys(tester, [_down]);
        expect(focusedSpot(), _at(TvZone.retry));

        await pressKeys(tester, [_left]);
        expect(focusedSpot(), _at(TvZone.connect));
        await pressKeys(tester, [_down, _up]);
        expect(focusedSpot(), _at(TvZone.pill, ShellDestination.home));
      },
    );
  });
}
