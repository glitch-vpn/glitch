// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/utils/platform_channels.dart';
import 'package:glitch/core/utils/secret_clipboard.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late List<MethodCall> marked;
  late List<MethodCall> plain;

  setUp(() {
    marked = [];
    plain = [];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(secretClipboardChannel, (call) async {
      marked.add(call);
      return null;
    });
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      plain.add(call);
      return null;
    });
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(secretClipboardChannel, null);
      messenger.setMockMethodCallHandler(SystemChannels.platform, null);
    });
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.windows]) {
    test('${platform.name} is told that the copied text is a secret', () async {
      debugDefaultTargetPlatformOverride = platform;
      await copySecret('vless://made-up');
      expect(marked.single.method, 'copy');
      expect(marked.single.arguments, 'vless://made-up');
      expect(plain, isEmpty);
    });
  }

  // The marks are the system's own names, set in native code no test here runs.
  for (final (source, mark) in [
    (
      'android/app/src/main/kotlin/io/github/glitchvpn/glitch/SecretClipboard.kt',
      'putBoolean(ClipDescription.EXTRA_IS_SENSITIVE, true)',
    ),
    (
      'windows/runner/secret_clipboard.cpp',
      'L"ExcludeClipboardContentFromMonitorProcessing"',
    ),
  ]) {
    test('$source sets its mark', () {
      expect(File(source).readAsStringSync(), contains(mark));
    });
  }

  test('a platform with no such mark copies the text as it is', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.linux;
    await copySecret('vless://made-up');
    expect(plain.single.method, 'Clipboard.setData');
    expect((plain.single.arguments as Map)['text'], 'vless://made-up');
    expect(marked, isEmpty);
  });
}
