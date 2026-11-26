// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/sending_listener_opener.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/diagnostics_run.dart';
import '../support/fake_sending_listener.dart';
import '../support/pump_screen.dart';
import '../support/tv_harness.dart';
import '../support/tv_info_harness.dart';
import '../support/tv_settings_harness.dart';

// What the television sends as K34 draws it, at 960x540 in the four themes: the
// report waiting with its code (TV29), the report taken (TV30) and the logs
// waiting with «Hide app names» (TV33), a TV with no network (TV70) and the
// report being sent to a proven peer (TV72).

const _select = LogicalKeyboardKey.select;

Future<FakeSendingListener> _openReport(
  WidgetTester tester,
  ThemeVariant variant, {
  LinkFailure? failToOpen,
}) async {
  // The listener has 1:42 left, as the pages draw it.
  final sender = FakeSendingListener(remaining: const Duration(seconds: 102))
    ..failToOpen = failToOpen;
  await pumpTvDiagnostics(
    tester,
    variant: variant,
    fakeRun:
        (provider) => sampleRun(count: provider.servers.length, checked: 3),
    extraOverrides: [
      sendingListenerOpenerProvider.overrideWithValue(sender.opener),
    ],
  );
  await downTo(tester, AppLocale.en.translations.diagnostics.run);
  await pressKeys(tester, [_select, _select]);
  await settleTv(tester);
  await pressKeys(tester, [_select]);
  await pumpFrames(tester);
  return sender;
}

void _frames(
  String name,
  String label,
  Future<void> Function(WidgetTester tester, ThemeVariant variant) steps,
) {
  for (final variant in goldenTelevisionVariants.entries) {
    testWidgets('$name $label, ${variant.key}', (tester) async {
      await underAndroid(() async {
        await steps(tester, variant.value);
        await settleTv(tester);
        await expectLater(
          find.byType(WidgetsApp),
          matchesGoldenFile('goldens/tv_send_${name}_${variant.key}.png'),
        );
      });
    });
  }
}

void main() {
  setUpAll(loadAppFonts);

  // Design golden: TV29 goldens/tv_send_tv29
  _frames('tv29', 'the report waiting', _openReport);

  // Design golden: TV30 goldens/tv_send_tv30
  _frames('tv30', 'the report taken', (tester, variant) async {
    final sender = await _openReport(tester, variant);
    sender.peerTook('Pixel 8');
    await pumpFrames(tester);
  });

  // Design golden: TV70 goldens/tv_send_tv70
  _frames('tv70', 'no network', (tester, variant) async {
    await _openReport(tester, variant, failToOpen: const LinkCannotListen());
  });

  // Design golden: TV72 goldens/tv_send_tv72
  _frames('tv72', 'the report being sent', (tester, variant) async {
    final sender = await _openReport(tester, variant);
    sender.latest.peerArrives('Pixel 8');
    await pumpFrames(tester);
  });

  // Design golden: TV33 goldens/tv_send_tv33
  _frames('tv33', 'the logs waiting', (tester, variant) async {
    final sender = FakeSendingListener(remaining: const Duration(seconds: 118));
    await pumpTvInfo(
      tester,
      variant: variant,
      extraOverrides: [
        sendingListenerOpenerProvider.overrideWithValue(sender.opener),
      ],
    );
    await pressKeys(tester, [
      _select,
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.arrowRight,
      _select,
    ]);
    await pumpFrames(tester);
  });
}
