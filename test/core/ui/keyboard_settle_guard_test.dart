// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/keyboard_settle_guard.dart';

Future<void> _pump(WidgetTester tester, double inset, VoidCallback onTap) =>
    tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: MediaQueryData(
            size: const Size(400, 800),
            viewInsets: EdgeInsets.only(bottom: inset),
          ),
          child: KeyboardSettleGuard(
            child: Center(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onTap,
                child: const SizedBox(
                  key: Key('target'),
                  width: 80,
                  height: 80,
                ),
              ),
            ),
          ),
        ),
      ),
    );

void main() {
  /// A golden cannot see a tap that arrives while the layout is in motion.
  testWidgets('absorbs a tap while the keyboard moves, then lets it through', (
    tester,
  ) async {
    var taps = 0;
    await _pump(tester, 300, () => taps++);
    await tester.tap(find.byKey(const Key('target')));
    expect(taps, 1);

    await _pump(tester, 0, () => taps++);
    await tester.tap(find.byKey(const Key('target')), warnIfMissed: false);
    expect(taps, 1);

    await tester.pump(KeyboardSettleGuard.settleDuration);
    await tester.tap(find.byKey(const Key('target')));
    expect(taps, 2);
  });
}
