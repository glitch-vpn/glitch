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

  group('the error under the field', () {
    AddConfigFlow flowReading(ImportedLink Function(String text) read) {
      final flow = AddConfigFlow(
        addSubscription:
            (_, {onCreated, cancelled}) async => throw UnimplementedError(),
        deleteSubscription: (_) async => throw UnimplementedError(),
        addConfigs: (_) async => throw UnimplementedError(),
        readLink: (text) async => read(text),
      );
      addTearDown(flow.dispose);
      return flow;
    }

    ImportedLink readAsPrefix(String text) =>
        text.startsWith('https://')
            ? ImportedSubscription(text)
            : const ImportedUnreadable();

    testWidgets('waits for typing to pause', (tester) async {
      final flow = flowReading(readAsPrefix);

      flow.input.text = 'h';
      await tester.pump();
      flow.input.text = 'ht';
      await tester.pump(unreadableErrorDelay - const Duration(milliseconds: 1));
      expect(flow.fieldError, isNull);

      await tester.pump(unreadableErrorDelay);
      expect(flow.fieldError, AddConfigFieldError.unreadable);
    });

    testWidgets('is cleared by the next keystroke and never shows if the '
        'text then reads', (tester) async {
      final flow = flowReading(readAsPrefix);

      flow.input.text = 'ht';
      await tester.pump(unreadableErrorDelay);
      expect(flow.fieldError, AddConfigFieldError.unreadable);

      flow.input.text = 'htt';
      await tester.pump();
      expect(flow.fieldError, isNull);

      flow.input.text = 'https://a.example.invalid';
      await tester.pump(unreadableErrorDelay * 2);
      expect(flow.fieldError, isNull);
      expect(flow.step, AddConfigStep.subscription);
    });

    testWidgets('shows at once for text that arrived in one piece', (
      tester,
    ) async {
      final flow = flowReading(readAsPrefix);

      flow.input.text = 'hello, this is not a config';
      await tester.pump();

      expect(flow.fieldError, AddConfigFieldError.unreadable);
    });

    testWidgets('keeps a recognised link immediate', (tester) async {
      final flow = flowReading(readAsPrefix);

      flow.input.text = 'https://a.example.invalid';
      await tester.pump();

      expect(flow.step, AddConfigStep.subscription);
    });
  });
}
