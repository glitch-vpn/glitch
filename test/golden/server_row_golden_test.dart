// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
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

void main() {
  setUpAll(loadAppFonts);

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
}
