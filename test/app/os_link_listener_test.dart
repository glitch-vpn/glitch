// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/home_shell.dart';
import 'package:glitch_vpn/app/os_link_listener.dart';
import 'package:glitch_vpn/app/os_link_source.dart';
import 'package:glitch_vpn/core/theme/glitch_icons.g.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/sources/incoming_link.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';

final _translations = AppLocale.en.translations;
final _labels = _translations.addConfig;
final _confirm = _translations.linkConfirm;

const _subscription = 'https://sub.example.invalid/api/token123';
final _subscriptionLink = 'glitchvpn://import/${base64Text(_subscription)}';

const _vless =
    'vless://00000000-0000-4000-8000-000000000000@ams1.example.invalid:443'
    '?type=xhttp&security=reality&sni=sni.example.invalid&path=%2Fxhttp'
    '&fp=chrome&pbk=FAKEKEY#Amsterdam%201';
final _serverLink = 'glitchvpn://import/${base64Text(_vless)}';

final _routingLink =
    'glitchvpn://routing/add/${base64Text(jsonEncode({
      'proxy': ['example.org'],
    }))}';

class _FakeSource implements OsLinkSource {
  _FakeSource([this.initial]);

  String? initial;
  final controller = StreamController<String>.broadcast();

  @override
  Stream<String> get links => controller.stream;

  @override
  Future<String?> takeInitialLink() async {
    final link = initial;
    initial = null;
    return link;
  }
}

late AppDatabase _db;

Future<void> _pump(WidgetTester tester, _FakeSource source) async {
  _db = inMemoryStore();
  await pumpHome(
    tester,
    root: OsLinkListener(
      readLink: (raw) async => incomingLinkFrom(raw),
      child: const HomeShell(),
    ),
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
      appVersionProvider.overrideWithValue('1.0.0'),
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
      await _pump(tester, _FakeSource(_subscriptionLink));
      await pumpFrames(tester);

      expect(find.text(_labels.title), findsOneWidget);
      expect(find.text('https://sub.example.invalid/********'), findsOneWidget);
      expect(find.textContaining('token123'), findsNothing);
      expect(find.textContaining('glitchvpn://'), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(await _subscriptionGroups(tester), 0);
    });

    testWidgets('arriving while the app runs opens the same confirmation', (
      tester,
    ) async {
      final source = _FakeSource();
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
        _FakeSource('glitchvpn://import/http://sub.example.invalid/t'),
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
      await _pump(tester, _FakeSource(_subscriptionLink));
      await pumpFrames(tester);

      expect(find.text(_labels.insecureLink), findsNothing);
    });

    testWidgets('shows the address in full only when asked', (tester) async {
      await _pump(tester, _FakeSource(_subscriptionLink));
      await pumpFrames(tester);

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
      await _pump(tester, _FakeSource(_subscriptionLink));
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
      await _pump(tester, _FakeSource(_serverLink));
      await pumpFrames(tester);

      expect(find.text(_confirm.section.server.toUpperCase()), findsOneWidget);
      expect(find.text('Amsterdam 1'), findsOneWidget);
      expect(find.text('ams1.example.invalid:443'), findsOneWidget);
      expect(find.text('reality'), findsOneWidget);
      expect(find.text('sni.example.invalid'), findsOneWidget);
      expect(find.text('/xhttp'), findsOneWidget);
      expect(find.text('chrome'), findsOneWidget);
      expect(find.textContaining('FAKEKEY'), findsNothing);
      expect(find.textContaining('00000000-0000'), findsNothing);
      expect(find.textContaining('glitchvpn://'), findsNothing);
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
        _FakeSource('glitchvpn://import/${base64Text(link)}'),
      );
      await pumpFrames(tester);

      expect(find.text('Amsterdam 1'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Add stores the server and closes the stepper', (tester) async {
      await _pump(tester, _FakeSource(_serverLink));
      await pumpFrames(tester);

      await tester.tap(find.text(_labels.submit));
      await tester.pump();
      await _awaitWorkers(tester);

      expect(await _storedServers(tester), 1);
      expect(find.text('Amsterdam 1'), findsNothing);
    });

    testWidgets('Add keeps the link as it came when no fingerprint was '
        'picked', (tester) async {
      await _pump(tester, _FakeSource(_serverLink));
      await pumpFrames(tester);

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

  group('a link with several servers', () {
    const trojan =
        'trojan://secretpw@ams3.example.invalid:8443?security=tls#Trojan%20three';
    final blob = [
      _vless,
      _vless
          .replaceAll('ams1', 'ams2')
          .replaceAll('Amsterdam%201', 'Amsterdam%202'),
      trojan,
    ].join(String.fromCharCode(10));
    final link = 'glitchvpn://import/${base64Text(blob)}';

    testWidgets(
      'opens the stepper holding them, shows how many and names each, '
      'and draws nothing of their keys',
      (tester) async {
        await _pump(tester, _FakeSource(link));
        await _awaitWorkers(tester);

        expect(find.text(_labels.title), findsOneWidget);
        expect(_fieldText(tester), _labels.fromLink(n: 3));
        expect(find.text('Amsterdam 1'), findsOneWidget);
        expect(find.text('Trojan three'), findsOneWidget);
        expect(find.text('ams3.example.invalid:8443'), findsOneWidget);
        expect(find.textContaining('secretpw'), findsNothing);
        expect(find.textContaining('00000000-0000'), findsNothing);
        expect(find.textContaining('FAKEKEY'), findsNothing);
        expect(find.textContaining('glitchvpn://'), findsNothing);
        expect(_fieldText(tester), isNot(contains('secretpw')));
        expect(await _storedServers(tester), 0);
      },
    );

    testWidgets('Add stores them as a paste of the same payload would', (
      tester,
    ) async {
      await _pump(tester, _FakeSource(link));
      await _awaitWorkers(tester);

      await tester.tap(find.text(_labels.submit));
      await tester.pump();
      await _awaitWorkers(tester);
      await _awaitWorkers(tester);

      expect(await _storedServers(tester), 3);
    });

    testWidgets('clearing the field drops them and returns to an empty field', (
      tester,
    ) async {
      await _pump(tester, _FakeSource(link));
      await _awaitWorkers(tester);

      await tester.enterText(find.byType(TextField), '');
      await pumpFrames(tester);

      expect(_fieldText(tester), isEmpty);
      expect(find.text('Amsterdam 1'), findsNothing);
      expect(
        tester
            .widget<GlitchButton>(
              find.widgetWithText(GlitchButton, _labels.submit),
            )
            .onPressed,
        isNull,
      );
    });
  });

  group('a routing link', () {
    testWidgets('opens the routing import and not the add stepper', (
      tester,
    ) async {
      await _pump(tester, _FakeSource(_routingLink));
      await _awaitWorkers(tester);

      expect(find.text(_translations.routingImport.title), findsOneWidget);
      expect(find.text(_labels.title), findsNothing);
    });

    testWidgets('a second one while the drawer is open does not replace it', (
      tester,
    ) async {
      final source = _FakeSource();
      await _pump(tester, source);
      source.controller.add(_routingLink);
      await _awaitWorkers(tester);

      await tester.enterText(find.byType(TextField), 'My rules');
      await pumpFrames(tester);
      source.controller.add(_routingLink);
      await _awaitWorkers(tester);

      expect(find.text(_translations.routingImport.title), findsOneWidget);
      expect(_fieldText(tester), 'My rules');
    });

    testWidgets('pasted into the stepper opens the same drawer', (
      tester,
    ) async {
      await _pump(tester, _FakeSource());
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
      final source = _FakeSource();
      await _pump(tester, source);

      source.controller.add('glitchvpn://import/not-a-payload');
      await pumpFrames(tester);

      expect(
        find.text(_translations.configImport.malformedLink),
        findsOneWidget,
      );
      expect(find.text(_labels.title), findsNothing);
    });

    testWidgets('names an encrypted link', (tester) async {
      final source = _FakeSource();
      await _pump(tester, source);

      source.controller.add('glitchvpn://crypt2/abcdef');
      await pumpFrames(tester);

      expect(find.text(_labels.cryptUnsupported), findsOneWidget);
    });

    testWidgets('of another scheme opens nothing and says nothing', (
      tester,
    ) async {
      final source = _FakeSource('happ://add/abc');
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
    final source = _FakeSource();
    await _pump(tester, source);
    await tester.tap(find.byIcon(GlitchIcons.add).first);
    await pumpFrames(tester);

    source.controller.add(_subscriptionLink);
    await pumpFrames(tester);

    expect(find.text('https://sub.example.invalid/********'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });
}
