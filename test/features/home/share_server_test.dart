// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_qr_code.dart';
import 'package:glitch/core/ui/text_sharer.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/data/sources/link_parser.dart' show maximumLinkLength;
import 'package:glitch/data/sources/server_share_link.dart';
import 'package:glitch/features/home/presentation/share_server.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/copy_button.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;
const _icons = AppIcons();

const _link = 'vless://uuid@own.example.com:443#Own';

final _server = savedServer(7, 'Own').copyWith(rawLink: _link);

void main() {
  setUpAll(loadAppFonts);

  late String? clipboard;
  late List<String> shared;

  setUp(() {
    clipboard = null;
    shared = [];
    captureSecretClipboard((text) => clipboard = text);
  });

  List<Override> overrides() => [
    ...homeOverrides(
      vpn: FakeVpnService(),
      groups: [
        ProviderWithServers(provider: manualProvider, servers: [_server]),
      ],
    ),
    textSharerProvider.overrideWithValue((link) async => shared.add(link)),
  ];

  group('the share body', () {
    Future<void> pumpBody(WidgetTester tester, {SavedServer? server}) =>
        pumpHome(
          tester,
          root: SingleChildScrollView(
            child: ShareServerBody(server: server ?? _server),
          ),
          overrides: overrides(),
        );

    test('a document with no room for its new name is shared under the old', () {
      String document(int length) =>
          'mihomo://${base64Url.encode(utf8.encode('[{"password":"${'p' * length}",'
          '"port":443,"server":"a.test","type":"trojan"}]')).replaceAll('=', '')}#Old';
      final link = document(49000);
      expect(link.length, lessThanOrEqualTo(maximumLinkLength));
      final server = _server.copyWith(rawLink: link, name: 'New' * 200);
      expect(sharedLinkOf(server), link);
      expect(sharedServerText(sharedLinkOf(server)), startsWith('proxies: '));
      expect(
        sharedLinkOf(server.copyWith(rawLink: document(10))),
        endsWith('#${'New' * 200}'),
      );
    });

    for (final scheme in ['mihomo', 'xray']) {
      testWidgets('copy a $scheme config and scan the same server', (
        tester,
      ) async {
        final payload =
            scheme == 'mihomo'
                ? '{"type":"vless","uuid":"fake","server":"one.test","port":443,"packet-addr":true}'
                : '{"protocol":"vless","settings":{"address":"one.test","port":443,"id":"fake"}}';
        final raw =
            '$scheme://${base64Url.encode(utf8.encode('[$payload]')).replaceAll('=', '')}';
        await pumpBody(
          tester,
          server: _server.copyWith(rawLink: raw, name: 'Renamed'),
        );
        final code =
            tester.widget<GlitchQrCode>(find.byType(GlitchQrCode)).data;
        expect(code, startsWith('glitch://import/'));
        final received = incomingLinkFrom(code) as IncomingServer;
        expect(received.server.name, 'Renamed');
        expect(
          find.text(_labels.serverSelection.shareRows.config),
          findsOneWidget,
        );
        await tester.tap(findIconButton(_labels.accessibility.copy));
        await tester.pump();
        if (scheme == 'mihomo') {
          expect(clipboard, startsWith('proxies:'));
          expect(parseConfigBlob(clipboard!).servers.single, received.server);
        } else {
          final config = jsonDecode(clipboard!) as Map;
          expect(config['remarks'], 'Renamed');
          expect(
            (config['outbounds'] as List).single,
            containsPair('protocol', 'vless'),
          );
        }
        await tester.tap(findIconButton(_labels.accessibility.share));
        await tester.pump();
        expect(shared, [clipboard]);
        await tester.pump(GlitchButton.copiedDuration);
      });
    }

    testWidgets('a large config can still be copied without a QR code', (
      tester,
    ) async {
      final raw =
          parseConfigBlob(
            'proxies: [{type: vless, uuid: user, server: node.test, port: 443, extra: "${'a' * 3000}"}]',
          ).servers.single.rawLink;
      await pumpBody(tester, server: _server.copyWith(rawLink: raw));
      expect(find.byType(GlitchQrCode), findsNothing);
      await tester.tap(findIconButton(_labels.accessibility.copy));
      await tester.pump();
      expect(parseConfigBlob(clipboard!).servers.single.host, 'node.test');
      await tester.pump(GlitchButton.copiedDuration);
    });

    testWidgets('a chain travels intact, never as its first server alone', (
      tester,
    ) async {
      const chain =
          '[{"type":"socks5","server":"one.test","port":443},{"type":"socks5","server":"next.test","port":1080}]';
      final raw =
          'mihomo://${base64Url.encode(utf8.encode(chain)).replaceAll('=', '')}';
      await pumpBody(tester, server: _server.copyWith(rawLink: raw));
      await tester.tap(findIconButton(_labels.accessibility.copy));
      await tester.pump();
      expect(clipboard, startsWith('glitch://import/'));
      final server = (incomingLinkFrom(clipboard!) as IncomingServer).server;
      expect(server.rawLink, contains('#Own'));
      expect(server.host, 'one.test');
      expect(
        utf8.decode(
          base64Url.decode(
            base64Url.normalize(server.rawLink.split('#').first.substring(9)),
          ),
        ),
        contains('next.test'),
      );
      await tester.pump(GlitchButton.copiedDuration);
    });

    testWidgets('carries the name the user gave in the QR, the copy and the '
        'share', (tester) async {
      const renamedLink = 'vless://uuid@own.example.com:443#Own%20renamed';
      await pumpBody(tester, server: _server.copyWith(name: 'Own renamed'));

      expect(find.text(renamedLink), findsOneWidget);
      expect(
        tester.widget<GlitchQrCode>(find.byType(GlitchQrCode)).data,
        renamedLink,
      );

      await tester.tap(findIconButton(_labels.accessibility.copy));
      await tester.pump();
      expect(clipboard, renamedLink);

      await tester.tap(findIconButton(_labels.accessibility.share));
      await tester.pump();
      expect(shared, [renamedLink]);

      await tester.pump(GlitchButton.copiedDuration);
      await tester.pumpAndSettle();
    });

    testWidgets('shows the server, its link and the QR code', (tester) async {
      await pumpBody(tester);

      expect(
        find.text(_labels.serverSelection.shareRows.server),
        findsOneWidget,
      );
      expect(find.text(_labels.serverSelection.shareRows.link), findsOneWidget);
      expect(find.text('Own'), findsOneWidget);
      expect(find.text(_link), findsOneWidget);
      expect(find.byType(GlitchQrCode), findsOneWidget);
    });

    testWidgets('puts the buttons on the label line and the value under it, '
        'full width', (tester) async {
      await pumpBody(tester);

      final label = tester.getRect(
        find.text(_labels.serverSelection.shareRows.link),
      );
      final copy = tester.getRect(findIconButton(_labels.accessibility.copy));
      final share = tester.getRect(findIconButton(_labels.accessibility.share));
      final value = tester.getRect(find.text(_link));

      expect(copy.center.dy, closeTo(label.center.dy, 1));
      expect(share.center.dy, closeTo(label.center.dy, 1));
      expect(value.top, greaterThanOrEqualTo(copy.bottom));
      expect(share.right, greaterThan(value.right));
    });

    testWidgets('names the row for a config and shows its lines whole', (
      tester,
    ) async {
      const config = '[Interface]\nPrivateKey = key\nAddress = 10.8.0.2/32';
      await pumpBody(tester, server: _server.copyWith(rawLink: config));

      expect(
        find.text(_labels.serverSelection.shareRows.config),
        findsOneWidget,
      );
      expect(find.text(_labels.serverSelection.shareRows.link), findsNothing);
      expect(find.text(config), findsOneWidget);
    });

    testWidgets('copies the link and confirms it on the button itself', (
      tester,
    ) async {
      await pumpBody(tester);
      final copy = findIconButton(_labels.accessibility.copy);

      await tester.tap(copy);
      await tester.pump();

      expect(clipboard, _link);
      expect(
        find.descendant(of: copy, matching: find.byIcon(_icons.check)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: copy, matching: find.byIcon(_icons.copy)),
        findsNothing,
      );

      await tester.pump(GlitchButton.copiedDuration);
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: copy, matching: find.byIcon(_icons.copy)),
        findsOneWidget,
      );
    });

    testWidgets('hands the link to the system share through its seam', (
      tester,
    ) async {
      await pumpBody(tester);

      await tester.tap(findIconButton(_labels.accessibility.share));
      await tester.pump();

      expect(shared, [_link]);
    });
  });
}
