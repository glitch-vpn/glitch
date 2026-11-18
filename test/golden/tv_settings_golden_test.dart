// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/vpn/diagnostics.dart';

import '../support/diagnostics_run.dart';
import '../support/fake_diagnostics_run.dart';

import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_settings_harness.dart';

// Flow T's Settings as K35 draws it, at 960×540 in the four themes: the
// sections in the lead, a section's rows in main, and the screens under
// Settings (Language, the DNS server, the licences and a licence's text).

const _down = LogicalKeyboardKey.arrowDown;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

Future<void> _expectGolden(WidgetTester tester, String name, String theme) =>
    expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/tv_settings_${name}_$theme.png'),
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
        await settleTv(tester);
        await _expectGolden(tester, name, variant.key);
      });
    });
  }
}

/// Walks the D-pad down until it stands on the row or section named [spot].
Future<void> _downTo(WidgetTester tester, String spot) async {
  for (var step = 0; step < 80 && focusedSpot() != spot; step++) {
    await pressKeys(tester, [_down]);
  }
  expect(focusedSpot(), spot);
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

  // TV25: Routing, the D-pad on the ads preset.
  _frames('tv25', 'Routing', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _right, _down]);
  });

  // TV25 with the D-pad on Split tunneling, the first row of a block whose next
  // row stands under the ring.
  _frames('tv25_split', 'Routing, Split tunneling', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _right]);
    await _downTo(tester, 'Split tunneling');
  });

  // TV44: Routing, the ads preset just changed with the tunnel up: K16's toast
  // at the foot of the main column holds the D-pad on Reconnect.
  _frames('tv44', 'the Reconnect toast', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant, sessionUp: true);
    await pressKeys(tester, [_down, _right, _down, _select]);
  });

  // TV26: Announcements, the D-pad on the second provider.
  _frames('tv26', 'Announcements', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _right, _down]);
  });

  // TV27: About, the D-pad on Collect diagnostics.
  _frames('tv27', 'About', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _down, _right]);
  });

  // TV39: the DNS server, the D-pad on Cloudflare, Automatic in force.
  _frames('tv39', 'the DNS server', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _right, _down, _down, _down, _select]);
    await pressKeys(tester, [_down]);
  });

  // TV40: the open-source licences, the D-pad on Xray-Core: the row above
  // Mihomo, which stands at the foot of the list and would scroll it.
  _frames('tv40', 'the licences', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _down, _right, _down, _select]);
    await _downTo(tester, 'Xray-Core');
  });

  // TV41: a licence's text, held by the D-pad.
  _frames('tv41', 'a licence text', (tester, variant) async {
    await pumpTvSettings(tester, variant: variant);
    await pressKeys(tester, [_down, _down, _down, _right, _down, _select]);
    await _downTo(tester, 'Mihomo');
    await pressKeys(tester, [_select]);
  });

  // TV37: the diagnostics' first step, the D-pad one provider down from the
  // one picked.
  _frames('tv37', 'the diagnostics providers', (tester, variant) async {
    await pumpTvDiagnostics(tester, variant: variant);
    await pressKeys(tester, [_down]);
  });

  // TV38: twelve of thirty servers checked and one being checked, Stop holding
  // the D-pad.
  _frames('tv38', 'the diagnostics run', (tester, variant) async {
    await pumpTvDiagnostics(tester, variant: variant, fakeRun: (_) => _midRun);
    await _runFromProviders(tester);
    await precacheVisibleImages(tester, settle: false);
  });

  // TV28: the result of a finished run.
  _frames('tv28', 'the diagnostics result', (tester, variant) async {
    late FakeDiagnosticsRun started;
    await pumpTvDiagnostics(
      tester,
      variant: variant,
      fakeRun: (_) => _finishedRun,
      onStarted: (run) => started = run,
    );
    await _runFromProviders(tester);
    await started.end();
    await pumpFrames(tester, frames: 3);
    await precacheVisibleImages(tester, settle: false);
  });
}

final _midRun = sampleRun(
  count: 30,
  checked: 12,
  checking: true,
  places: _cities,
  checksPerServer: 6,
  failures: {
    3: DiagnosticFailureKind.timedOut,
    8: DiagnosticFailureKind.tlsHandshake,
  },
  passedChecks: {6: 4},
);

final _finishedRun = sampleRun(
  count: 30,
  checked: 30,
  places: _cities,
  checksPerServer: 6,
  failures: {
    3: DiagnosticFailureKind.timedOut,
    8: DiagnosticFailureKind.tlsHandshake,
  },
  passedChecks: {6: 4},
);

const _cities = [
  ('Amsterdam', 'nl'),
  ('Frankfurt', 'de'),
  ('Helsinki', 'fi'),
  ('London', 'gb'),
  ('New York', 'us'),
  ('Istanbul', 'tr'),
];

/// Walks the D-pad to Run and presses it.
Future<void> _runFromProviders(WidgetTester tester) async {
  await _downTo(tester, 'Run');
  await pressKeys(tester, [_select]);
}
