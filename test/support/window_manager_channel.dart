// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Answers the desktop window plugin's calls with [handler] until the test ends.
void mockWindowManager(Future<Object?> Function(MethodCall call) handler) {
  const channel = MethodChannel('window_manager');
  final messenger =
      TestWidgetsFlutterBinding.instance.defaultBinaryMessenger
        ..setMockMethodCallHandler(channel, handler);
  addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
}
