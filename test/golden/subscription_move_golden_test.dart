// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/move_host.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';

// A provider's move in the three containers B-0023 draws: AS18, AP13 and AM21
// put the new address to the user, AS19, AP14 and AM22 refuse a local one, and
// AS20, AP15 and AM23 warn that it arrived over http. The addresses are made
// up.
const _target = 'https://sub.securenet.net/api/v1/token/c41d0e77b9';
const _localTarget = 'http://192.168.1.20/api/v1/token/c41d0e77b9';
const _httpStored = 'http://sub.securenet.io/api/v1/token/c41d0e77b9';

void main() {
  setUpAll(loadAppFonts);

  const frames = {
    // Design golden: AS18 goldens/subscription_move_simple
    // Design golden: AP13 goldens/subscription_move_advanced
    // Design golden: AM21 goldens/subscription_move_mobile
    '': (target: _target, stored: moveStoredAddress),
    // Design golden: AS19 goldens/subscription_move_refused_simple
    // Design golden: AP14 goldens/subscription_move_refused_advanced
    // Design golden: AM22 goldens/subscription_move_refused_mobile
    '_refused': (target: _localTarget, stored: moveStoredAddress),
    // Design golden: AS20 goldens/subscription_move_insecure_simple
    // Design golden: AP15 goldens/subscription_move_insecure_advanced
    // Design golden: AM23 goldens/subscription_move_insecure_mobile
    '_insecure': (target: _target, stored: _httpStored),
  };

  for (final variant in goldenVariants.entries) {
    for (final shell in goldenShells.entries) {
      for (final frame in frames.entries) {
        testWidgets('subscription move${frame.key} ${shell.key} ${variant.key}', (
          tester,
        ) async {
          final stored = await moveOverrides(storedAddress: frame.value.stored);
          final host = await pumpPanelHost(
            tester,
            overrides: stored.overrides,
            mode: shell.value,
            variant: variant.value,
          );
          await openMove(
            tester,
            context: host.context,
            ref: host.ref,
            target: frame.value.target,
            stored: frame.value.stored,
          );
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pump(const Duration(milliseconds: 100));

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/subscription_move${frame.key}_${shell.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }
}
