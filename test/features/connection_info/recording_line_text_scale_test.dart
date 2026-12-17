// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/features/connection_info/application/connection_info.dart';
import 'package:glitch/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch/features/connection_info/presentation/recording_status.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/overflow_collector.dart';
import '../../support/pump_screen.dart';

/// The phone's recording line (IM11) on a screen 360 dp wide: the time left and
/// Stop share a line while both fit whole, otherwise the time left stands above
/// the button, and the choice holds as the seconds tick.
void main() {
  setUpAll(loadAppFonts);

  for (final locale in [AppLocale.ru, AppLocale.de]) {
    for (final textScale in [1.0, 1.4, 2.0]) {
      testWidgets('the time left and Stop are whole at text ×$textScale in '
          '${locale.languageCode}', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final vpn = FakeVpnService();
        var now = DateTime.utc(2026, 11, 26, 12);
        final collector = OverflowCollector();
        await collector.collecting(() async {
          await pumpScreen(
            tester,
            PhoneInspectorScreen(onBack: () {}, onSelect: (_) {}),
            size: const Size(360, 800),
            locale: locale,
            overrides: [
              ...inspectorOverrides(vpn, clock: () => now),
              connectionInfoProvider(
                ConnectionSelection.none,
              ).overrideWithValue(
                const ConnectionInfo(
                  phase: ConnectionPhase.disconnected,
                  node: null,
                  stats: null,
                  ipv4: AddressUnavailable(AddressPhrase.pending),
                  ipv6: AddressUnavailable(AddressPhrase.pending),
                ),
              ),
            ],
            settle: false,
            tickersEnabled: true,
          );
          await pumpFrames(tester);
          await startInspectorRecording(tester);
          await pumpFrames(tester);
        });

        Rect clock() => tester.getRect(find.byType(RecordingTimeLeft));
        Rect button() => tester.getRect(find.byType(RecordingButton));
        bool shareLine() => clock().bottom > button().top;

        final shared = shareLine();
        expect(collector.overflows, isEmpty);
        if (shared) {
          expect(clock().right, lessThanOrEqualTo(button().left));
        } else {
          expect(clock().bottom, lessThanOrEqualTo(button().top));
        }
        expect(button().right, lessThanOrEqualTo(360));
        expect(clock().right, lessThanOrEqualTo(360));

        for (var second = 0; second < 70; second += 7) {
          now = now.add(const Duration(seconds: 7));
          await tester.pump(const Duration(seconds: 7));
          expect(shareLine(), shared, reason: 'the choice holds at $second');
        }
        expect(collector.overflows, isEmpty);
        if (textScale == 1) expect(shared, isTrue);
        if (locale == AppLocale.ru && textScale == 2) {
          expect(shared, isFalse, reason: 'the Russian line needs two lines');
        }
      });
    }
  }
}
