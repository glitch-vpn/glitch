// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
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

SavedServer _own(String link) =>
    savedServer(7, 'Office', providerId: 1).copyWith(rawLink: link);

Future<void> _pump(WidgetTester tester, SavedServer server) => pumpScreen(
  tester,
  TvShareServer(server: server),
  mode: ShellMode.television,
);

void main() {
  setUpAll(loadAppFonts);

  group('the code of each kind of own server', () {
    for (final (kind, link) in [
      ('VLESS', 'vless://uuid@office.example.com:443?security=tls#Office'),
      ('Trojan', 'trojan://made-up-password@office.example.com:443#Office'),
      ('Hysteria2', 'hysteria2://made-up@office.example.com:443#Office'),
      ('WireGuard link', wireguardLink(fragment: '#Office')),
      ('WireGuard file', _wireguardFile),
    ]) {
      testWidgets('reads back through incomingLinkFrom as that server: $kind', (
        tester,
      ) async {
        await _pump(tester, _own(link));

        final code = tester.widget<GlitchQrCode>(find.byType(GlitchQrCode));
        final read = incomingLinkFrom(code.data);
        expect(read, isA<IncomingServer>());
        expect(
          (read as IncomingServer).server.rawLink,
          link.trim(),
          reason: kind,
        );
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
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'tv screen back');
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
    expect(GlitchQrCode.fits(tvShareCodeOf(_own(link)) ?? link), isFalse);
    await _pump(tester, _own(link));

    expect(tvShareCodeOf(_own(link)), isNull);
    expect(find.text(_labels.deviceLink.scanWithCamera), findsNothing);
    expect(
      find.textContaining('vless://uuid@office.example.com'),
      findsOneWidget,
    );
  });
}
