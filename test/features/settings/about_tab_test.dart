// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart' show SingleChildScrollView;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/features/settings/presentation/about_tab.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show CoreVersions, VpnEngine;

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

List<Override> _overrides(CoreVersions versions) => [
  coreVersionsProvider.overrideWith((ref) async => versions),
];

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpAbout(WidgetTester tester, CoreVersions versions) async {
    await pumpScreen(
      tester,
      const AboutTab(),
      mode: ShellMode.desktopSimple,
      overrides: _overrides(versions),
      // Riverpod reschedules the async read on a ticker.
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  String version(String text) => _labels.settings.about.version(version: text);

  testWidgets('every engine that reported draws its version', (tester) async {
    await pumpAbout(
      tester,
      const CoreVersions(xrayCore: '1.260204.0', mihomo: '1.19.15'),
    );

    expect(find.text(version('1.0.1')), findsOneWidget);
    expect(find.text(version('1.260204.0')), findsOneWidget);
    expect(find.text(version('1.19.15')), findsOneWidget);
  });

  testWidgets('a missing version reads as a dash and offers no copy', (
    tester,
  ) async {
    await pumpAbout(tester, const CoreVersions(xrayCore: '1.260204.0'));

    expect(find.text(version('—')), findsOneWidget);
    // The app's and Xray-Core's rows only.
    expect(find.bySemanticsLabel(_labels.accessibility.copy), findsNWidgets(2));
  });

  testWidgets('copy puts the version on the clipboard', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pumpAbout(tester, const CoreVersions(mihomo: '1.19.15'));

    await tester.tap(find.bySemanticsLabel(_labels.accessibility.copy).last);
    await pumpFrames(tester);

    expect(copied, '1.19.15');
  });

  testWidgets('Support is not drawn until diagnostics can open', (
    tester,
  ) async {
    await pumpAbout(tester, const CoreVersions());

    expect(find.text(_labels.settings.about.support), findsNothing);
  });

  testWidgets('Support draws its row once diagnostics can open', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      AboutTab(onCollectDiagnostics: () {}),
      mode: ShellMode.desktopSimple,
      overrides: _overrides(const CoreVersions()),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);

    expect(find.text(_labels.settings.about.support), findsOneWidget);
    expect(
      find.text(_labels.settings.about.collectDiagnostics),
      findsOneWidget,
    );
  });

  testWidgets('the phone settings home ends with the versions, and no Support '
      'row', (tester) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      overrides: [
        ..._overrides(
          const CoreVersions(xrayCore: '1.260204.0', mihomo: '1.19.15'),
        ),
        // A drift stream outlives the tree; the section it feeds is not under
        // test.
        subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
        availableEnginesProvider.overrideWith(
          (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
        ),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -4000),
    );
    await pumpFrames(tester);

    expect(
      find.text(_labels.settings.aboutSection.toUpperCase()),
      findsOneWidget,
    );
    expect(find.text(version('1.0.1')), findsOneWidget);
    expect(find.text(version('1.260204.0')), findsOneWidget);
    expect(find.text(version('1.19.15')), findsOneWidget);
    expect(find.text(_labels.settings.about.support), findsNothing);
  });
}
