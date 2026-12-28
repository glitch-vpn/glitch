// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show WidgetRef;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/os_link_listener.dart';
import 'package:glitch/app/os_link_source.dart';
import 'package:glitch/app/receive_from_tv/receive_from_tv_panel.dart';
import 'package:glitch/app/receive_from_tv/receiving_link_opener.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/utils/isolated_name.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/features/home/application/config_sender.dart';
import 'package:glitch/data/net/device_link/link_client.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/features/home/application/qr_scanner.dart';
import 'package:glitch/features/home/application/send_to_tv_from_options.dart';
import 'package:glitch/features/home/presentation/send_to_tv_from_options.dart';
import 'package:glitch/features/home/presentation/send_to_tv_step.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/add_rule_wizard.dart';
import 'package:glitch/features/settings/presentation/proxy_panel.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/fake_link_opener.dart';
import '../support/fake_peer_name.dart';
import '../support/fake_qr_scanner.dart';
import '../support/fake_receiving_link.dart';
import '../support/fake_sending_link.dart';
import '../support/fake_os_link_source.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/os_link_app.dart' show linkQuestion, pumpPastLinkHold;
import '../support/pump_screen.dart';
import '../support/send_to_tv_options.dart';

final _translations = AppLocale.en.translations;
final _labels = _translations.addConfig;
final _confirm = _translations.linkConfirm;

const _subscription = 'https://sub.example.invalid/api/token123';
final _subscriptionLink = 'glitch://import/${base64Text(_subscription)}';

const _vless =
    'vless://00000000-0000-4000-8000-000000000000@ams1.example.invalid:443'
    '?type=xhttp&security=reality&sni=sni.example.invalid&path=%2Fxhttp'
    '&fp=chrome&pbk=FAKEKEY#Amsterdam%201';
final _serverLink = 'glitch://import/${base64Text(_vless)}';

const _trojan =
    'trojan://secretpw@ams3.example.invalid:8443?security=tls#Trojan%20three';
final _serversBlob = [
  _vless,
  _vless
      .replaceAll('ams1', 'ams2')
      .replaceAll('Amsterdam%201', 'Amsterdam%202'),
  _trojan,
].join(String.fromCharCode(10));
final _serversLink = 'glitch://import/${base64Text(_serversBlob)}';

final _routingLink =
    'glitch://routing/add/${base64Text(jsonEncode({
      'proxy': ['example.org'],
    }))}';

late AppDatabase _db;

Future<void> _pump(
  WidgetTester tester,
  FakeOsLinkSource source, {
  ShellMode mode = ShellMode.mobile,
  Future<IncomingLink> Function(String link)? readLink,
  List<Override> extraOverrides = const [],
}) async {
  _db = inMemoryStore();
  await pumpHome(
    tester,
    root: OsLinkListener(
      readLink: readLink ?? (raw) async => incomingLinkFrom(raw),
      child: const HomeShell(),
    ),
    mode: mode,
    overrides: [
      ...homeOverrides(
        db: _db,
        vpn: FakeVpnService(),
        groups: [
          ProviderWithServers(
            provider: manualProvider,
            servers: [savedServer(1, 'A')],
          ),
        ],
      ),
      osLinkSourceProvider.overrideWithValue(source),
      ...extraOverrides,
    ],
  );
}

/// The links are read on worker isolates, which only a real clock completes.
Future<void> _awaitWorkers(WidgetTester tester) async {
  await tester.runAsync(() => Future<void>.delayed(const Duration(seconds: 1)));
  await pumpFrames(tester);
}

Future<int> _storedServers(WidgetTester tester) async =>
    (await tester.runAsync(() => _db.select(_db.servers).get()))!.length;

Future<int> _subscriptionGroups(WidgetTester tester) async =>
    (await tester.runAsync(
      () => _db.select(_db.providers).get(),
    ))!.where((row) => row.kind == ProviderKind.subscription).length;

String? _fieldText(WidgetTester tester) {
  final fields = find.byType(TextField);
  if (fields.evaluate().isEmpty) return null;
  return tester.widget<TextField>(fields).controller?.text;
}

void main() {
  setUpAll(loadAppFonts);

  group('a subscription link', () {
    testWidgets('started with the app shows its masked address and stores '
        'nothing', (tester) async {
      await _pump(tester, FakeOsLinkSource(_subscriptionLink));
      await pumpFrames(tester);

      expect(find.text(_labels.title), findsOneWidget);
      expect(find.text('https://sub.example.invalid/********'), findsOneWidget);
      expect(find.textContaining('token123'), findsNothing);
      expect(find.textContaining('glitch://'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(await _subscriptionGroups(tester), 0);
    });

    testWidgets('arriving while the app runs opens the same confirmation', (
      tester,
    ) async {
      final source = FakeOsLinkSource();
      await _pump(tester, source);
      expect(find.text('https://sub.example.invalid/********'), findsNothing);

      source.controller.add(_subscriptionLink);
      await pumpFrames(tester);

      expect(find.text('https://sub.example.invalid/********'), findsOneWidget);
    });

    testWidgets('over http is warned about as a pasted one is, and Add still '
        'goes on', (tester) async {
      await _pump(
        tester,
        FakeOsLinkSource('glitch://import/http://sub.example.invalid/t'),
      );
      await pumpFrames(tester);

      expect(find.text(_labels.insecureLink), findsOneWidget);
      expect(find.text('http://sub.example.invalid/********'), findsOneWidget);
      expect(
        tester
            .widget<GlitchButton>(
              find.widgetWithText(GlitchButton, _labels.submit),
            )
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('over https shows no warning', (tester) async {
      await _pump(tester, FakeOsLinkSource(_subscriptionLink));
      await pumpFrames(tester);

      expect(find.text(_labels.insecureLink), findsNothing);
    });

    testWidgets('shows the address in full only when asked', (tester) async {
      await _pump(tester, FakeOsLinkSource(_subscriptionLink));
      await pumpFrames(tester);

      await pumpPastLinkHold(tester);
      await tester.tap(
        find.bySemanticsLabel(_translations.accessibility.showAddress),
      );
      await pumpFrames(tester);

      expect(find.text(_subscription), findsOneWidget);
      await tester.tap(
        find.bySemanticsLabel(_translations.accessibility.hideAddress),
      );
      await pumpFrames(tester);
      expect(find.text(_subscription), findsNothing);
    });

    testWidgets('closing it stores nothing and asks nothing', (tester) async {
      await _pump(tester, FakeOsLinkSource(_subscriptionLink));
      await pumpFrames(tester);

      await tester.binding.handlePopRoute();
      await pumpFrames(tester);

      expect(find.text('https://sub.example.invalid/********'), findsNothing);
      expect(find.text(_translations.addConfig.exit.title), findsNothing);
      expect(await _subscriptionGroups(tester), 0);
    });
  });

  group('a one-server link', () {
    testWidgets('describes the server and keeps its link and key out of '
        'sight', (tester) async {
      await _pump(tester, FakeOsLinkSource(_serverLink));
      await pumpFrames(tester);

      expect(find.text(_confirm.section.server.toUpperCase()), findsOneWidget);
      expect(find.text('Amsterdam 1'), findsOneWidget);
      expect(find.text('ams1.example.invalid:443'), findsOneWidget);
      expect(
        find.text('vless reality xhttp', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Security'), findsNothing);
      expect(find.text('sni.example.invalid'), findsOneWidget);
      expect(find.text('/xhttp'), findsOneWidget);
      expect(find.text('chrome'), findsOneWidget);
      expect(find.textContaining('FAKEKEY'), findsNothing);
      expect(find.textContaining('00000000-0000'), findsNothing);
      expect(find.textContaining('glitch://'), findsNothing);
      expect(await _storedServers(tester), 0);
    });

    testWidgets('keeps the name on screen when the transport is huge', (
      tester,
    ) async {
      final link =
          'vless://00000000-0000-4000-8000-000000000000@h.example.invalid:443'
          '?type=${'x' * 5000}%E2%80%AE#Amsterdam%201';
      await _pump(
        tester,
        FakeOsLinkSource('glitch://import/${base64Text(link)}'),
      );
      await pumpFrames(tester);

      expect(find.text('Amsterdam 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Add stores the server and closes the stepper', (tester) async {
      await _pump(tester, FakeOsLinkSource(_serverLink));
      await pumpFrames(tester);

      await pumpPastLinkHold(tester);
      await tester.tap(find.text(_labels.submit));
      await tester.pump();
      await _awaitWorkers(tester);

      expect(await _storedServers(tester), 1);
      expect(find.text('Amsterdam 1'), findsNothing);
    });

    testWidgets('Add keeps the link as it came when no fingerprint was '
        'picked', (tester) async {
      await _pump(tester, FakeOsLinkSource(_serverLink));
      await pumpFrames(tester);

      await pumpPastLinkHold(tester);
      await tester.tap(find.text(_labels.submit));
      await tester.pump();
      await _awaitWorkers(tester);

      final links =
          (await tester.runAsync(
            () => _db.select(_db.servers).get(),
          ))!.map((row) => row.rawLink).toList();
      expect(links, [_vless]);
    });
  });

  group('a confirmation a link opened', () {
    testWidgets('takes no tap until it has settled, then takes Add', (
      tester,
    ) async {
      final source = FakeOsLinkSource();
      await _pump(tester, source);
      await tester.tap(find.byIcon(GlitchIcons.add).first);
      await pumpFrames(tester);
      source.controller.add(_serverLink);
      await pumpFrames(tester);

      await tester.tap(find.text(_labels.submit), warnIfMissed: false);
      await tester.pump();
      await _awaitWorkers(tester);
      expect(await _storedServers(tester), 0);

      await pumpPastLinkHold(tester);
      await tester.tap(find.text(_labels.submit));
      await tester.pump();
      await _awaitWorkers(tester);
      expect(await _storedServers(tester), 1);
    });
  });

  group('a link with several servers', () {
    final blob = _serversBlob;
    final link = _serversLink;

    testWidgets('opens the stepper with their text in the field, storing '
        'nothing before Add', (tester) async {
      await _pump(tester, FakeOsLinkSource(link));
      await _awaitWorkers(tester);

      expect(find.text(_labels.title), findsOneWidget);
      expect(_fieldText(tester), blob);
      expect(await _storedServers(tester), 0);
    });

    testWidgets('on the television Add stores the batch without an editor', (
      tester,
    ) async {
      await _pump(tester, FakeOsLinkSource(link), mode: ShellMode.television);
      await _awaitWorkers(tester);

      expect(find.text(_labels.title), findsOneWidget);
      expect(find.text('3 SERVERS'), findsOneWidget);
      expect(_fieldText(tester), isNull);
      expect(await _storedServers(tester), 0);

      await pumpPastLinkHold(tester);
      await pumpFrames(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.select);
      await _awaitWorkers(tester);

      expect(await _storedServers(tester), 3);
    });

    testWidgets('Add stores them as a paste of the same payload would', (
      tester,
    ) async {
      await _pump(tester, FakeOsLinkSource(link));
      await _awaitWorkers(tester);

      await pumpPastLinkHold(tester);
      await tester.tap(find.text(_labels.submit));
      await tester.pump();
      await _awaitWorkers(tester);
      await _awaitWorkers(tester);

      expect(await _storedServers(tester), 3);
    });

    testWidgets('from outside leave what the person typed in the open field', (
      tester,
    ) async {
      final source = FakeOsLinkSource();
      await _pump(tester, source);
      await tester.tap(find.byIcon(GlitchIcons.add).first);
      await pumpFrames(tester);
      await tester.enterText(find.byType(TextField), 'vless://u@mine:443#mine');
      await pumpFrames(tester);

      source.controller.add(link);
      await pumpFrames(tester);

      expect(_fieldText(tester), 'vless://u@mine:443#mine');
    });
  });

  group('a link with one server', () {
    testWidgets('from outside leaves a single server the person typed', (
      tester,
    ) async {
      final source = FakeOsLinkSource();
      await _pump(tester, source);
      await tester.tap(find.byIcon(GlitchIcons.add).first);
      await pumpFrames(tester);
      await tester.enterText(find.byType(TextField), _vless);
      await _awaitWorkers(tester);

      source.controller.add(_serverLink);
      await _awaitWorkers(tester);

      expect(_fieldText(tester), _vless);
    });
  });

  group('a routing link', () {
    testWidgets('opens the routing import and not the add stepper', (
      tester,
    ) async {
      await _pump(tester, FakeOsLinkSource(_routingLink));
      await _awaitWorkers(tester);

      expect(find.text(_translations.routingImport.title), findsOneWidget);
      expect(find.text(_labels.title), findsNothing);
    });

    testWidgets('a second one while the drawer is open does not replace it', (
      tester,
    ) async {
      final source = FakeOsLinkSource();
      await _pump(tester, source);
      source.controller.add(_routingLink);
      await _awaitWorkers(tester);

      await pumpPastLinkHold(tester);
      await tester.enterText(find.byType(TextField), 'My rules');
      await pumpFrames(tester);
      source.controller.add(_routingLink);
      await _awaitWorkers(tester);

      expect(find.text(_translations.routingImport.title), findsOneWidget);
      expect(_fieldText(tester), 'My rules');
      expect(linkQuestion, findsOneWidget);
    });

    testWidgets('is left out over an address typed in the stepper', (
      tester,
    ) async {
      final source = FakeOsLinkSource();
      await _pump(tester, source);
      await tester.tap(find.byIcon(GlitchIcons.add).first);
      await pumpFrames(tester);
      await tester.enterText(find.byType(TextField), 'typed by hand');
      await pumpFrames(tester);

      source.controller.add(_routingLink);
      await _awaitWorkers(tester);

      expect(find.text(_translations.routingImport.title), findsNothing);
      expect(find.text('typed by hand'), findsOneWidget);
      expect(linkQuestion, findsOneWidget);
    });

    testWidgets('is left out over the type picked for a new rule', (
      tester,
    ) async {
      final source = FakeOsLinkSource();
      await _pump(tester, source);
      final shell = tester.element(find.byType(HomeShell));
      unawaited(
        showAddRuleWizard(
          shell,
          shell as WidgetRef,
          projection: StandardProjection.read(
            mode: CatchAll.proxyAll,
            appKind: RuleKind.app,
            groups: [ruleGroupWithRules()],
          ),
        ),
      );
      await pumpFrames(tester);
      final routing = _translations.settings.routing;
      await tester.tap(find.text(routing.entryKind.site).last);
      await pumpFrames(tester);

      source.controller.add(_routingLink);
      await _awaitWorkers(tester);

      expect(find.text(routing.wizard.domain), findsOneWidget);
      expect(find.text(_translations.routingImport.title), findsNothing);
      expect(linkQuestion, findsOneWidget);
    });

    testWidgets('of many that come at once, the first and the last are read, '
        'one at a time', (tester) async {
      final source = FakeOsLinkSource();
      final reads = <(String, Completer<IncomingLink>)>[];
      await _pump(
        tester,
        source,
        readLink: (link) {
          final read = Completer<IncomingLink>();
          reads.add((link, read));
          return read.future;
        },
      );
      final last = '$_routingLink#last';

      source.controller.add(_subscriptionLink);
      for (var press = 0; press < 20; press++) {
        source.controller.add(_routingLink);
      }
      source.controller.add(last);
      await pumpFrames(tester);
      expect([for (final (link, _) in reads) link], [_subscriptionLink]);

      reads.single.$2.complete(incomingLinkFrom(_subscriptionLink));
      await pumpFrames(tester);
      expect([for (final (link, _) in reads) link], [_subscriptionLink, last]);
      expect(openAddConfigOf(tester).flow?.confirming, isNotNull);
      expect(linkQuestion, findsNothing);

      reads.last.$2.complete(incomingLinkFrom(_routingLink));
      await _awaitWorkers(tester);
      expect(openAddConfigOf(tester).flow?.confirming, isNotNull);
      expect(linkQuestion, findsOneWidget);
    });

    testWidgets('opens over the port the proxy panel shows', (tester) async {
      final source = FakeOsLinkSource();
      await _pump(tester, source);
      unawaited(showProxyPanel(tester.element(find.byType(HomeShell))));
      await pumpFrames(tester);
      final stored = [
        for (final field in tester.widgetList<TextField>(
          find.byType(TextField),
        ))
          field.controller!.text,
      ];
      expect(stored, contains(isNotEmpty));

      source.controller.add(_routingLink);
      await _awaitWorkers(tester);

      expect(find.text(_translations.routingImport.title), findsOneWidget);
    });

    testWidgets('pasted into the stepper opens the same drawer', (
      tester,
    ) async {
      await _pump(tester, FakeOsLinkSource());
      await tester.tap(find.byIcon(GlitchIcons.add).first);
      await pumpFrames(tester);

      await tester.enterText(find.byType(TextField), _routingLink);
      await _awaitWorkers(tester);
      await _awaitWorkers(tester);

      expect(find.text(_translations.routingImport.title), findsOneWidget);
    });
  });

  group('a link that cannot be imported', () {
    testWidgets('is a warning and opens nothing', (tester) async {
      final source = FakeOsLinkSource();
      await _pump(tester, source);

      source.controller.add('glitch://import/not-a-payload');
      await pumpFrames(tester);

      expect(
        find.text(_translations.configImport.malformedLink),
        findsOneWidget,
      );
      expect(find.text(_labels.title), findsNothing);
    });

    testWidgets('names an encrypted link', (tester) async {
      final source = FakeOsLinkSource();
      await _pump(tester, source);

      source.controller.add('glitch://crypt2/abcdef');
      await pumpFrames(tester);

      expect(find.text(_labels.appLinks(app: 'Happ')), findsOneWidget);
    });

    testWidgets('of another scheme opens nothing and says nothing', (
      tester,
    ) async {
      final source = FakeOsLinkSource('happ://add/abc');
      await _pump(tester, source);

      source.controller.add('incy://import/abc');
      source.controller.add('://import/abc');
      await pumpFrames(tester);

      expect(find.text(_translations.configImport.malformedLink), findsNothing);
      expect(find.text(_labels.title), findsNothing);
      expect(_fieldText(tester), isNull);
    });
  });

  testWidgets('a link arriving over a stepper the user is typing in shows its '
      'confirmation there', (tester) async {
    final source = FakeOsLinkSource();
    await _pump(tester, source);
    await tester.tap(find.byIcon(GlitchIcons.add).first);
    await pumpFrames(tester);

    source.controller.add(_subscriptionLink);
    await pumpFrames(tester);

    expect(find.text('https://sub.example.invalid/********'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  group('a device link', () {
    const toListener = 'glitch://link/to-listener/192.168.1.24:41873/K7QM2X';
    const fromListener =
        'glitch://link/from-listener/192.168.1.24:41873/K7QM2X';
    const address = '192.168.1.24:41873';

    late FakeLinkOpener<SendingLink> sending;
    late FakeLinkOpener<ReceivingLink> receiving;
    late FakeQrScanner scanner;
    late FakeOsLinkSource source;

    Future<void> pumpApp(
      WidgetTester tester,
      ShellMode mode, {
      LinkOpener<SendingLink>? sendOpener,
      LinkOpener<ReceivingLink>? receiveOpener,
    }) async {
      source = FakeOsLinkSource();
      sending = FakeLinkOpener.sending();
      receiving = FakeLinkOpener.receiving();
      scanner = FakeQrScanner([const ScannerReady()]);
      await _pump(
        tester,
        source,
        mode: mode,
        extraOverrides: [
          configSenderOpenerProvider.overrideWithValue(
            sendOpener ?? sending.opener,
          ),
          receivingLinkOpenerProvider.overrideWithValue(
            receiveOpener ?? receiving.opener,
          ),
          qrScannerProvider.overrideWithValue(scanner),
        ],
      );
    }

    // The advanced shell keeps a search field of its own beside the form's.
    List<String> fields(WidgetTester tester) {
      final texts = [
        for (final field in tester.widgetList<TextField>(
          find.byType(TextField),
        ))
          field.controller!.text,
      ];
      return texts.sublist(texts.length - 2);
    }

    Future<void> deliver(WidgetTester tester, String link) async {
      source.controller.add(link);
      await pumpFrames(tester);
    }

    Future<void> openSendByHand(WidgetTester tester) async {
      await tester.tap(find.byIcon(GlitchIcons.add).first);
      await pumpFrames(tester);
      await tester.tap(find.text(_translations.deviceLink.sendToTv));
      await pumpFrames(tester);
    }

    Future<void> openReceiveByHand(WidgetTester tester) async {
      unawaited(showReceiveFromTv(tester.element(find.byType(HomeShell))));
      await pumpFrames(tester);
    }

    Future<void> openScanner(WidgetTester tester, ShellMode mode) async {
      if (!mode.hasCamera) return;
      await tester.tap(find.text(_translations.scanner.title));
      await pumpFrames(tester);
    }

    Future<void> type(WidgetTester tester) async {
      final field = find.byType(TextField);
      final count = field.evaluate().length;
      await tester.enterText(field.at(count - 2), '192.168.1.9:1111');
      await tester.enterText(field.at(count - 1), 'K7QM2X');
      await pumpFrames(tester);
    }

    Future<void> connect(WidgetTester tester) async {
      await tester.tap(find.text(_translations.deviceLink.connect));
      await pumpFrames(tester);
    }

    final peer = isolatedName(defaultPeerName);
    final toPeer = _translations.deviceLink.to(name: peer);
    final receivingFromPeer = _translations.deviceLink.receivingFrom(
      name: peer,
    );

    for (final mode in [
      ShellMode.mobile,
      ShellMode.desktopSimple,
      ShellMode.desktopAdvanced,
    ]) {
      group('$mode', () {
        testWidgets('to the listener opens Send to TV filled, with the scanner '
            'closed and nothing opened until Connect', (tester) async {
          await pumpApp(tester, mode);

          await deliver(tester, toListener);

          expect(find.text(_labels.title), findsNothing);
          expect(fields(tester), [address, 'K7Q-M2X']);
          expect(find.text(_translations.deviceLink.sendToTv), findsWidgets);
          expect(scanner.startCount, 0);
          expect(sending.opened, isEmpty);

          await pumpPastLinkHold(tester);
          await connect(tester);

          expect(sending.opened, [
            (host: '192.168.1.24', port: 41873, code: 'K7QM2X'),
          ]);
        });

        testWidgets('from the listener opens Receive from TV filled, with the '
            'scanner closed and nothing opened until Connect', (tester) async {
          await pumpApp(tester, mode);

          await deliver(tester, fromListener);

          expect(fields(tester), [address, 'K7Q-M2X']);
          expect(
            find.text(_translations.deviceLink.receiveFromTv),
            findsOneWidget,
          );
          expect(scanner.startCount, 0);
          expect(receiving.opened, isEmpty);

          await pumpPastLinkHold(tester);
          await connect(tester);

          expect(receiving.opened, [
            (host: '192.168.1.24', port: 41873, code: 'K7QM2X'),
          ]);
        });
      });
    }

    for (final link in [toListener, fromListener]) {
      testWidgets('is ignored on the television: $link', (tester) async {
        await pumpApp(tester, ShellMode.television);

        await deliver(tester, link);

        expect(find.byType(TextField), findsNothing);
        expect(find.text(_labels.title), findsNothing);
        expect(find.text(_translations.deviceLink.receiveFromTv), findsNothing);
        expect(sending.opened, isEmpty);
        expect(receiving.opened, isEmpty);
      });
    }

    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      group('$mode over a step that is open', () {
        testWidgets('an untouched Send to TV step takes a to-listener link and '
            'closes its scanner', (tester) async {
          await pumpApp(tester, mode);
          await openSendByHand(tester);
          await openScanner(tester, mode);

          await deliver(tester, toListener);

          expect(fields(tester), [address, 'K7Q-M2X']);
          expect(find.text(_labels.title), findsNothing);
          if (mode.hasCamera) {
            expect(scanner.startCount, 1);
            expect(scanner.stopCount, greaterThan(0));
          }
          expect(sending.opened, isEmpty);
        });

        testWidgets('an untouched Receive from TV step takes a from-listener '
            'link and closes its scanner', (tester) async {
          await pumpApp(tester, mode);
          await openReceiveByHand(tester);
          await openScanner(tester, mode);

          await deliver(tester, fromListener);

          expect(fields(tester), [address, 'K7Q-M2X']);
          if (mode.hasCamera) {
            expect(scanner.startCount, 1);
            expect(scanner.stopCount, greaterThan(0));
          }
          expect(receiving.opened, isEmpty);
          await pumpPastLinkHold(tester);
        });

        testWidgets('a Send to TV step the person typed in is left as it is by '
            'a link of either direction', (tester) async {
          await pumpApp(tester, mode);
          await openSendByHand(tester);
          await type(tester);
          final typed = fields(tester);

          await deliver(tester, toListener);
          await deliver(tester, fromListener);

          expect(fields(tester), typed);
          expect(
            find.text(_translations.deviceLink.receiveFromTv),
            findsNothing,
          );
        });

        testWidgets('a Receive from TV step the person typed in is left as it '
            'is by a link of either direction', (tester) async {
          await pumpApp(tester, mode);
          await openReceiveByHand(tester);
          await type(tester);
          final typed = fields(tester);

          await deliver(tester, fromListener);
          await deliver(tester, toListener);

          expect(fields(tester), typed);
          expect(find.text(_translations.deviceLink.sendToTv), findsNothing);
        });

        testWidgets('a step that is connecting is left as it is', (
          tester,
        ) async {
          final opened = <String>[];
          final answer = Completer<Result<ReceivingLink, LinkFailure>>();
          await pumpApp(
            tester,
            mode,
            receiveOpener: ({required address, required port, required code}) {
              opened.add(address.address);
              return answer.future;
            },
          );
          await openReceiveByHand(tester);
          await type(tester);
          final typed = fields(tester);
          await connect(tester);
          expect(opened, hasLength(1));

          await deliver(tester, fromListener);
          await deliver(tester, toListener);

          expect(fields(tester), typed);
          expect(opened, hasLength(1));
          expect(find.text(_translations.deviceLink.sendToTv), findsNothing);

          answer.complete(const Err(LinkPeerNotReached()));
          await pumpFrames(tester);
        });

        testWidgets('a Send to TV step that holds a link is left as it is', (
          tester,
        ) async {
          final link = FakeSendingLink();
          await pumpApp(
            tester,
            mode,
            sendOpener: FakeLinkOpener.sending(Ok(link)).opener,
          );
          await openSendByHand(tester);
          await type(tester);
          await connect(tester);
          expect(find.text(toPeer), findsOneWidget);

          await deliver(tester, toListener);
          await deliver(tester, fromListener);

          expect(find.text(toPeer), findsOneWidget);
          expect(
            find.text(_translations.deviceLink.receiveFromTv),
            findsNothing,
          );
          expect(link.closed, isFalse);
        });

        testWidgets('a Receive from TV step that is receiving is left as it '
            'is', (tester) async {
          final link = FakeReceivingLink();
          await pumpApp(
            tester,
            mode,
            receiveOpener: FakeLinkOpener.receiving(Ok(link)).opener,
          );
          await openReceiveByHand(tester);
          await type(tester);
          await connect(tester);
          expect(find.text(receivingFromPeer), findsOneWidget);

          await deliver(tester, fromListener);
          await deliver(tester, toListener);

          expect(find.text(receivingFromPeer), findsOneWidget);
          expect(find.text(_labels.title), findsNothing);
          expect(find.text(_translations.deviceLink.sendToTv), findsNothing);
          expect(link.closed, isFalse);
        });

        testWidgets('an untouched Receive from TV step gives way to a '
            'to-listener link', (tester) async {
          await pumpApp(tester, mode);
          await openReceiveByHand(tester);

          await deliver(tester, toListener);
          await pumpPastLinkHold(tester);

          expect(fields(tester), [address, 'K7Q-M2X']);
          expect(
            find.text(_translations.deviceLink.receiveFromTv),
            findsNothing,
          );
          expect(find.text(_translations.deviceLink.sendToTv), findsWidgets);
        });

        testWidgets('an untouched Send to TV step gives way to a '
            'from-listener link', (tester) async {
          await pumpApp(tester, mode);
          await openSendByHand(tester);

          await deliver(tester, fromListener);
          await pumpPastLinkHold(tester);

          expect(fields(tester), [address, 'K7Q-M2X']);
          expect(
            find.text(_translations.deviceLink.receiveFromTv),
            findsOneWidget,
          );
          expect(find.text(_translations.deviceLink.sendToTv), findsNothing);
        });
      });
    }

    group('over Send to TV opened from the options of a config', () {
      // The phone holds the step in the picker, the advanced table in a drawer
      // of its own.
      Future<void> openFromOptions(WidgetTester tester, ShellMode mode) async {
        if (mode == ShellMode.mobile) {
          await openSendToTvFromOwnServerOptions(tester);
          return;
        }
        unawaited(
          showSendToTv(
            tester.element(find.byType(HomeShell)),
            serverSendChoice(savedServer(1, 'A')),
          ),
        );
        await pumpFrames(tester);
      }

      SendToTvFromOptions openStep(WidgetTester tester) =>
          openAddConfigOf(tester).sendToTvFromOptions!;

      for (final mode in [ShellMode.mobile, ShellMode.desktopAdvanced]) {
        group('$mode', () {
          testWidgets('an untouched step takes a to-listener link and keeps '
              'its config', (tester) async {
            await pumpApp(tester, mode);
            await openFromOptions(tester, mode);
            final step = openStep(tester).flow;

            await deliver(tester, toListener);

            expect(fields(tester), [address, 'K7Q-M2X']);
            expect(find.text(_labels.title), findsNothing);
            expect(openStep(tester).flow, same(step));
            expect(step.presetChoice?.name, 'A');
            expect(sending.opened, isEmpty);

            await pumpPastLinkHold(tester);
            await connect(tester);

            expect(sending.opened, hasLength(1));
            expect(find.text(toPeer), findsOneWidget);
            expect(step.choice, same(step.presetChoice));
            expect(step.canSend, isTrue);
          });

          testWidgets('a step the person typed in is left as it is by a link '
              'of either direction, and nothing closes', (tester) async {
            await pumpApp(tester, mode);
            await openFromOptions(tester, mode);
            final step = openStep(tester).flow;
            await type(tester);
            final typed = fields(tester);

            await deliver(tester, toListener);
            await deliver(tester, fromListener);

            expect(fields(tester), typed);
            expect(openStep(tester).flow, same(step));
            expect(find.text(_labels.title), findsNothing);
            expect(
              find.text(_translations.deviceLink.receiveFromTv),
              findsNothing,
            );
          });

          testWidgets('a step that holds a link is left as it is by a link '
              'of either direction, and nothing closes', (tester) async {
            final link = FakeSendingLink();
            await pumpApp(
              tester,
              mode,
              sendOpener: FakeLinkOpener.sending(Ok(link)).opener,
            );
            await openFromOptions(tester, mode);
            await type(tester);
            await connect(tester);
            expect(find.text(toPeer), findsOneWidget);

            await deliver(tester, toListener);
            await deliver(tester, fromListener);

            expect(find.text(toPeer), findsOneWidget);
            expect(find.text(_labels.title), findsNothing);
            expect(
              find.text(_translations.deviceLink.receiveFromTv),
              findsNothing,
            );
            expect(link.closed, isFalse);
          });
        });
      }
    });

    group('a link of any other kind from outside', () {
      final links = {
        'an import': _subscriptionLink,
        'several servers': _serversLink,
        'a routing profile': _routingLink,
      };

      Future<void> deliverParsed(WidgetTester tester, String link) async {
        source.controller.add(link);
        await _awaitWorkers(tester);
      }

      for (final entry in links.entries) {
        testWidgets('${entry.key} leaves a Send to TV opened from options '
            'that holds a link open', (tester) async {
          final link = FakeSendingLink();
          await pumpApp(
            tester,
            ShellMode.mobile,
            sendOpener: FakeLinkOpener.sending(Ok(link)).opener,
          );
          await openSendToTvFromOwnServerOptions(tester);
          await type(tester);
          await connect(tester);
          expect(find.text(toPeer), findsOneWidget);

          await deliverParsed(tester, entry.value);

          expect(find.text(toPeer), findsOneWidget);
          expect(find.text(_labels.title), findsNothing);
          expect(link.closed, isFalse);
        });

        testWidgets('${entry.key} leaves a Receive from TV that is receiving '
            'open', (tester) async {
          final link = FakeReceivingLink();
          await pumpApp(
            tester,
            ShellMode.mobile,
            receiveOpener: FakeLinkOpener.receiving(Ok(link)).opener,
          );
          await openReceiveByHand(tester);
          await type(tester);
          await connect(tester);
          expect(find.text(receivingFromPeer), findsOneWidget);

          await deliverParsed(tester, entry.value);

          expect(find.text(receivingFromPeer), findsOneWidget);
          expect(find.text(_labels.title), findsNothing);
          expect(link.closed, isFalse);
        });
      }

      testWidgets('an import opens its panel over an untouched step from '
          'options', (tester) async {
        await pumpApp(tester, ShellMode.mobile);
        await openSendToTvFromOwnServerOptions(tester);

        await deliverParsed(tester, _subscriptionLink);

        expect(find.text(_labels.title), findsOneWidget);
      });
    });

    testWidgets('over an idle add stepper opens Send to TV in it, and a tap '
        'meant for Add does not reach Connect until the step has settled', (
      tester,
    ) async {
      await pumpApp(tester, ShellMode.mobile);
      await tester.tap(find.byIcon(GlitchIcons.add).first);
      await pumpFrames(tester);

      await deliver(tester, toListener);
      await tester.tap(
        find.text(_translations.deviceLink.connect),
        warnIfMissed: false,
      );
      await pumpFrames(tester);

      expect(fields(tester), [address, 'K7Q-M2X']);
      expect(scanner.startCount, 0);
      expect(sending.opened, isEmpty);

      await pumpPastLinkHold(tester);
      await connect(tester);

      expect(sending.opened, hasLength(1));
    });

    testWidgets('over an untouched Send to TV step holds its input until the '
        'fields have settled', (tester) async {
      await pumpApp(tester, ShellMode.desktopSimple);
      await openSendByHand(tester);

      await deliver(tester, toListener);
      await tester.tap(
        find.text(_translations.deviceLink.connect),
        warnIfMissed: false,
      );
      await pumpFrames(tester);

      expect(sending.opened, isEmpty);

      await pumpPastLinkHold(tester);
      await connect(tester);

      expect(sending.opened, hasLength(1));
    });
  });
}
