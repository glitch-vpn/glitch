// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/base64_text.dart';
import '../support/fake_os_link_source.dart';
import '../support/first_run_host.dart';
import '../support/fixtures.dart';
import '../support/pump_screen.dart';

final _t = AppLocale.en.translations;

final _added = [
  ProviderWithServers(
    provider: subscriptionProvider(1, 'Glitch VPN'),
    servers: [savedServer(1, 'Amsterdam 1')],
  ),
];

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  group('the first run', () {
    testWidgets('shows on a fresh database, Skip while nothing is added', (
      tester,
    ) async {
      await pumpFirstRun(tester);

      expect(find.text(_t.onboarding.addServers.title), findsOneWidget);
      expect(find.text(_t.common.skip), findsOneWidget);
      expect(find.text(_t.common.next), findsNothing);
      expect(find.byKey(homeReached), findsNothing);
    });

    testWidgets('keeps Skip while only the empty My servers group exists', (
      tester,
    ) async {
      await pumpFirstRun(
        tester,
        groups: [ProviderWithServers(provider: manualProvider, servers: [])],
      );

      expect(find.text(_t.common.skip), findsOneWidget);
      expect(find.text(_t.common.next), findsNothing);
    });

    testWidgets('shows nothing while the stored fact loads', (tester) async {
      await pumpFirstRun(tester, loaded: false);

      expect(find.text(_t.onboarding.addServers.title), findsNothing);
      expect(find.byKey(homeReached), findsNothing);
    });

    testWidgets('never shows once it is done', (tester) async {
      await pumpFirstRun(tester, done: true);

      expect(find.byKey(homeReached), findsOneWidget);
      expect(find.text(_t.onboarding.addServers.title), findsNothing);
    });

    testWidgets('a skip goes on to Home style and the first run goes on', (
      tester,
    ) async {
      final settings = await pumpFirstRun(tester);

      await _tap(tester, _t.common.skip);

      expect(find.text(_t.settings.homeStyle.title), findsOneWidget);
      expect(settings.done, isFalse);
      expect(find.byKey(homeReached), findsNothing);
    });

    testWidgets('offers Next once something is added, and the steps write '
        'their choices, Advanced on Done', (tester) async {
      final settings = await pumpFirstRun(tester, groups: _added);

      expect(find.text('Glitch VPN'), findsOneWidget);
      expect(find.text(_t.common.skip), findsNothing);

      await _tap(tester, _t.common.next);
      expect(find.text(_t.settings.homeStyle.title), findsOneWidget);
      await _tap(tester, _t.settings.homeStyle.list);
      expect(settings.homeStyle, HomeStyle.list);
      expect(settings.done, isFalse);

      await _tap(tester, _t.common.next);
      expect(find.text(_t.onboarding.mode.title), findsOneWidget);
      expect(find.text(_t.common.done), findsOneWidget);
      await _tap(tester, _t.onboarding.mode.advanced);
      // The desktop window grows with Advanced, so it waits for Done.
      expect(settings.advanced, isFalse);

      await _tap(tester, _t.common.done);
      expect(settings.advanced, isTrue);
      expect(settings.done, isTrue);
      expect(find.byKey(homeReached), findsOneWidget);
    });

    testWidgets('Back returns to the step before', (tester) async {
      await pumpFirstRun(tester, groups: _added);

      await _tap(tester, _t.common.next);
      await tester.tap(find.bySemanticsLabel(_t.accessibility.back));
      await pumpFrames(tester);

      expect(find.text(_t.onboarding.addServers.title), findsOneWidget);
    });

    testWidgets('a launch through an import link starts after the add step', (
      tester,
    ) async {
      await pumpFirstRun(
        tester,
        links: FakeOsLinkSource(
          'glitchvpn://import/${base64Text('https://sub.example.invalid/token')}',
        ),
      );
      await pumpFrames(tester, frames: 12);

      expect(find.text(_t.settings.homeStyle.title), findsOneWidget);
      expect(find.text(_t.onboarding.addServers.title), findsNothing);
    });

    testWidgets('the desktop offers Table and no camera', (tester) async {
      await pumpFirstRun(tester, mode: ShellMode.desktopSimple, groups: _added);

      expect(find.text(_t.scanner.title), findsNothing);

      await _tap(tester, _t.common.next);
      expect(find.text(_t.settings.homeStyle.table), findsOneWidget);
      await _tap(tester, _t.settings.homeStyle.table);
      await pumpFrames(tester);
      expect(find.text(_t.common.back), findsOneWidget);
    });

    testWidgets('the phone offers the camera and no Table', (tester) async {
      await pumpFirstRun(tester);

      expect(find.text(_t.scanner.title), findsOneWidget);
    });

    testWidgets('the tablet draws the same steps', (tester) async {
      await pumpFirstRun(tester, mode: ShellMode.tablet, groups: _added);

      await _tap(tester, _t.common.next);
      expect(find.text(_t.settings.homeStyle.list), findsOneWidget);
      expect(find.text(_t.settings.homeStyle.table), findsNothing);
    });
  });
}
