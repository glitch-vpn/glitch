// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_qr_code.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/application/link_sharer.dart';
import 'package:glitch_vpn/features/home/presentation/share_server.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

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
    captureClipboard((text) => clipboard = text);
  });

  List<Override> overrides() => [
    ...homeOverrides(
      vpn: FakeVpnService(),
      groups: [
        ProviderWithServers(provider: manualProvider, servers: [_server]),
      ],
    ),
    linkSharerProvider.overrideWithValue((link) async => shared.add(link)),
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
