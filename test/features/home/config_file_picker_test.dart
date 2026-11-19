// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/utils/platform_channels.dart';
import 'package:glitch_vpn/features/home/application/config_file_picker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(documentsChannel, null);
  });

  test('Android answers from the channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    for (final answer in [true, false]) {
      messenger.setMockMethodCallHandler(documentsChannel, (call) async {
        expect(call.method, 'canOpenDocument');
        return answer;
      });
      expect(await const SystemConfigFilePicker().canPick(), answer);
    }
  });

  test('a failing channel reads as no picker', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(
      documentsChannel,
      (call) async => throw PlatformException(code: 'broken'),
    );
    expect(await const SystemConfigFilePicker().canPick(), isFalse);
  });

  test('another platform has a picker and never asks the channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    messenger.setMockMethodCallHandler(documentsChannel, (call) async {
      fail('asked ${call.method}');
    });
    expect(await const SystemConfigFilePicker().canPick(), isTrue);
  });
}
