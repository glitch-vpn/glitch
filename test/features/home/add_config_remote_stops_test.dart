// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/features/home/application/add_config_flow.dart';
import 'package:glitch/features/home/presentation/add_config_stepper.dart';

import '../../support/fake_remote_controls.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('Add is a disabled stop while the field is empty', (
    tester,
  ) async {
    final flow = AddConfigFlow(
      replaceSubscriptionLink:
          (_, _, {onCreated, cancelled, letThrough}) =>
              fail('no link is replaced'),
      addSubscription:
          (url, {onCreated, cancelled, letThrough}) =>
              throw UnimplementedError(),
      deleteSubscription: (providerId) => throw UnimplementedError(),
      addConfigs: (blob, {wireguardConfigName}) => throw UnimplementedError(),
    );
    addTearDown(flow.dispose);
    final remote = FakeRemoteControls();

    await pumpScreen(
      tester,
      AddConfigStepperActions(
        flow: flow,
        onSubmit: () {},
        onTryAgain: () {},
        onPasteLink: () {},
        onClose: () {},
        remote: remote,
      ),
    );

    expect(remote.stops.map((stop) => (stop.enabled, stop.hasSelect)), [
      (false, false),
    ]);
  });
}
