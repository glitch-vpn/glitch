// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';

import '../../../core/ui/link_form.dart';
import '../../../data/net/device_link/link_client.dart';
import '../../../data/net/device_link/link_direction.dart';
import '../../../data/net/device_link/link_invitation.dart';
import 'qr_scanner.dart';

/// What F20's camera shows while a link is being entered.
enum LinkScanCamera { starting, reading, denied, unavailable }

/// Why a link opened from a scan did not stand: AM27 and AM28.
enum LinkScanFailure { expired, unreached }

/// What the step's body draws: the camera with the way to the fields, the
/// failure after the camera, or the fields themselves.
enum LinkScanView { camera, failure, fields }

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
  }) : _scanner = scanner {
    form.addListener(_onFormChanged);
  }

  final QrScanner _scanner;

  /// The direction of the code this step reads: the other one is refused.
  final LinkDirection expected;
  final LinkFormController<ClosableLink> form;
  final VoidCallback onConnect;

  LinkScanCamera? _camera;
  LinkScanFailure? _failure;

  /// What the last scan wrote into the fields; null once either was edited, so
  /// that a failure of what was typed stays on its field.
  ({String address, String code})? _scanned;
  bool _wrongDirection = false;
  bool _canAskAgain = true;
  bool _disposed = false;

  /// Null while the fields are shown instead of the camera.
  LinkScanCamera? get camera => _camera;
  LinkScanFailure? get failure => _failure;

  /// The last code read was the other direction's.
  bool get wrongDirection => _wrongDirection;

  CameraController? get cameraController => _scanner.cameraController;

  LinkScanView get view =>
      _failure != null
          ? LinkScanView.failure
          : _camera != null
          ? LinkScanView.camera
          : LinkScanView.fields;

  /// Opens the camera; a denied one keeps its state while access is asked
  /// again.
  Future<void> start() async {
    if (_disposed) return;
    _scanned = null;
    _wrongDirection = false;
    if (_camera != LinkScanCamera.denied) {
      _camera = LinkScanCamera.starting;
      notifyListeners();
    }

    final started = await _scanner.start(_onScanned);
    if (_disposed || _camera == null) {
      await _scanner.stop();
      return;
    }
    switch (started) {
      case ScannerReady():
        _camera = LinkScanCamera.reading;
      case ScannerDenied(:final canAskAgain):
        _canAskAgain = canAskAgain;
        _camera = LinkScanCamera.denied;
      case ScannerUnavailable():
        _camera = LinkScanCamera.unavailable;
    }
    notifyListeners();
  }

  /// «Allow access»: asks again, or opens the system's settings once the
  /// system has stopped asking.
  Future<void> allow() async {
    if (_camera != LinkScanCamera.denied) return;
    if (_canAskAgain) return start();
    await _scanner.openSettings();
  }

  /// «Enter address and code»: the camera goes and the fields stand empty.
  void enterAddressAndCode() {
    if (_camera == null) return;
    _camera = null;
    _wrongDirection = false;
    unawaited(_scanner.stop());
    notifyListeners();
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

  Future<void> stop() async {
    _camera = null;
    await _scanner.stop();
  }

  void _onScanned(String text) {
    if (_disposed || _camera != LinkScanCamera.reading) return;
    final invitation = readLinkInvitation(text);
    if (invitation == null) return;
    if (invitation.direction != expected) {
      if (!_wrongDirection) {
        _wrongDirection = true;
        notifyListeners();
      }
      return;
    }
    _camera = null;
    _wrongDirection = false;
    unawaited(_scanner.stop());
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
      TvNotReachedFailure() => LinkScanFailure.unreached,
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
    _disposed = true;
    form.removeListener(_onFormChanged);
    unawaited(_scanner.stop());
    super.dispose();
  }
}
