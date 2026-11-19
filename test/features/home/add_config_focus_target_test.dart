// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/home/application/add_config_flow.dart';
import 'package:glitch_vpn/features/home/presentation/add_config_stepper.dart';

import '../../support/pump_screen.dart';

// What the stepper tells a remote's focus target about each of its buttons:
// Add is not a stop while there is nothing to add, and is one OK does nothing
// on while it stores.

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Add is a disabled target while the field is empty', (
    tester,
  ) async {
    final flow = AddConfigFlow(
      addSubscription:
          (url, {onCreated, cancelled}) => throw UnimplementedError(),
      deleteSubscription: (providerId) => throw UnimplementedError(),
      addConfigs: (blob) => throw UnimplementedError(),
    );
    addTearDown(flow.dispose);
    final targets = <({bool enabled, bool hasSelect})>[];

    await pumpScreen(
      tester,
      AddConfigStepperActions(
        flow: flow,
        onSubmit: () {},
        onDeleteUnfetched: () {},
        onClose: () {},
        focusTarget: ({
          required label,
          required onSelect,
          required enabled,
          required button,
          required autofocus,
        }) {
          targets.add((enabled: enabled, hasSelect: onSelect != null));
          return button;
        },
      ),
    );

    expect(targets, [(enabled: false, hasSelect: false)]);
  });
}
