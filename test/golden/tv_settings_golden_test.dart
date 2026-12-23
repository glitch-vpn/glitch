// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_defaults.dart';
import 'package:glitch/data/repositories/notice_repository.dart';
import 'package:glitch/features/notifications/application/notices.dart';
import 'package:glitch/features/settings/application/announcement_switches.dart';
import 'package:glitch/features/settings/application/standard_routing.dart'
    show adsGeositeTag, dnsServersStored;
import 'package:glitch/i18n/translations.g.dart';

import '../support/diagnostics_run.dart';
import '../support/fake_diagnostics_run.dart';

import '../support/golden_frames.dart';
import '../support/geo_downloads.dart' show holdGeoFile;
import '../support/home_harness.dart' show inMemoryStore;
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_settings_harness.dart';
import '../support/tv_split_tunneling_host.dart';

// Flow T's Settings as K35 draws it, at 960×540 in the four themes: the
// sections in the lead, a section's plain list in main, a choice opened in
// place in main (Language, App theme, the TLS fingerprint, Routing mode, the
// DNS server), and the screens under Settings (split tunnelling, the licences
// and a licence's text, the diagnostics).

final _labels = AppLocale.en.buildSync();

const _down = LogicalKeyboardKey.arrowDown;
const _up = LogicalKeyboardKey.arrowUp;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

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
) => goldenFrames(
  file: 'tv_settings',
  name: name,
  label: label,
  pump: pump,
  settleDPad: true,
);

void main() {
  setUpAll(loadAppFonts);

  // TV23: Interface, the D-pad on Language.
  // Design golden: TV23 goldens/tv_settings_tv23
  _frames('tv23', 'Interface', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_right]);
  });

  // TV93: Interface with Reduce motion on, the D-pad on its row.
  // Design golden: TV93 goldens/tv_settings_tv93
  _frames('tv93', 'Interface, Reduce motion', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant, reduceMotionChoice: true);
    await pressKeys(tester, [_right, _down, _down, _down]);
  });

  // TV119: Interface with Connect button's row, Power Comet in force, the D-pad
  // on it.
  // Design golden: TV119 goldens/tv_settings_tv119
  _frames('tv119', 'Interface, Connect button', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_right, _down, _down]);
  });

  // TV120: the Connect looks in place, Power Comet in force, the D-pad passed
  // up to Glitch Dog.
  // Design golden: TV120 goldens/tv_settings_tv120
  _frames('tv120', 'the Connect button choice', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_right, _down, _down, _select, _up]);
  });

  // TV24: the language choice in place; the current language holds the D-pad.
  // Design golden: TV24 goldens/tv_settings_tv24
  _frames('tv24', 'the language choice', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_right, _select]);
  });

  // TV158: Connection, the D-pad on the TLS fingerprint row.
  _frames('tv158', 'Connection', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _right, _down, _down, _down]);
  });

  // TV175: Connection, the D-pad on Share HWID with providers.
  // Design golden: TV175 goldens/tv_settings_tv175
  _frames('tv175', 'Share HWID with providers', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _right, _down, _down]);
  });

  // TV66: the TLS fingerprint choice in place; From the server is in force and
  // holds the D-pad, and the list runs under the column's foot.
  // Design golden: TV66 goldens/tv_settings_tv66
  _frames('tv66', 'the TLS fingerprint choice', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _right, _down, _down, _down, _select]);
  });

  // TV106: the App theme choice in place, the theme of the frame in force and the
  // D-pad passed to Light Rose: up to the first, then two down.
  // Design golden: TV106 goldens/tv_settings_tv106
  _frames('tv106', 'the App theme choice', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [
      _right,
      _down,
      _select,
      _up,
      _up,
      _up,
      _down,
      _down,
    ]);
  });

  // TV107: the Routing mode choice in place, All through VPN in force and the
  // D-pad passed down to Selected only.
  // Design golden: TV107 goldens/tv_settings_tv107
  _frames('tv107', 'the Routing mode choice', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _right, _select, _down]);
  });

  // TV25: Routing, the D-pad on the ads preset.
  // Design golden: TV25 goldens/tv_settings_tv25
  _frames('tv25', 'Routing', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _right, _down]);
  });

  _frames('tv25_split', 'Routing, Split tunneling', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _right]);
    await downTo(tester, 'Split tunneling');
  });

  // TV44: Routing, the ads preset just changed with the tunnel up: K16's toast
  // at the foot of the main column holds the D-pad on Reconnect.
  // Design golden: TV44 goldens/tv_settings_tv44
  _frames('tv44', 'the Reconnect toast', (tester, variant) async {
    final db = inMemoryStore();
    await holdGeoFile(db, defaultGeositeUrl, GeoTagKind.site, [adsGeositeTag]);
    await pumpTvSettings(tester, variant: variant, sessionUp: true, db: db);
    await pressKeys(tester, [_down, _down, _right, _down, _select]);
  });

  // TV60: split tunnelling in All through VPN, so it opens on Bypass VPN; the
  // D-pad on the first app.
  // Design golden: TV60 goldens/tv_settings_tv60
  _frames('tv60', 'Split tunneling', (tester, variant) async {
    await openTvSplitTunneling(tester, variant: variant);
  });

  // TV61: Hide system apps unticked, the D-pad on its row.
  // Design golden: TV61 goldens/tv_settings_tv61
  _frames('tv61', 'Hide system apps off', (tester, variant) async {
    await openTvSplitTunneling(tester, variant: variant);
    await pressKeys(tester, [_left, _up, _select]);
  });

  // TV67: down from Bypass VPN, the ring on Through VPN and the choice kept.
  // Design golden: TV67 goldens/tv_settings_tv67
  _frames('tv67', 'passing Through VPN', (tester, variant) async {
    await openTvSplitTunneling(tester, variant: variant);
    await pressKeys(tester, [_left, _down]);
  });

  // TV68: OK on Through VPN, the list ticks what goes through the VPN.
  // Design golden: TV68 goldens/tv_settings_tv68
  _frames('tv68', 'Through VPN chosen', (tester, variant) async {
    await openTvSplitTunneling(tester, variant: variant);
    await pressKeys(tester, [_left, _down, _select]);
  });

  // TV62: back on Routing after a tick with the tunnel up, the toast holding
  // the D-pad on Reconnect.
  // Design golden: TV62 goldens/tv_settings_tv62
  _frames('tv62', 'the Reconnect toast after split tunneling', (
    tester,
    variant,
  ) async {
    await openTvSplitTunneling(tester, variant: variant, sessionUp: true);
    await pressKeys(tester, [_select]);
    await pressBack(tester);
  });

  // TV131: Notifications, the D-pad on Announcements.
  // Design golden: TV131 goldens/tv_settings_tv131
  _frames('tv131', 'Notifications', (tester, variant) async {
    await pumpTvSettings(
      tester,
      variant: variant,
      notices: [
        NoticeItem(
          id: 1,
          kind: NoticeKind.newVersion,
          version: '1.4.0',
          arrivedAt: tvMoment,
          readAt: tvMoment,
        ),
      ],
      extraOverrides: [
        noticeMomentProvider.overrideWithValue(tvMoment),
        announcementsSummaryProvider.overrideWithValue(
          const AnnouncementsSummary(on: 13, total: 15, allProviders: true),
        ),
      ],
    );
    await pressKeys(tester, [_down, _down, _down]);
    await openTvNoticeSettings(tester);
    await pressKeys(tester, [_down, _down]);
  });

  // TV132: Announcements in place, the D-pad on All providers.
  // Design golden: TV132 goldens/tv_settings_tv132
  _frames('tv132', 'Announcements', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _down]);
    await openTvNoticeSettings(tester);
    await pressKeys(tester, [_down, _down, _select]);
  });

  // TV27: About, the D-pad on Collect diagnostics, under the update row.
  // Design golden: TV27 goldens/tv_settings_tv27
  _frames('tv27', 'About', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _down, _down, _right, _down]);
  });

  // TV39: the DNS server in place, the D-pad on Cloudflare, Automatic in force and an
  // address of one's own kept from an earlier visit.
  // Design golden: TV39 goldens/tv_settings_tv39
  _frames('tv39', 'the DNS server', (tester, variant) async {
    await _openDnsServer(
      tester,
      variant,
      customDnsServers: dnsServersStored(_ownDns),
    );
    await pressKeys(tester, [_down]);
  });

  // TV46: OK on Custom with nothing typed yet: the overlay over TV39.
  // Design golden: TV46 goldens/tv_settings_tv46
  _frames('tv46', 'Custom, empty', (tester, variant) async {
    await _openDnsServer(tester, variant);
    await downTo(tester, _labels.settings.routing.dnsServer.custom);
    await pressKeys(tester, [_select]);
  });

  // TV47: Done met an address that does not read.
  // Design golden: TV47 goldens/tv_settings_tv47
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
      _down,
      _select,
    ]);
    await downTo(tester, 'Xray-Core');
  });

  // TV41: a licence's text, held by the D-pad.
  // Design golden: TV41 goldens/tv_settings_tv41
  _frames('tv41', 'a licence text', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [
      _down,
      _down,
      _down,
      _down,
      _right,
      _down,
      _down,
      _select,
    ]);
    await downTo(tester, 'Mihomo');
    await pressKeys(tester, [_select]);
  });

  // TV37: the diagnostics' first step, the D-pad one provider down from the
  // one picked.
  // Design golden: TV37 goldens/tv_settings_tv37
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
  // Design golden: TV45 goldens/tv_settings_tv45
  _frames('tv45', 'typing a check address', (tester, variant) async {
    await _openAddresses(tester, variant);
    await pressKeys(tester, [_down, _select]);
  });

  // TV48: the first Back over TV45: the keyboard away, Cancel and Save under the
  // field, the D-pad on Save.
  // Design golden: TV48 goldens/tv_settings_tv48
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
  // Design golden: TV38 goldens/tv_settings_tv38
  _frames('tv38', 'the diagnostics run', (tester, variant) async {
    await pumpTvDiagnostics(
      tester,
      variant: variant,
      fakeRun:
          (_) => sampleMixedRun(
            checking: true,
            timeLeft: const Duration(seconds: 80),
          ),
    );
    await _runFromProviders(tester);
    await precacheVisibleImages(tester, settle: false);
  });

  // TV28: the result of a finished run.
  // Design golden: TV28 goldens/tv_settings_tv28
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
