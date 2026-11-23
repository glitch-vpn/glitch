// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/features/settings/application/standard_routing.dart'
    show dnsServersStored;
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/diagnostics_run.dart';
import '../support/fake_diagnostics_run.dart';

import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_settings_harness.dart';
import '../support/tv_split_tunneling_host.dart';

// Flow T's Settings as K35 draws it, at 960×540 in the four themes: the
// sections in the lead, a section's rows in main, and the screens under
// Settings (Language, the TLS fingerprint, the DNS server, the licences and a
// licence's text).

final _labels = AppLocale.en.buildSync();

const _down = LogicalKeyboardKey.arrowDown;
const _up = LogicalKeyboardKey.arrowUp;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

Future<void> _expectGolden(WidgetTester tester, String name, String theme) =>
    expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/tv_settings_${name}_$theme.png'),
    );

Future<void> _openAddresses(WidgetTester tester, ThemeVariant variant) async {
  await pumpTvDiagnostics(tester, variant: variant);
  await downTo(tester, _labels.diagnostics.checkAddresses);
  await pressKeys(tester, [_select]);
}

const _ownDns = 'https://dns.nextdns.io/3f9a1c';

Future<void> _openDnsServer(
  WidgetTester tester,
  ThemeVariant variant, {
  String? customDnsServers,
}) async {
  await pumpTvSettings(
    tester,
    variant: variant,
    customDnsServers: customDnsServers,
  );
  await pressKeys(tester, [_down, _down, _right, _down, _down, _down, _select]);
}

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) pump,
) {
  for (final variant in goldenTelevisionVariants.entries) {
    testWidgets('$name $label, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await pump(tester, variant.value);
        await settleTv(tester);
        await _expectGolden(tester, name, variant.key);
      });
    });
  }
}

void main() {
  setUpAll(loadAppFonts);

  // TV23: Interface, the D-pad on Language.
  _frames('tv23', 'Interface', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_right]);
  });

  // TV24: the language choice, a screen of its own; the current language holds
  // the D-pad.
  _frames('tv24', 'the language choice', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_right, _select]);
  });

  // TV42: Connection, the D-pad on the TLS fingerprint row.
  _frames('tv42', 'Connection', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _right]);
  });

  // TV66: the TLS fingerprint choice, a screen of its own; From the server is
  // in force and holds the D-pad, and the list runs under the column's foot.
  _frames('tv66', 'the TLS fingerprint choice', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _right, _select]);
  });

  // TV25: Routing, the D-pad on the ads preset.
  _frames('tv25', 'Routing', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _right, _down]);
  });

  // TV25 with the D-pad on Split tunneling, the first row of a block whose next
  // row stands under the ring.
  _frames('tv25_split', 'Routing, Split tunneling', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _right]);
    await downTo(tester, 'Split tunneling');
  });

  // TV44: Routing, the ads preset just changed with the tunnel up: K16's toast
  // at the foot of the main column holds the D-pad on Reconnect.
  _frames('tv44', 'the Reconnect toast', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant, sessionUp: true);
    await pressKeys(tester, [_down, _down, _right, _down, _select]);
  });

  // TV60: split tunnelling in All through VPN, so it opens on Bypass VPN; the
  // D-pad on the first app.
  _frames('tv60', 'Split tunneling', (tester, variant) async {
    await openTvSplitTunneling(tester, variant: variant);
  });

  // TV61: Hide system apps unticked, the D-pad on its row.
  _frames('tv61', 'Hide system apps off', (tester, variant) async {
    await openTvSplitTunneling(tester, variant: variant);
    await pressKeys(tester, [_left, _up, _select]);
  });

  // TV67: down from Bypass VPN, the ring on Through VPN and the choice kept.
  _frames('tv67', 'passing Through VPN', (tester, variant) async {
    await openTvSplitTunneling(tester, variant: variant);
    await pressKeys(tester, [_left, _down]);
  });

  // TV68: OK on Through VPN, the list ticks what goes through the VPN.
  _frames('tv68', 'Through VPN chosen', (tester, variant) async {
    await openTvSplitTunneling(tester, variant: variant);
    await pressKeys(tester, [_left, _down, _select]);
  });

  // TV62: back on Routing after a tick with the tunnel up, the toast holding
  // the D-pad on Reconnect.
  _frames('tv62', 'the Reconnect toast after split tunneling', (
    tester,
    variant,
  ) async {
    await openTvSplitTunneling(tester, variant: variant, sessionUp: true);
    await pressKeys(tester, [_select]);
    await pressBack(tester);
  });

  // TV26: Announcements, the D-pad on the second provider.
  _frames('tv26', 'Announcements', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _down, _right, _down]);
  });

  // TV27: About, the D-pad on Collect diagnostics.
  _frames('tv27', 'About', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _down, _down, _right]);
  });

  // TV39: the DNS server, the D-pad on Cloudflare, Automatic in force and an
  // address of one's own kept from an earlier visit.
  _frames('tv39', 'the DNS server', (tester, variant) async {
    await _openDnsServer(
      tester,
      variant,
      customDnsServers: dnsServersStored(_ownDns),
    );
    await pressKeys(tester, [_down]);
  });

  // TV46: OK on Custom with nothing typed yet: the overlay over TV39.
  _frames('tv46', 'Custom, empty', (tester, variant) async {
    await _openDnsServer(tester, variant);
    await downTo(tester, _labels.settings.routing.dnsServer.custom);
    await pressKeys(tester, [_select]);
  });

  // TV47: Done met an address that does not read.
  _frames('tv47', 'Custom, an address that does not read', (
    tester,
    variant,
  ) async {
    await _openDnsServer(tester, variant);
    await downTo(tester, _labels.settings.routing.dnsServer.custom);
    await pressKeys(tester, [_select]);
    await typeOnKeyboard(tester, 'https//dns.google/dns-query');
    await pressKeyboardDone(tester);
  });

  // TV40: the open-source licences, the D-pad on Xray-Core: the row above
  // Mihomo, which stands at the foot of the list and would scroll it.
  _frames('tv40', 'the licences', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [
      _down,
      _down,
      _down,
      _down,
      _right,
      _down,
      _select,
    ]);
    await downTo(tester, 'Xray-Core');
  });

  // TV41: a licence's text, held by the D-pad.
  _frames('tv41', 'a licence text', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [
      _down,
      _down,
      _down,
      _down,
      _right,
      _down,
      _select,
    ]);
    await downTo(tester, 'Mihomo');
    await pressKeys(tester, [_select]);
  });

  // TV37: the diagnostics' first step, the D-pad one provider down from the
  // one picked.
  _frames('tv37', 'the diagnostics providers', (tester, variant) async {
    await pumpTvDiagnostics(tester, variant: variant);
    await pressKeys(tester, [_down]);
  });

  // TV37 with Check addresses open: the D-pad on the first address, its stop
  // ringed and no keyboard.
  _frames('tv37_field', 'the check addresses, an address', (
    tester,
    variant,
  ) async {
    await _openAddresses(tester, variant);
    await pressKeys(tester, [_down]);
  });

  // TV45: OK on a check address: the overlay over TV37 with the stored address.
  _frames('tv45', 'typing a check address', (tester, variant) async {
    await _openAddresses(tester, variant);
    await pressKeys(tester, [_down, _select]);
  });

  // TV48: the first Back over TV45: the keyboard away, Cancel and Save under the
  // field, the D-pad on Save.
  _frames('tv48', 'the keyboard hidden', (tester, variant) async {
    await _openAddresses(tester, variant);
    await pressKeys(tester, [_down, _select]);
    await pressBack(tester);
  });

  // TV37 with Check addresses open, the D-pad on «Add address», scrolled into
  // view with the ring round it.
  _frames('tv37_add', 'the check addresses, add address', (
    tester,
    variant,
  ) async {
    await _openAddresses(tester, variant);
    await downTo(tester, _labels.diagnostics.addAddress);
  });

  // TV38: twelve of thirty servers checked and one being checked, Stop holding
  // the D-pad.
  _frames('tv38', 'the diagnostics run', (tester, variant) async {
    await pumpTvDiagnostics(
      tester,
      variant: variant,
      fakeRun: (_) => sampleMixedRun(checking: true),
    );
    await _runFromProviders(tester);
    await precacheVisibleImages(tester, settle: false);
  });

  // TV28: the result of a finished run.
  _frames('tv28', 'the diagnostics result', (tester, variant) async {
    late FakeDiagnosticsRun started;
    await pumpTvDiagnostics(
      tester,
      variant: variant,
      fakeRun: (_) => sampleMixedRun(checked: 30),
      onStarted: (run) => started = run,
    );
    await _runFromProviders(tester);
    await started.end();
    await pumpFrames(tester, frames: 3);
    await precacheVisibleImages(tester, settle: false);
  });
}

Future<void> _runFromProviders(WidgetTester tester) async {
  await downTo(tester, 'Run');
  await pressKeys(tester, [_select]);
}
