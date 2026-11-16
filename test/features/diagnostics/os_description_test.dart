// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/diagnostics/application/os_description.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('io.github.glitchvpn/system_settings');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  void answer(Future<Object?> Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, handler);
  }

  test('Android names the release the channel reports', () async {
    String? asked;
    answer((call) async {
      asked = call.method;
      return '14';
    });

    expect(await describeOperatingSystem(isAndroid: true), 'Android 14');
    expect(asked, 'osRelease');
  });

  test('Android without an answer says only the platform', () async {
    answer((call) async => throw PlatformException(code: 'X'));
    expect(await describeOperatingSystem(isAndroid: true), 'Android');

    answer((call) async => '');
    expect(await describeOperatingSystem(isAndroid: true), 'Android');
  });

  test('Windows is named by its version and build number', () async {
    expect(
      await describeOperatingSystem(
        isAndroid: false,
        isWindows: true,
        operatingSystemVersion: '"Windows 10 Pro" 10.0 (Build 22631)',
      ),
      'Windows 10.0.22631',
    );
  });

  test('Windows is named alone when its version does not parse', () async {
    expect(
      await describeOperatingSystem(
        isAndroid: false,
        isWindows: true,
        operatingSystemVersion: 'something else',
      ),
      'Windows',
    );
  });

  test('any other platform keeps its own name and version', () async {
    expect(
      await describeOperatingSystem(isAndroid: false, isWindows: false),
      '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
    );
  });
}
