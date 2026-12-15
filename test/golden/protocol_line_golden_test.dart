// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/badges/protocol_line.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/data/sources/parsed_server.dart';

import '../support/pump_screen.dart';

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(['nl', 'de', 'fi']);
  });

  const frame = Size(300, 224);
  const narrowPhoneWidth = 320;

  for (final variant in goldenVariants.entries) {
    testWidgets('protocol line ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        Material(
          type: MaterialType.transparency,
          child: framed(
            Builder(
              builder:
                  (context) => Padding(
                    padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: context.tokens.metrics.spacingXs,
                      children: const [
                        ProtocolLine(
                          protocol: ServerProtocol.vless,
                          rawLink:
                              'vless://id@example.com:443?security=reality',
                          transport: 'xhttp',
                        ),
                        ProtocolLine(
                          protocol: ServerProtocol.trojan,
                          rawLink: 'trojan://id@example.com:443',
                          transport: 'httpupgrade',
                        ),
                        ProtocolLine(
                          protocol: ServerProtocol.vless,
                          rawLink: 'vless://id@example.com:443',
                          transport: 'tcp',
                        ),
                        ProtocolLine(
                          protocol: ServerProtocol.shadowsocks,
                          rawLink: 'ss://x@example.com:1',
                        ),
                        ProtocolLine(
                          protocol: ServerProtocol.socks,
                          rawLink: 'socks5://example.com:1080',
                        ),
                        ProtocolLine(
                          protocol: ServerProtocol.http,
                          rawLink: 'http://example.com:8080',
                        ),
                        ProtocolLine(
                          protocol: ServerProtocol.http,
                          rawLink: 'https://example.com:443',
                        ),
                        ProtocolLine(
                          protocol: ServerProtocol.socks,
                          rawLink: 'socks5://example.com:1080',
                          compact: true,
                        ),
                      ],
                    ),
                  ),
            ),
          ),
        ),
        size: frame,
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/protocol_line_${variant.key}.png'),
      );
    });

    for (final width in [
      narrowPhoneWidth,
      ShellMode.mobile.frame.width.toInt(),
    ]) {
      testWidgets('K11 protocol at $width ${variant.key}', (tester) async {
        await pumpScreen(
          tester,
          framed(
            Builder(
              builder:
                  (context) => Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: context.tokens.metrics.spacingMd,
                    ),
                    child: Column(
                      children: [
                        for (final (
                              name,
                              country,
                              protocol,
                              transport,
                              link,
                              ping,
                              provider,
                            )
                            in [
                              (
                                'Amsterdam 1',
                                'nl',
                                ServerProtocol.vless,
                                'xhttp',
                                'vless://id@example.invalid:443?security=reality',
                                87,
                                null,
                              ),
                              (
                                'Sindre Germany',
                                'de',
                                ServerProtocol.trojan,
                                'httpupgrade',
                                'trojan://id@example.invalid:443',
                                320,
                                null,
                              ),
                              (
                                'Ragadas Helsinki 4',
                                'fi',
                                ServerProtocol.vless,
                                'tcp',
                                'vless://id@example.invalid:443',
                                1200,
                                null,
                              ),
                              (
                                'Amsterdam 2',
                                'nl',
                                ServerProtocol.vless,
                                'tcp',
                                'vless://id@example.invalid:443?security=reality',
                                87,
                                'Example VPN',
                              ),
                            ])
                          ServerChoiceRow(
                            name: name,
                            countryCode: country,
                            protocol: protocol,
                            transport: transport,
                            rawLink: link,
                            serverId: 1,
                            pingMilliseconds: ping,
                            provider: provider,
                            favourite: (on: provider != null, onToggle: () {}),
                            onTap: () {},
                          ),
                      ],
                    ),
                  ),
            ),
          ),
          mode: ShellMode.mobile,
          size: Size(width.toDouble(), frame.height),
          variant: variant.value,
        );
        for (final text in [
          'vless reality xhttp',
          'trojan tls httpupgrade',
          'vless tcp',
          'vless reality tcp',
          'unencrypted',
        ]) {
          expect(
            tester
                .renderObject<RenderParagraph>(
                  find.text(text, findRichText: true),
                )
                .didExceedMaxLines,
            isFalse,
            reason: text,
          );
        }
        // At 320 the provider name is cut. The phone width shows it whole.
        expect(
          tester
              .renderObject<RenderParagraph>(
                find.text('Example VPN', findRichText: true),
              )
              .didExceedMaxLines,
          width == narrowPhoneWidth,
          reason: 'Example VPN',
        );
        await expectLater(
          find.byKey(frameKey),
          matchesGoldenFile(
            'goldens/protocol_line_k11_${width}_${variant.key}.png',
          ),
        );
      });
    }
  }
}
