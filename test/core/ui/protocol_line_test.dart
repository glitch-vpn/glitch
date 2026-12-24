// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/badges/protocol_line.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/i18n/translations.g.dart';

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

  testWidgets('colours the protocol and its security, and mutes the transport', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const Center(
        child: ProtocolLine(
          protocol: ServerProtocol.vless,
          rawLink:
              'vless://id@example.invalid:443?security=reality&type=splithttp',
          transport: 'splithttp',
        ),
      ),
    );

    final colors = tester.element(find.byType(ProtocolLine)).tokens.colors;
    final span = tester.widget<Text>(find.byType(Text)).textSpan! as TextSpan;
    expect(span.style!.color, colors.accentBlue);
    expect(span.toPlainText(), 'vless reality xhttp');
    expect((span.children![1] as TextSpan).style?.color, isNull);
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
    await pumpScreen(
      tester,
      const SizedBox(),
      variant: goldenVariants['light']!,
    );
    final colors = tester.element(find.byType(SizedBox).first).tokens.colors;

    for (final protocol in [
      ServerProtocol.vless,
      ServerProtocol.vmess,
      ServerProtocol.trojan,
      ServerProtocol.anytls,
    ]) {
      expect(protocolAccent(colors, protocol), colors.accentBlueFg);
    }
    for (final protocol in [
      ServerProtocol.hysteria,
      ServerProtocol.hysteria2,
      ServerProtocol.tuic,
    ]) {
      expect(protocolAccent(colors, protocol), colors.accentGreenFg);
    }
    for (final protocol in [
      ServerProtocol.wireguard,
      ServerProtocol.amneziaWg,
    ]) {
      expect(protocolAccent(colors, protocol), colors.warningFg);
    }
    for (final protocol in [
      ServerProtocol.shadowsocks,
      ServerProtocol.shadowsocksR,
      ServerProtocol.mieru,
    ]) {
      expect(protocolAccent(colors, protocol), colors.strongMuted);
    }
  });

  testWidgets(
    'K8 shows the transport for Hysteria and mieru and the short label for ShadowsocksR',
    (tester) async {
      await pumpScreen(
        tester,
        const Column(
          children: [
            ProtocolLine(protocol: ServerProtocol.hysteria, transport: 'udp'),
            ProtocolLine(protocol: ServerProtocol.mieru, transport: 'tcp'),
            ProtocolLine(protocol: ServerProtocol.shadowsocksR),
          ],
        ),
      );
      for (final line in ['hysteria udp', 'mieru tcp', 'ssr']) {
        expect(find.text(line, findRichText: true), findsOneWidget);
      }
    },
  );

  group('the unverified certificate mark', () {
    const link = 'hysteria2://p@h:443?insecure=1';

    Future<void> pumpLine(
      WidgetTester tester, {
      required bool marks,
      String rawLink = link,
    }) => pumpScreen(
      tester,
      Center(
        child: ProtocolLine(
          protocol: ServerProtocol.hysteria2,
          rawLink: rawLink,
          marksUnverifiedTls: marks,
        ),
      ),
    );

    testWidgets('stands after the line, in muted-fg', (tester) async {
      await pumpLine(tester, marks: true);

      final colors = tester.element(find.byType(ProtocolLine)).tokens.colors;
      expect(
        tester.widget<Text>(find.text('TLS unverified')).style!.color,
        colors.mutedFg,
      );
      expect(
        tester.getTopLeft(find.byType(TlsUnverifiedMark)).dx,
        greaterThan(
          tester.getTopRight(find.text('hysteria2', findRichText: true)).dx,
        ),
      );
      expect(find.byType(UnencryptedMark), findsNothing);
    });

    testWidgets('is read by a screen reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpLine(tester, marks: true);

      expect(find.bySemanticsLabel(RegExp('TLS unverified')), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('is left off a line that does not ask and a checked link', (
      tester,
    ) async {
      await pumpLine(tester, marks: false);
      expect(find.byType(TlsUnverifiedMark), findsNothing);

      await pumpLine(tester, marks: true, rawLink: 'hysteria2://p@h:443');
      expect(find.byType(TlsUnverifiedMark), findsNothing);
    });

    testWidgets('gives way to the unencrypted mark', (tester) async {
      await pumpScreen(
        tester,
        const Center(
          child: ProtocolLine(
            protocol: ServerProtocol.vless,
            rawLink: 'vless://id@h:443?insecure=1',
            marksUnverifiedTls: true,
          ),
        ),
      );

      expect(find.byType(UnencryptedMark), findsOneWidget);
      expect(find.byType(TlsUnverifiedMark), findsNothing);
    });

    // The confirmation's Name row on a 320 phone has 264; K8's longest line
    // with the Russian mark needs 274.
    testWidgets('keeps the Russian mark and the server name on a 320 phone, '
        'where the transport yields', (tester) async {
      await pumpScreen(
        tester,
        const Center(
          child: SizedBox(
            width: 264,
            child: ProtocolLine.withLeading(
              protocol: ServerProtocol.vmess,
              rawLink:
                  'vmess://id@h:443?security=tls&type=httpupgrade&insecure=1',
              transport: 'httpupgrade',
              marksUnverifiedTls: true,
              leading: Text(
                'Helsinki 2',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ),
        locale: AppLocale.ru,
      );

      expect(
        tester
            .renderObject<RenderParagraph>(find.text('TLS без проверки'))
            .didExceedMaxLines,
        isFalse,
      );
      expect(
        tester.getSize(find.text('Helsinki 2')).width,
        greaterThanOrEqualTo(52),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps its word where a long line yields to it', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const Center(
          child: SizedBox(
            width: 200,
            child: ProtocolLine(
              protocol: ServerProtocol.vmess,
              rawLink:
                  'vmess://id@h:443?security=tls&type=httpupgrade&insecure=1',
              transport: 'httpupgrade',
              marksUnverifiedTls: true,
            ),
          ),
        ),
      );

      expect(
        tester
            .renderObject<RenderParagraph>(find.text('TLS unverified'))
            .didExceedMaxLines,
        isFalse,
      );
      expect(tester.takeException(), isNull);
    });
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

    testWidgets('marks a plain VLESS link but not a core-only VLESS line', (
      tester,
    ) async {
      await pumpLine(tester, ServerProtocol.vless, 'vless://id@h:443');
      expect(find.byType(UnencryptedMark), findsOneWidget);

      await pumpScreen(
        tester,
        const Center(
          child: ProtocolLine(
            protocol: ServerProtocol.vless,
            transport: 'splithttp',
          ),
        ),
      );
      expect(find.text('vless splithttp', findRichText: true), findsOneWidget);
      expect(find.byType(UnencryptedMark), findsNothing);
    });

    testWidgets('a long plaintext transport yields to the warning', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const Center(
          child: SizedBox(
            width: 167,
            child: ProtocolLine(
              protocol: ServerProtocol.vless,
              rawLink: 'vless://id@h:443?type=httpupgrade',
              transport: 'httpupgrade',
            ),
          ),
        ),
      );
      final transport = find.text('vless httpupgrade', findRichText: true);
      final warning = find.text('unencrypted');
      expect(
        tester.renderObject<RenderParagraph>(transport).didExceedMaxLines,
        isTrue,
      );
      expect(
        tester.renderObject<RenderParagraph>(warning).didExceedMaxLines,
        isFalse,
      );
      expect(tester.takeException(), isNull);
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

    testWidgets('keeps only the newest link readings', (tester) async {
      clearProtocolLinkReads();
      addTearDown(clearProtocolLinkReads);
      await pumpScreen(
        tester,
        SingleChildScrollView(
          child: Column(
            children: [
              for (var index = 0; index < 200; index++)
                ProtocolLine(
                  protocol: ServerProtocol.vless,
                  rawLink: 'vless://id$index@example.invalid:443?security=none',
                ),
            ],
          ),
        ),
      );

      expect(protocolLinkReadCount, lessThanOrEqualTo(128));
      expect(protocolLinkReadCount, greaterThan(0));
      expect(find.text('vless', findRichText: true), findsWidgets);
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
