// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/badges/protocol_line.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('writes the protocol and its transport after a space', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Center(
        child: ProtocolLine(protocol: ServerProtocol.vless, transport: 'xhttp'),
      ),
    );

    expect(find.text('vless xhttp', findRichText: true), findsOneWidget);
    expect(find.textContaining('•', findRichText: true), findsNothing);
  });

  testWidgets('colours the protocol and mutes the transport', (tester) async {
    await pumpScreen(
      tester,
      const Center(
        child: ProtocolLine(protocol: ServerProtocol.vless, transport: 'xhttp'),
      ),
    );

    final colors = tester.element(find.byType(ProtocolLine)).tokens.colors;
    final span = tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan;
    expect(span.style!.color, colors.accentBlue);
    expect((span.children!.last as TextSpan).style!.color, colors.mutedFg);
  });

  testWidgets('leaves the transport out when there is none', (tester) async {
    await pumpScreen(
      tester,
      const Center(child: ProtocolLine(protocol: ServerProtocol.amneziaWg)),
    );

    expect(find.text('awg', findRichText: true), findsOneWidget);
  });

  testWidgets('colours a protocol by its transport family', (tester) async {
    await pumpScreen(tester, const SizedBox());
    final colors = tester.element(find.byType(SizedBox).first).tokens.colors;

    for (final protocol in [
      ServerProtocol.vless,
      ServerProtocol.vmess,
      ServerProtocol.trojan,
      ServerProtocol.anytls,
    ]) {
      expect(protocolAccent(colors, protocol), colors.accentBlue);
    }
    for (final protocol in [ServerProtocol.hysteria2, ServerProtocol.tuic]) {
      expect(protocolAccent(colors, protocol), colors.accentGreen);
    }
    for (final protocol in [
      ServerProtocol.wireguard,
      ServerProtocol.amneziaWg,
    ]) {
      expect(protocolAccent(colors, protocol), colors.accentYellow);
    }
    expect(
      protocolAccent(colors, ServerProtocol.shadowsocks),
      colors.strongMuted,
    );
  });

  group('the unencrypted mark', () {
    Future<void> pumpLine(
      WidgetTester tester,
      ServerProtocol protocol,
      String rawLink, {
      bool compact = false,
    }) => pumpScreen(
      tester,
      Center(
        child: ProtocolLine(
          protocol: protocol,
          rawLink: rawLink,
          compact: compact,
        ),
      ),
    );

    testWidgets('marks a socks proxy', (tester) async {
      await pumpLine(tester, ServerProtocol.socks, 'socks5://h:1080');

      expect(find.text('socks', findRichText: true), findsOneWidget);
      expect(find.text('unencrypted'), findsOneWidget);
      expect(find.byType(UnencryptedMark), findsOneWidget);
    });

    testWidgets('marks an http proxy', (tester) async {
      await pumpLine(tester, ServerProtocol.http, 'http://h:8080');

      expect(find.text('http', findRichText: true), findsOneWidget);
      expect(find.text('unencrypted'), findsOneWidget);
    });

    testWidgets('reads an https proxy as https, in the TLS colour, unmarked', (
      tester,
    ) async {
      await pumpLine(tester, ServerProtocol.http, 'https://h:443');

      final colors = tester.element(find.byType(ProtocolLine)).tokens.colors;
      final span = tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan;
      expect(find.text('https', findRichText: true), findsOneWidget);
      expect(span.style!.color, colors.accentBlue);
      expect(find.byType(UnencryptedMark), findsNothing);
    });

    testWidgets('leaves other protocols unmarked', (tester) async {
      await pumpLine(tester, ServerProtocol.shadowsocks, 'ss://x@h:1');

      expect(find.byType(UnencryptedMark), findsNothing);
    });

    testWidgets('draws the glyph alone, with the word as its tooltip, when '
        'compact', (tester) async {
      await pumpLine(
        tester,
        ServerProtocol.socks,
        'socks5://h:1080',
        compact: true,
      );

      expect(find.text('unencrypted'), findsNothing);
      expect(find.byTooltip('unencrypted'), findsOneWidget);
    });

    testWidgets('marks an http line that has no link', (tester) async {
      await pumpScreen(
        tester,
        const Center(child: ProtocolLine(protocol: ServerProtocol.http)),
      );

      expect(find.byType(UnencryptedMark), findsOneWidget);
    });
  });
}
