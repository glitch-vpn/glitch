import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/server_row.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../support/pump_screen.dart';

const _rows = <ServerRowData>[
  ServerRowData(
    name: 'Amsterdam 1',
    protocol: ServerProtocol.vless,
    transport: 'tcp',
    countryCode: 'nl',
    pingMs: 87,
  ),
  ServerRowData(
    name: 'Amsterdam 1',
    protocol: ServerProtocol.vless,
    transport: 'xhttp',
    countryCode: 'nl',
    pingMs: 320,
  ),
  ServerRowData(
    name: 'Amsterdam 1',
    protocol: ServerProtocol.hysteria2,
    countryCode: 'de',
    pingMs: 1200,
  ),
  ServerRowData(
    name: 'Amsterdam 1',
    protocol: ServerProtocol.amneziaWg,
    countryCode: 'fi',
  ),
  ServerRowData(
    name: 'No country here',
    protocol: ServerProtocol.wireguard,
    pingMs: 42,
  ),
];

Color _fill(WidgetTester tester) => decorationOf(tester, ServerRow).color!;

Color _border(WidgetTester tester) =>
    decorationOf(tester, ServerRow).border!.top.color;

void main() {
  setUpAll(loadAppFonts);

  final colors = GlitchColors.of(ThemeVariant.dark);

  for (final variant in goldenVariants.entries) {
    testWidgets('server rows ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(
          Builder(
            builder:
                (context) => Padding(
                  padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final data in _rows) ...[
                        ServerRow(data: data, onTap: () {}),
                        SizedBox(height: context.tokens.metrics.spacingXs),
                      ],
                      ServerRow(
                        data: _rows.first,
                        selected: true,
                        onTap: () {},
                      ),
                      SizedBox(height: context.tokens.metrics.spacingXs),
                      ServerRow(
                        data: _rows.first,
                        enabled: false,
                        unsupportedReason: 'AmneziaWG does not support vless',
                      ),
                    ],
                  ),
                ),
          ),
        ),
        size: const Size(393, 700),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/server_rows_${variant.key}.png'),
      );
    });
  }

  Future<void> pumpRow(WidgetTester tester, {bool selected = false}) =>
      pumpScreen(
        tester,
        Center(
          child: ServerRow(data: _rows.first, selected: selected, onTap: () {}),
        ),
        size: const Size(393, 200),
      );

  group('the surface ladder', () {
    testWidgets('moves one rung on hover and two on press', (tester) async {
      await pumpRow(tester);
      expect(_fill(tester), colors.surface2);

      await hoverOver(tester, find.byType(ServerRow));
      expect(_fill(tester), colors.surface3);

      final press = await tester.startGesture(
        tester.getCenter(find.byType(ServerRow)),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), colors.border);

      await press.up();
      await tester.pumpAndSettle();
    });

    testWidgets('starts a selected row on its accent fill and keeps the '
        'accent border at every rung', (tester) async {
      await pumpRow(tester, selected: true);
      expect(_fill(tester), colors.accentBgYellow);
      expect(_border(tester), colors.accentYellow);

      await hoverOver(tester, find.byType(ServerRow));
      expect(_fill(tester), colors.border);
      expect(_border(tester), colors.accentYellow);

      final press = await tester.startGesture(
        tester.getCenter(find.byType(ServerRow)),
      );
      await tester.pumpAndSettle();
      expect(_fill(tester), colors.border);
      expect(_border(tester), colors.accentYellow);

      await press.up();
      await tester.pumpAndSettle();
    });
  });

  testWidgets('the fills are the whole of the feedback', (tester) async {
    await pumpRow(tester);

    final ink = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(ServerRow),
        matching: find.byType(InkWell),
      ),
    );
    expect(
      ink.overlayColor?.resolve(const {WidgetState.hovered}),
      Colors.transparent,
    );
    expect(
      ink.overlayColor?.resolve(const {WidgetState.pressed}),
      Colors.transparent,
    );
  });
}
