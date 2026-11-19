// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/keyboard_forcer.dart';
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

  test('Android shows the keyboard forced through the channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final asked = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      asked.add(call.method);
      return null;
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(keyboardForcerProvider)();

    expect(asked, ['showKeyboardForced']);
  });

  test('another platform leaves the keyboard as Flutter shows it', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    messenger.setMockMethodCallHandler(channel, (call) async {
      fail('asked ${call.method}');
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(keyboardForcerProvider)();
  });

  test('a keyboard the channel cannot force is not an error', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    messenger.setMockMethodCallHandler(
      channel,
      (call) async => throw PlatformException(code: 'broken'),
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(keyboardForcerProvider)();
  });

  test('the host telling the keyboard is hidden reaches the watcher until it '
      'stops', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    final asked = <String>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      asked.add(call.method);
      return null;
    });
    final container = ProviderContainer();
    addTearDown(container.dispose);
    var hidden = 0;

    final stop = container.read(keyboardWatcherProvider)(() => hidden++);
    expect(asked, ['watchKeyboard']);

    Future<void> hostSays(String method) => messenger.handlePlatformMessage(
      channel.name,
      channel.codec.encodeMethodCall(MethodCall(method)),
      (_) {},
    );
    await hostSays('keyboardHidden');
    expect(hidden, 1);

    stop();
    expect(asked, ['watchKeyboard', 'stopWatchingKeyboard']);
    await hostSays('keyboardHidden');
    expect(hidden, 1);
  });
}
