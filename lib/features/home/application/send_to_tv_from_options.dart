// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'config_sender.dart';
import 'qr_scan_flow.dart';
import 'qr_scanner.dart';
import 'send_to_tv_flow.dart';

/// Send to TV opened from one config's own options: a step whose config is
/// [choice] from the start. A TV's code the step's scanner reads leads to a new
/// step for the same config in the same container, so this holds the step that
/// is current and swaps it when the app hands one over ([adopt]).
class SendToTvFromOptions extends ChangeNotifier {
  SendToTvFromOptions({
    required this.choice,
    required ConfigSenderOpener open,
    QrScanner? scanner,
    QrScanHost? scanHost,
    this.onLeft,
  }) : _open = open,
       _scanner = scanner,
       _scanHost = scanHost {
    _flow = newStep()..addListener(notifyListeners);
  }

  final SendChoice choice;

  /// Called once, when [leave] ends the link.
  final VoidCallback? onLeft;

  final ConfigSenderOpener _open;
  final QrScanner? _scanner;
  final QrScanHost? _scanHost;
  late SendToTvFlow _flow;

  /// Steps the scanner replaced: their fields stay until [dispose], since the
  /// body that holds them is still on screen while it fades out.
  final List<SendToTvFlow> _replaced = [];
  bool _left = false;

  SendToTvFlow get flow => _flow;

  /// A step for [choice], wired as this one is.
  SendToTvFlow newStep() => SendToTvFlow(
    open: _open,
    presetChoice: choice,
    scanner: _scanner,
    scanHost: _scanHost,
  );

  /// Shows [step], whose link the scanner opened, in place of the current one.
  void adopt(SendToTvFlow step) {
    final previous = _flow;
    previous.removeListener(notifyListeners);
    unawaited(previous.leave());
    _replaced.add(previous);
    _flow = step..addListener(notifyListeners);
    notifyListeners();
  }

  /// Closes the link now, without telling listeners: what is on screen stays
  /// as it is. [dispose] frees the fields later.
  Future<void> leave() {
    if (!_left) {
      _left = true;
      onLeft?.call();
    }
    return _flow.leave();
  }

  @override
  void dispose() {
    unawaited(leave());
    _flow
      ..removeListener(notifyListeners)
      ..dispose();
    for (final replaced in _replaced) {
      replaced.dispose();
    }
    super.dispose();
  }
}
