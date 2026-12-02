// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart' show kSecondaryMouseButton;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/choice_rows.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../../support/pump_screen.dart';

void main() {
  testWidgets('a pointer row opens its options by a right click', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      Center(
        child: ServerChoiceRow(
          name: 'Alpha',
          protocol: ServerProtocol.vless,
          rawLink: 'vless://alpha',
          pingMilliseconds: 40,
          onTap: () {},
          end: ServerRowEnd.pointer,
          favourite: (on: false, onToggle: () {}),
          onPing: () {},
          menuItems: [GlitchMenuItem(label: 'Rename', onSelected: () {})],
        ),
      ),
      mode: ShellMode.desktopAdvanced,
      tickersEnabled: true,
    );

    expect(find.text('Rename'), findsNothing);

    await tester.tap(find.text('Alpha'), buttons: kSecondaryMouseButton);
    await pumpFrames(tester);

    expect(find.text('Rename'), findsOneWidget);
  });
}
