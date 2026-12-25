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
import 'qr_scan_flow.dart';

/// An open step that links to a TV: Send to TV or Receive from TV.
abstract interface class DeviceLinkStep implements Listenable {
  /// The direction of the TV's code this step reads.
  LinkDirection get direction;

  /// The step shows its scanner or empty fields, holds no link and has none
  /// opening: nothing of the person's is in it.
  bool get isUntouched;

  /// Closing the step would end a link or lose what is in it.
  bool get holdsInput;

  /// Writes [invitation] into the fields and closes the scanner. Nothing
  /// connects.
  void fillFromLink(LinkInvitation invitation);

  /// The address and code, and the failure that sits on either.
  LinkFormController<ClosableLink> get form;

  Future<void> connect();

  /// The link is open: the step has left its form for the choice or the wait.
  bool get isLinked;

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

/// What Send to TV and Receive from TV do alike. A link from outside puts its
/// invitation into the form as typing would, and the step takes no input until
/// it has settled. Where the phone has a camera, the form's «Scan QR code» link
/// opens the one scanner a step deeper than the fields (AM34), and ← returns to
/// them.
mixin DeviceLinkInput on ChangeNotifier implements DeviceLinkStep {
  @override
  LinkFormController<ClosableLink> get form;

  late final ExternalInputHold _inputHold = ExternalInputHold(notifyListeners);

  /// The scanner the form's link opens; the step builds it with the camera
  /// and host it was given, if any.
  ScannerSlot get scanSlot;

  @override
  bool get holdsInput => !isUntouched;

  bool get inputHeld => _inputHold.held;

  void endInputTransition() => _inputHold.transitionEnded();

  QrScanFlow? get scan => scanSlot.scan;

  /// The scanner has read a TV's code and is opening its link, which the step
  /// answers for until it settles.
  bool get scanConnecting => scan?.isConnecting ?? false;

  bool get offersScan => scanSlot.isOffered && !form.connecting;

  void openScanner() {
    if (offersScan) scanSlot.open();
  }

  /// ← from the scanner to the fields.
  void leaveScanner() => scanSlot.leave();

  void closeScanner() => scanSlot.close();

  @override
  void fillFromLink(LinkInvitation invitation) {
    closeScanner();
    form.fill(invitation);
    _inputHold.start();
  }

  @override
  void dispose() {
    scanSlot.dispose();
    _inputHold.dispose();
    super.dispose();
  }
}

/// Some step of the [open] ones is connecting, holds a link or has fields the
/// person typed: a link from outside leaves everything as it is.
bool holdsOffLinks(Iterable<DeviceLinkStep> open) =>
    open.any((step) => !step.isUntouched);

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
/// steps. An add stepper in use ([addStepperInUse]) counts as a touched step,
/// since a panel opened over it would close the container it is in. It is not a
/// [DeviceLinkStep] itself: its Send to TV step is.
DeviceLinkRoute routeDeviceLink(
  LinkDirection direction,
  Iterable<DeviceLinkStep> open, {
  required bool addStepperInUse,
}) {
  if (addStepperInUse || holdsOffLinks(open)) return const DeviceLinkIgnored();
  for (final step in open) {
    if (step.direction == direction) return DeviceLinkFillsStep(step);
  }
  return const DeviceLinkOpensStep();
}
