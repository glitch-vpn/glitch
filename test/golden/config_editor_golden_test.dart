// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_icons.g.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/config_editor/budgeted_column.dart';
import 'package:glitch_vpn/core/ui/config_editor/config_editing_controller.dart';
import 'package:glitch_vpn/core/ui/glitch_config_preview.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';

import '../support/pump_screen.dart';

// Every key is made up: a key is FAKE padded to base64's 44, an id is zeros.
const _wireGuard =
    '# Home server\n'
    '[Interface]\n'
    'PrivateKey = FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0FAKEKEY0AAA=\n'
    'Address = 10.8.0.2/32, fd00::2/128\n'
    'DNS = 1.1.1.1\n'
    '\n'
    '[Peer]\n'
    'PublicKey = FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0FAKEPUB0AAA=\n'
    'Endpoint = 203.0.113.7:51820\n'
    'AllowedIPs = 0.0.0.0/0, ::/0';

const _mihomo =
    'proxies:\n'
    '  - name: glitch-ams\n'
    '    type: vless\n'
    '    server: 203.0.113.7\n'
    '    port: 443\n'
    '    uuid: 00000000-0000-4000-8000-000000000000\n'
    '    tls: true # reality below\n'
    'proxy-groups:\n'
    '  - name: Auto\n'
    '    type: url-test\n'
    '    proxies: [glitch-ams]\n'
    'rules:\n'
    '  - MATCH,Auto';

const _xray =
    '{\n'
    '  "outbounds": [\n'
    '    {\n'
    '      "protocol": "vless",\n'
    '      "tag": "proxy",\n'
    '      "settings": { "port": 443, "udp": true, "flow": null }\n'
    '    }\n'
    '  ]\n'
    '}';

// F2's SAMPLE_XRAY and SAMPLE_MIHOMO as `design/cross-platform/kit-controls.jsx`
// draws them folded.
const _foldedXray =
    '{\n'
    '  "outbounds": [\n'
    '    {\n'
    '      "protocol": "vless",\n'
    '      "settings": {\n'
    '        "address": "203.0.113.7",\n'
    '        "port": 443,\n'
    '        "id": "00000000-0000-4000-8000-000000000000"\n'
    '      },\n'
    '      "streamSettings": { "network": "tcp", "security": "reality" }\n'
    '    }\n'
    '  ]\n'
    '}';

const _link =
    'vless://00000000-0000-4000-8000-000000000000@a.example.com:443#A';

/// A frame of editors, 358 wide as a phone's sheet holds one, each under a
/// 16-high gap.
Widget _column(List<Widget> editors) => framed(
  Builder(
    builder: (context) {
      final metrics = context.tokens.metrics;
      return Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: EdgeInsets.all(metrics.spacingMd),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: metrics.spacingMd,
            children: editors,
          ),
        ),
      );
    },
  ),
);

/// Folds the [index]th opener of the frame by its chevron.
Future<void> _fold(WidgetTester tester, int index) async {
  await tester.tap(find.byIcon(GlitchIcons.keyboardArrowDown).at(index));
  await tester.pump();
}

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('config editor formats ${variant.key}', (tester) async {
      final controllers = [
        for (final text in [_wireGuard, _mihomo, _xray])
          ConfigEditingController(text: text),
      ];
      addTearDown(() {
        for (final controller in controllers) {
          controller.dispose();
        }
      });
      await pumpScreen(
        tester,
        _column([
          for (final controller in controllers)
            GlitchField.configEditor(
              controller: controller,
              messageLine: false,
            ),
        ]),
        size: const Size(390, 1080),
        variant: variant.value,
      );
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/config_editor_formats_${variant.key}.png'),
      );
    });

    testWidgets('config editor states ${variant.key}', (tester) async {
      final controllers = [
        ConfigEditingController(text: _link),
        ConfigEditingController(),
        ConfigEditingController(
          text: 'http://spellbox.io/sub/8f3ac91e2b7dasdpja',
        ),
        ConfigEditingController(text: _wireGuard),
      ];
      addTearDown(() {
        for (final controller in controllers) {
          controller.dispose();
        }
      });
      await pumpScreen(
        tester,
        _column([
          // A link: one line of it, no numbers, no colours.
          GlitchField.configEditor(
            controller: controllers[0],
            messageLine: false,
          ),
          GlitchField.configEditor(
            controller: controllers[1],
            placeholder: 'Paste config or subscription link',
            messageLine: false,
          ),
          GlitchField.configEditor(
            controller: controllers[2],
            tone: GlitchFieldTone.warning,
            message: 'insecure http link',
          ),
          // At the container's limit: the field gives way and scrolls inside.
          SizedBox(
            height: 180,
            child: BudgetedColumn(
              budget: 180,
              minimumHeight: 72,
              stretching: GlitchField.configEditor(
                controller: controllers[3],
                messageLine: false,
              ),
              fixed: const SizedBox.shrink(),
            ),
          ),
          // The read-only preview: selectable, not dimmed.
          const GlitchConfigPreview(
            text: '[Interface]\nMTU = 1280\nDNS = 1.1.1.1',
          ),
        ]),
        size: const Size(390, 720),
        variant: variant.value,
      );
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/config_editor_states_${variant.key}.png'),
      );
    });

    testWidgets('config editor folded ${variant.key}', (tester) async {
      final controllers = [
        for (final text in [_foldedXray, _mihomo, _mihomo])
          ConfigEditingController(text: text),
      ];
      addTearDown(() {
        for (final controller in controllers) {
          controller.dispose();
        }
      });
      await pumpScreen(
        tester,
        _column([
          for (final controller in controllers)
            GlitchField.configEditor(
              controller: controller,
              messageLine: false,
            ),
          const GlitchConfigPreview(text: _foldedXray),
        ]),
        size: const Size(390, 1400),
        variant: variant.value,
      );
      // The preview's array of outbounds, the third editor's first list item,
      // the second editor's proxies block and the first editor's array, last
      // to first so the chevrons still to tap keep their place.
      for (final chevron in [15, 10, 4, 1]) {
        await _fold(tester, chevron);
      }
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/config_editor_folded_${variant.key}.png'),
      );
    });
  }
}
