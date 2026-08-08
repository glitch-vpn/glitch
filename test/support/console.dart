// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Takes the console for the group it is called in and hands back what was
/// written to it, for the tests that assert a key or a config link never got
/// that far. `debugPrint` is process-wide, so the previous callback is put back
/// after every test rather than at the end of the file.
List<String> silenceDebugPrint() {
  final printed = <String>[];
  late DebugPrintCallback restore;

  setUp(() {
    printed.clear();
    restore = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
  });

  tearDown(() => debugPrint = restore);

  return printed;
}
