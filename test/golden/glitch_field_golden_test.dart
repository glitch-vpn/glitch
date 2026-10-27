// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/core/ui/keyboard_focus.dart';

import '../support/pump_screen.dart';

/// One state of the card's column: what the caller passes, plus the two states
/// a field owns itself and a golden has to drive — hover and focus.
class _Cell {
  const _Cell({
    this.text = '',
    this.tone = GlitchFieldTone.none,
    this.message,
    this.enabled = true,
    this.hovered = false,
    this.focused = false,
  });

  final String text;
  final GlitchFieldTone tone;
  final String? message;
  final bool enabled;
  final bool hovered;
  final bool focused;
}

/// A column of one field type in the states F2 draws for it, 358 wide as a
/// phone sheet holds it.
class _Column {
  const _Column(
    this.name,
    this.type,
    this.cells, {
    this.placeholder,
    this.compact = false,
    this.singleLine = false,
    this.messageLine = true,
    required this.height,
  });

  final String name;
  final GlitchFieldType type;
  final List<_Cell> cells;
  final String? placeholder;
  final bool compact;
  final bool singleLine;
  final bool messageLine;

  /// The frame's height: the column and its 16 margins.
  final double height;
}

const _geoUrl = 'https://cdn.example.com/geodata/releases/latest/geoip.dat';

const _columns = [
  _Column(
    'app_input',
    GlitchFieldType.appInput,
    [
      _Cell(),
      _Cell(hovered: true),
      _Cell(text: 'netf', focused: true),
      _Cell(text: 'youtube.com'),
      _Cell(
        text: 'youtube.com',
        tone: GlitchFieldTone.warning,
        message: 'Already in another list',
      ),
      _Cell(
        text: 'google',
        tone: GlitchFieldTone.error,
        message: 'Enter a valid domain',
      ),
      _Cell(enabled: false),
    ],
    placeholder: 'Enter a site URL',
    height: 470,
  ),
  _Column(
    'search',
    GlitchFieldType.search,
    [
      _Cell(),
      _Cell(hovered: true),
      _Cell(text: 'Amst', focused: true),
      _Cell(text: 'Amst'),
      _Cell(enabled: false),
    ],
    placeholder: 'Search servers by name, protocol or country',
    height: 280,
  ),
  _Column(
    'search_compact',
    GlitchFieldType.search,
    [
      _Cell(),
      _Cell(hovered: true),
      _Cell(text: 'Amst', focused: true),
      _Cell(text: 'Amst'),
      _Cell(enabled: false),
    ],
    placeholder: 'Search',
    compact: true,
    height: 240,
  ),
  _Column('rename', GlitchFieldType.rename, [
    _Cell(text: 'Pixel 8'),
    _Cell(text: 'Pixel 8', hovered: true),
    _Cell(text: 'Pixel 8', focused: true, message: '7/13'),
    _Cell(text: 'Work laptop', tone: GlitchFieldTone.warning, message: '13/13'),
    _Cell(tone: GlitchFieldTone.error, message: 'The name cannot be empty'),
    _Cell(text: 'Pixel 8', enabled: false),
  ], height: 410),
  _Column(
    'code',
    GlitchFieldType.code,
    [
      _Cell(),
      _Cell(hovered: true),
      _Cell(text: 'k7f3-9', focused: true),
      _Cell(text: 'k7f3-92md', tone: GlitchFieldTone.valid),
      _Cell(
        text: 'k7f3-92mx',
        tone: GlitchFieldTone.error,
        message: 'Invalid code',
      ),
      _Cell(text: 'k7f3-92md', enabled: false),
    ],
    placeholder: 'Enter the recovery code',
    height: 410,
  ),
  _Column(
    'config',
    GlitchFieldType.config,
    [
      _Cell(),
      _Cell(hovered: true),
      _Cell(text: 'https://spellbox.io/su', focused: true),
      _Cell(
        text:
            '[Interface]\nPrivateKey = qL9c\nAddress = 10.8.0.2/32\n[Peer]\n...',
        tone: GlitchFieldTone.valid,
      ),
      _Cell(
        text: 'http://spellbox.io/sub/8f3ac91e',
        tone: GlitchFieldTone.warning,
        message: 'insecure http link',
      ),
      _Cell(
        text: 'htps://spellbox.io/sub/8f3ac91e',
        tone: GlitchFieldTone.error,
        message: 'This link could not be read',
      ),
      _Cell(text: 'https://spellbox.io/sub/8f3ac91e2b7d', enabled: false),
    ],
    placeholder: 'Paste config or subscription link',
    height: 540,
  ),
  _Column(
    'config_one_line',
    GlitchFieldType.config,
    [
      _Cell(text: _geoUrl),
      _Cell(text: _geoUrl, hovered: true),
      _Cell(text: _geoUrl, focused: true),
      _Cell(text: 'https://cdn.example.com/geoip.dat'),
      _Cell(),
      _Cell(text: _geoUrl, enabled: false),
    ],
    placeholder: 'Paste a geo file address',
    height: 280,
    singleLine: true,
    messageLine: false,
  ),
];

void main() {
  setUpAll(loadAppFonts);

  for (final column in _columns) {
    for (final variant in goldenVariants.entries) {
      testWidgets('glitch field ${column.name} ${variant.key}', (tester) async {
        final controllers = [
          for (final cell in column.cells)
            TextEditingController(text: cell.text),
        ];
        final focusNodes = [for (final _ in column.cells) FocusNode()];
        addTearDown(() {
          for (final controller in controllers) {
            controller.dispose();
          }
          for (final node in focusNodes) {
            node.dispose();
          }
        });

        await pumpScreen(
          tester,
          framed(
            Builder(
              builder: (context) {
                final metrics = context.tokens.metrics;

                return Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: EdgeInsets.all(metrics.spacingMd),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        for (final (index, cell) in column.cells.indexed) ...[
                          if (index > 0) SizedBox(height: metrics.spacingXs),
                          GlitchField(
                            key: ValueKey(index),
                            type: column.type,
                            controller: controllers[index],
                            focusNode: focusNodes[index],
                            placeholder: column.placeholder,
                            tone: cell.tone,
                            message: cell.message,
                            messageLine: column.messageLine,
                            enabled: cell.enabled,
                            compact: column.compact,
                            singleLine: column.singleLine,
                            onChanged: (_) {},
                            onSubmitted: (_) {},
                            onCancelled: () {},
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          size: Size(390, column.height),
          variant: variant.value,
          // The focused field's caret blinks for ever, which `pumpAndSettle`
          // would wait on; the ring's transition needs live tickers.
          settle: false,
          tickersEnabled: true,
        );

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        for (final (index, cell) in column.cells.indexed) {
          final target = find.byKey(ValueKey(index));
          if (cell.hovered) {
            await mouse.moveTo(tester.getTopLeft(target) + const Offset(8, 8));
          }
          if (cell.focused) {
            if (column.singleLine) {
              await tester.tap(target);
            } else {
              focusNodes[index].requestFocus();
            }
          }
        }
        // F6 draws its focused state as the keyboard reaches it; a tap above
        // would otherwise hide the look.
        GlitchFocusVisibility.instance.onKey(
          const KeyDownEvent(
            physicalKey: PhysicalKeyboardKey.tab,
            logicalKey: LogicalKeyboardKey.tab,
            timeStamp: Duration.zero,
          ),
        );
        addTearDown(GlitchFocusVisibility.instance.reset);
        // A focus and a hover each take a frame to reach the field's state.
        await pumpFrames(tester, frames: 6);

        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/glitch_field_${column.name}_${variant.key}.png',
          ),
        );
      });
    }
  }
}
