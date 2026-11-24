// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';

import '../../../core/ui/link_form.dart';
import '../../../data/net/device_link/link_client.dart';
import '../../../data/net/device_link/link_direction.dart';
import '../../../data/net/device_link/link_invitation.dart';
import 'qr_camera.dart';
import 'qr_scanner.dart';

/// Why a link opened from a scan did not stand: AM27 and AM28.
enum LinkScanFailure { expired, tvNotReached }

/// What the step's body draws: the camera with the way to the fields, the
/// failure after the camera, or the fields themselves.
sealed class LinkScanView {
  const LinkScanView();
}

final class ScanShowsCamera extends LinkScanView {
  const ScanShowsCamera();
}

final class ScanShowsFailure extends LinkScanView {
  const ScanShowsFailure(this.failure);

  final LinkScanFailure failure;
}

final class ScanShowsFields extends LinkScanView {
  const ScanShowsFields();
}

/// K38's camera in front of the address and code, for Send to TV and Receive
/// from TV on the phone. A TV's QR is read by [readLinkInvitation] and fills
/// the same [form] that typing fills, then [onConnect] runs as Connect does.
/// A failure of a link that came from a scan stands in the camera's place;
/// one that came from typing stays on its field.
class LinkScanFlow extends ChangeNotifier {
  LinkScanFlow({
    required QrScanner scanner,
    required this.expected,
    required this.form,
    required this.onConnect,
  }) : camera = QrCamera(scanner) {
    form.addListener(_onFormChanged);
    camera.addListener(notifyListeners);
  }

  /// The flow of a step that has a camera; null where there is none, the
  /// desktop.
  static LinkScanFlow? ifCamera({
    required QrScanner? scanner,
    required LinkDirection expected,
    required LinkFormController<ClosableLink> form,
    required VoidCallback onConnect,
  }) =>
      scanner == null
          ? null
          : LinkScanFlow(
            scanner: scanner,
            expected: expected,
            form: form,
            onConnect: onConnect,
          );

  /// F20's camera; closed while the fields are shown.
  final QrCamera camera;

  /// The direction of the code this step reads: the other one is refused.
  final LinkDirection expected;
  final LinkFormController<ClosableLink> form;
  final VoidCallback onConnect;

  LinkScanFailure? _failure;

  /// What the last scan wrote into the fields; null once either was edited, so
  /// that a failure of what was typed stays on its field.
  ({String address, String code})? _scanned;
  bool _wrongDirection = false;

  bool get wrongDirection => _wrongDirection;

  LinkScanView get view => switch (_failure) {
    final failure? => ScanShowsFailure(failure),
    null when camera.state != null => const ScanShowsCamera(),
    null => const ScanShowsFields(),
  };

  /// Opens the camera, and clears what the last scan left.
  Future<void> start() {
    _scanned = null;
    _wrongDirection = false;
    return camera.start(_onScanned);
  }

  /// Closes the camera, and the fields stand empty. «Enter address and code»
  /// does this, and so does leaving the step.
  void close() {
    _wrongDirection = false;
    camera.close();
  }

  /// «Scan again»: the failure and the values it left go, and the camera
  /// returns.
  Future<void> scanAgain() async {
    _failure = null;
    // The failure of the link that was scanned stays on the form until its
    // field is cleared: it is not a failure of the next one.
    _scanned = null;
    form.address.clear();
    form.code.clear();
    await start();
  }

  void _onScanned(String text) {
    final invitation = readLinkInvitation(text);
    if (invitation == null) return;
    if (invitation.direction != expected) {
      if (!_wrongDirection) {
        _wrongDirection = true;
        notifyListeners();
      }
      return;
    }
    close();
    final address = writeLinkEndpoint((
      address: invitation.address,
      port: invitation.port,
    ));
    form.address.text = address;
    form.code.text = invitation.code;
    _scanned = (address: address, code: form.code.text);
    onConnect();
  }

  void _onFormChanged() {
    final scanned = _scanned;
    if (scanned == null || _failure != null) return;
    if (form.address.text != scanned.address ||
        form.code.text != scanned.code) {
      _scanned = null;
      return;
    }
    final reason = switch (form.failure) {
      ExpiredCodeFailure() => LinkScanFailure.expired,
      TvNotReachedFailure() => LinkScanFailure.tvNotReached,
      WrongCodeFailure() ||
      PayloadTooLargeFailure() ||
      UnreadablePayloadFailure() ||
      LinkCutFailure() ||
      null => null,
    };
    if (reason == null) return;
    _failure = reason;
    notifyListeners();
  }

  @override
  void dispose() {
    form.removeListener(_onFormChanged);
    camera
      ..removeListener(notifyListeners)
      ..dispose();
    super.dispose();
  }
}
