// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, you can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:isolate';

import 'package:crypto/crypto.dart';

Future<String> hashDownloadedFile(String path) => Isolate.run(() async {
  final digest = await sha256.bind(File(path).openRead()).single;
  return digest.toString();
});

/// Keeps chunk boundaries from setting the rate of UI updates.
final class DownloadProgress {
  DownloadProgress(this._publish);

  static const _interval = Duration(milliseconds: 100);

  final void Function(int received) _publish;
  final _sinceLast = Stopwatch();
  int _lastReceived = 0;
  bool _intervalStarted = false;

  void report(int received) {
    if (!_sinceLast.isRunning || _sinceLast.elapsed >= _interval) {
      finish(received);
    }
  }

  void finish(int received) {
    // The opening zero is a report: it starts the interval, so the next chunk
    // does not publish again in the same moment.
    if (_intervalStarted && received == _lastReceived) return;
    _intervalStarted = true;
    _lastReceived = received;
    _sinceLast
      ..reset()
      ..start();
    _publish(received);
  }
}
