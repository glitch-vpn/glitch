// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/receive_from_tv/receive_from_tv_panel.dart';
import 'package:glitch_vpn/app/receive_from_tv/receiving_link_opener.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/utils/isolated_name.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/diagnostics/application/report_files.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/diagnostics_run.dart';
import '../../support/fake_link_opener.dart';
import '../../support/fake_peer_name.dart';
import '../../support/fake_qr_scanner.dart';
import '../../support/fixtures.dart';
import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';
import '../../support/scan_flow.dart';

// K38's camera in front of the address and code: a TV's QR fills the form that
// typing fills and connects as Connect does, in Send to TV (AM24) and Receive
// from TV (DM6); a failure of a scanned link stands in the camera's place
// (AM27, AM28).

final _labels = AppLocale.en.translations.deviceLink;

/// What the TV's QR carries: the TV listens to receive (Send to TV) or to send
/// (Receive from TV).
const _sendCode = 'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X';
const _receiveCode = 'glitchvpn://link/from-listener/192.168.1.24:41873/K7QM2X';

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  List<Override> sendOverrides() => [
    appDatabaseProvider.overrideWithValue(db),
    configGroupsProvider.overrideWith(
      (ref) => Stream.value([
        ProviderWithServers(
          provider: manualProvider,
          servers: [savedServer(5, 'Home router')],
        ),
      ]),
    ),
  ];

  Future<void> openSend(
    WidgetTester tester,
    FakeQrScanner scanner,
    FakeLinkOpener<SendingLink> opener,
  ) async {
    final host = await pumpPanelHost(tester, overrides: sendOverrides());
    final flow = stubFlow(scanner: scanner, openSender: opener.opener);
    unawaited(showAddConfigPanel(host.context, flow: flow));
    await tester.pumpAndSettle();
    await tester.tap(find.text(_labels.sendToTv));
    await tester.pumpAndSettle();
  }

  Future<void> openReceive(
    WidgetTester tester,
    FakeQrScanner scanner,
    FakeLinkOpener<ReceivingLink> opener, {
    ShellMode mode = ShellMode.mobile,
  }) async {
    final host = await pumpPanelHost(
      tester,
      mode: mode,
      overrides: [
        receivingLinkOpenerProvider.overrideWithValue(opener.opener),
        reportFilesProvider.overrideWithValue(FakeReportFiles()),
        qrScannerProvider.overrideWithValue(scanner),
      ],
    );
    unawaited(showReceiveFromTv(host.context));
    await tester.pumpAndSettle();
  }

  // A link that answers lets the loader run, which never settles.
  Future<void> scan(
    WidgetTester tester,
    FakeQrScanner scanner,
    String text,
  ) async {
    scanner.scan(text);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  group('Send to TV', () {
    testWidgets('opens on the camera with the way to the fields', (
      tester,
    ) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      await openSend(tester, scanner, FakeLinkOpener.sending());

      expect(scanner.startCount, 1);
      expect(find.text(_labels.enterAddressAndCode), findsOneWidget);
      expect(find.text(_labels.connect), findsNothing);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('a scan fills the form and connects', (tester) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      final opener = FakeLinkOpener.sending();
      await openSend(tester, scanner, opener);

      await scan(tester, scanner, _sendCode);

      expect(opener.opened, [
        (host: '192.168.1.24', port: 41873, code: 'K7QM2X'),
      ]);
      expect(
        find.text(_labels.to(name: isolatedName(defaultPeerName))),
        findsOneWidget,
      );
      expect(scanner.stopCount, greaterThan(0));
    });

    testWidgets('a code of the other direction is refused before connecting', (
      tester,
    ) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      final opener = FakeLinkOpener.sending();
      await openSend(tester, scanner, opener);

      await scan(tester, scanner, _receiveCode);

      expect(opener.opened, isEmpty);
      expect(
        find.text(_labels.wrongDirection(action: _labels.receiveFromTv)),
        findsOneWidget,
      );
      expect(find.text(_labels.enterAddressAndCode), findsOneWidget);
    });

    testWidgets('a text that is not a TV code is ignored', (tester) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      final opener = FakeLinkOpener.sending();
      await openSend(tester, scanner, opener);

      await scan(tester, scanner, 'vless://abc@example.org:443');

      expect(opener.opened, isEmpty);
      expect(find.textContaining('Choose'), findsNothing);
    });

    testWidgets('an expired code after the camera reads AM27', (tester) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      await openSend(
        tester,
        scanner,
        FakeLinkOpener.sending(const Err(LinkCodeExpired())),
      );

      await scan(tester, scanner, _sendCode);

      expect(find.text(_labels.codeExpired), findsOneWidget);
      expect(find.text(_labels.pressNewCode), findsOneWidget);
      expect(find.text(_labels.scanAgain), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
    });

    testWidgets('a TV not reached after the camera reads AM28', (tester) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      await openSend(
        tester,
        scanner,
        FakeLinkOpener.sending(const Err(LinkPeerNotReached())),
      );

      await scan(tester, scanner, _sendCode);

      expect(find.text(_labels.tvNotReached), findsOneWidget);
      expect(find.text(_labels.sameNetwork), findsOneWidget);
      expect(find.text(_labels.scanAgain), findsOneWidget);
    });

    testWidgets('Scan again returns to the camera with the fields empty', (
      tester,
    ) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      await openSend(
        tester,
        scanner,
        FakeLinkOpener.sending(const Err(LinkCodeExpired())),
      );
      await scan(tester, scanner, _sendCode);

      await tester.tap(find.text(_labels.scanAgain));
      await tester.pumpAndSettle();

      expect(scanner.startCount, 2);
      expect(find.text(_labels.enterAddressAndCode), findsOneWidget);
      expect(find.text(_labels.codeExpired), findsNothing);
    });

    testWidgets('typing after the camera keeps its failure on the field', (
      tester,
    ) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      await openSend(
        tester,
        scanner,
        FakeLinkOpener.sending(const Err(LinkCodeExpired())),
      );
      await tester.tap(find.text(_labels.enterAddressAndCode));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField).at(0),
        '192.168.1.24:41873',
      );
      await tester.enterText(find.byType(TextField).at(1), 'K7Q-M2X');
      await tester.pump();
      await tester.tap(find.text(_labels.connect));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(_labels.codeExpiredHint), findsOneWidget);
      expect(find.text(_labels.scanAgain), findsNothing);
    });

    testWidgets('a failure of a link typed after a scan stays on its field', (
      tester,
    ) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      final opener = FakeLinkOpener.sending(
        const Err(LinkWrongCode(triesLeft: 2)),
      );
      await openSend(tester, scanner, opener);
      await scan(tester, scanner, _sendCode);
      expect(find.byType(TextField), findsNWidgets(2));

      opener.answer = const Err(LinkCodeExpired());
      await tester.enterText(find.byType(TextField).at(1), 'ABC-DEF');
      await tester.pump();
      await tester.tap(find.text(_labels.connect));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text(_labels.codeExpiredHint), findsOneWidget);
      expect(find.text(_labels.scanAgain), findsNothing);
      expect(find.text(_labels.codeExpired), findsNothing);
    });

    testWidgets('a camera that is off offers Allow access, and settings open', (
      tester,
    ) async {
      final scanner = FakeQrScanner([const ScannerDenied(canAskAgain: false)]);
      await openSend(tester, scanner, FakeLinkOpener.sending());

      await tester.tap(
        find.text(AppLocale.en.translations.addConfig.camera.allow),
      );
      await tester.pump();

      expect(scanner.settingsOpened, 1);
      expect(find.text(_labels.enterAddressAndCode), findsOneWidget);
    });
  });

  group('Receive from TV', () {
    testWidgets('a scan fills the form and connects', (tester) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      final opener = FakeLinkOpener.receiving();
      await openReceive(tester, scanner, opener);

      await scan(tester, scanner, _receiveCode);

      expect(opener.opened, [
        (host: '192.168.1.24', port: 41873, code: 'K7QM2X'),
      ]);
      expect(
        find.text(_labels.receivingFrom(name: isolatedName(defaultPeerName))),
        findsOneWidget,
      );
    });

    testWidgets('a code of the other direction is refused', (tester) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      final opener = FakeLinkOpener.receiving();
      await openReceive(tester, scanner, opener);

      await scan(tester, scanner, _sendCode);

      expect(opener.opened, isEmpty);
      expect(
        find.text(_labels.wrongDirection(action: _labels.sendToTv)),
        findsOneWidget,
      );
    });

    testWidgets('an expired code after the camera reads AM27 and scans again', (
      tester,
    ) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      await openReceive(
        tester,
        scanner,
        FakeLinkOpener.receiving(const Err(LinkCodeExpired())),
      );

      await scan(tester, scanner, _receiveCode);
      expect(find.text(_labels.codeExpired), findsOneWidget);
      expect(find.text(_labels.pressNewCode), findsOneWidget);

      await tester.tap(find.text(_labels.scanAgain));
      await tester.pumpAndSettle();
      expect(scanner.startCount, 2);
      expect(find.text(_labels.enterAddressAndCode), findsOneWidget);
    });

    testWidgets('a TV not reached after the camera reads AM28', (tester) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      await openReceive(
        tester,
        scanner,
        FakeLinkOpener.receiving(const Err(LinkPeerNotReached())),
      );

      await scan(tester, scanner, _receiveCode);

      expect(find.text(_labels.tvNotReached), findsOneWidget);
      expect(find.text(_labels.sameNetwork), findsOneWidget);
    });

    testWidgets('the desktop has no camera and keeps the form alone', (
      tester,
    ) async {
      final scanner = FakeQrScanner([const ScannerReady()]);
      await openReceive(
        tester,
        scanner,
        FakeLinkOpener.receiving(),
        mode: ShellMode.desktopSimple,
      );

      expect(scanner.startCount, 0);
      expect(find.text(_labels.enterAddressAndCode), findsNothing);
      expect(find.byType(TextField), findsNWidgets(2));
    });
  });
}
