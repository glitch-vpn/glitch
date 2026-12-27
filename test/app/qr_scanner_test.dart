// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart' show TextField;
import 'package:flutter/widgets.dart'
    show EditableText, EditableTextState, Navigator;
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/os_link_listener.dart';
import 'package:glitch/app/os_link_source.dart';
import 'package:glitch/app/receive_from_tv/receive_from_tv_panel.dart';
import 'package:glitch/app/receive_from_tv/receiving_link_opener.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/link_form.dart';
import 'package:glitch/data/net/device_link/link_client.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/features/home/application/config_sender.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';
import 'package:glitch/features/home/application/send_to_tv_flow.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/fake_link_opener.dart';
import '../support/fake_os_link_source.dart';
import '../support/fake_qr_scanner.dart';
import '../support/fake_receiving_link.dart';
import '../support/fake_sending_link.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';
import '../support/send_to_tv_options.dart';

final _translations = AppLocale.en.translations;

const _toListener = 'glitch://link/to-listener/192.168.1.24:41873/K7QM2X';
const _fromListener = 'glitch://link/from-listener/192.168.1.24:41873/K7QM2X';
const _vless =
    'vless://00000000-0000-4000-8000-000000000000@ams1.example.invalid:443'
    '?type=xhttp&security=reality&sni=sni.example.invalid&path=%2Fxhttp'
    '&fp=chrome&pbk=FAKEKEY#Amsterdam%201';
const _subscription = 'https://sub.example.invalid/api/token123';

late FakeQrScanner _scanner;
late FakeOsLinkSource _links;

Future<void> _pump(
  WidgetTester tester, {
  FakeLinkOpener<SendingLink>? sending,
  FakeLinkOpener<ReceivingLink>? receiving,
  ShellMode mode = ShellMode.mobile,
}) async {
  _scanner = FakeQrScanner([const ScannerReady()]);
  _links = FakeOsLinkSource();
  await pumpHome(
    tester,
    root: OsLinkListener(
      readLink: (raw) async => incomingLinkFrom(raw),
      child: const HomeShell(),
    ),
    mode: mode,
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
      osLinkSourceProvider.overrideWithValue(_links),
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

Future<void> _deliver(WidgetTester tester, String link) async {
  _links.controller.add(link);
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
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

  final routing =
      'glitch://routing/add/${base64Text(jsonEncode({
        'Name': 'Rules',
        'DirectSites': ['domain:example.invalid'],
      }))}';
  for (final mode in [ShellMode.mobile, ShellMode.tablet]) {
    for (final (name, code) in [
      ('Receive from TV', _fromListener),
      ('routing', routing),
    ]) {
      testWidgets('${mode.name}: a $name code cancelled over a pasted '
          'subscription asks once until the scanner is opened anew', (
        tester,
      ) async {
        await _pump(tester, mode: mode);
        await tester.tap(find.byIcon(GlitchIcons.add).first);
        await pumpFrames(tester);
        await tester.enterText(find.byType(EditableText).last, _subscription);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 300)),
        );
        await pumpFrames(tester);
        await tester.tap(find.byIcon(GlitchIcons.qrScan).last);
        await pumpFrames(tester);
        await _scan(tester, code);
        expect(find.text(_translations.addConfig.exit.title), findsOneWidget);

        await tester.tap(find.text(_translations.common.cancel).last);
        await pumpFrames(tester);
        expect(find.text(_translations.scanner.connecting), findsNothing);
        await _scan(tester, code);
        expect(find.text(_translations.addConfig.exit.title), findsNothing);

        await _scan(tester, 'hello');
        expect(find.text(_translations.scanner.notGlitchCode), findsOneWidget);

        await tester.tap(find.byIcon(GlitchIcons.arrowBack).first);
        await pumpFrames(tester);
        await tester.tap(find.byIcon(GlitchIcons.qrScan).last);
        await pumpFrames(tester);
        await _scan(tester, code);
        expect(find.text(_translations.addConfig.exit.title), findsOneWidget);
      });
    }
  }

  for (final typed in [
    'abc',
    'vless://11111111-2222-3333-4444-555555555555@a.example.invalid:443#Mine',
    'https://sub.example.invalid/x?token=1',
  ]) {
    testWidgets('the stepper\'s own scanner shows a scan\'s confirmation over '
        'typed text "$typed"', (tester) async {
      await _pump(tester);
      await tester.tap(find.byIcon(GlitchIcons.add).first);
      await pumpFrames(tester);
      await tester.enterText(find.byType(EditableText).first, typed);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 1)),
      );
      await pumpFrames(tester);
      await tester.tap(find.byIcon(GlitchIcons.qrScan).last);
      await pumpFrames(tester);
      expect(find.text(_translations.scanner.title), findsOneWidget);

      await _scan(tester, _vless);

      expect(find.text(_translations.scanner.title), findsNothing);
      expect(find.text('Amsterdam 1'), findsWidgets);
    });
  }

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

  group('an Amnezia key without a usable tunnel', () {
    final keys = {
      'paid service': {
        'config_version': 2,
        'api_config': {'service_type': 'amnezia-premium'},
      },
      'full access': {
        'hostName': 'vpn.example.invalid',
        'userName': 'synthetic-admin',
        'password': 'synthetic-password',
        'containers': [
          {'container': 'amnezia-awg2', 'awg': <String, Object>{}},
          {'container': 'amnezia-openvpn', 'openvpn': <String, Object>{}},
        ],
      },
    };
    for (final entry in keys.entries) {
      final key = 'vpn://${base64Text(jsonEncode(entry.value))}';
      final unsupported =
          entry.key == 'full access'
              ? _translations.configImport.fullAccessAmneziaKey
              : [
                _translations.addConfig.rejected(count: 1),
                _translations.subscription.noServers.unsupportedFormat,
              ].join('\n');

      testWidgets('${entry.key} shows the unsupported message when scanned', (
        tester,
      ) async {
        await _pump(tester);
        await _openFromTopBar(tester);
        await _scan(tester, key);

        expect(find.text(unsupported), findsOneWidget);
        expect(find.text(_translations.scanner.notGlitchCode), findsNothing);
        expect(find.text(_translations.scanner.title), findsOneWidget);
        expect(_scanner.stopCount, 0);
      });

      testWidgets('${entry.key} shows the same message from a deep link', (
        tester,
      ) async {
        await _pump(tester);
        await _deliver(tester, 'glitch://import/${base64Text(key)}');

        expect(find.text(unsupported), findsOneWidget);
        expect(find.text(_translations.addConfig.title), findsNothing);
      });

      testWidgets('${entry.key} shows the same message from pasted input', (
        tester,
      ) async {
        await _pump(tester);
        await tester.tap(find.byIcon(GlitchIcons.add).first);
        await pumpFrames(tester);
        await tester.enterText(find.byType(EditableText).first, key);
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 1)),
        );
        await pumpFrames(tester);
        await tester.tap(find.text(_translations.addConfig.submit));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(seconds: 1)),
        );
        await pumpFrames(tester);

        expect(find.text(unsupported), findsOneWidget);
      });
    }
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
    expect(
      tester
          .state<EditableTextState>(find.byType(EditableText))
          .widget
          .focusNode
          .hasFocus,
      isTrue,
    );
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

  group('the scanner a form opens', () {
    Future<void> openSendForm(WidgetTester tester) async {
      await tester.tap(find.byIcon(GlitchIcons.add).first);
      await pumpFrames(tester);
      await tester.tap(find.text(_translations.deviceLink.sendToTv));
      await pumpFrames(tester);
    }

    Future<void> openReceiveForm(WidgetTester tester) async {
      unawaited(showReceiveFromTv(tester.element(find.byType(HomeShell))));
      await pumpFrames(tester);
    }

    Future<void> openScanner(WidgetTester tester) async {
      await tester.tap(find.text(_translations.scanner.title));
      await pumpFrames(tester);
    }

    Future<void> back(WidgetTester tester) async {
      await tester.tap(find.byIcon(GlitchIcons.arrowBack).first);
      await pumpFrames(tester);
    }

    for (final (name, open) in [
      ('Send to TV', openSendForm),
      ('Receive from TV', openReceiveForm),
    ]) {
      testWidgets('$name opens on empty fields with the focus in Address', (
        tester,
      ) async {
        await _pump(tester);
        await open(tester);

        final fields = tester.widgetList<TextField>(find.byType(TextField));
        expect(fields.map((field) => field.controller!.text), ['', '']);
        expect(fields.first.focusNode?.hasFocus, isTrue);
        expect(_scanner.startCount, 0);
        expect(find.text(_translations.scanner.title), findsOneWidget);
        expect(
          tester
              .widget<GlitchButton>(
                find.widgetWithText(
                  GlitchButton,
                  _translations.deviceLink.connect,
                ),
              )
              .onPressed,
          isNull,
        );
      });

      testWidgets('$name: the link opens the scanner a step deeper and ← '
          'returns to the fields', (tester) async {
        await _pump(tester);
        await open(tester);

        await openScanner(tester);

        expect(_scanner.startCount, 1);
        expect(find.byType(TextField), findsNothing);
        expect(find.text(_translations.deviceLink.connect), findsNothing);

        await back(tester);

        expect(_scanner.stopCount, greaterThan(0));
        expect(find.byType(TextField), findsNWidgets(2));
        expect(find.text(_translations.deviceLink.connect), findsOneWidget);
      });

      testWidgets('$name: a subscription read there opens its confirmation', (
        tester,
      ) async {
        await _pump(tester);
        await open(tester);
        await openScanner(tester);

        await _scan(tester, _subscription);

        expect(
          find.text('https://sub.example.invalid/********'),
          findsOneWidget,
        );
        expect(find.text(_translations.scanner.title), findsNothing);
        expect(find.byType(GlitchField), findsNothing);
      });

      testWidgets("$name: a code that is none of the app's reads Not a Glitch "
          'code and the camera keeps reading', (tester) async {
        await _pump(tester);
        await open(tester);
        await openScanner(tester);

        await _scan(tester, 'hello');

        expect(find.text(_translations.scanner.notGlitchCode), findsOneWidget);
        expect(_scanner.stopCount, 0);
      });
    }

    for (final (name, open) in <(String, Future<void> Function(WidgetTester))>[
      ('the bar', _openFromTopBar),
      (
        'Add',
        (tester) async {
          await tester.tap(find.byIcon(GlitchIcons.add).first);
          await pumpFrames(tester);
          await tester.tap(find.byIcon(GlitchIcons.qrScan).last);
          await pumpFrames(tester);
        },
      ),
      (
        'Send to TV',
        (tester) async {
          await openSendForm(tester);
          await openScanner(tester);
        },
      ),
      (
        'Receive from TV',
        (tester) async {
          await openReceiveForm(tester);
          await openScanner(tester);
        },
      ),
    ]) {
      testWidgets('$name: a refused routing profile is told once and another '
          'code is read at once', (tester) async {
        await _pump(tester);
        await open(tester);
        final refused = 'glitch://routing/add/${base64Text('{}')}';

        await _scan(tester, refused);
        expect(
          find.text(_translations.routingLink.refused.profile),
          findsOneWidget,
        );
        final starts = _scanner.startCount;
        await _scan(tester, refused);
        expect(_scanner.startCount, starts);

        await _scan(tester, _vless);
        expect(find.text(_translations.scanner.title), findsNothing);
        expect(find.text('Amsterdam 1'), findsWidgets);
      });
    }

    for (final mode in [ShellMode.mobile, ShellMode.tablet]) {
      testWidgets('${mode.name}: a subscription scanned from Send to TV with a '
          'typed address opens its confirmation', (tester) async {
        await _pump(tester, mode: mode);
        await openSendForm(tester);
        await tester.enterText(
          find
              .descendant(
                of: find.byType(LinkForm),
                matching: find.byType(TextField),
              )
              .first,
          '192.168',
        );
        await tester.pump();
        await openScanner(tester);

        await _scan(tester, _subscription);

        expect(
          find.text('https://sub.example.invalid/********'),
          findsOneWidget,
        );
        expect(find.text(_translations.scanner.title), findsNothing);
      });
    }

    testWidgets('Send to TV: a TV code that receives replaces the form with '
        'the choice', (tester) async {
      final sending = FakeLinkOpener.sending();
      await _pump(tester, sending: sending);
      await openSendForm(tester);
      await openScanner(tester);

      await _scan(tester, _toListener);

      expect(sending.opened.single.host, '192.168.1.24');
      expect(find.text(_translations.scanner.title), findsNothing);
      expect(find.text(_translations.deviceLink.send), findsOneWidget);
    });

    testWidgets('Send to TV: a TV code that sends hands over to Receive from '
        'TV', (tester) async {
      final receiving = FakeLinkOpener.receiving(
        Ok(FakeReceivingLink(payload: null)),
      );
      await _pump(tester, receiving: receiving);
      await openSendForm(tester);
      await openScanner(tester);

      await _scan(tester, _fromListener);

      expect(receiving.opened.single.host, '192.168.1.24');
      expect(find.text(_translations.deviceLink.receiveFromTv), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('Receive from TV: a TV code that sends replaces the form with '
        'the wait', (tester) async {
      final receiving = FakeLinkOpener.receiving(
        Ok(FakeReceivingLink(payload: null)),
      );
      await _pump(tester, receiving: receiving);
      await openReceiveForm(tester);
      await openScanner(tester);

      await _scan(tester, _fromListener);

      expect(receiving.opened.single.host, '192.168.1.24');
      expect(find.text(_translations.scanner.title), findsNothing);
      expect(find.text(_translations.deviceLink.receiveFromTv), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('Receive from TV: a TV code that receives opens Send to TV at '
        'its choice', (tester) async {
      final sending = FakeLinkOpener.sending();
      await _pump(tester, sending: sending);
      await openReceiveForm(tester);
      await openScanner(tester);

      await _scan(tester, _toListener);

      expect(sending.opened.single.host, '192.168.1.24');
      expect(find.text(_translations.deviceLink.send), findsOneWidget);
    });

    testWidgets('Send to TV with a typed address keeps its scanner and fields '
        'when a subscription link arrives', (tester) async {
      await _pump(tester);
      await openSendForm(tester);
      await tester.enterText(
        find.byType(TextField).first,
        '192.168.1.24:41873',
      );
      await tester.pump();
      await openScanner(tester);

      await _deliver(tester, 'glitch://import/${base64Text(_subscription)}');

      expect(find.text('https://sub.example.invalid/********'), findsNothing);
      expect(find.text(_translations.scanner.title), findsOneWidget);
      await back(tester);
      expect(
        tester
            .widgetList<TextField>(find.byType(TextField))
            .first
            .controller!
            .text,
        '192.168.1.24:41873',
      );
    });

    testWidgets('a TV link from outside does not take over a scan that is '
        'connecting', (tester) async {
      final sending = FakeLinkOpener<SendingLink>.deferred();
      await _pump(tester, sending: sending);
      await openSendForm(tester);
      await openScanner(tester);
      await _scan(tester, _toListener);
      expect(find.text(_translations.scanner.connecting), findsOneWidget);

      await _deliver(tester, _toListener);

      expect(find.text(_translations.scanner.connecting), findsOneWidget);
      final link = FakeSendingLink();
      sending.pending.single.complete(Ok(link));
      await pumpFrames(tester);
      expect(link.closed, isFalse);
      expect(find.text(_translations.deviceLink.send), findsOneWidget);
    });

    testWidgets('a from-listener link from outside leaves the Receive from TV '
        'that a scan opened as it is', (tester) async {
      final link = FakeReceivingLink(payload: null);
      await _pump(tester, receiving: FakeLinkOpener.receiving(Ok(link)));
      await openReceiveForm(tester);
      await openScanner(tester);
      await _scan(tester, _fromListener);
      await tester.pump(const Duration(seconds: 1));
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      );
      final receiving = container.read(openReceiveFromTvProvider).flow;
      expect(receiving, isNotNull);

      await _deliver(tester, _fromListener);

      expect(link.closed, isFalse);
      expect(container.read(openReceiveFromTvProvider).flow, same(receiving));
      expect(find.text(_translations.deviceLink.receiveFromTv), findsOneWidget);
    });

    group('opened from the options of an own server', () {
      Future<void> openFromOptions(WidgetTester tester) async {
        await openSendToTvFromOwnServerOptions(tester);
        await openScanner(tester);
      }

      testWidgets('a TV code that receives keeps the config on the step it '
          'leads to, in the same container', (tester) async {
        final sending = FakeLinkOpener.sending();
        await _pump(tester, sending: sending);
        await openFromOptions(tester);
        final form = openAddConfigOf(tester).sendToTvFromOptions!.flow;

        await _scan(tester, _toListener);

        final step = openAddConfigOf(tester).sendToTvFromOptions!.flow;
        expect(step, isNot(same(form)));
        expect(step.phase, SendToTvPhase.choose);
        expect(step.choice, same(step.presetChoice));
        expect(step.choice?.name, 'A');
        expect(step.canSend, isTrue);
        expect(sending.opened.single.host, '192.168.1.24');
        expect(find.text(_translations.addConfig.title), findsNothing);
        expect(find.text(_translations.deviceLink.send), findsOneWidget);
        // The step opened from outside holds its input for a moment.
        await tester.pump(const Duration(seconds: 1));
      });

      testWidgets('a TV code that sends goes to Receive from TV as from '
          'anywhere, and the options step ends', (tester) async {
        final receiving = FakeLinkOpener.receiving(
          Ok(FakeReceivingLink(payload: null)),
        );
        final sending = FakeSendingLink();
        await _pump(
          tester,
          sending: FakeLinkOpener.sending(Ok(sending)),
          receiving: receiving,
        );
        await openFromOptions(tester);

        await _scan(tester, _fromListener);

        expect(receiving.opened.single.host, '192.168.1.24');
        expect(
          find.text(_translations.deviceLink.receiveFromTv),
          findsOneWidget,
        );
        expect(find.text(_translations.addConfig.title), findsNothing);
        expect(openAddConfigOf(tester).sendToTvFromOptions, isNull);
        // The wait for the TV's data runs on a timer.
        await tester.pump(const Duration(seconds: 2));
      });
    });

    testWidgets('an expired code after a scan from Send to TV stays in the '
        'scanner, and ← returns to the fields', (tester) async {
      await _pump(
        tester,
        sending: FakeLinkOpener.sending(Err(const LinkCodeExpired())),
      );
      await openSendForm(tester);
      await openScanner(tester);

      await _scan(tester, _toListener);
      expect(find.text(_translations.deviceLink.codeExpired), findsOneWidget);

      await back(tester);
      expect(find.byType(TextField), findsNWidgets(2));
    });
  });
}
