// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/connection_info_panel.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  const entries = [
    ConnectionInfoValue('Provider', 'Glitch VPN'),
    ConnectionInfoValue('Server Name', 'Amsterdam 1'),
    ConnectionInfoCountry('Country', 'Netherlands', 'nl'),
    ConnectionInfoProtocol('Protocol', ServerProtocol.vless, 'xhttp'),
  ];

  var toggles = 0;

  Widget panel({
    bool expanded = true,
    List<ConnectionInfoEntry> entries = entries,
  }) => Align(
    alignment: Alignment.topCenter,
    child: ConnectionInfoPanel(
      status: 'Connected',
      emptyMessage: 'Server not selected',
      entries: entries,
      expanded: expanded,
      onToggle: () => toggles++,
    ),
  );

  GlitchTokens tokensOf(WidgetTester tester) =>
      tester.element(find.byType(ConnectionInfoPanel)).tokens;

  Color? cardColor(WidgetTester tester) =>
      decorationOf(tester, ConnectionInfoPanel).color;

  setUp(() => toggles = 0);

  testWidgets('collapsed shows the state and nothing else', (tester) async {
    await pumpScreen(tester, panel(expanded: false));

    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('Provider'), findsNothing);
    expect(find.text('Server not selected'), findsNothing);
  });

  testWidgets('expanded with no entries reports that nothing is selected', (
    tester,
  ) async {
    await pumpScreen(tester, panel(entries: const []));

    expect(find.text('Connected'), findsOneWidget);
    expect(find.text('Server not selected'), findsOneWidget);
    expect(find.text('Provider'), findsNothing);
  });

  testWidgets('expanded with entries lists them instead of the placeholder', (
    tester,
  ) async {
    await pumpScreen(tester, panel());

    expect(find.text('Server not selected'), findsNothing);
    expect(find.text('Provider'), findsOneWidget);
    expect(find.text('Glitch VPN'), findsOneWidget);
    expect(find.text('Netherlands'), findsOneWidget);
  });

  testWidgets('the header icons take their design box and overflow the glyph', (
    tester,
  ) async {
    await pumpScreen(tester, panel(expanded: false));
    final metrics = tokensOf(tester).metrics;
    const icons = AppIcons();

    Size slotOf(IconData icon) => tester.getSize(
      find
          .ancestor(of: find.byIcon(icon), matching: find.byType(SizedBox))
          .first,
    );

    expect(
      slotOf(icons.info),
      const Size(ConnectionInfoPanel.iconBox, ConnectionInfoPanel.iconBox),
    );
    expect(
      slotOf(icons.collapse),
      const Size(
        ConnectionInfoPanel.chevronBox,
        ConnectionInfoPanel.chevronBox,
      ),
    );
    expect(
      tester.getSize(find.byIcon(icons.info)).width,
      metrics.icon(ConnectionInfoPanel.iconSize),
    );
  });

  testWidgets('the header is the tap target', (tester) async {
    await pumpScreen(tester, panel());

    await tester.tap(find.text('Connected'));
    await tester.pumpAndSettle();

    expect(toggles, 1);
  });

  testWidgets('hovering the header fills the card with surface2', (
    tester,
  ) async {
    await pumpScreen(tester, panel(expanded: false));
    expect(cardColor(tester), tokensOf(tester).colors.surface);

    await hoverOver(tester, find.text('Connected'));

    expect(cardColor(tester), tokensOf(tester).colors.surface2);
  });

  testWidgets('pressing the header fills the card with surface3', (
    tester,
  ) async {
    await pumpScreen(tester, panel(expanded: false));

    final press = await tester.startGesture(
      tester.getCenter(find.text('Connected')),
    );
    await tester.pumpAndSettle();
    expect(cardColor(tester), tokensOf(tester).colors.surface3);

    await press.up();
    await tester.pumpAndSettle();
    expect(cardColor(tester), tokensOf(tester).colors.surface);
  });
}
