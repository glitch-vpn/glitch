// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';

import '../support/pump_screen.dart';

/// F1's card: every type in every state, each in the size the card draws it.
/// «copied» is drawn only where the card draws it, on the icon buttons and on
/// the compact secondary that carries a copy icon.
const _states = GlitchButtonState.values;

const _cellWidth = 144.0;
const _nameWidth = 176.0;
const _rowHeight = 64.0;

/// The padding on every side, the caption row, and a row per type.
const _framePadding = 24.0;
final _frame = Size(
  2 * _framePadding + _nameWidth + _cellWidth * _states.length,
  2 * _framePadding + _rowHeight * (_rows.length + 1),
);

typedef _Specimen =
    GlitchButton Function(BuildContext context, GlitchButtonState state);

class _Row {
  const _Row(this.name, this.specimen, {this.drawsCopied = false});

  final String name;
  final _Specimen specimen;
  final bool drawsCopied;
}

final _rows = <_Row>[
  _Row(
    'primary',
    (context, state) => GlitchButton.primary(
      label: 'Connect',
      icon: context.tokens.icons.add,
      onPressed: () {},
      forcedState: state,
    ),
  ),
  _Row(
    'secondary',
    (context, state) => GlitchButton.secondary(
      label: 'Copy all',
      icon: context.tokens.icons.copy,
      onPressed: () {},
      forcedState: state,
    ),
  ),
  _Row(
    'secondary-icon',
    (context, state) => GlitchButton.secondaryIcon(
      icon: context.tokens.icons.copy,
      semanticLabel: 'Copy',
      onPressed: () {},
      forcedState: state,
    ),
    drawsCopied: true,
  ),
  _Row(
    'danger',
    (context, state) => GlitchButton.danger(
      label: 'Remove',
      onPressed: () {},
      forcedState: state,
    ),
  ),
  _Row(
    'icon-btn',
    (context, state) => GlitchButton.icon(
      icon: context.tokens.icons.copy,
      semanticLabel: 'Copy',
      onPressed: () {},
      forcedState: state,
    ),
    drawsCopied: true,
  ),
  _Row(
    'link',
    (context, state) => GlitchButton.link(
      label: 'Browse…',
      onPressed: () {},
      forcedState: state,
    ),
  ),
  _Row(
    'link · external',
    (context, state) => GlitchButton.link(
      label: 'Pricing',
      external: true,
      onPressed: () {},
      forcedState: state,
    ),
  ),
  _Row(
    'link · icon',
    (context, state) => GlitchButton.link(
      label: 'Add address',
      icon: context.tokens.icons.add,
      onPressed: () {},
      forcedState: state,
    ),
  ),
  _Row(
    'primary · compact',
    (context, state) => GlitchButton.primary(
      label: 'Reconnect',
      size: GlitchButtonSize.compact,
      onPressed: () {},
      forcedState: state,
    ),
  ),
  _Row(
    'secondary · compact',
    (context, state) => GlitchButton.secondary(
      label: 'Copy JSON',
      icon: context.tokens.icons.copy,
      size: GlitchButtonSize.compact,
      onPressed: () {},
      forcedState: state,
    ),
    drawsCopied: true,
  ),
  _Row(
    'danger · compact',
    (context, state) => GlitchButton.danger(
      label: 'Remove',
      size: GlitchButtonSize.compact,
      onPressed: () {},
      forcedState: state,
    ),
  ),
];

Widget _card() => framed(
  Builder(
    builder: (context) {
      final tokens = context.tokens;
      final caption = tokens.typography.codeS.copyWith(
        color: tokens.colors.mutedFg,
      );

      Widget cell(Widget child) => SizedBox(
        width: _cellWidth,
        height: _rowHeight,
        child: Align(alignment: Alignment.centerLeft, child: child),
      );

      return Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: EdgeInsets.all(tokens.metrics.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const SizedBox(width: _nameWidth),
                  for (final state in _states)
                    SizedBox(
                      width: _cellWidth,
                      child: Text(state.name, style: caption),
                    ),
                ],
              ),
              for (final row in _rows)
                Row(
                  children: [
                    SizedBox(
                      width: _nameWidth,
                      child: Text(row.name, style: caption),
                    ),
                    for (final state in _states)
                      cell(
                        state == GlitchButtonState.copied && !row.drawsCopied
                            ? const SizedBox.shrink()
                            : row.specimen(context, state),
                      ),
                  ],
                ),
            ],
          ),
        ),
      );
    },
  ),
);

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('glitch buttons ${variant.key}', (tester) async {
      await pumpScreen(tester, _card(), size: _frame, variant: variant.value);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/glitch_button_${variant.key}.png'),
      );
    });
  }
}
