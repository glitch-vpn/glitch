// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/features/home/presentation/advanced_home.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

Finder get _copyButton => find.byWidgetPredicate(
  (widget) =>
      widget is GlitchButton &&
      widget.semanticLabel == _labels.accessibility.copy,
);

void main() {
  setUpAll(loadAppFonts);

  group('the details column', () {
    String? clipboard;

    setUp(() {
      clipboard = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
            if (call.method == 'Clipboard.setData') {
              clipboard = (call.arguments as Map)['text'] as String?;
            }
            return null;
          });
    });

    tearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, null);
    });

    testWidgets('reads «-» and Not connected without a session', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(find.text(_labels.home.status.notConnected), findsOneWidget);
      expect(find.text('-'), findsNWidgets(6));
    });

    testWidgets('shows the session and confirms a copy on the glyph', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha']);
      final vpn = FakeVpnService();
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        vpn: vpn,
      );
      await tester.tap(find.text('Alpha'));
      await pumpFrames(tester);

      vpn.emit(VpnStatus.connected);
      // The column listens once a session is up; a broadcast event sent
      // before that is lost.
      await pumpFrames(tester);
      vpn.emitStats(VpnStats.now(4404019, 439398, 1438000));
      vpn.emitExternalIp(ipv4: '203.0.113.7', ipv6: '2001:db8::1');
      await pumpFrames(tester);

      expect(find.text('23m 58s'), findsOneWidget);
      expect(find.text('4.2 MB'), findsOneWidget);
      expect(find.text('429 KB'), findsOneWidget);
      expect(find.text('203.0.113.7'), findsOneWidget);
      expect(find.text('2001:db8::1'), findsOneWidget);

      await tester.tap(_copyButton.first);
      await pumpFrames(tester);

      expect(clipboard, '203.0.113.7');

      final icons = tester.element(find.byType(AdvancedHome)).tokens.icons;
      expect(
        find.descendant(
          of: _copyButton.first,
          matching: find.byIcon(icons.check),
        ),
        findsOneWidget,
      );

      await tester.pump(GlitchButton.copiedDuration);
      await pumpFrames(tester);
    });

    testWidgets('says why an address is missing and offers nothing to copy', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha']);
      final vpn = FakeVpnService();
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        vpn: vpn,
      );

      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      expect(
        find.text(_labels.connectionInfo.address.pending),
        findsNWidgets(2),
      );
      await tester.tap(_copyButton.first);
      await pumpFrames(tester);
      expect(clipboard, isNull);
    });
  });
}
