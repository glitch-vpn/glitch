// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/link_form.dart';
import '../../../data/net/device_link/link_direction.dart';
import '../../../data/net/device_link/link_invitation.dart';
import '../../../data/sources/incoming_link.dart';
import 'device_link_steps.dart';
import 'qr_camera.dart';
import 'qr_scanner.dart';

/// What a QR scan hands to the app that owns the destinations: the app shell
/// fills it in, since the destinations (Send to TV, Receive from TV, the
/// routing import) live in more than one feature.
class QrScanHost {
  /// Reads the text a code carried, as a link from outside is read.
  Future<IncomingLink> Function(String text)? read;

  /// Opens what a link carries, replacing the scanner; a device link's
  /// invitation goes to `connectNow` instead of waiting for Connect.
  Future<void> Function(
    IncomingLink link, {
    required Future<void> Function(LinkInvitation invitation) connectNow,
  })?
  open;

  /// A step that links to a TV for a code of [LinkDirection].
  DeviceLinkStep Function(LinkDirection direction)? newStep;

  /// The top bar's «Scan QR code» sheet while it is open, so that a link from
  /// outside can see a scan in progress there.
  QrScanFlow? topBarScan;

  /// Shows [step], whose link is open, in the container of its direction,
  /// replacing the scanner.
  Future<void> Function(DeviceLinkStep step)? handOver;
}

final qrScanHostProvider = Provider<QrScanHost>((ref) => QrScanHost());

/// Why a link opened from a scan did not stand: AM27 and AM28.
enum LinkScanFailure { expired, tvNotReached }

/// What the scanner's camera place shows.
sealed class QrScanPhase {
  const QrScanPhase();
}

/// The camera reads; [notGlitchCode] is the line under it (AM32).
final class ScanReading extends QrScanPhase {
  const ScanReading({this.notGlitchCode = false});

  final bool notGlitchCode;
}

/// A TV's code was read and its link is opening (AM33).
final class ScanConnecting extends QrScanPhase {
  const ScanConnecting(this.host);

  final String host;
}

/// The link did not open (AM27, AM28).
final class ScanFailed extends QrScanPhase {
  const ScanFailed(this.failure);

  final LinkScanFailure failure;
}

/// The «Scan QR code» sheet a step offers a step deeper than itself (AM34): the
/// owner opens it, ← leaves it, and a scanner that was left is kept until the
/// slot is disposed, since its view is on screen while the step fades out.
/// Without a [scanner] and a [host], as on the desktop, nothing is offered.
class ScannerSlot extends ChangeNotifier {
  ScannerSlot({this.scanner, this.host});

  final QrScanner? scanner;
  final QrScanHost? host;

  QrScanFlow? _scan;
  final List<QrScanFlow> _departed = [];

  QrScanFlow? get scan => _scan;

  bool get isOffered => scanner != null && host != null && _scan == null;

  void open() {
    final scanner = this.scanner;
    final host = this.host;
    if (scanner == null || host == null || !isOffered) return;
    _scan = QrScanFlow(scanner: scanner, host: host)
      ..addListener(notifyListeners);
    unawaited(_scan!.start());
    notifyListeners();
  }

  /// ← from the scanner.
  void leave() {
    if (_scan == null) return;
    close();
    notifyListeners();
  }

  /// Ends the scanner without telling listeners, for an owner that is itself
  /// changing.
  void close() {
    final scan = _scan;
    if (scan == null) return;
    _scan = null;
    scan
      ..removeListener(notifyListeners)
      ..cancel();
    _departed.add(scan);
  }

  @override
  void dispose() {
    close();
    for (final scan in _departed) {
      scan.dispose();
    }
    super.dispose();
  }
}

/// F20's «Scan QR code» sheet: the one camera. What it reads goes through the
/// reader of a link from outside; a TV's code connects here, in the camera's
/// place, and only a link that opened is handed on. The scanner stores and
/// sends nothing, and never fills a field.
class QrScanFlow extends ChangeNotifier {
  QrScanFlow({required QrScanner scanner, required QrScanHost host})
    : camera = QrCamera(scanner),
      _host = host {
    camera.addListener(notifyListeners);
  }

  final QrCamera camera;
  final QrScanHost _host;

  DeviceLinkStep? _step;
  String? _connectingHost;
  LinkScanFailure? _failure;
  bool _notGlitchCode = false;
  bool _reading = false;
  bool _disposed = false;
  bool _cancelled = false;

  /// What was read last. While the scanner stays open the same code is not
  /// acted on again: it is still before the lens once it is refused.
  String? _ignoredText;

  QrScanPhase get phase {
    if (_failure case final failure?) return ScanFailed(failure);
    if (_connectingHost case final host?) return ScanConnecting(host);
    return ScanReading(notGlitchCode: _notGlitchCode);
  }

  /// A TV's code was read and its link is opening. A scanner that was left no
  /// longer is, though its sheet still shows the phase while it animates out.
  bool get isConnecting => !_cancelled && phase is ScanConnecting;

  Future<void> start() => camera.start(_onScanned);

  /// «Scan again»: the camera returns and the failure goes. The press asks for
  /// the same code too, since a TV that was not reached may answer now.
  Future<void> scanAgain() {
    _ignoredText = null;
    return _resume();
  }

  Future<void> _resume() async {
    _failure = null;
    _dropStep();
    notifyListeners();
    await start();
  }

  Future<void> _onScanned(String text) async {
    if (_cancelled || _reading || _connectingHost != null || _failure != null) {
      return;
    }
    if (text == _ignoredText) return;
    _reading = true;
    try {
      final read = _host.read;
      final open = _host.open;
      if (read == null || open == null) return;
      final incoming = await read(text);
      if (_disposed || _cancelled || _connectingHost != null) return;

      _ignoredText = text;
      switch (incoming) {
        case IncomingRefused(encryptedFor: null, rejected: []):
          if (!_notGlitchCode) {
            _notGlitchCode = true;
            notifyListeners();
          }
        case IncomingRefused():
          // The same toast a link from outside shows; the camera reads on.
          _notGlitchCode = false;
          notifyListeners();
          await open(incoming, connectNow: _connect);
        case IncomingImport() ||
            IncomingConfigs() ||
            IncomingRoutingProfile() ||
            IncomingDeviceLink():
          _notGlitchCode = false;
          camera.close();
          notifyListeners();
          await open(incoming, connectNow: _connect);
          // A destination can be refused, leaving this scanner in place.
          if (!_cancelled && phase is ScanReading && camera.state == null) {
            await start();
          }
      }
    } finally {
      _reading = false;
    }
  }

  Future<void> _connect(LinkInvitation invitation) async {
    final newStep = _host.newStep;
    if (newStep == null || _disposed || _cancelled) return;
    camera.close();
    final step = newStep(invitation.direction);
    _step = step;
    _connectingHost = invitation.address.address;
    notifyListeners();
    step
      ..addListener(_onStepChanged)
      ..fillFromLink(invitation);
    // Receive from TV can wait for a document long after the handover was
    // refused. The step listener settles the scan as soon as the link opens.
    unawaited(step.connect());
  }

  Future<void> _onStepChanged() async {
    final step = _step;
    if (step == null || _disposed) return;
    if (step.isLinked) {
      final handOver = _host.handOver;
      if (handOver != null) {
        _step = null;
        step.removeListener(_onStepChanged);
        await handOver(step);
      }
      if (!_cancelled) await _resume();
      return;
    }
    // A code that came from a QR cannot be mistyped, so a wrong code is as
    // spent as an expired one; the fields of a typed code read it differently.
    final failure = switch (step.form.failure) {
      ExpiredCodeFailure() ||
      WrongCodeFailure() ||
      PayloadTooLargeFailure() ||
      UnreadablePayloadFailure() => LinkScanFailure.expired,
      TvNotReachedFailure() || LinkCutFailure() => LinkScanFailure.tvNotReached,
      null => null,
    };
    if (failure == null) return;
    _failure = failure;
    _dropStep();
    notifyListeners();
  }

  void _dropStep() {
    _connectingHost = null;
    _releaseStep();
  }

  void _releaseStep() {
    final step = _step;
    _step = null;
    if (step == null) return;
    step.removeListener(_onStepChanged);
    endUnshownStep(step);
  }

  /// The scanner is left: the camera closes and a TV link still opening ends,
  /// so it can neither hand itself over nor stay open with no screen. A step
  /// already handed over belongs to its container. What the sheet shows stays
  /// as it is while the sheet animates out; [dispose] follows.
  void cancel() {
    if (_cancelled) return;
    _cancelled = true;
    camera.close();
    _releaseStep();
  }

  @override
  void dispose() {
    _disposed = true;
    _cancelled = true;
    _releaseStep();
    camera
      ..removeListener(notifyListeners)
      ..dispose();
    super.dispose();
  }
}
