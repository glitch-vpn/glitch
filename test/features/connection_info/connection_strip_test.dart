// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_strip.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final longName = List.filled(40, 'Amsterdam').join(' ');

  ConnectionInfo info(String name) => ConnectionInfo(
    phase: ConnectionPhase.connected,
    node: LiveNode(
      name: name,
      countryCode: 'nl',
      protocol: ServerProtocol.vless,
      rawLink: 'vless://uuid@fasgot.example.com:443',
      transport: 'xhttp',
    ),
    stats: VpnStats.now(4404019, 439398, 23 * 60000 + 58000),
    ipv4: const AddressReported('198.51.100.43'),
    ipv6: const AddressReported('2001:db8:381:76cb::'),
  );

  Future<void> pump(WidgetTester tester, String name, {double width = 1124}) =>
      pumpScreen(
        tester,
        const ConnectionStrip(),
        mode: ShellMode.desktopAdvanced,
        size: Size(width, 40),
        overrides: [
          connectionInfoProvider(
            ConnectionSelection.none,
          ).overrideWithValue(info(name)),
        ],
      );

  Finder nameText(String name) => find.text(name);

  testWidgets('a long name takes all the width the strip gains', (
    tester,
  ) async {
    await pump(tester, longName);
    final narrow = tester.getSize(nameText(longName)).width;
    final figures = tester.getRect(find.text('198.51.100.43')).size;

    await pump(tester, longName, width: 1324);

    expect(tester.getSize(nameText(longName)).width - narrow, 200);
    expect(tester.getRect(find.text('198.51.100.43')).size, figures);
  });

  testWidgets('a name that does not fit ends in an ellipsis', (tester) async {
    await pump(tester, longName);

    final text = tester.widget<Text>(nameText(longName));
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.maxLines, 1);
  });

  testWidgets('the whole name is in a tooltip', (tester) async {
    await pump(tester, longName);

    final tooltip = find.ancestor(
      of: nameText(longName),
      matching: find.byType(Tooltip),
    );
    expect(tooltip, findsOneWidget);
    expect(tester.widget<Tooltip>(tooltip).message, longName);
  });

  testWidgets('the whole name is selectable', (tester) async {
    await pump(tester, longName);

    expect(
      find.ancestor(
        of: nameText(longName),
        matching: find.byType(SelectionArea),
      ),
      findsOneWidget,
    );
  });
}
