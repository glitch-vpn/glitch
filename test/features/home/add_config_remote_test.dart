// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/core/ui/tv_remote_controls.dart';
import 'package:glitch_vpn/core/ui/tv_settings_rows.dart';
import 'package:glitch_vpn/core/ui/tv_typing_field.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_stepper.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fake_remote_controls.dart';
import '../../support/pump_screen.dart';
import '../../support/scan_flow.dart';
import '../../support/tv_harness.dart';

final _labels = AppLocale.en.buildSync();

bool _fieldReadOnly(WidgetTester tester) =>
    tester.widget<GlitchField>(find.byType(GlitchField)).readOnly;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('given no remote the stepper draws as on the phone', (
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
    expect(_fieldReadOnly(tester), isFalse);
  });

  testWidgets('a remote makes the config field a read-only stop', (
    tester,
  ) async {
    final flow = scanOnlyFlow(null);
    addTearDown(flow.dispose);
    final remote = FakeRemoteControls();
    await pumpScreen(
      tester,
      Scaffold(
        body: AddConfigStepperBody(
          flow: flow,
          showPaste: false,
          remote: remote,
        ),
      ),
      mode: ShellMode.television,
    );

    expect(remote.stops.map((stop) => stop.label), [
      _labels.addConfig.tvFieldPlaceholder,
    ]);
    expect(remote.stops.single.enabled, isTrue);
    expect(_fieldReadOnly(tester), isTrue);
  });

  testWidgets('the television makes the stop and OK opens the overlay', (
    tester,
  ) async {
    final flow = scanOnlyFlow(null);
    addTearDown(flow.dispose);
    await pumpScreen(
      tester,
      Scaffold(
        body: AddConfigStepperBody(
          flow: flow,
          showPaste: false,
          remote: const TvRemoteControls(),
        ),
      ),
      mode: ShellMode.television,
    );
    await pumpFrames(tester);

    expect(find.byType(TvFocusBox), findsOneWidget);
    expect(find.byType(TvTypingField), findsNothing);

    await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
    await pressKeys(tester, [LogicalKeyboardKey.select]);

    expect(find.byType(TvTypingField), findsOneWidget);
  });
}
