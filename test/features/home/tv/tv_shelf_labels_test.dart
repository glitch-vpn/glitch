// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/layout/tv_layout.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/badges/ping_badge.dart';
import 'package:glitch/core/ui/tv_focus.dart';
import 'package:glitch/core/ui/tv_running_text.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/features/home/presentation/shelf_tiles.dart';
import 'package:glitch/features/home/presentation/tv/tv_shelf.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../../support/pump_screen.dart';

const _provider = 'Northern Lights Secure Network behind the second router';

void main() {
  setUpAll(loadAppFonts);

  // A still frame samples one locale and cannot show movement after focus.
  for (final locale in AppLocale.values) {
    testWidgets('selected shelf labels fit in ${locale.name}', (tester) async {
      final hub = TvFocusHub();
      addTearDown(hub.dispose);
      final longOk = TvLongPress();
      const mode = ShellMode.television;
      final scale = mode.scaleFor(1);
      final width =
          mode.frame.width -
          2 * TvLayout.safeHorizontal -
          TvLayout.mainStart * scale;

      await pumpScreen(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: ListenableBuilder(
              listenable: hub,
              builder: (context, _) {
                final strings = context.t.serverSelection;
                final tokens = context.tokens;
                return TvShelf(
                  tiles: [
                    ShelfTile(
                      id: 'auto',
                      name: strings.auto.title,
                      factAt:
                          (_) => (
                            text: strings.auto.allProviders,
                            tone: DeadlineTone.calm,
                            wraps: true,
                          ),
                      icon: tokens.icons.vpnLock,
                      pingMilliseconds: 9999,
                      chosen: true,
                      nameFromData: false,
                    ),
                    ShelfTile(
                      id: 'favourites',
                      name: strings.favourites,
                      factAt:
                          (_) => (
                            text: strings.serverCount(n: 4),
                            tone: DeadlineTone.calm,
                            wraps: false,
                          ),
                      icon: tokens.icons.favourite,
                      chosen: true,
                      nameFromData: false,
                    ),
                    ShelfTile(
                      id: 'manual',
                      name: strings.myOwnServers,
                      factAt:
                          (_) => (
                            text: strings.serverCount(n: 4),
                            tone: DeadlineTone.calm,
                            wraps: false,
                          ),
                      chosen: true,
                      nameFromData: false,
                    ),
                    ShelfTile(
                      id: 'provider',
                      name: _provider,
                      factAt:
                          (_) => (
                            text: strings.serverCount(n: 4),
                            tone: DeadlineTone.calm,
                            wraps: false,
                          ),
                    ),
                  ],
                  hub: hub,
                  width: width,
                  openId: 'auto',
                  holdIndex: 0,
                  addLabel: context.t.accessibility.add,
                  longOk: longOk,
                  liftedId: null,
                  onKeyEvent: (_, _) => KeyEventResult.ignored,
                  onSelect: (_) {},
                  onMenuChanged: (_, _) {},
                );
              },
            ),
          ),
        ),
        mode: mode,
        locale: locale,
        tickersEnabled: true, // The shelf animates when focus moves.
      );

      for (final id in ['auto', 'favourites', 'manual', 'provider']) {
        final tile = find.byKey(ValueKey<Object>(id));
        final spot = TvSpot(TvZone.tile, id);
        hub.go(spot);
        await tester.pump();
        await tester.pump();
        await tester.pump(TvLayout.shelfSlide);
        expect(hub.current, spot);

        final title = find.descendant(
          of: tile,
          matching: find.byType(TvRunningText),
        );
        expect(tester.widget<TvRunningText>(title).running, id == 'provider');
        if (id != 'provider') {
          final paragraph = find.descendant(
            of: title,
            matching: find.byType(RichText),
          );
          expect(
            tester.renderObject<RenderParagraph>(paragraph).didExceedMaxLines,
            isFalse,
          );
        }
        final bounds = tester.getRect(tile);
        expect(
          bounds.size,
          Size(TvLayout.tileWidth * scale, TvLayout.tileHeight * scale),
        );
        expect(
          bounds.right + TvLayout.focusRoom * scale,
          lessThanOrEqualTo(width + 0.01),
        );
      }

      // Auto's caption takes a second line where it does not fit beside the
      // ping, broken at its last space, and stands on the ping's baseline.
      final words = locale.translations.serverSelection.auto.allProviders;
      final breakAt = words.lastIndexOf(' ');
      final whole = find.text(words);
      final lines =
          whole.evaluate().isNotEmpty
              ? [whole]
              : [
                find.text(words.substring(0, breakAt)),
                find.text(words.substring(breakAt + 1)),
              ];
      for (final line in lines) {
        final paragraph = find.descendant(
          of: line,
          matching: find.byType(RichText),
        );
        expect(
          tester.renderObject<RenderParagraph>(paragraph).didExceedMaxLines,
          isFalse,
        );
      }
      expect(
        tester.getRect(lines.last).bottom,
        closeTo(tester.getRect(find.byType(PingBadge)).bottom, 0.01),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
