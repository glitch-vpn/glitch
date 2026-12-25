// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Answered by DeviceShell.kt of android/app/src/androidTest, to this app alone.
const _androidShell = MethodChannel('scenarios/shell');

/// The first line of what OpenPage.java prints.
const _opened = 'opened\n', _notOpened = 'closed\n';

/// curl's codes for a page that does not open: no such name, no connection, no
/// answer in time, an empty answer, a connection cut.
const _closed = {6, 7, 28, 52, 56};

/// What [script] prints when Android's shell user runs it.
Future<String> runInAndroid(String script) async =>
    (await _androidShell.invokeMethod<String>('run', script))!;

/// The page at [address] as another program on this device reads it, on Android
/// through [proxy] if given, or null when that program says it does not open.
Future<String?> openInAnotherProgram(Uri address, {String proxy = ''}) async {
  if (Platform.isAndroid) {
    // The shell user: the app's own traffic never enters its VPN.
    final said = await runInAndroid(
      'CLASSPATH=\$TEST_APK app_process / '
      "io.github.glitchvpn.glitch.OpenPage '$address' $proxy",
    ).timeout(const Duration(seconds: 20));
    if (said.startsWith(_opened)) return said.substring(_opened.length);
    if (said.startsWith(_notOpened)) return null;
    throw StateError('OpenPage did not read $address: «$said»');
  }
  final arguments = ['-sSm5', '$address'];
  final read = await Process.run('curl.exe', arguments, stdoutEncoding: utf8);
  if (read.exitCode == 0) return '${read.stdout}';
  if (_closed.contains(read.exitCode)) return null;
  throw ProcessException('curl.exe', arguments, '${read.stderr}');
}
