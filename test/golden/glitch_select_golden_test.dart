// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_select.dart';

import '../support/pump_screen.dart';

const _options = [
  (value: 'asis', label: 'AsIs'),
  (value: 'ifnonmatch', label: 'IpIfNonMatch'),
  (value: 'ondemand', label: 'IpOnDemand'),
];

Widget _select({
  String value = 'asis',
  ValueChanged<String>? onChanged,
  bool compact = false,
  Key? key,
}) => GlitchSelect<String>(
  key: key,
  value: value,
  options: _options,
  onChanged: onChanged,
  compact: compact,
);

void main() {
  setUpAll(loadAppFonts);

  const statesFrame = Size(358, 280);
  const openFrame = Size(358, 240);

  // Hover and the open panel are interaction states, so these run with live
  // tickers: muted, the fill transition freezes where the frame caught it.
  for (final variant in goldenVariants.entries) {
    testWidgets('select states ${variant.key}', (tester) async {
      const hovered = Key('hovered-select');
      await pumpScreen(
        tester,
        framed(
          Builder(
            builder:
                (context) => Padding(
                  padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: context.tokens.metrics.spacingMd,
                    children: [
                      _select(onChanged: (_) {}),
                      _select(key: hovered, onChanged: (_) {}),
                      _select(value: 'ifnonmatch'),
                      _select(onChanged: (_) {}, compact: true),
                      _select(compact: true),
                    ],
                  ),
                ),
          ),
        ),
        size: statesFrame,
        variant: variant.value,
        tickersEnabled: true,
      );

      await hoverOver(tester, find.byKey(hovered));

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/glitch_select_states_${variant.key}.png'),
      );
    });

    testWidgets('select open ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Builder(
            builder:
                (context) => Padding(
                  padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: _select(value: 'ifnonmatch', onChanged: (_) {}),
                  ),
                ),
          ),
        ),
        size: openFrame,
        variant: variant.value,
        tickersEnabled: true,
      );

      await tester.tap(find.byType(GlitchSelect<String>));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/glitch_select_open_${variant.key}.png'),
      );
    });
  }
}
