// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/net/device_link/link_direction.dart';
import 'config_sender.dart';
import 'device_link_steps.dart';
import 'qr_scan_flow.dart';
import 'qr_scanner.dart';
import 'send_to_tv_flow.dart';

/// Send to TV opened from one config's own options: a step whose
/// config is [choice] from the start. A TV's code the step's scanner reads
/// leads to the same step in the same container, with the same config, so this
/// holds the step that is current and swaps it when the scanner hands one over.
class SendToTvFromOptions extends ChangeNotifier {
  SendToTvFromOptions({
    required this.choice,
    required ConfigSenderOpener open,
    QrScanner? scanner,
    QrScanHost? scanHost,
  }) : _open = open,
       _scanner = scanner {
    _scanHost = scanHost == null ? null : _hostOver(scanHost);
    _flow = _newStep();
  }

  final SendChoice choice;
  final ConfigSenderOpener _open;
  final QrScanner? _scanner;
  late final QrScanHost? _scanHost;
  late SendToTvFlow _flow;

  /// Steps the scanner replaced or ← left: their fields stay until [dispose],
  /// since the body that holds them is still on screen while it fades out.
  final List<SendToTvFlow> _departed = [];
  bool _left = false;

  SendToTvFlow get flow => _flow;

  SendToTvFlow _newStep() => SendToTvFlow(
    open: _open,
    presetChoice: choice,
    scanner: _scanner,
    scanHost: _scanHost,
  )..addListener(notifyListeners);

  /// The app's host, but a Send to TV code opens another step here instead of
  /// in a container of its own. Anything else the scanner reads goes where the
  /// app sends it.
  QrScanHost _hostOver(QrScanHost app) {
    final appNewStep = app.newStep;
    final appHandOver = app.handOver;
    return QrScanHost()
      ..read = app.read
      ..open = app.open
      ..newStep = (direction) {
        if (direction == LinkDirection.toListener || appNewStep == null) {
          return _newStep();
        }
        return appNewStep(direction);
      }
      ..handOver = (step) async {
        if (step is SendToTvFlow && !_left) {
          _adopt(step);
        } else if (appHandOver != null) {
          await appHandOver(step);
        } else {
          endUnshownStep(step);
        }
      };
  }

  void _adopt(SendToTvFlow step) {
    final previous = _flow;
    previous.removeListener(notifyListeners);
    unawaited(previous.leave());
    _departed.add(previous);
    _flow = step;
    notifyListeners();
  }

  /// Closes the link now; [dispose] frees the fields later.
  Future<void> leave() {
    _left = true;
    return _flow.leave();
  }

  @override
  void dispose() {
    unawaited(leave());
    _flow
      ..removeListener(notifyListeners)
      ..dispose();
    for (final departed in _departed) {
      departed.dispose();
    }
    super.dispose();
  }
}
