// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/play_button.dart';
import 'package:glitch_vpn/data/live_session.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

// K42's button: what a screen reader reads (the action, never the state) and
// which taps it takes. Its drawing is the golden's.
void main() {
  setUpAll(loadAppFonts);

  final words = AppLocale.en.translations.accessibility;

  Future<void> pump(
    WidgetTester tester, {
    ConnectionPhase phase = ConnectionPhase.disconnected,
    bool reconnecting = false,
    VoidCallback? onPressed,
  }) => pumpScreen(
    tester,
    Center(
      child: PlayButton(
        phase: phase,
        reconnecting: reconnecting,
        onPressed: onPressed,
      ),
    ),
  );

  testWidgets('the label is the action each state offers', (tester) async {
    final handle = tester.ensureSemantics();
    final expected = {
      ConnectionPhase.disconnected: words.connect,
      ConnectionPhase.connecting: words.disconnect,
      ConnectionPhase.connected: words.disconnect,
      ConnectionPhase.disconnecting: words.disconnecting,
      ConnectionPhase.error: words.retry,
    };
    for (final entry in expected.entries) {
      await pump(tester, phase: entry.key, onPressed: () {});
      expect(find.bySemanticsLabel(entry.value), findsOneWidget);
    }

    await pump(
      tester,
      phase: ConnectionPhase.connected,
      reconnecting: true,
      onPressed: () {},
    );
    expect(find.bySemanticsLabel(words.disconnect), findsOneWidget);
    handle.dispose();
  });

  testWidgets('a tap calls back, except while disconnecting', (tester) async {
    var taps = 0;
    await pump(tester, onPressed: () => taps++);
    await tester.tap(find.byType(PlayButton));
    expect(taps, 1);

    await pump(
      tester,
      phase: ConnectionPhase.connecting,
      onPressed: () => taps++,
    );
    await tester.tap(find.byType(PlayButton));
    expect(taps, 2);

    await pump(
      tester,
      phase: ConnectionPhase.disconnecting,
      onPressed: () => taps++,
    );
    await tester.tap(find.byType(PlayButton), warnIfMissed: false);
    expect(taps, 2);
  });

  testWidgets('with no handler nothing is taken and the button is dimmed', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    final node = tester.getSemantics(find.bySemanticsLabel(words.connect));
    expect(node.getSemanticsData().label, words.connect);
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    expect(tester.widget<Opacity>(find.byType(Opacity).first).opacity, 0.4);
    handle.dispose();
  });

  testWidgets('it stands as high as the navigation pill in every state', (
    tester,
  ) async {
    for (final phase in ConnectionPhase.values) {
      await pump(tester, phase: phase, onPressed: () {});
      final pill =
          tester.element(find.byType(PlayButton)).tokens.metrics.pillHeight;
      expect(tester.getSize(find.byType(PlayButton)), Size.square(pill));
    }
  });
}
