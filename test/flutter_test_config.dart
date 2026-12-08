// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hand_disconnect/hand_disconnect.dart';

/// Every test with a binding answers the hand-disconnect channel as Android's
/// plugin does in a fresh process: nothing written yet. Unanswered, each read
/// would wait out its host wait on a timer a test's fake clock never reaches.
/// A test of a host that does not answer clears this handler itself.
///
/// A binding is never created here: the widgets test binding answers every
/// HTTP request with 400, which a test with a real local server must not get.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  setUp(() {
    final TestDefaultBinaryMessengerBinding binding;
    try {
      binding = TestDefaultBinaryMessengerBinding.instance;
    } on Object {
      return;
    }
    binding.defaultBinaryMessenger.setMockMethodCallHandler(
      handDisconnectChannel,
      (call) async => call.method == 'read' ? false : null,
    );
  });
  await testMain();
}
