// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_qr_code.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/sources/incoming_link.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_share_server.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../../support/fixtures.dart';
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// TV58: the code of an own server for a phone's camera, and its link whole, on
// a screen under Home. Nothing to copy or send; the ring is on the way back.

final _labels = AppLocale.en.translations;

const _wireguardFile = '''
[Interface]
PrivateKey = AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=
Address = 10.0.0.2/32

[Peer]
PublicKey = BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=
AllowedIPs = 0.0.0.0/0
Endpoint = wg.example.com:51820
''';

final _amneziaFile = File('test/fixtures/amnezia.conf').readAsStringSync();

SavedServer _own(String link) =>
    savedServer(7, 'Office', providerId: 1).copyWith(rawLink: link);

Future<void> _pump(
  WidgetTester tester,
  SavedServer server, {
  bool tickersEnabled = false,
}) => pumpScreen(
  tester,
  TvShareServer(server: server),
  mode: ShellMode.television,
  tickersEnabled: tickersEnabled,
);

void main() {
  setUpAll(loadAppFonts);

  group('the code of each kind of own server', () {
    const uuid = '00000000-0000-4000-8000-000000000000';
    final kinds = <(String, String, {bool isFile})>[
      (
        'vless',
        'vless://$uuid@h.example.com:443?type=ws&security=tls#Old',
        isFile: false,
      ),
      ('ss', 'ss://aes-256-gcm:pw@h.example.com:8388#Old', isFile: false),
      ('trojan', 'trojan://made-up@h.example.com:443#Old', isFile: false),
      (
        'vmess',
        'vmess://$uuid@h.example.com:443?type=ws&encryption=auto#Old',
        isFile: false,
      ),
      (
        'hysteria2',
        'hysteria2://made-up@h.example.com:443?sni=h.example.com#Old',
        isFile: false,
      ),
      (
        'tuic',
        'tuic://$uuid:made-up@h.example.com:443?alpn=h3#Old',
        isFile: false,
      ),
      ('anytls', 'anytls://made-up@h.example.com:443#Old', isFile: false),
      ('WireGuard link', wireguardLink(fragment: '#Old'), isFile: false),
      (
        'AmneziaWG link',
        wireguardLink(query: '&jc=4&jmin=10', fragment: '#Old'),
        isFile: false,
      ),
      ('socks', 'socks5://a:b@h.example.com:1080#Old', isFile: false),
      ('http', 'http://a:b@h.example.com:8080#Old', isFile: false),
      ('WireGuard file', _wireguardFile, isFile: true),
      ('AmneziaWG file', _amneziaFile, isFile: true),
    ];

    for (final (kind, link, :isFile) in kinds) {
      testWidgets("a phone's camera reads it back as that server: $kind", (
        tester,
      ) async {
        final stored = parsedServer(link);
        final server = _own(link).copyWith(
          name: 'Renamed',
          protocol: stored.protocol,
          host: stored.host,
          port: stored.port,
        );
        await _pump(tester, server);

        final code = tester.widget<GlitchQrCode>(find.byType(GlitchQrCode));
        final read = (incomingLinkFrom(code.data) as IncomingServer).server;

        expect(read.protocol, stored.protocol);
        expect((read.host, read.port), (stored.host, stored.port));
        if (isFile) {
          expect(read.rawLink, link.trim());
        } else {
          expect(read.name, 'Renamed');
        }
        expect(find.text(_labels.deviceLink.scanWithCamera), findsOneWidget);
      });
    }
  });

  testWidgets('the link is written whole beside the code, with no Copy or '
      'Share', (tester) async {
    const link = 'vless://uuid@office.example.com:443?security=tls#Office';
    await _pump(tester, _own(link));

    expect(find.text(link), findsOneWidget);
    expect(find.text('Office'), findsOneWidget);
    expect(find.text(_labels.serverSelection.share), findsOneWidget);
    // The way back is the one button, and it holds the ring.
    expect(find.byType(GlitchButton), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, tvScreenBackLabel);
  });

  testWidgets('a kind the reader refuses shows no code and no line under it', (
    tester,
  ) async {
    await _pump(tester, _own('not a server'));

    expect(find.byType(GlitchQrCode), findsNothing);
    expect(find.text(_labels.deviceLink.scanWithCamera), findsNothing);
    expect(find.text('not a server'), findsOneWidget);
  });

  testWidgets('a link too long for a code shows the link alone', (
    tester,
  ) async {
    final link =
        'vless://uuid@office.example.com:443?security=tls&path=${'a' * 3200}#Office';
    await _pump(tester, _own(link));

    expect(tvShareCodeOf(_own(link)), isNull);
    expect(find.text(_labels.deviceLink.scanWithCamera), findsNothing);
    expect(
      find.textContaining('vless://uuid@office.example.com'),
      findsOneWidget,
    );
  });

  group('a link longer than the screen', () {
    final longFile = '$_amneziaFile\n# ${'padding ' * 600}';

    testWidgets('is a reading stop the screen opens on, and ↓ and ↑ scroll '
        'it', (tester) async {
      // The scroll is an animation, which a muted ticker never advances.
      await _pump(tester, _own(longFile), tickersEnabled: true);
      final scroll = find.descendant(
        of: find.byType(TvShareServer),
        matching: find.byType(Scrollable),
      );
      double offset() => tester.state<ScrollableState>(scroll).position.pixels;

      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        'tv share server block',
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(offset(), greaterThan(0));
      expect(
        FocusManager.instance.primaryFocus?.debugLabel,
        'tv share server block',
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pumpAndSettle();
      expect(offset(), 0);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus?.debugLabel, tvScreenBackLabel);
    });
  });
}
