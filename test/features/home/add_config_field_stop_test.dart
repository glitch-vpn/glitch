// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/tv_settings_rows.dart';
import 'package:glitch_vpn/data/sources/import_link.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_stepper.dart';

import '../../support/pump_screen.dart';

// The stepper's shared field wraps itself for no shell's D-pad: the television's
// screen hands it the stop it wants, and without one the field is K7's editor
// on the television as anywhere.

AddConfigFlow _flow() => AddConfigFlow(
  addSubscription:
      (_, {onCreated, cancelled}) async => throw UnimplementedError(),
  deleteSubscription: (_) async => const Ok(null),
  addConfigs:
      (_) async => const AddConfigOutcome(
        added: 0,
        duplicates: 0,
        rejected: [],
        unstored: [],
      ),
  readLink: (text) async => ImportedSubscription(text.trim()),
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the stepper on the television has no stop of its own', (
    tester,
  ) async {
    final flow = _flow();
    addTearDown(flow.dispose);
    await pumpScreen(
      tester,
      Scaffold(body: AddConfigStepperBody(flow: flow, showPaste: false)),
      mode: ShellMode.television,
    );

    expect(find.byType(TvFocusBox), findsNothing);
  });

  testWidgets('a stop the television hands the field wraps it', (tester) async {
    final flow = _flow();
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
