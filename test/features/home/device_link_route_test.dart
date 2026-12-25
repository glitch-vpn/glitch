// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/link_form.dart';
import 'package:glitch/data/net/device_link/link_client.dart';
import 'package:glitch/data/net/device_link/link_direction.dart';
import 'package:glitch/data/net/device_link/link_invitation.dart';
import 'package:glitch/features/home/application/device_link_steps.dart';

class _Step extends ChangeNotifier implements DeviceLinkStep {
  _Step(this.direction, {required this.isUntouched});

  @override
  final LinkDirection direction;

  @override
  final bool isUntouched;

  @override
  bool get holdsInput => !isUntouched;

  @override
  LinkFormController<ClosableLink> get form => throw UnimplementedError();

  @override
  bool get isLinked => false;

  @override
  void fillFromLink(LinkInvitation invitation) {}

  @override
  Future<void> connect() async {}

  @override
  Future<void> leave() async {}
}

void main() {
  test(
    'an add stepper in use counts as a touched step, so the link is ignored',
    () {
      final route = routeDeviceLink(
        LinkDirection.fromListener,
        const [],
        addStepperInUse: true,
      );

      expect(route, isA<DeviceLinkIgnored>());
    },
  );

  test('an idle add stepper leaves the link to the steps', () {
    final untouched = _Step(LinkDirection.fromListener, isUntouched: true);

    expect(
      routeDeviceLink(
        LinkDirection.fromListener,
        const [],
        addStepperInUse: false,
      ),
      isA<DeviceLinkOpensStep>(),
    );
    expect(
      routeDeviceLink(LinkDirection.fromListener, [
        untouched,
      ], addStepperInUse: false),
      isA<DeviceLinkFillsStep>(),
    );
  });
}
