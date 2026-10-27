// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';

import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  // A test that taps, hovers or opens a menu runs with `tickersEnabled: true`:
  // under muted tickers the ripple and the fill transitions freeze wherever the
  // frame caught them, which no image can pin.

  const controlsFrame = Size(390, 420);
  const statesFrame = Size(390, 180);
  const outboundFrame = Size(390, 320);

  Widget column(List<Widget> children) => framed(
    Builder(
      builder:
          (context) => Padding(
            padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: context.tokens.metrics.spacingMd,
              children: children,
            ),
          ),
    ),
  );

  GlitchSegmented<String> segmented(
    List<GlitchSegment<String>> options,
    String selected, {
    double height = GlitchSegmented.compactHeight,
    bool fill = false,
    bool enabled = true,
    bool code = false,
    double itemWidth = GlitchSegmented.defaultItemWidth,
  }) => GlitchSegmented<String>(
    options: options,
    selected: selected,
    onSelected: (_) {},
    height: height,
    fill: fill,
    enabled: enabled,
    code: code,
    itemWidth: itemWidth,
  );

  const mode = [
    GlitchSegment(value: 'standard', label: 'Standard'),
    GlitchSegment(value: 'advanced', label: 'Advanced'),
  ];
  const engine = [
    GlitchSegment(value: 'auto', label: 'AUTO'),
    GlitchSegment(value: 'xray', label: 'XRAY-CORE'),
    GlitchSegment(value: 'mihomo', label: 'MIHOMO', disabled: true),
    GlitchSegment(value: 'awg', label: 'AMNEZIA-WG'),
  ];
  const strategy = [
    GlitchSegment(value: 'asis', label: 'AsIs'),
    GlitchSegment(value: 'ipifnonmatch', label: 'IPIfNonMatch'),
    GlitchSegment(value: 'ipondemand', label: 'IPOnDemand'),
  ];

  for (final variant in goldenVariants.entries) {
    testWidgets('segmented controls ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        column([
          segmented(mode, 'standard', itemWidth: 104),
          segmented(engine, 'auto'),
          segmented(engine, 'xray', enabled: false),
          segmented(strategy, 'ipifnonmatch', code: true, itemWidth: 0),
          segmented(mode, 'advanced', fill: true),
          segmented(mode, 'standard', height: 40, itemWidth: 104),
        ]),
        size: controlsFrame,
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/glitch_segmented_${variant.key}.png'),
      );
    });

    testWidgets('segmented hover and press ${variant.key}', (tester) async {
      // The keyboard reaches a segment of the first row, a mouse hovers one of
      // the second and a finger holds one of the third; the selected segment
      // stays picked under any of them.
      await pumpScreen(
        tester,
        column([
          segmented(engine, 'auto'),
          segmented(engine, 'auto'),
          segmented(engine, 'auto'),
        ]),
        size: statesFrame,
        variant: variant.value,
        tickersEnabled: true,
      );

      await hoverOver(tester, find.text('XRAY-CORE').at(1));
      final finger = await tester.startGesture(
        tester.getCenter(find.text('AMNEZIA-WG').at(2)),
      );
      addTearDown(finger.cancel);
      // A pointer down hides the ring, so the keyboard comes last.
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/glitch_segmented_states_${variant.key}.png'),
      );
    });

    testWidgets('outbound segmented ${variant.key}', (tester) async {
      GlitchOutboundSegmented<String> outbounds(
        String? selected, {
        bool withReject = true,
        double height = GlitchOutboundSegmented.defaultHeight,
      }) => GlitchOutboundSegmented<String>(
        selected: selected,
        onSelected: (_) {},
        height: height,
        options: [
          if (withReject)
            const GlitchOutboundOption(
              value: 'reject',
              label: 'reject',
              tone: GlitchOutboundTone.reject,
            ),
          const GlitchOutboundOption(
            value: 'direct',
            label: 'direct',
            tone: GlitchOutboundTone.direct,
          ),
          const GlitchOutboundOption(
            value: 'proxy',
            label: 'proxy',
            tone: GlitchOutboundTone.proxy,
          ),
        ],
      );

      await pumpScreen(
        tester,
        column([
          outbounds('reject'),
          outbounds('direct'),
          outbounds('proxy'),
          outbounds(null),
          outbounds('proxy', withReject: false),
          const Row(
            spacing: 8,
            children: [
              GlitchOutboundChip(
                tone: GlitchOutboundTone.reject,
                label: 'reject',
              ),
              GlitchOutboundChip(
                tone: GlitchOutboundTone.direct,
                label: 'direct',
              ),
              GlitchOutboundChip(
                tone: GlitchOutboundTone.proxy,
                label: 'proxy',
              ),
            ],
          ),
          outbounds('direct', height: 32),
        ]),
        size: outboundFrame,
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/glitch_outbound_segmented_${variant.key}.png',
        ),
      );
    });
  }
}
