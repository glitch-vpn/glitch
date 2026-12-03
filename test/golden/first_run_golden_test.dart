// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/features/home/application/config_receiver.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/first_run_host.dart';
import '../support/fixtures.dart';
import '../support/golden_frames.dart';
import '../support/pump_screen.dart';
import '../support/fake_listening_link.dart';

// The first run as K44 draws it, in the two themes (the television in four):
// Add servers with nothing added and with Glitch VPN added, Home style, Settings
// mode, and the steps after a provider's import link on the phone (OM1 to OM5);
// the same steps on the desktop (OS1 to OS3) and the tablet (OB1, OB2); and the
// television's one step (TV128). A golden cannot see a tap or the crossfade
// between steps, which the widget tests of the first run drive.

final _labels = AppLocale.en.translations;

/// Glitch VPN with the 19 servers the frames draw.
final _glitchVpn = [
  ProviderWithServers(
    provider: subscriptionProvider(1, 'Glitch VPN'),
    servers: [for (var id = 1; id <= 19; id++) savedServer(id, 'Server $id')],
  ),
];

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) => goldenFrames(
  file: 'first_run',
  name: name,
  label: label,
  pump: pump,
  variants: goldenVariants,
);

/// The step after Add servers: Next on the page that holds Glitch VPN.
Future<void> _next(WidgetTester tester) async {
  await tester.tap(find.text(_labels.common.next));
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  // Design golden: OM1 goldens/first_run_om1
  _frames('om1', 'phone, Add servers', (tester, variant) async {
    await pumpFirstRun(tester, variant: variant);
  });

  // Design golden: OM2 goldens/first_run_om2
  _frames('om2', 'phone, Glitch VPN added', (tester, variant) async {
    await pumpFirstRun(tester, variant: variant, groups: _glitchVpn);
  });

  // Design golden: OM3 goldens/first_run_om3
  _frames('om3', 'phone, Home style', (tester, variant) async {
    await pumpFirstRun(tester, variant: variant, groups: _glitchVpn);
    await _next(tester);
  });

  // Design golden: OM4 goldens/first_run_om4
  _frames('om4', 'phone, Settings mode', (tester, variant) async {
    await pumpFirstRun(tester, variant: variant, groups: _glitchVpn);
    await _next(tester);
    await _next(tester);
  });

  // Design golden: OM5 goldens/first_run_om5
  _frames('om5', 'phone, after an import link', (tester, variant) async {
    await pumpFirstRun(tester, variant: variant, importLaunch: true);
  });

  // Design golden: OS1 goldens/first_run_os1
  _frames('os1', 'desktop, Add servers', (tester, variant) async {
    await pumpFirstRun(tester, mode: ShellMode.desktopSimple, variant: variant);
  });

  // Design golden: OS2 goldens/first_run_os2
  _frames('os2', 'desktop, Home style', (tester, variant) async {
    await pumpFirstRun(
      tester,
      mode: ShellMode.desktopSimple,
      variant: variant,
      groups: _glitchVpn,
    );
    await _next(tester);
    await hoverOver(
      tester,
      find.text(_labels.settings.homeStyle.list),
      settle: false, // the mascot never stops
    );
  });

  // Design golden: OS3 goldens/first_run_os3
  _frames('os3', 'desktop, Settings mode', (tester, variant) async {
    await pumpFirstRun(
      tester,
      mode: ShellMode.desktopSimple,
      variant: variant,
      groups: _glitchVpn,
    );
    await _next(tester);
    await _next(tester);
  });

  // Design golden: OB1 goldens/first_run_ob1
  _frames('ob1', 'tablet, Add servers', (tester, variant) async {
    await pumpFirstRun(tester, mode: ShellMode.tablet, variant: variant);
  });

  // Design golden: OB2 goldens/first_run_ob2
  _frames('ob2', 'tablet, Home style', (tester, variant) async {
    await pumpFirstRun(
      tester,
      mode: ShellMode.tablet,
      variant: variant,
      groups: _glitchVpn,
      homeStyle: HomeStyle.list,
    );
    await _next(tester);
  });

  // Design golden: TV128 goldens/first_run_tv128
  goldenFrames(
    file: 'first_run',
    name: 'tv128',
    label: 'television, Add servers',
    settleDPad: true,
    pump: (tester, variant) async {
      await pumpFirstRun(
        tester,
        mode: ShellMode.television,
        variant: variant,
        overrides: [
          configReceiverOpenerProvider.overrideWithValue(
            FakeConfigReceiver(remaining: const Duration(seconds: 102)).opener,
          ),
        ],
      );
      await pumpFrames(tester);
    },
  );
}
