// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';

/// Publishes the log lines and routes a test has just emitted. They are
/// applied at the start of the next frame, which a plain test does not draw.
Future<void> settleRecordedFrame() async {
  await Future<void>.delayed(Duration.zero);
  final binding = TestWidgetsFlutterBinding.instance;
  if (binding.inTest) {
    await binding.pump();
    return;
  }
  final stamp =
      binding.currentSystemFrameTimeStamp + const Duration(milliseconds: 16);
  binding.handleBeginFrame(stamp);
  binding.handleDrawFrame();
}
