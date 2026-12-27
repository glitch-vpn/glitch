// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/link_warning.dart';
import 'package:glitch/core/ui/notice_text.dart';

import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/notifications/application/notices.dart';
import 'package:glitch/features/notifications/presentation/notice_card.dart';
import 'package:glitch/features/notifications/presentation/notice_toast.dart';

import '../support/pump_screen.dart';

// K48: a provider's text with its marks (UM20), the address a long press, the
// pointer's rest and the D-pad's focus show before a link opens (UM21, US14,
// TV136), and the warning before it opens: one line, two, and 2.5 with a
// scroll (UM22, UM23, US15, US16), on the television a screen with the QR code
// (TV137, TV138). The text and the addresses are made up. The text stands in
// the centre's own card.

const _statusAddress = 'https://glitch-vpn.github.io/status/2026-12-04';

const _markedText =
    'We move the **Frankfurt** exit to new hardware on _Friday_. Read the '
    '[status page]($_statusAddress) first; ***all*** servers there stay on.';

const _shortAddress = 'https://status.example.net/a';
const _twoLinesAddress =
    'https://status.example.net/incidents/2026/frankfurt-exit';
const _lookalikeAddress =
    'https://glitch-vpn.github.io.example-login.net/account/verify/session/'
    'abcdefghijklmnopqrstuvwxyz0123456789/abcdefghijklmnopqrstuvwxyz012345678'
    '9/continue?return=https%3A%2F%2Fglitch-vpn.github.io%2Fdocs&token=0123456'
    '789abcdef0123456789abcdef0123456789abcdef';

void main() {
  setUpAll(loadAppFonts);

  Widget card({ShellMode? mode}) => framed(
    Builder(
      builder: (context) {
        final tokens = context.tokens;
        return Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              tokens.metrics.spacingMd,
              96 * tokens.metrics.scale,
              tokens.metrics.spacingMd,
              tokens.metrics.spacingMd,
            ),
            child: SizedBox(
              width: 358 * tokens.metrics.scale,
              child: ProviderScope(
                overrides: [
                  noticeMomentProvider.overrideWithValue(
                    DateTime.utc(2026, 8, 5, 12),
                  ),
                ],
                // The page's Material is what a card draws its text on.
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      NoticeCard(
                        entry: NoticeEntry(
                          noticeId: 1,
                          kind: NoticeKind.announcement,
                          providerName: 'SecureNet VPN',
                          text: _markedText,
                          arrivedAt: DateTime.utc(2026, 8, 5, 11, 48),
                          unread: true,
                        ),
                        pulses: false,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );

  for (final variant in goldenVariants.entries) {
    testWidgets('notice text ${variant.key}', (tester) async {
      await pumpScreen(tester, card(), variant: variant.value);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/notice_links_text_mobile_${variant.key}.png',
        ),
      );
    });

    // Design golden: UM21 goldens/notice_links_pressed_mobile
    testWidgets('a long press on a link ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        card(),
        variant: variant.value,
        tickersEnabled: true,
      );
      final press = await tester.startGesture(_linkOnScreen(tester));
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
      await press.up();
      await pumpFrames(tester, frames: 4);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/notice_links_pressed_mobile_${variant.key}.png',
        ),
      );
    });

    // Design golden: US14 goldens/notice_links_hover_simple
    testWidgets('the pointer on a link ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        card(),
        mode: ShellMode.desktopSimple,
        variant: variant.value,
        tickersEnabled: true,
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(_linkOnScreen(tester));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
      await tester.pump(GlitchMenuAnchor.appearDuration);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/notice_links_hover_simple_${variant.key}.png',
        ),
      );
    });

    for (final shell in [ShellMode.mobile, ShellMode.desktopSimple]) {
      final name = shell == ShellMode.mobile ? 'mobile' : 'simple';
      for (final (state, address) in [
        // Design golden: UM22 goldens/link_warning_short_mobile
        ('short', _shortAddress),
        ('two', _twoLinesAddress),
        // Design golden: UM23 goldens/link_warning_long_mobile
        ('long', _lookalikeAddress),
      ]) {
        testWidgets('warning $state $name ${variant.key}', (tester) async {
          await _raise(tester, address, shell, variant.value);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/link_warning_${state}_${name}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }

  // K46's push toast with a provider's marked text, which shows plain.
  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      testWidgets('push toast ${shell.key} ${variant.key}', (tester) async {
        await pumpScreen(
          tester,
          framed(const SizedBox.expand(key: Key('toast-body'))),
          mode: shell.value,
          variant: variant.value,
          tickersEnabled: true,
        );
        showNoticeToast(
          tester.element(find.byKey(const Key('toast-body'))),
          type: GlitchToastType.info,
          title: 'SecureNet VPN',
          text: _markedText,
          openCentre: () {},
        );
        await pumpFrames(tester, frames: 6);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/notice_toast_${shell.key}_${variant.key}.png',
          ),
        );
      });
    }
  }

  for (final variant in goldenTelevisionVariants.entries) {
    testWidgets('push toast television ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(const SizedBox.expand(key: Key('toast-body'))),
        mode: ShellMode.television,
        variant: variant.value,
        tickersEnabled: true,
      );
      showNoticeToast(
        tester.element(find.byKey(const Key('toast-body'))),
        type: GlitchToastType.info,
        title: 'SecureNet VPN',
        text: _markedText,
        openCentre: () {},
      );
      await pumpFrames(tester, frames: 6);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/notice_toast_television_${variant.key}.png'),
      );
    });

    // Design golden: TV136 goldens/notice_links_focus_television
    testWidgets('the D-pad on a link ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        card(),
        mode: ShellMode.television,
        variant: variant.value,
        tickersEnabled: true,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      await tester.pump(GlitchMenuAnchor.appearDuration);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/notice_links_focus_television_${variant.key}.png',
        ),
      );
    });

    // Design golden: TV137 goldens/link_warning_television
    testWidgets('television screen ${variant.key}', (tester) async {
      await _raise(
        tester,
        _lookalikeAddress,
        ShellMode.television,
        variant.value,
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/link_warning_television_${variant.key}.png'),
      );
    });

    // Design golden: TV138 goldens/link_warning_television_scrolled
    testWidgets('television screen scrolled ${variant.key}', (tester) async {
      await _raise(
        tester,
        _lookalikeAddress,
        ShellMode.television,
        variant.value,
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pump();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/link_warning_television_scrolled_${variant.key}.png',
        ),
      );
    });
  }
}

/// The status page link in the marked text, found by where the paragraph
/// lays it out.
Offset _linkOnScreen(WidgetTester tester) {
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(
      of: find.byType(NoticeText),
      matching: find.byType(RichText),
    ),
  );
  const start =
      'We move the Frankfurt exit to new hardware on Friday. Read the ';
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: start.length, extentOffset: start.length + 11),
  );
  return paragraph.localToGlobal(boxes.first.toRect().center);
}

Future<void> _raise(
  WidgetTester tester,
  String address,
  ShellMode mode,
  ThemeVariant variant,
) async {
  await pumpScreen(
    tester,
    framed(
      Builder(
        builder:
            (context) => Center(
              child: TextButton(
                onPressed: () => showLinkWarning(context, address),
                child: const Text('raise'),
              ),
            ),
      ),
    ),
    mode: mode,
    variant: variant,
    tickersEnabled: true,
  );
  await tester.tap(find.text('raise'));
  await tester.pumpAndSettle();
}
