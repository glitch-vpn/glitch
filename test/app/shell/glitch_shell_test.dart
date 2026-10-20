// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/glitch_top_bar.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';

import '../../support/pump_screen.dart';

const _bodyKey = Key('shell-body');
const _statusBar = EdgeInsets.only(top: 48);

Widget _shell() => Builder(
  builder:
      (context) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(padding: _statusBar, viewPadding: _statusBar),
        child: GlitchShell(
          selected: ShellDestination.home,
          onSelected: (_) {},
          railExpanded: false,
          onToggleRail: () {},
          onToggleTheme: () {},
          body: const SizedBox.expand(key: _bodyKey),
        ),
      ),
);

/// The goldens zero the view padding out, so a body paying the status bar twice
/// is invisible to them: it only shows up as a dead band under the top bar on a
/// device that has one.
void main() {
  setUpAll(loadAppFonts);

  for (final entry in goldenShells.entries) {
    testWidgets('the body starts at the top bar on ${entry.key}', (
      tester,
    ) async {
      await pumpScreen(tester, _shell(), mode: entry.value);

      expect(
        tester.getRect(find.byKey(_bodyKey)).top,
        tester.getRect(find.byType(GlitchTopBar)).bottom,
      );
    });
  }

  testWidgets('the top bar still clears the status bar', (tester) async {
    await pumpScreen(tester, _shell());

    expect(tester.getRect(find.byType(GlitchTopBar)).top, _statusBar.top);
  });
}
