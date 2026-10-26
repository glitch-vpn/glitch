// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/import_link.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';

/// The reader runs on a worker isolate, which the test clock never completes,
/// so each call runs in real time.
Future<ImportedLink> _read(WidgetTester tester, String text) async =>
    (await tester.runAsync(() => readPastedLink(text)))!;

void main() {
  testWidgets('a lone address reads as a subscription', (tester) async {
    final link = await _read(tester, 'https://panel.example.com/sub/abc');

    expect(link, isA<ImportedSubscription>());
  });

  testWidgets('a server link reads as configs', (tester) async {
    final link = await _read(tester, 'vless://uuid@a.example.com:443#A');

    expect(link, isA<ImportedConfigs>());
  });

  testWidgets('text that holds no server is unreadable, not configs', (
    tester,
  ) async {
    final link = await _read(tester, 'hello, this is not a config');

    expect(link, isA<ImportedUnreadable>());
  });

  testWidgets('a crypt link is named for what it is', (tester) async {
    final link = await _read(tester, 'happ://crypt2/abcdef');

    expect(link, isA<ImportedEncrypted>());
  });
}
