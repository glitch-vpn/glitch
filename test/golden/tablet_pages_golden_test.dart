// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/app/shell/tablet_shell.dart';
import 'package:glitch/core/launcher_identity.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/features/home/application/qr_scan_flow.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_home.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch/features/connection_info/presentation/tablet_info.dart';
import 'package:glitch/features/settings/presentation/proxy_panel.dart';
import 'package:glitch/features/settings/presentation/tablet_settings.dart';

import '../support/connection_info_fixtures.dart';
import '../support/copy_button.dart';
import '../support/fake_link_opener.dart';
import '../support/fixtures.dart';
import '../support/inspector_host.dart';
import '../support/pump_screen.dart';
import '../support/scan_flow.dart';
import '../support/tablet_harness.dart';
import '../support/tv_harness.dart';

// Flow B's pages as K36 draws them at 1280×800 in the two themes: Settings with
// its sections in the lead, Info with the connection card and the logs, and
// the phone's shell in portrait with its content in a column. A golden cannot
// see a tap, which the tablet's widget tests drive.

final _labels = AppLocale.en.translations;

/// Pumped by hand: the stepper's fetching step holds a loader that never
/// settles.
Future<void> _pumpSteps(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

/// The tablet's Settings as Android has it, with the disguise at its end.
final _androidSettings = TabletPage(
  lead: const TabletSettingsSections(),
  main: TabletSettingsDetail(
    readLauncherIdentity: () async => LauncherIdentity.glitch,
    selectLauncherIdentity: (identity) async => identity,
  ),
);

/// The disguise's tiles decode off the frame.
Future<void> _drawPictures(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final picture in find.byType(Image).evaluate()) {
      await precacheImage((picture.widget as Image).image, picture);
    }
  });
  await pumpFrames(tester);
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  for (final variant in goldenVariants.entries) {
    Future<void> expectRecordDrawer(
      WidgetTester tester, {
      required String rowText,
      required String frame,
    }) async {
      await tester.tap(find.text(rowText).hitTestable());
      await pumpFrames(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/tablet_info_${frame}_drawer_${variant.key}.png',
        ),
      );
    }

    // Design golden: TB11 goldens/tablet_settings_tb11
    testWidgets('tb11 Settings, Interface, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pumpTabletPage(
          tester,
          variant.value,
          ShellDestination.settings,
          _androidSettings,
        );
        await _drawPictures(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_settings_tb11_${variant.key}.png'),
        );
      });
    });

    // Design golden: TB13 goldens/tablet_settings_tb13
    testWidgets('tb13 Language in the drawer, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pumpTabletPage(
          tester,
          variant.value,
          ShellDestination.settings,
          _androidSettings,
        );
        await tester.tap(find.text(_labels.settings.language.title));
        await pumpFrames(tester, frames: 20);
        await _drawPictures(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_settings_tb13_${variant.key}.png'),
        );
      });
    });

    Future<void> openProxyPanel(WidgetTester tester) async {
      await pumpTabletPage(
        tester,
        variant.value,
        ShellDestination.settings,
        const TabletPage(
          lead: TabletSettingsSections(),
          main: TabletSettingsDetail(),
        ),
        storedPreferences: preferences(
          themeMode: variant.value.mode,
          connectionMode: ConnectionMode.proxy,
          proxy: const ProxySettings(
            login: 'u5k2m9qd',
            password: 'Xr7pQ2vLm9KdT4wz',
          ),
        ),
        extraOverrides: [
          proxyPortProbeProvider.overrideWithValue((_) async => false),
        ],
      );
      await tester.tap(find.text(_labels.settings.tab.connection));
      await pumpFrames(tester);
      await tester.tap(find.byKey(const Key('proxy-row')));
      await pumpFrames(tester, frames: 20);
    }

    // Design golden: TB19 goldens/tablet_settings_tb19
    testWidgets('tb19 the proxy panel, ${variant.key}', (tester) async {
      await underAndroid(() async {
        captureSecretClipboard((_) {});
        await openProxyPanel(tester);
        await tester.tap(findIconButton(_labels.accessibility.copy).first);
        await pumpFrames(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_settings_tb19_${variant.key}.png'),
        );
      });
    });

    // Design golden: TB40 goldens/tablet_settings_tb40
    testWidgets('tb40 the login left a character out, ${variant.key}', (
      tester,
    ) async {
      await underAndroid(() async {
        await openProxyPanel(tester);
        await tester.enterText(
          find.byKey(const Key('proxy-login-field')),
          'ivan@home',
        );
        FocusManager.instance.primaryFocus?.unfocus();
        await pumpFrames(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_settings_tb40_${variant.key}.png'),
        );
      });
    });

    // Design golden: TB14 goldens/tablet_info_tb14
    testWidgets('tb14 Info, Logs, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pumpTabletPage(
          tester,
          variant.value,
          ShellDestination.info,
          const TabletPage(
            lead: TabletInfoLead(selection: ConnectionSelection.none),
            main: TabletInfoMain(),
          ),
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_info_tb14_${variant.key}.png'),
        );
        await expectRecordDrawer(
          tester,
          rowText: 'connection reset by peer',
          frame: 'tb14',
        );
      });
    });

    // Design golden: TB41 goldens/tablet_info_tb41
    testWidgets('tb41 Info on an unverified server, ${variant.key}', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpTabletPage(
          tester,
          variant.value,
          ShellDestination.info,
          const TabletPage(
            lead: TabletInfoLead(selection: ConnectionSelection.none),
            main: TabletInfoMain(),
          ),
          info: connectedUnverifiedInfo(),
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_info_tb41_${variant.key}.png'),
        );
      });
    });

    // Design golden: TB15 goldens/tablet_add_tb15
    testWidgets('tb15 Add configuration with the keyboard, ${variant.key}', (
      tester,
    ) async {
      await underAndroid(() async {
        await pumpHomeOver(
          tester,
          variant: variant.value,
          connected: true,
          liveServerId: 11,
          root: betweenTabletBars(tabletShell(), keyboard: true),
          mode: ShellMode.tablet,
        );
        final flow = stubFlow(
          openSender:
              FakeLinkOpener.sending(const Err(LinkPeerNotReached())).opener,
          scanHost: QrScanHost(),
        );
        unawaited(
          showAddConfigPanel(
            tester.element(find.byType(TabletHome)),
            flow: flow,
          ),
        );
        await _pumpSteps(tester);
        await tester.enterText(
          // The drawer's field, over the Home's search.
          find.byType(TextField).last,
          'https://spellbox.io/sub/8f3ac91e2b7dasdpja',
        );
        await _pumpSteps(tester);
        // A frame is drawn at rest: no caret, no ring.
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.idle();
        await _pumpSteps(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_add_tb15_${variant.key}.png'),
        );
      });
    });

    // Design golden: TB24 goldens/tablet_info_tb24
    testWidgets('tb24 Routing Inspector, recording, ${variant.key}', (
      tester,
    ) async {
      await underAndroid(() async {
        var now = tabletClockEpoch;
        final vpn = await pumpTabletPage(
          tester,
          variant.value,
          ShellDestination.info,
          const TabletPage(
            lead: TabletInfoLead(selection: ConnectionSelection.none),
            main: TabletInfoMain(),
          ),
          clock: () => now,
        );
        await tester.tap(find.text(_labels.inspector.title));
        await pumpFrames(tester);
        await startInspectorRecording(tester);
        for (final event in connectionSamples.take(8)) {
          vpn.emitConnection(event);
        }
        // 4:12 of the five minutes are left.
        now = tabletClockEpoch.add(const Duration(seconds: 48));
        await tester.pump(const Duration(seconds: 1));
        await pumpFrames(tester);
        await precacheVisibleImages(tester, settle: false);
        await pumpFrames(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_info_tb24_${variant.key}.png'),
        );
        await expectRecordDrawer(
          tester,
          rowText: 'netflix.com:443',
          frame: 'tb24',
        );
      });
    });

    // Design golden: TB25 goldens/tablet_info_tb25
    // The same line under a system font 1.3 times larger, where the tabs drop
    // their words before the record button does.
    for (final (suffix, textScale) in const [('', 1.0), ('_font', 1.3)]) {
      testWidgets(
        'tb25$suffix Routing Inspector in Russian at 960 by 600, ${variant.key}',
        (tester) async {
          await underAndroid(() async {
            var now = tabletClockEpoch;
            final vpn = await pumpTabletPage(
              tester,
              variant.value,
              ShellDestination.info,
              const TabletPage(
                lead: TabletInfoLead(selection: ConnectionSelection.none),
                main: TabletInfoMain(),
              ),
              locale: AppLocale.ru,
              size: tabletCompact,
              clock: () => now,
            );
            // Loaded by the pump above.
            final russian = AppLocale.ru.buildSync();
            await tester.tap(find.text(russian.inspector.title));
            await pumpFrames(tester);
            tester.platformDispatcher.textScaleFactorTestValue = textScale;
            addTearDown(
              tester.platformDispatcher.clearTextScaleFactorTestValue,
            );
            await pumpFrames(tester);
            await startInspectorRecording(tester);
            for (var route = 0; route < 1284; route++) {
              vpn.emitConnection(
                connectionSamples[route % connectionSamples.length],
              );
            }
            await pumpFrames(tester);
            await tester.tap(find.text(russian.inspector.stopRecording));
            await pumpFrames(tester);
            await precacheVisibleImages(tester, settle: false);
            await pumpFrames(tester);
            await expectLater(
              find.byType(MaterialApp),
              matchesGoldenFile(
                'goldens/tablet_info_tb25${suffix}_${variant.key}.png',
              ),
            );
            if (suffix.isEmpty) {
              await expectRecordDrawer(
                tester,
                rowText: 'netflix.com:443',
                frame: 'tb25',
              );
            }
          });
        },
      );
    }

    // The phone's shell on an 800 by 1280 window: the header and the
    // navigation across it, the content in a column of the sheet's width.
    // Design golden: TB16 goldens/tablet_portrait_tb16
    testWidgets('tb16 portrait, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pumpHomeOver(
          tester,
          variant: variant.value,
          connected: true,
          liveServerId: 11,
          root: betweenTabletBars(const HomeShell(animate: false)),
          mode: ShellMode.mobile,
          size: tabletPortrait,
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/tablet_portrait_tb16_${variant.key}.png'),
        );
      });
    });
  }
}
