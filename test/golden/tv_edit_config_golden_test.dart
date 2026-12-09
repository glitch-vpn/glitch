// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/features/home/application/config_receiver.dart';
import 'package:glitch/features/home/presentation/tv/tv_edit_config.dart';

import '../support/fake_listening_link.dart';
import '../support/fixtures.dart';
import '../support/golden_frames.dart';
import '../support/pump_screen.dart';
import '../support/tv_add_harness.dart';

// Edit config on the television (TV162 to TV164), at 960x540 in the four
// themes. TV162 waits on its code; a refused text opens a new one for two
// minutes.

const _threeServers = '''
vless://11111111-2222-3333-4444-555555555555@de1.example.net:443?type=tcp#Frankfurt%201
vless://11111111-2222-3333-4444-555555555555@de2.example.net:443?type=xhttp#Frankfurt%202
trojan://example-trojan@nl.example.net:443?type=ws#Amsterdam
''';

final _router = savedServer(
  31,
  'Home router',
).copyWith(host: '198.51.100.24', port: 51820);

final _replacement = tvReceivedAmneziaConfig.replaceAll(
  '198.51.100.24:51820',
  '203.0.113.42:51820',
);

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, FakeConfigReceiver receiver)
  steps, {
  Duration remaining = const Duration(seconds: 102),
  List<String> codes = const ['K7QM2X'],
}) => goldenFrames(
  file: 'tv_edit_config',
  name: name,
  label: label,
  settleDPad: true,
  pump: (tester, variant) async {
    final receiver = FakeConfigReceiver(remaining: remaining, codes: codes);
    await pumpScreen(
      tester,
      TvEditConfig(server: _router),
      mode: ShellMode.television,
      variant: variant,
      overrides: [
        configReceiverOpenerProvider.overrideWithValue(receiver.opener),
        receivedConfigReaderProvider.overrideWithValue(readReceivedAtOnce),
      ],
    );
    await steps(tester, receiver);
  },
);

void main() {
  setUpAll(loadAppFonts);

  // TV162: waiting, the ring on Home, the server named over the steps.
  // Design golden: TV162 goldens/tv_edit_config_tv162
  _frames('tv162', 'waiting for a config', (tester, receiver) async {
    await pumpFrames(tester);
  });

  // TV163: the new config, Save holding the ring, the user's name.
  // Design golden: TV163 goldens/tv_edit_config_tv163
  _frames('tv163', 'the new config', (tester, receiver) async {
    await pumpFrames(tester);
    receiver.latest.settle(Ok(receivedText(_replacement)));
    await pumpFrames(tester);
  });

  // TV164: three servers, the line under the steps, a new code at two minutes.
  // Design golden: TV164 goldens/tv_edit_config_tv164
  _frames(
    'tv164',
    'a text that cannot replace the server',
    (tester, receiver) async {
      await pumpFrames(tester);
      receiver.latest.settle(Ok(receivedText(_threeServers)));
      await pumpFrames(tester);
    },
    remaining: const Duration(minutes: 2),
    codes: const ['K7QM2X', 'P3R9TV'],
  );
}
