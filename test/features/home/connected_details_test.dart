// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_colors.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/advanced_details.dart';
import 'package:glitch_vpn/features/home/presentation/advanced_home.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

/// The status dot, the one circle `AdvancedDetails` draws.
Color _dotColor(WidgetTester tester) {
  final dot = find.descendant(
    of: find.byType(AdvancedDetails),
    matching: find.byWidgetPredicate(
      (widget) =>
          widget is Container &&
          (widget.decoration as BoxDecoration?)?.shape == BoxShape.circle,
    ),
  );
  return ((tester.widget<Container>(dot).decoration)! as BoxDecoration).color!;
}

void main() {
  setUpAll(loadAppFonts);

  group('the advanced details header', () {
    final dots = <ConnectionPhase, Color Function(GlitchColors)>{
      ConnectionPhase.disconnected: (colors) => colors.divider,
      ConnectionPhase.connecting: (colors) => colors.accentYellow,
      ConnectionPhase.disconnecting: (colors) => colors.accentYellow,
      ConnectionPhase.error: (colors) => colors.danger,
    };
    final titles = {
      ConnectionPhase.disconnected: _labels.home.status.notConnected,
      ConnectionPhase.connecting: _labels.connectionInfo.state.connecting,
      ConnectionPhase.disconnecting: _labels.connectionInfo.state.disconnecting,
      ConnectionPhase.error: _labels.connectionInfo.state.error,
    };

    for (final entry in titles.entries) {
      testWidgets('reads «${entry.value}» while ${entry.key.name}', (
        tester,
      ) async {
        await pumpScreen(
          tester,
          const ConnectedDetails(),
          overrides: [
            connectionPhaseProvider.overrideWithValue(entry.key),
            homeCollectingProvider.overrideWithValue(false),
          ],
        );

        expect(find.text(entry.value), findsOneWidget);
        final colors =
            tester.element(find.byType(AdvancedDetails)).tokens.colors;
        expect(_dotColor(tester), dots[entry.key]!(colors));
      });
    }

    testWidgets('reads «${_labels.home.status.collecting}» while the start is '
        'collecting', (tester) async {
      await pumpScreen(
        tester,
        const ConnectedDetails(),
        overrides: [
          connectionPhaseProvider.overrideWithValue(
            ConnectionPhase.disconnected,
          ),
          homeCollectingProvider.overrideWithValue(true),
        ],
      );

      expect(find.text(_labels.home.status.collecting), findsOneWidget);
      expect(find.text(_labels.home.status.notConnected), findsNothing);
    });
  });
}
