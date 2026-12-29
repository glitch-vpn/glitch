// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/utils/platform_channels.dart';

void answerLauncherIdentity({required bool disguised}) {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(launcherChannel, (call) async {
    expect(call.method, 'isDisguised');
    return disguised;
  });
  addTearDown(() => messenger.setMockMethodCallHandler(launcherChannel, null));
}
