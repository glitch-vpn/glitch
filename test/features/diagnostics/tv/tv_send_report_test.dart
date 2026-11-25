// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_qr_code.dart';
import 'package:glitch_vpn/core/ui/sending_listener_opener.dart';
import 'package:glitch_vpn/core/utils/isolated_name.dart';
import 'package:glitch_vpn/data/net/device_link/link_envelope.dart';
import 'package:glitch_vpn/features/diagnostics/application/diagnostics_controller.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/diagnostics_run.dart';
import '../../../support/fake_sending_listener.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_settings_harness.dart';

// Send on the diagnostics result (TV28): TV29, the listening screen in the
// sending direction with the report, and TV30 once a phone or computer has it.

final _t = AppLocale.en.translations;

const _select = LogicalKeyboardKey.select;

/// The run is stopped at once, which leaves the result with Send in focus.
Future<FakeSendingListener> _openTv28(WidgetTester tester) async {
  final sender = FakeSendingListener();
  await pumpTvDiagnostics(
    tester,
    fakeRun:
        (provider) => sampleRun(count: provider.servers.length, checked: 3),
    extraOverrides: [
      sendingListenerOpenerProvider.overrideWithValue(sender.opener),
    ],
  );
  await downTo(tester, _t.diagnostics.run);
  await pressKeys(tester, [_select, _select]);
  await settleTv(tester);
  return sender;
}

Future<FakeSendingListener> _openTv29(WidgetTester tester) async {
  final sender = await _openTv28(tester);
  await pressKeys(tester, [_select]);
  await pumpFrames(tester);
  return sender;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the result holds the D-pad on Send, and OK opens TV29', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = await _openTv28(tester);

      expect(focusedSpot(), _t.deviceLink.send);
      expect(sender.opened, isEmpty);

      await pressKeys(tester, [_select]);
      await pumpFrames(tester);

      expect(sender.opened, hasLength(1));
      expect(find.text(_t.deviceLink.sendToAnotherDevice), findsOneWidget);
      expect(find.text(_t.deviceLink.chooseReceiveFromTv), findsOneWidget);
      expect(find.text(_t.diagnostics.reportTitle), findsOneWidget);
      expect(find.text(_t.shareSheet.hideAppNames), findsNothing);
      expect(
        tester.widget<GlitchQrCode>(find.byType(GlitchQrCode)).data,
        'glitchvpn://link/from-listener/192.168.1.24:41873/K7QM2X',
      );
      expect(focusedSpot(), tvScreenBackLabel);
      expect(sender.asked, 0);
    });
  });

  testWidgets('a proven peer is sent the report the phone would save', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = await _openTv29(tester);

      final sent = await sender.peerAsks('Pixel 8');

      final envelope = sentEnvelope(sent);
      expect(envelope.kind, LinkDocumentKind.report);
      final held = ProviderScope.containerOf(
        tester.element(find.byType(GlitchQrCode)),
      ).read(diagnosticsControllerProvider);
      expect(held, isA<DiagnosticsFinished>());
      expect(
        envelope.body,
        (held as DiagnosticsFinished).report.bytes,
        reason: 'the bytes are the ones Save writes',
      );
      expect(sender.asked, 1);
    });
  });

  testWidgets('TV30 names the device, and OK returns to the result', (
    tester,
  ) async {
    await underAndroid(() async {
      final sender = await _openTv29(tester);

      sender.peerTook('Pixel 8');
      await pumpFrames(tester);

      expect(
        find.text(_t.deviceLink.sentTo(name: isolatedName('Pixel 8'))),
        findsOneWidget,
      );
      expect(find.text(_t.diagnostics.reportTitle), findsOneWidget);
      expect(sender.latest.closed, isTrue);
      expect(focusedSpot(), tvScreenBackLabel);

      await pressKeys(tester, [_select]);

      expect(find.byType(GlitchQrCode), findsNothing);
      expect(focusedSpot(), _t.deviceLink.send);
    });
  });

  testWidgets('a report that was sent closes without asking', (tester) async {
    await underAndroid(() async {
      final sender = await _openTv29(tester);
      sender.peerTook('Pixel 8');
      await pumpFrames(tester);
      await pressKeys(tester, [_select]);

      await pressBack(tester);

      expect(find.text(_t.diagnostics.discard.title), findsNothing);
      expect(find.text(_t.deviceLink.send), findsNothing);
      expect(find.text(_t.diagnostics.title), findsNothing);
    });
  });

  testWidgets('a report whose send was abandoned still asks', (tester) async {
    await underAndroid(() async {
      await _openTv29(tester);
      await pressBack(tester);

      await pressBack(tester);

      expect(find.text(_t.diagnostics.discard.title), findsOneWidget);
    });
  });

  group('the listener closes on every way out', () {
    testWidgets('Back returns to the result with no dialog', (tester) async {
      await underAndroid(() async {
        final sender = await _openTv29(tester);

        await pressBack(tester);

        expect(sender.latest.closed, isTrue);
        expect(find.text(_t.diagnostics.discard.title), findsNothing);
        expect(find.text(_t.deviceLink.send), findsOneWidget);
      });
    });

    testWidgets('the app going to the background', (tester) async {
      await underAndroid(() async {
        final sender = await _openTv29(tester);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);

        expect(sender.latest.closed, isTrue);
      });
    });
  });
}
