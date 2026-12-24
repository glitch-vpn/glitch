// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Answered by PageReader.kt of android/app/src/androidTest, to this app alone.
const _androidReader = MethodChannel('scenarios/page_reader');

/// curl's codes for a page that does not open: no such name, no connection, no
/// answer in time, an empty answer, a connection cut.
const _closed = {6, 7, 28, 52, 56};

/// The page at [address] as another program on this device reads it, or null
/// when that program says it does not open. Throws when nobody could look.
Future<String?> openInAnotherProgram(Uri address) async {
  if (Platform.isAndroid) {
    return _androidReader
        .invokeMethod<String>('open', '$address')
        .timeout(const Duration(seconds: 20));
  }
  final arguments = ['-sSm5', '$address'];
  final read = await Process.run('curl.exe', arguments, stdoutEncoding: utf8);
  if (read.exitCode == 0) return '${read.stdout}';
  if (_closed.contains(read.exitCode)) return null;
  throw ProcessException('curl.exe', arguments, '${read.stderr}');
}
