// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/badges/ping_badge.dart';
import 'package:glitch_vpn/core/ui/country_flag.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/select_server_button.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

Future<void> _pump(
  WidgetTester tester, {
  required ShellMode mode,
  bool autoPicked = false,
  bool balancing = false,
  bool showsPing = true,
  int? ping = 87,
}) async {
  await pumpScreen(
    tester,
    Center(
      child: SelectServerButton(
        mode: mode,
        title: 'Amsterdam 1',
        provider: 'Mug VPN',
        countryCode: 'nl',
        autoPicked: autoPicked,
        balancing: balancing,
        showsPing: showsPing,
        pingMilliseconds: ping,
        onPressed: () {},
      ),
    ),
    mode: mode,
  );
}

bool _ringed(Widget widget) =>
    widget is DecoratedBox &&
    widget.decoration is BoxDecoration &&
    (widget.decoration as BoxDecoration).border != null;

void main() {
  setUpAll(loadAppFonts);

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets('the card is a fill and no ring on ${mode.name}', (
      tester,
    ) async {
      await _pump(tester, mode: mode);

      final ringed = find.ancestor(
        of: find.text('Amsterdam 1'),
        matching: find.byWidgetPredicate(_ringed),
      );
      expect(ringed, findsNothing);
    });
  }

  testWidgets('the desktop card is still and its Change button opens', (
    tester,
  ) async {
    var taps = 0;
    await pumpScreen(
      tester,
      Center(
        child: SelectServerButton(
          mode: ShellMode.desktopSimple,
          title: 'Amsterdam 1',
          provider: 'Mug VPN',
          onPressed: () => taps++,
        ),
      ),
      mode: ShellMode.desktopSimple,
    );

    await tester.tap(find.text('Amsterdam 1'));
    expect(taps, 0);

    await tester.tap(find.text(_labels.serverSelection.change));
    expect(taps, 1);
    expect(find.byType(GlitchButton), findsOneWidget);
  });

  testWidgets('the phone card is the target and draws no Change', (
    tester,
  ) async {
    var taps = 0;
    await pumpScreen(
      tester,
      Center(
        child: SelectServerButton(
          mode: ShellMode.mobile,
          title: 'Amsterdam 1',
          provider: 'Mug VPN',
          onPressed: () => taps++,
        ),
      ),
    );

    expect(find.text(_labels.serverSelection.change), findsNothing);
    expect(find.byType(GlitchButton), findsNothing);

    await tester.tap(find.text('Amsterdam 1'));
    expect(taps, 1);
  });

  testWidgets('the ping stands in its own slot until nothing is chosen', (
    tester,
  ) async {
    await _pump(tester, mode: ShellMode.mobile, ping: 87);
    expect(find.byType(PingBadge), findsOneWidget);

    await _pump(tester, mode: ShellMode.mobile, ping: null);
    expect(find.text(_labels.ping.unavailable), findsOneWidget);

    await _pump(tester, mode: ShellMode.mobile, showsPing: false);
    expect(find.byType(PingBadge), findsNothing);
  });

  testWidgets('a server Auto chose carries the lock before its provider', (
    tester,
  ) async {
    await _pump(tester, mode: ShellMode.mobile, autoPicked: true);
    final lock = find.byWidgetPredicate(
      (widget) => widget is Icon && widget.icon == const AppIcons().vpnLock,
    );
    expect(lock, findsOneWidget);

    await _pump(tester, mode: ShellMode.mobile);
    expect(lock, findsNothing);
  });

  testWidgets('a balancer has no flag and draws the lock in its slot', (
    tester,
  ) async {
    final lock = find.byWidgetPredicate(
      (widget) => widget is Icon && widget.icon == const AppIcons().vpnLock,
    );

    await _pump(tester, mode: ShellMode.mobile);
    expect(find.byType(CountryFlag), findsOneWidget);

    await _pump(tester, mode: ShellMode.mobile, balancing: true);
    expect(find.byType(CountryFlag), findsNothing);
    expect(lock, findsOneWidget);
  });
}
