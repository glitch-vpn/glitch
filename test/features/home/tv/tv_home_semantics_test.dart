// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/tv_shell.dart';

import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';

// A screen reader says a tile and a row once: the label of the element, not
// the label and then the words drawn in it.

int _mostTimesSaid(SemanticsNode node, String name) {
  var most =
      RegExp(
        RegExp.escape(name),
      ).allMatches(node.getSemanticsData().label).length;
  node.visitChildren((child) {
    final inChild = _mostTimesSaid(child, name);
    if (inChild > most) most = inChild;
    return true;
  });
  return most;
}

void main() {
  setUpAll(loadAppFonts);

  for (final name in ['Glitch VPN', 'Amsterdam 2', 'Amsterdam 1']) {
    testWidgets('$name is spoken once', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpHomeOver(tester);

      final root = tester.getSemantics(find.byType(TvShell));
      expect(_mostTimesSaid(root, name), 1);
      handle.dispose();
    });
  }
}
