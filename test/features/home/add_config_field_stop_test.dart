// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/tv_settings_rows.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_stepper.dart';

import '../../support/pump_screen.dart';
import '../../support/scan_flow.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the stepper on the television has no stop of its own', (
    tester,
  ) async {
    final flow = scanOnlyFlow(null);
    addTearDown(flow.dispose);
    await pumpScreen(
      tester,
      Scaffold(body: AddConfigStepperBody(flow: flow, showPaste: false)),
      mode: ShellMode.television,
    );

    expect(find.byType(TvFocusBox), findsNothing);
  });

  testWidgets('a stop the television hands the field wraps it', (tester) async {
    final flow = scanOnlyFlow(null);
    addTearDown(flow.dispose);
    await pumpScreen(
      tester,
      Scaffold(
        body: AddConfigStepperBody(
          flow: flow,
          showPaste: false,
          fieldStop:
              (context, field) => TvFocusBox(
                label: 'config text',
                radius: 0,
                builder: (context, focused) => field,
              ),
        ),
      ),
      mode: ShellMode.television,
    );

    expect(find.byType(TvFocusBox), findsOneWidget);
  });
}
