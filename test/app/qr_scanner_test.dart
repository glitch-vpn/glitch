// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart' show Navigator;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/app/os_link_listener.dart';
import 'package:glitch_vpn/app/os_link_source.dart';
import 'package:glitch_vpn/app/receive_from_tv/receiving_link_opener.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/theme/glitch_icons.g.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/sources/incoming_link.dart';
import 'package:glitch_vpn/features/home/application/config_sender.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fake_link_opener.dart';
import '../support/fake_qr_scanner.dart';
import '../support/fake_receiving_link.dart';
import '../support/fake_sending_link.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

final _translations = AppLocale.en.translations;

const _toListener = 'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X';
const _fromListener =
    'glitchvpn://link/from-listener/192.168.1.24:41873/K7QM2X';
const _vless =
    'vless://00000000-0000-4000-8000-000000000000@ams1.example.invalid:443'
    '?type=xhttp&security=reality&sni=sni.example.invalid&path=%2Fxhttp'
    '&fp=chrome&pbk=FAKEKEY#Amsterdam%201';
const _subscription = 'https://sub.example.invalid/api/token123';

class _NoLinks implements OsLinkSource {
  @override
  Stream<String> get links => const Stream.empty();

  @override
  Future<String?> takeInitialLink() async => null;
}

late FakeQrScanner _scanner;

Future<void> _pump(
  WidgetTester tester, {
  FakeLinkOpener<SendingLink>? sending,
  FakeLinkOpener<ReceivingLink>? receiving,
}) async {
  _scanner = FakeQrScanner([const ScannerReady()]);
  await pumpHome(
    tester,
    root: OsLinkListener(
      readLink: (raw) async => incomingLinkFrom(raw),
      child: const HomeShell(),
    ),
    mode: ShellMode.mobile,
    overrides: <Override>[
      ...homeOverrides(
        db: inMemoryStore(),
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A')],
          ),
        ],
      ),
      osLinkSourceProvider.overrideWithValue(_NoLinks()),
      configSenderOpenerProvider.overrideWithValue(
        (sending ?? FakeLinkOpener.sending()).opener,
      ),
      receivingLinkOpenerProvider.overrideWithValue(
        (receiving ?? FakeLinkOpener.receiving()).opener,
      ),
      qrScannerProvider.overrideWithValue(_scanner),
    ],
  );
}

Future<void> _openFromTopBar(WidgetTester tester) async {
  await tester.tap(find.byIcon(GlitchIcons.qrScan).first);
  await pumpFrames(tester);
}

Future<void> _scan(WidgetTester tester, String text) async {
  _scanner.scan(text);
  // A text that is not the app's own scheme is read on a worker isolate.
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the top bar\'s QR opens the one scanner', (tester) async {
    await _pump(tester);
    await _openFromTopBar(tester);

    expect(find.text(_translations.scanner.title), findsOneWidget);
    expect(_scanner.startCount, 1);
    expect(find.text(_translations.addConfig.title), findsNothing);
  });

  testWidgets('a server link opens Add configuration on its confirmation and '
      'leaves the field empty', (tester) async {
    await _pump(tester);
    await _openFromTopBar(tester);
    await _scan(tester, _vless);

    expect(find.text(_translations.scanner.title), findsNothing);
    expect(find.text(_translations.addConfig.title), findsOneWidget);
    expect(find.text('Amsterdam 1'), findsWidgets);
    expect(find.byType(GlitchField), findsNothing);
  });

  testWidgets('a subscription address opens its confirmation', (tester) async {
    await _pump(tester);
    await _openFromTopBar(tester);
    await _scan(tester, _subscription);

    expect(find.text('https://sub.example.invalid/********'), findsOneWidget);
    expect(find.byType(GlitchField), findsNothing);
  });

  testWidgets('a code that is none of the app\'s reads Not a Glitch code and '
      'the camera keeps reading', (tester) async {
    await _pump(tester);
    await _openFromTopBar(tester);
    await _scan(tester, 'hello');

    expect(find.text(_translations.scanner.notGlitchCode), findsOneWidget);
    expect(find.text(_translations.scanner.title), findsOneWidget);
    expect(_scanner.stopCount, 0);
  });

  testWidgets('a code of a TV that receives connects in the scanner and '
      'hands over to Send to TV', (tester) async {
    final sending = FakeLinkOpener.sending();
    await _pump(tester, sending: sending);
    await _openFromTopBar(tester);
    await _scan(tester, _toListener);

    expect(sending.opened.single.host, '192.168.1.24');
    expect(find.text(_translations.scanner.title), findsNothing);
    expect(find.text(_translations.deviceLink.sendToTv), findsOneWidget);
    expect(find.text(_translations.deviceLink.send), findsOneWidget);
  });

  testWidgets('closing the top bar\'s sheet while a TV link opens ends the '
      'link and opens nothing', (tester) async {
    final sending = FakeLinkOpener<SendingLink>.deferred();
    await _pump(tester, sending: sending);
    await _openFromTopBar(tester);
    await _scan(tester, _toListener);
    expect(find.text(_translations.scanner.connecting), findsOneWidget);

    Navigator.of(tester.element(find.text(_translations.scanner.title))).pop();
    // The link lands while the sheet animates out.
    await tester.pump(const Duration(milliseconds: 50));
    final link = FakeSendingLink();
    sending.pending.single.complete(Ok(link));
    await pumpFrames(tester);

    expect(link.closed, isTrue);
    expect(find.text(_translations.deviceLink.sendToTv), findsNothing);
    expect(find.text(_translations.scanner.title), findsNothing);
  });

  testWidgets('a code of a TV that sends connects in the scanner and hands '
      'over to Receive from TV', (tester) async {
    final receiving = FakeLinkOpener.receiving(
      Ok(FakeReceivingLink(payload: null)),
    );
    await _pump(tester, receiving: receiving);
    await _openFromTopBar(tester);
    await _scan(tester, _fromListener);

    expect(receiving.opened.single.host, '192.168.1.24');
    expect(find.text(_translations.scanner.title), findsNothing);
    expect(find.text(_translations.deviceLink.receiveFromTv), findsOneWidget);
    // The step holds input for a moment after it is handed a link.
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('an expired code stays in the scanner and Scan again returns '
      'the camera', (tester) async {
    await _pump(
      tester,
      sending: FakeLinkOpener.sending(Err(const LinkCodeExpired())),
    );
    await _openFromTopBar(tester);
    await _scan(tester, _toListener);

    expect(find.text(_translations.scanner.title), findsOneWidget);
    expect(find.text(_translations.deviceLink.codeExpired), findsOneWidget);

    await tester.tap(find.text(_translations.deviceLink.scanAgain));
    await pumpFrames(tester);

    expect(find.text(_translations.deviceLink.codeExpired), findsNothing);
    expect(_scanner.startCount, 2);
  });

  testWidgets('a TV that was not reached stays in the scanner', (tester) async {
    await _pump(
      tester,
      receiving: FakeLinkOpener.receiving(Err(const LinkPeerNotReached())),
    );
    await _openFromTopBar(tester);
    await _scan(tester, _fromListener);

    expect(find.text(_translations.scanner.title), findsOneWidget);
    expect(find.text(_translations.deviceLink.tvNotReached), findsOneWidget);
  });

  testWidgets('QR beside Paste opens the scanner a step deeper, and ← returns '
      'to the field', (tester) async {
    await _pump(tester);
    await tester.tap(find.byIcon(GlitchIcons.add).first);
    await pumpFrames(tester);

    await tester.tap(find.byIcon(GlitchIcons.qrScan).last);
    await pumpFrames(tester);

    expect(find.text(_translations.scanner.title), findsOneWidget);
    expect(find.byType(GlitchField), findsNothing);

    await tester.tap(find.byIcon(GlitchIcons.arrowBack).first);
    await pumpFrames(tester);

    expect(find.text(_translations.scanner.title), findsNothing);
    expect(find.byType(GlitchField), findsOneWidget);
  });

  testWidgets('a code read from K7\'s QR never fills Add\'s field', (
    tester,
  ) async {
    await _pump(tester);
    await tester.tap(find.byIcon(GlitchIcons.add).first);
    await pumpFrames(tester);
    await tester.tap(find.byIcon(GlitchIcons.qrScan).last);
    await pumpFrames(tester);
    await _scan(tester, _vless);

    expect(find.byType(GlitchField), findsNothing);
    expect(find.text(_translations.addConfig.title), findsOneWidget);
  });
}
