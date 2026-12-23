// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/format/subscription_usage.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch/features/connection_info/presentation/connection_info_page.dart';

import '../support/connection_info_fixtures.dart';
import '../support/fake_vpn_service.dart';
import '../support/inspector_host.dart';
import '../support/pump_screen.dart';

/// The Info destination as IP1–IP3 draw it on the advanced desktop and IS1 and IS2 in the simple window (the strip
/// and the tabs over the logs, a log open, the inspector with a connection
/// open) and IM1 on the phone (the connection card and the two entries), and
/// IM14, the entries while a recording runs. The recording's dot stands still,
/// as under reduced motion.
void main() {
  setUpAll(loadAppFonts);

  // The advanced body under the window header, beside the rail.
  const advancedBody = Size(1124, 690);

  // The simple body: 744 less the rail.
  const simpleBody = Size(688, 690);

  final epoch = DateTime.utc(2026, 11, 26, 12);
  var now = epoch;

  Future<FakeVpnService> pumpPage(
    WidgetTester tester,
    ShellMode mode,
    ThemeVariant variant, {
    bool showWindowChrome = false,
    LogLevelChoice initialLogLevel = LogLevelChoice.off,
    ConnectionInfo? info,
  }) async {
    final vpn = FakeVpnService(initialLogLevel: initialLogLevel)
      ..loggedLines.addAll(sampleLogs);
    now = epoch;
    reduceMotion(tester);
    final page = framed(
      const Material(
        type: MaterialType.transparency,
        child: ConnectionInfoPage(),
      ),
    );
    await pumpScreen(
      tester,
      showWindowChrome
          ? GlitchShell(
            selected: ShellDestination.info,
            onSelected: (_) {},
            onToggleTheme: () {},
            onAdd: () {},
            onNotifications: () {},
            onMinimize: () {},
            onClose: () {},
            statusBar: SubscriptionStatusBar(
              mode: mode,
              status: const SubscriptionStatus(
                providerName: 'Example VPN',
                usage: SubscriptionUsage(used: 10737418240, total: 21474836480),
              ),
              sessionDuration: '00:23:58',
              onToggleDetails: () {},
            ),
            statusBarHeight: SubscriptionStatusBar.height,
            body: page,
          )
          : page,
      mode: mode,
      size: switch ((showWindowChrome, mode)) {
        (true, _) || (_, ShellMode.mobile) => null,
        (_, ShellMode.desktopSimple) => simpleBody,
        _ => advancedBody,
      },
      variant: variant,
      overrides: [
        ...inspectorOverrides(vpn, clock: () => now),
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(info ?? connectedInfo()),
      ],
      settle: false,
      // The tabs and the open record are widget state, which a tap drives.
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    await precacheVisibleImages(tester, settle: false);
    await pumpFrames(tester);
    return vpn;
  }

  for (final variant in goldenVariants.entries) {
    // Design golden: IM1 goldens/info_mobile
    testWidgets('info phone ${variant.key}', (tester) async {
      await pumpPage(tester, ShellMode.mobile, variant.value);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/info_mobile_${variant.key}.png'),
      );
    });

    // IM16 and IP14: a server whose certificate is not checked.
    // Design golden: IM16 goldens/info_unverified_mobile
    testWidgets('info phone unverified ${variant.key}', (tester) async {
      await pumpPage(
        tester,
        ShellMode.mobile,
        variant.value,
        info: connectedUnverifiedInfo(),
      );
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/info_unverified_mobile_${variant.key}.png'),
      );
    });

    // Design golden: IP14 goldens/info_unverified_advanced
    testWidgets('info logs unverified ${variant.key}', (tester) async {
      await pumpPage(
        tester,
        ShellMode.desktopAdvanced,
        variant.value,
        info: connectedUnverifiedInfo(),
      );
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/info_unverified_advanced_${variant.key}.png',
        ),
      );
    });

    // IM14.
    // Design golden: IM14 goldens/info_recording_mobile
    testWidgets('info phone recording ${variant.key}', (tester) async {
      await pumpPage(tester, ShellMode.mobile, variant.value);
      await startInspectorRecording(tester);
      now = epoch.add(const Duration(minutes: 2, seconds: 29));
      await tester.pump(const Duration(seconds: 1));
      await pumpFrames(tester);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/info_recording_mobile_${variant.key}.png'),
      );
    });

    // Design golden: IP1 goldens/info_logs_advanced
    testWidgets('info logs advanced ${variant.key}', (tester) async {
      await pumpPage(tester, ShellMode.desktopAdvanced, variant.value);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/info_logs_advanced_${variant.key}.png'),
      );
    });

    // Design golden: IP2 goldens/info_log_open_advanced
    testWidgets('info log open advanced ${variant.key}', (tester) async {
      await pumpPage(tester, ShellMode.desktopAdvanced, variant.value);
      await tester.tap(find.text('connection reset by peer'));
      await pumpFrames(tester);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/info_log_open_advanced_${variant.key}.png'),
      );
    });

    // K25 defines the Simple Logs drawer without a separate design frame.
    testWidgets('info log open simple ${variant.key}', (tester) async {
      final vpn = await pumpPage(
        tester,
        ShellMode.desktopSimple,
        variant.value,
        showWindowChrome: true,
        initialLogLevel: LogLevelChoice.info,
      );
      // The window wordmark's glitch is tied to the pumped frames.
      await pumpFrames(tester);
      await tester.tap(find.text('connection reset by peer'));
      await pumpFrames(tester);
      // The image cannot show whether the screen commanded a level: the only
      // one set is the initial one.
      expect(vpn.logLevelsSet, [LogLevelChoice.info]);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/info_log_open_simple_${variant.key}.png'),
      );
    });

    // Design golden: IP3 goldens/info_inspector_open_advanced
    testWidgets('info inspector open advanced ${variant.key}', (tester) async {
      final vpn = await pumpPage(
        tester,
        ShellMode.desktopAdvanced,
        variant.value,
      );
      await tester.tap(find.text('Routing Inspector'));
      await pumpFrames(tester);
      await startInspectorRecording(tester);
      for (final event in connectionSamples.take(4)) {
        vpn.emitConnection(event);
      }
      await pumpFrames(tester);
      await precacheVisibleImages(tester, settle: false);
      await pumpFrames(tester);
      await tester.tap(find.text('netflix.com:443'));
      await pumpFrames(tester);
      await precacheVisibleImages(tester, settle: false);
      await pumpFrames(tester);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/info_inspector_open_advanced_${variant.key}.png',
        ),
      );
    });

    Future<FakeVpnService> openSimpleInspector(WidgetTester tester) async {
      final vpn = await pumpPage(
        tester,
        ShellMode.desktopSimple,
        variant.value,
      );
      await tester.tap(find.text('Routing Inspector'));
      await pumpFrames(tester);
      await startInspectorRecording(tester);
      for (final event in connectionSamples) {
        vpn.emitConnection(event);
      }
      await pumpFrames(tester);
      await precacheVisibleImages(tester, settle: false);
      await pumpFrames(tester);
      return vpn;
    }

    // Design golden: IS1 goldens/info_inspector_simple
    testWidgets('info inspector simple ${variant.key}', (tester) async {
      await openSimpleInspector(tester);
      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/info_inspector_simple_${variant.key}.png'),
      );
    });

    // Design golden: IS2 goldens/info_inspector_open_simple
    testWidgets('info inspector open simple ${variant.key}', (tester) async {
      await openSimpleInspector(tester);
      await tester.tap(find.text('netflix.com:443'));
      await pumpFrames(tester);
      await precacheVisibleImages(tester, settle: false);
      await pumpFrames(tester);
      await expectLater(
        // The drawer is a route over the page, outside the frame.
        find.byType(MaterialApp),
        matchesGoldenFile(
          'goldens/info_inspector_open_simple_${variant.key}.png',
        ),
      );
    });
  }
}
