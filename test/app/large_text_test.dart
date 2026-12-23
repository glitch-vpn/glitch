// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glyph_slot.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/features/settings/presentation/about_tab.dart';
import 'package:glitch/features/settings/presentation/app_update_row.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/first_run_host.dart';
import '../support/play_home_harness.dart';
import '../support/pump_screen.dart';
import '../support/small_phone.dart';

// A Redmi at the largest display size, with text a person has enlarged.
const _size = Size(320, 569);
const _bars = FakeViewPadding(top: 24, bottom: 48);

void main() {
  setUpAll(loadAppFonts);

  for (final locale in AppLocale.values) {
    for (final scale in [2.0, 1.3]) {
      final at = '${locale.languageCode}, text $scale';

      void useLargeText(WidgetTester tester) {
        useSystemBars(tester, _bars);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      }

      // German compounds wider than a line at twice the size only.
      final exempt = scale == 2.0 ? _widerThanTheLine : const <String>{};

      testWidgets('the first run opens at its top, words whole, $at', (
        tester,
      ) async {
        useLargeText(tester);
        await pumpFirstRun(
          tester,
          locale: locale,
          size: _size,
          statusBar: false,
        );
        final labels = locale.translations;
        for (final onward in [
          labels.common.skip,
          labels.common.next,
          labels.common.done,
        ]) {
          final scroll = tester.state<ScrollableState>(
            find.byType(Scrollable).first,
          );
          expect(scroll.position.pixels, 0, reason: onward);
          _expectWordsWhole(tester, exempt: exempt);
          scroll.position.jumpTo(scroll.position.maxScrollExtent);
          await tester.pump();
          await tester.tap(find.widgetWithText(GlitchButton, onward));
          await pumpFrames(tester);
        }
        expect(find.byKey(homeReached), findsOneWidget);
      });

      testWidgets('Settings keeps its words whole, $at', (tester) async {
        useLargeText(tester);
        await pumpPlayHome(
          tester,
          locale: locale,
          size: _size,
          destination: ShellDestination.settings,
        );
        _expectWordsWhole(tester, exempt: exempt);
        expectNothingCut(tester, find.byType(SupportGroup));
        expectNothingCut(tester, find.byType(AppUpdateGroup));
      });

      testWidgets('the menus show their rows whole, $at', (tester) async {
        useLargeText(tester);
        for (final rows in _menus(locale.translations)) {
          await pumpScreen(
            tester,
            Scaffold(
              key: ValueKey(rows.join()),
              body: Align(
                alignment: Alignment.topRight,
                child: GlitchOptionsMenu(
                  items: [
                    for (final row in rows)
                      GlitchMenuItem(
                        label: row,
                        icon: Icons.info,
                        onSelected: () {},
                      ),
                  ],
                ),
              ),
            ),
            size: _size,
            locale: locale,
          );
          await tester.tap(find.byType(GlitchOptionsMenu));
          await tester.pumpAndSettle();
          _expectWordsWhole(tester);
          expectNothingCut(tester, find.byType(GlitchMenuPanel));

          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await tester.pump();
          await tester.pump();
          final focused = find.ancestor(
            of: find.text(rows.first),
            matching: find.byType(GlitchMenuRow),
          );
          expect(
            tester.getSize(find.byType(GlitchFocusRing)).height,
            greaterThanOrEqualTo(tester.getSize(focused).height),
          );
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.pumpAndSettle();
        }
      });
    }
  }

  testWidgets('a chevron stays beside a name no line holds, text 1.0', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Scaffold(
        body: GlitchSettingsGroup(
          children: [
            GlitchSettingsRow(
              label: 'flutter_secure_storage_windows_platform_interface',
              trail: GlitchRowTrail.link,
              onTap: () {},
            ),
          ],
        ),
      ),
      size: _size,
    );
    final name = tester.getRect(
      find.text('flutter_secure_storage_windows_platform_interface'),
    );
    final chevron = tester.getRect(find.byType(GlyphSlot));
    expect(chevron.left, greaterThanOrEqualTo(name.right));
    expect(chevron.center.dy, closeTo(name.center.dy, 1));
  });
}

/// The labels of the server's, the provider's, My servers' and the routing
/// group's menus.
List<List<String>> _menus(Translations t) {
  final server = t.serverSelection.serverMenu;
  final group = t.settings.routing.group;
  return [
    [
      server.addFavourite,
      server.removeFavourite,
      server.checkPing,
      t.home.rename,
      server.editConfig,
      t.serverSelection.share,
      t.deviceLink.sendToTv,
      t.home.delete,
    ],
    [
      t.serverSelection.account,
      t.serverSelection.support,
      t.serverSelection.details,
      t.deviceLink.sendToTv,
      t.home.delete,
    ],
    [t.home.rename, t.home.delete],
    [group.rename, group.export, group.delete],
  ];
}

/// German compounds wider than the whole line at twice the size, with no hyphen
/// that helps: no smaller type and no line of their own holds them.
const _widerThanTheLine = {
  'Einstellungsmodus',
  'Oberflächenskalierung',
  'Logo und Verbindungsschaltfläche statisch',
};

/// No line on screen ends inside a word, but for one of [exempt].
void _expectWordsWhole(WidgetTester tester, {Set<String> exempt = const {}}) {
  for (final paragraph in tester.renderObjectList<RenderParagraph>(
    find.byType(RichText),
  )) {
    if (!paragraph.softWrap || paragraph.maxLines == 1) continue;
    final text = paragraph.text.toPlainText();
    if (exempt.contains(text)) continue;
    double? lineTop;
    for (var index = 0; index < text.length; index++) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: index, extentOffset: index + 1),
      );
      if (boxes.isEmpty) continue;
      final top = boxes.first.top;
      final wraps = lineTop != null && top > lineTop + 1;
      lineTop = top;
      if (!wraps) continue;
      // Chinese breaks between any two of its characters.
      if (text.codeUnitAt(index) >= 0x2E80) continue;
      expect(
        text[index - 1],
        anyOf(' ', '-', '/', '\n'),
        reason: '$text, broken before "${text.substring(index)}"',
      );
    }
  }
}
