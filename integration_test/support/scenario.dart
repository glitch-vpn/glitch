// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:patrol/patrol.dart';

import 'device.dart';
import 'failure_picture.dart';
import 'glitch.dart';

export 'glitch.dart' show Glitch, site;

const _longest = Timeout(Duration(minutes: 3));

/// One thing a person does with the real app on the device this runs on:
/// [body] says what is done and what must hold. Patrol runs it on Android,
/// where it presses the system's own dialogs, and knows no Windows.
void scenario(String description, Future<void> Function(Glitch glitch) body) {
  Future<void> run(WidgetTester tester, Device device) async {
    final glitch = Glitch(tester, device);
    try {
      await body(glitch);
    } on Object {
      try {
        glitch.printRecords();
        await keepPicture(tester);
      } on Object catch (error) {
        debugPrintSynchronously('Not all of the failure was kept: $error');
      }
      rethrow;
    }
  }

  if (Platform.isAndroid) {
    patrolTest(
      description,
      timeout: _longest,
      (patrol) => run(patrol.tester, AndroidDevice(patrol.platform.android)),
    );
  } else {
    // The app draws by itself, not only when the test pumps.
    IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
        LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;
    testWidgets(
      description,
      timeout: _longest,
      (tester) => run(tester, WindowsDevice()),
    );
  }
}
