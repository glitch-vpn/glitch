// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/badges/protocol_line.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  const frame = Size(300, 200);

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
                          rawLink: 'vless://id@example.com:443',
                          transport: 'xhttp',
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
  }
}
