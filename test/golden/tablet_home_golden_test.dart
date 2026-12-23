// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_search_field.dart';
import 'package:glitch/features/home/presentation/tablet/tablet_shelf.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/connection_status.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/fixtures.dart';
import '../support/golden_frames.dart';
import '../support/pump_screen.dart';
import '../support/tablet_harness.dart';
import '../support/tv_harness.dart';

// Flow B's Home as K36 draws it, 1280×800 in the two themes. The choice in
// force is Example VPN's Auto; connected, the tunnel runs through Amsterdam 1.
// A golden cannot see a tap, a swipe or a long press, which the widget tests
// of the tablet's Home drive.

final _labels = AppLocale.en.translations;

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) => goldenFrames(
  file: 'tablet_home',
  name: name,
  label: label,
  pump: pump,
  variants: goldenVariants,
);

Future<void> _pumpProxyHome(
  WidgetTester tester,
  ThemeVariant variant, {
  bool connected = false,
}) async {
  const settings = ProxySettings(
    login: 'u5k2m9qd',
    password: 'Xr7pQ2vLm9KdT4wz',
  );
  final stored = preferences(
    themeMode: variant.mode,
    lightPalette: LightPalette.neutral,
    connectionMode: ConnectionMode.proxy,
    proxy: settings,
  );
  await pumpTabletHome(
    tester,
    variant: variant,
    connected: connected,
    liveServerId: connected ? 11 : null,
    preferences: stored,
    extraOverrides: [
      runningProxyProvider.overrideWithValue(
        connected
            ? SessionProxy.withReportedLogin(
              mode: ConnectionMode.proxy,
              port: 10808,
              credentials: settings.credentials,
            )
            : null,
      ),
    ],
  );
}

void main() {
  setUpAll(() async {
    await loadAppFonts();
    await preloadFlags(const ['nl', 'de', 'fi', 'gb']);
  });

  // Design golden: TB1 goldens/tablet_home_tb1
  _frames('tb1', 'Home, not connected', (tester, variant) async {
    await pumpTabletHome(tester, variant: variant);
  });

  // Design golden: TB2 goldens/tablet_home_tb2
  _frames('tb2', 'Home, connected', (tester, variant) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      connected: true,
      unread: true,
      liveServerId: 11,
    );
  });

  // Design golden: TB37 goldens/tablet_home_tb37
  _frames('tb37', 'Proxy mode, not running', (tester, variant) async {
    await _pumpProxyHome(tester, variant);
  });

  // Design golden: TB38 goldens/tablet_home_tb38
  _frames('tb38', 'Proxy mode, connected', (tester, variant) async {
    await _pumpProxyHome(tester, variant, connected: true);
  });

  // Design golden: TB39 goldens/tablet_home_tb39
  _frames('tb39', 'Proxy mode, the address open', (tester, variant) async {
    await _pumpProxyHome(tester, variant, connected: true);
    await tester.tap(find.byType(ProxyAddressLink));
    await pumpFrames(tester);
    expect(find.text(_labels.proxy.copyAsUrl), findsOne);
  });

  // Design golden: TB6 goldens/tablet_home_tb6
  _frames('tb6', 'a long press on Amsterdam 2', (tester, variant) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await longPress(tester, find.text('Amsterdam 2'));
    expect(find.text(_labels.serverSelection.serverMenu.checkPing), findsOne);
  });

  // Design golden: TB42 goldens/tablet_home_tb42
  _frames('tb42', 'a search in the provider over the keyboard', (
    tester,
    variant,
  ) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
      keyboard: true,
    );
    await tester.tap(find.byType(GlitchSearchField));
    await pumpFrames(tester);
    await typeOnKeyboard(tester, 'am');
  });

  // Design golden: TB43 goldens/tablet_home_tb43
  _frames('tb43', 'a search across every server on Auto', (
    tester,
    variant,
  ) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(TabletShelf),
        matching: find.text(_labels.serverSelection.auto.title),
      ),
    );
    await pumpFrames(tester);
    await tester.tap(find.byType(GlitchSearchField));
    await pumpFrames(tester);
    await typeOnKeyboard(tester, '1');
  });

  // The smallest landscape the layout takes: the lead at 240, the countries at
  // 160.
  // Design golden: TB17 goldens/tablet_home_tb17
  _frames('tb17', 'Home at 960 by 600', (tester, variant) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      connected: true,
      liveServerId: 11,
      size: tabletCompact,
    );
  });

  // Design golden: TB9 goldens/tablet_home_tb9
  _frames('tb9', 'no servers', (tester, variant) async {
    await pumpTabletHome(tester, variant: variant, groups: const []);
  });

  // Reduce motion (K40): the still wordmark and Power Comet as Connect.
  // Design golden: TB20 goldens/tablet_home_tb20
  _frames('tb20', 'Reduce motion, not connected', (tester, variant) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      reduceMotion: true,
      extraOverrides: [powerCometChoice],
    );
  });

  // Design golden: TB21 goldens/tablet_home_tb21
  _frames('tb21', 'Reduce motion, connecting', (tester, variant) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      reduceMotion: true,
      extraOverrides: [powerCometChoice],
      phase: ConnectionPhase.connecting,
    );
  });

  // Design golden: TB22 goldens/tablet_home_tb22
  _frames('tb22', 'Reduce motion, connected', (tester, variant) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      reduceMotion: true,
      extraOverrides: [powerCometChoice],
      connected: true,
      liveServerId: 11,
    );
  });

  // Design golden: TB23 goldens/tablet_home_tb23
  _frames('tb23', 'Reduce motion, error', (tester, variant) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      reduceMotion: true,
      extraOverrides: [powerCometChoice],
      phase: ConnectionPhase.error,
    );
  });
  // Design golden: TB26 goldens/tablet_home_tb26
  _frames('tb26', 'Reduce motion, still mascot, not connected', (
    tester,
    variant,
  ) async {
    await pumpTabletHome(tester, variant: variant, reduceMotion: true);
  });

  // Design golden: TB27 goldens/tablet_home_tb27
  _frames('tb27', 'Reduce motion, still mascot, connecting', (
    tester,
    variant,
  ) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      reduceMotion: true,
      phase: ConnectionPhase.connecting,
    );
  });

  // Design golden: TB28 goldens/tablet_home_tb28
  _frames('tb28', 'Reduce motion, still mascot, connected', (
    tester,
    variant,
  ) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      reduceMotion: true,
      connected: true,
      liveServerId: 11,
    );
  });

  // Design golden: TB29 goldens/tablet_home_tb29
  _frames('tb29', 'Reduce motion, still mascot, error', (
    tester,
    variant,
  ) async {
    await pumpTabletHome(
      tester,
      variant: variant,
      reduceMotion: true,
      phase: ConnectionPhase.error,
    );
  });
}
