// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch/features/connection_info/presentation/connection_strip.dart';
import 'package:glitch/i18n/translations.g.dart';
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
      rawLink: 'vless://uuid@amsterdam1.example.net:443',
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
          statusModeProvider.overrideWithValue(ConnectionMode.vpn),
          connectionInfoProvider(
            ConnectionSelection.none,
          ).overrideWithValue(info(name)),
        ],
      );

  testWidgets('a long name takes all the width the strip gains', (
    tester,
  ) async {
    await pump(tester, longName);
    final narrow = tester.getSize(find.text(longName)).width;
    final figures = tester.getRect(find.text('198.51.100.43')).size;

    await pump(tester, longName, width: 1324);

    expect(tester.getSize(find.text(longName)).width - narrow, 200);
    expect(tester.getRect(find.text('198.51.100.43')).size, figures);
  });

  testWidgets('a name that does not fit ends in an ellipsis', (tester) async {
    await pump(tester, longName);

    final text = tester.widget<Text>(find.text(longName));
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.maxLines, 1);
  });

  testWidgets('the whole name is in a tooltip', (tester) async {
    await pump(tester, longName);

    final tooltip = find.ancestor(
      of: find.text(longName),
      matching: find.byType(Tooltip),
    );
    expect(tooltip, findsOneWidget);
    expect(tester.widget<Tooltip>(tooltip).message, longName);
  });

  testWidgets('the whole name is selectable', (tester) async {
    await pump(tester, longName);

    expect(
      find.ancestor(
        of: find.text(longName),
        matching: find.byType(SelectionArea),
      ),
      findsOneWidget,
    );
  });

  group('at the window minimum width', () {
    // The advanced body, 1180 less the rail, is as narrow as the strip gets.
    const narrowest = Size(1124, 40);
    final worstStats = VpnStats.now(
      9999999999999,
      9999999999999,
      99 * 3600000 + 59 * 60000 + 59000,
    );

    Future<void> pumpWorst(
      WidgetTester tester,
      AppLocale locale, {
      required ConnectionPhase phase,
      required AddressReading ipv4,
      required AddressReading ipv6,
    }) => pumpScreen(
      tester,
      const ConnectionStrip(),
      mode: ShellMode.desktopAdvanced,
      size: narrowest,
      locale: locale,
      overrides: [
        connectionInfoProvider(ConnectionSelection.none).overrideWithValue(
          ConnectionInfo(
            phase: phase,
            node: LiveNode(
              name: longName,
              countryCode: 'nl',
              protocol: ServerProtocol.hysteria2,
              rawLink: 'hysteria2://uuid@amsterdam1.example.net:443',
              transport: 'splithttp',
            ),
            stats: worstStats,
            ipv4: ipv4,
            ipv6: ipv6,
          ),
        ),
      ],
    );

    for (final locale in AppLocale.values) {
      for (final phrase in AddressPhrase.values) {
        testWidgets('${locale.languageTag} holds ${phrase.name} phrases', (
          tester,
        ) async {
          await pumpWorst(
            tester,
            locale,
            phase: ConnectionPhase.connected,
            ipv4: AddressUnavailable(phrase),
            ipv6: AddressUnavailable(phrase),
          );

          expect(tester.takeException(), isNull);
        });
      }

      testWidgets('${locale.languageTag} holds a full IPv6 address', (
        tester,
      ) async {
        await pumpWorst(
          tester,
          locale,
          phase: ConnectionPhase.connected,
          ipv4: const AddressReported('255.255.255.255'),
          ipv6: const AddressReported(
            '2001:0db8:85a3:0000:0000:8a2e:0370:7334',
          ),
        );

        expect(tester.takeException(), isNull);
      });
    }
  });
}
