// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/features/home/presentation/tv/tv_share_server.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fixtures.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';

// Flow T's options and delete of an own server (TV50 to TV54) and its share
// screen (TV58), at 960x540 in the four themes. The menu and the dialog stand
// over a Home whose own servers are Home router, Office and Helsinki VPS.

const _servers = [
  ('Home router', null),
  ('Office', null),
  ('Helsinki VPS', null),
];

final _t = AppLocale.en.translations;

Future<void> _expectGolden(WidgetTester tester, String name, String theme) =>
    expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/tv_options_${name}_$theme.png'),
    );

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) {
  for (final variant in goldenTelevisionVariants.entries) {
    testWidgets('$name $label, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pump(tester, variant.value);
        await _expectGolden(tester, name, variant.key);
      });
    });
  }
}

Future<TvOwnServers> _onOffice(
  WidgetTester tester,
  ThemeVariant variant, {
  List<(String, String?)> servers = _servers,
  int row = 2,
}) async {
  final own = await pumpTvOwnServers(
    tester,
    servers: servers,
    variant: variant,
  );
  await focusOwnRow(tester, row);
  await settleTv(tester);
  return own;
}

void main() {
  setUpAll(loadAppFonts);

  // TV50: the D-pad on Office, an own server; nothing marks the long OK.
  // Design golden: TV50 goldens/tv_options_tv50
  _frames('tv50', 'the D-pad on an own server', (tester, variant) async {
    await _onOffice(tester, variant);
  });

  // TV51: a long OK, the menu at the row with the ring on Delete.
  // Design golden: TV51 goldens/tv_options_tv51
  _frames('tv51', 'its options', (tester, variant) async {
    await _onOffice(tester, variant, servers: tvOwnServersOfficeThird, row: 3);
    await holdOk(tester);
    await releaseOk(tester);
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowDown,
    ]);
  });

  // TV52: OK on Delete, the dialog with Cancel in focus.
  // Design golden: TV52 goldens/tv_options_tv52
  _frames('tv52', 'Delete asks first', (tester, variant) async {
    await _onOffice(tester, variant, servers: tvOwnServersOfficeThird, row: 3);
    await holdOk(tester);
    await releaseOk(tester);
    await chooseInMenu(tester, _t.home.delete);
    await pumpFrames(tester, frames: 12);
  });

  // TV53: Office gone, the ring on Helsinki VPS, which took its place.
  // Design golden: TV53 goldens/tv_options_tv53
  _frames('tv53', 'after the delete', (tester, variant) async {
    final own = await _onOffice(tester, variant);
    await holdOk(tester);
    await releaseOk(tester);
    await chooseInMenu(tester, _t.home.delete);
    await pumpFrames(tester, frames: 12);
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.select,
    ]);
    await pumpFrames(tester, frames: 12);
    await own.reload();
    await pumpFrames(tester, frames: 12);
  });

  // TV54: the last configuration deleted, the ring on Add configuration.
  // Design golden: TV54 goldens/tv_options_tv54
  _frames('tv54', 'the last configuration', (tester, variant) async {
    final own = await _onOffice(
      tester,
      variant,
      servers: const [('Office', null)],
      row: 1,
    );
    await holdOk(tester);
    await releaseOk(tester);
    await chooseInMenu(tester, _t.home.delete);
    await pumpFrames(tester, frames: 12);
    await pressKeys(tester, [
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.select,
    ]);
    await pumpFrames(tester, frames: 12);
    await own.reload(withGlitch: false);
    await pumpFrames(tester, frames: 12);
  });

  // TV58: Share of Office, the code beside its link, the ring on the way back.
  // Design golden: TV58 goldens/tv_options_tv58
  _frames('tv58', 'Share', (tester, variant) async {
    await pumpScreen(
      tester,
      TvShareServer(
        server: savedServer(2, 'Office', providerId: 1).copyWith(
          rawLink:
              'vless://00000000-0000-4000-8000-000000000000@'
              'office.example.com:443?security=tls&type=xhttp#Office',
        ),
      ),
      mode: ShellMode.television,
      variant: variant,
    );
  });
}
