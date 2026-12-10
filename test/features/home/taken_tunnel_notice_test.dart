// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/vpn/process_end.dart';
import 'package:glitch/features/home/presentation/taken_tunnel_notice.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:process_end/process_end.dart';

import '../../support/fake_system_consents.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(loadAppFonts);

  var taken = false;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() {
    taken = false;
    messenger.setMockMethodCallHandler(processEndChannel, (call) async {
      switch (call.method) {
        case 'noteTaken':
          taken = true;
          return null;
        case 'takeTaken':
          final was = taken;
          taken = false;
          return was;
        default:
          return null;
      }
    });
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(processEndChannel, null);
  });

  Future<void> pumpNotice(
    WidgetTester tester, {
    bool asksVpnConsent = true,
  }) async {
    await pumpScreen(
      tester,
      const TakenTunnelNotice(child: SizedBox.shrink()),
      settle: false,
      overrides: [
        systemConsentsProvider.overrideWithValue(
          FakeSystemConsents(asksVpnConsent: asksVpnConsent),
        ),
      ],
    );
    await pumpFrames(tester);
  }

  testWidgets('a takeover while the app is open says so once', (tester) async {
    await pumpNotice(tester);

    await noteTunnelTaken();
    await pumpFrames(tester);

    expect(find.text(_labels.vpnConsent.taken), findsOneWidget);
    expect(taken, isFalse);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpFrames(tester);
    expect(find.text(_labels.vpnConsent.taken), findsOneWidget);
  });

  testWidgets('a takeover in the background waits for the next open', (
    tester,
  ) async {
    await pumpNotice(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);

    await noteTunnelTaken();
    await pumpFrames(tester);
    expect(find.text(_labels.vpnConsent.taken), findsNothing);
    expect(taken, isTrue);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpFrames(tester);

    expect(find.text(_labels.vpnConsent.taken), findsOneWidget);
    expect(taken, isFalse);
  });

  testWidgets('a desktop says nothing', (tester) async {
    await pumpNotice(tester, asksVpnConsent: false);

    await noteTunnelTaken();
    await pumpFrames(tester);

    expect(find.text(_labels.vpnConsent.taken), findsNothing);
  });
}
