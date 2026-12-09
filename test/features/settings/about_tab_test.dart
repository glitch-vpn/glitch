// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart' show SingleChildScrollView;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/utils/documentation_addresses.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch/features/settings/presentation/about_tab.dart';
import 'package:glitch/features/settings/presentation/rule_labels.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show CoreVersions, VpnEngine;

import '../../support/diagnostics_step_host.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/recording_url_launcher.dart';

final _labels = AppLocale.en.buildSync();

// The shapes the core reports: a Go module pseudo-version for Xray-Core and an
// alpha build's for Mihomo.
const _xrayVersion = 'v1.260327.1-0.20261021115930-1b1647cd9ddf';
const _mihomoVersion = 'v1.19.34-0.20261105120044-7e1c4f9a2b3d';
const _coreVersion = 'v0.2.18';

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

  test(
    'the group address is the host and path About writes on a television',
    () {
      expect(
        DocumentationAddresses.communityGroupShown,
        't.me/glitch_vpn_client',
      );
      expect(
        DocumentationAddresses.communityGroupUrl,
        'https://${DocumentationAddresses.communityGroupShown}',
      );
    },
  );

  // A golden shows the row. It cannot see that the tap leaves the app.
  testWidgets(
    'the Telegram group sits over the licences and a tap hands its address '
    'to the system',
    (tester) async {
      final launcher = RecordingUrlLauncher()..install();
      await pumpAbout(tester, const CoreVersions());

      final about = _labels.settings.about;
      final group = find.text(about.telegramGroup);
      final licences = find.text(about.licences.title);
      expect(group, findsOneWidget);
      expect(launcher.launched, isEmpty);
      expect(
        tester.getTopLeft(group).dy,
        lessThan(tester.getTopLeft(licences).dy),
      );
      expect(
        find.descendant(
          of: find.ancestor(
            of: group,
            matching: find.byType(GlitchSettingsGroup),
          ),
          matching: licences,
        ),
        findsOneWidget,
      );

      await tester.tap(group);
      await pumpFrames(tester);

      expect(launcher.launched, [DocumentationAddresses.communityGroupUrl]);
    },
  );

  testWidgets('every engine that reported draws its version', (tester) async {
    await pumpAbout(
      tester,
      const CoreVersions(xrayCore: _xrayVersion, mihomo: _mihomoVersion),
    );

    expect(find.text('1.0.1'), findsOneWidget);
    expect(find.text(_xrayVersion), findsOneWidget);
    expect(find.text(_mihomoVersion), findsOneWidget);
  });

  testWidgets('the core row is first among the engines, after the app', (
    tester,
  ) async {
    await pumpAbout(
      tester,
      const CoreVersions(
        core: _coreVersion,
        xrayCore: _xrayVersion,
        mihomo: _mihomoVersion,
      ),
    );

    final order =
        [
          '1.0.1',
          _coreVersion,
          _xrayVersion,
          _mihomoVersion,
        ].map((shown) => tester.getTopLeft(find.text(shown)).dy).toList();
    expect(order, orderedEquals([...order]..sort()));
    expect(find.text(_labels.settings.about.core), findsOneWidget);
    expect(
      tester.getTopLeft(find.text(_labels.settings.about.core)).dy,
      lessThan(tester.getTopLeft(find.text(engineName(VpnEngine.xray))).dy),
    );
  });

  testWidgets('an older core reports no tag: no Core row, no dash', (
    tester,
  ) async {
    await pumpAbout(
      tester,
      const CoreVersions(xrayCore: _xrayVersion, mihomo: _mihomoVersion),
    );

    expect(find.text(_labels.settings.about.core), findsNothing);
    expect(find.text('—'), findsNothing);
  });

  testWidgets('a missing version reads as a dash and offers no copy', (
    tester,
  ) async {
    await pumpAbout(tester, const CoreVersions(xrayCore: _xrayVersion));

    expect(find.text('—'), findsOneWidget);
    // The app's and Xray-Core's rows only.
    expect(find.bySemanticsLabel(_labels.accessibility.copy), findsNWidgets(2));
  });

  testWidgets('a pseudo-version is drawn whole, in the column', (tester) async {
    await pumpAbout(
      tester,
      const CoreVersions(xrayCore: _xrayVersion, mihomo: _mihomoVersion),
    );

    expect(tester.takeException(), isNull);
    final column = tester.getRect(find.byType(AboutVersions));
    for (final shown in [_xrayVersion, _mihomoVersion]) {
      final text = find.textContaining(shown.substring(0, 12));
      expect(text, findsOneWidget);
      expect(
        column.contains(tester.getRect(text).bottomRight),
        isTrue,
        reason: 'the version stays inside the block',
      );
    }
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
    await pumpAbout(tester, const CoreVersions(mihomo: _mihomoVersion));

    await tester.tap(find.bySemanticsLabel(_labels.accessibility.copy).last);
    await pumpFrames(tester);

    expect(copied, _mihomoVersion);
  });

  testWidgets('copy on the Core row puts its tag on the clipboard', (
    tester,
  ) async {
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
    await pumpAbout(
      tester,
      const CoreVersions(core: _coreVersion, xrayCore: _xrayVersion),
    );

    // The app's row copies first, the core's second.
    await tester.tap(find.bySemanticsLabel(_labels.accessibility.copy).at(1));
    await pumpFrames(tester);

    expect(copied, _coreVersion);
  });

  testWidgets('Support is not drawn until diagnostics can open', (
    tester,
  ) async {
    await pumpAbout(tester, const CoreVersions());

    expect(find.text(_labels.settings.about.support), findsNothing);
  });

  Future<void> pumpSupport(
    WidgetTester tester,
    List<ProviderWithServers> groups,
  ) async {
    await pumpScreen(
      tester,
      AboutTab(onCollectDiagnostics: () {}),
      mode: ShellMode.desktopSimple,
      overrides: [
        ..._overrides(const CoreVersions()),
        configGroupsProvider.overrideWith((ref) => Stream.value(groups)),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  final collectButton = find.widgetWithText(
    GlitchButton,
    _labels.settings.about.collectDiagnostics,
  );

  testWidgets('Support draws its row once diagnostics can open', (
    tester,
  ) async {
    await pumpSupport(tester, threeProviders());

    expect(find.text(_labels.settings.about.support), findsOneWidget);
    expect(collectButton, findsOneWidget);
    expect(tester.widget<GlitchButton>(collectButton).onPressed, isNotNull);
  });

  testWidgets('Collect diagnostics is disabled while no provider has servers', (
    tester,
  ) async {
    await pumpSupport(tester, [groupOf(manualProvider, 0)]);

    expect(collectButton, findsOneWidget);
    expect(tester.widget<GlitchButton>(collectButton).onPressed, isNull);
  });

  testWidgets('the phone settings home ends with the versions, and no Support '
      'row', (tester) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      overrides: [
        ..._overrides(
          const CoreVersions(
            core: _coreVersion,
            xrayCore: _xrayVersion,
            mihomo: _mihomoVersion,
          ),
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
    expect(find.text('1.0.1'), findsOneWidget);
    expect(find.text(_coreVersion), findsOneWidget);
    expect(find.text(_xrayVersion), findsOneWidget);
    expect(find.text(_mihomoVersion), findsOneWidget);
    expect(find.text(_labels.settings.about.support), findsNothing);
  });

  testWidgets('the phone About shows the update row above the versions', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      overrides: [
        ..._overrides(
          const CoreVersions(
            core: _coreVersion,
            xrayCore: _xrayVersion,
            mihomo: _mihomoVersion,
          ),
        ),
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

    final row = find.text(_labels.settings.about.update.upToDate);
    expect(row, findsOneWidget);
    expect(find.text(_labels.settings.about.update.checkNow), findsOneWidget);
    expect(
      tester
          .getTopLeft(find.text(_labels.settings.aboutSection.toUpperCase()))
          .dy,
      lessThan(tester.getTopLeft(row).dy),
    );
    expect(
      tester.getTopLeft(row).dy,
      lessThan(tester.getTopLeft(find.text('1.0.1')).dy),
    );
  });

  group('Receive from TV', () {
    final row = find.text(_labels.deviceLink.receiveFromTv);

    testWidgets('has no row until the shell supplies it', (tester) async {
      await pumpSupport(tester, threeProviders());

      expect(row, findsNothing);
    });

    testWidgets('is a row of its own between Support and the licences', (
      tester,
    ) async {
      var opened = 0;
      await pumpScreen(
        tester,
        AboutTab(onCollectDiagnostics: () {}, onReceiveFromTv: () => opened++),
        mode: ShellMode.desktopSimple,
        overrides: [
          ..._overrides(const CoreVersions()),
          configGroupsProvider.overrideWith(
            (ref) => Stream.value(threeProviders()),
          ),
        ],
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      expect(row, findsOneWidget);
      expect(
        tester.getTopLeft(find.text(_labels.settings.about.support)).dy,
        lessThan(tester.getTopLeft(row).dy),
      );
      expect(
        tester.getTopLeft(row).dy,
        lessThan(
          tester
              .getTopLeft(find.text(_labels.settings.about.licences.title))
              .dy,
        ),
      );

      await tester.tap(row);
      await pumpFrames(tester);
      expect(opened, 1);
    });

    testWidgets('is on the phone settings home too', (tester) async {
      var opened = 0;
      await pumpScreen(
        tester,
        SettingsScreen(onReceiveFromTv: () => opened++),
        overrides: [
          ..._overrides(const CoreVersions()),
          subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
          preferencesProvider.overrideWith(
            (ref) => Stream.value(preferences()),
          ),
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

      await tester.tap(row);
      await pumpFrames(tester);
      expect(opened, 1);
    });
  });
}
