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
}
