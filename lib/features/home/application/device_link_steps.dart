// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/ui/external_input_hold.dart';
import '../../../core/ui/link_form.dart';
import '../../../data/net/device_link/link_client.dart';
import '../../../data/net/device_link/link_direction.dart';
import '../../../data/net/device_link/link_invitation.dart';
import 'link_scan_flow.dart';

/// An open step that links to a TV: Send to TV or Receive from TV.
abstract interface class DeviceLinkStep implements Listenable {
  /// The direction of the TV's code this step reads.
  LinkDirection get direction;

  /// The step shows its camera or empty fields and holds no link: nothing of
  /// the person's is in it.
  bool get isUntouched;

  /// Writes [invitation] into the fields and closes the camera. Nothing
  /// connects.
  void fillFromLink(LinkInvitation invitation);

  /// The address and code, and the failure that sits on either.
  LinkFormController<ClosableLink> get form;

  /// Opens the link from the fields.
  Future<void> connect();

  /// The link is open: the step has left its form for the choice or the wait.
  bool get isLinked;

  /// Ends the link at once.
  Future<void> leave();

  void dispose();
}

/// Ends a step no screen shows: its link closes, and it is disposed once the
/// notification it may be inside of has returned, since a notifier is not
/// disposed under its own call.
void endUnshownStep(DeviceLinkStep step) {
  unawaited(step.leave());
  scheduleMicrotask(step.dispose);
}

/// What Send to TV and Receive from TV do alike with a link from outside: its
/// invitation goes into the form as typing would put it, the camera closes, and
/// the step takes no input until it has settled.
mixin DeviceLinkFill on ChangeNotifier implements DeviceLinkStep {
  @override
  LinkFormController<ClosableLink> get form;
  LinkScanFlow? get scan;

  late final ExternalInputHold _inputHold = ExternalInputHold(notifyListeners);

  bool get inputHeld => _inputHold.held;

  @override
  void fillFromLink(LinkInvitation invitation) {
    scan?.close();
    form.fill(invitation);
    _inputHold.start();
  }

  @override
  void dispose() {
    _inputHold.dispose();
    super.dispose();
  }
}

/// What a device link from outside does with the steps open when it arrives.
sealed class DeviceLinkRoute {
  const DeviceLinkRoute();
}

/// Some step holds a link or is being worked on: nothing on screen changes.
final class DeviceLinkIgnored extends DeviceLinkRoute {
  const DeviceLinkIgnored();
}

/// An untouched step of the link's own direction takes it.
final class DeviceLinkFillsStep extends DeviceLinkRoute {
  const DeviceLinkFillsStep(this.step);

  final DeviceLinkStep step;
}

/// No step of its direction is open, and none is in use: the link opens its
/// own, which may replace an untouched step of the other direction.
final class DeviceLinkOpensStep extends DeviceLinkRoute {
  const DeviceLinkOpensStep();
}

/// What a device link of [direction] does when it arrives over the [open]
/// steps. An add stepper that is not idle takes no Send to TV step of its own,
/// and says so itself.
DeviceLinkRoute routeDeviceLink(
  LinkDirection direction,
  Iterable<DeviceLinkStep> open,
) {
  if (open.any((step) => !step.isUntouched)) return const DeviceLinkIgnored();
  for (final step in open) {
    if (step.direction == direction) return DeviceLinkFillsStep(step);
  }
  return const DeviceLinkOpensStep();
}
