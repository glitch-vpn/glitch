// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:glitch_vpn/features/home/application/qr_scanner.dart';

/// A scanner the test drives: each [start] answers the next of [starts] (the
/// last one again once they run out), and [scan] hands a text to the reader.
class FakeQrScanner implements QrScanner {
  FakeQrScanner(this.starts);

  final List<ScannerStart> starts;
  int startCount = 0;
  int stopCount = 0;
  int settingsOpened = 0;
  void Function(String text)? _onCode;

  @override
  Future<ScannerStart> start(void Function(String text) onCode) async {
    final answer =
        starts[startCount < starts.length ? startCount : starts.length - 1];
    startCount++;
    _onCode = onCode;
    return answer;
  }

  void scan(String text) => _onCode?.call(text);

  @override
  Widget get preview => const SizedBox.shrink();

  @override
  Future<void> stop() async {
    stopCount++;
  }

  @override
  Future<void> openSettings() async {
    settingsOpened++;
  }
}
