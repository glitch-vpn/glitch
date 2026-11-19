// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/television.dart';
import 'package:glitch_vpn/core/utils/platform_channels.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = televisionChannel;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('Android answers from the channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(channel, (call) async => true);
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(await container.read(isTelevisionProvider.future), isTrue);
  });

  test('a failing channel reads as not a television', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => throw PlatformException(code: 'broken'),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(await container.read(isTelevisionProvider.future), isFalse);
  });

  test('another platform never asks the channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    messenger.setMockMethodCallHandler(channel, (call) async {
      fail('asked ${call.method}');
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(await container.read(isTelevisionProvider.future), isFalse);
  });
}
