// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/tv_settings_rows.dart';

void main() {
  testWidgets('a reveal still waiting when its widget goes does not throw', (
    tester,
  ) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(
      TvRevealOnFocus(child: Focus(focusNode: node, child: const SizedBox())),
    );

    node.requestFocus();
    await tester.idle();
    await tester.pumpWidget(const SizedBox());

    expect(tester.takeException(), isNull);
  });
}
