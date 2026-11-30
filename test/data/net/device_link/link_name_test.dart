// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/utils/platform_channels.dart';
import 'package:glitch_vpn/data/net/device_link/link_name.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = deviceChannel;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  group('a device name', () {
    test('is cleaned of controls, bidi marks and runs of space', () {
      final override = String.fromCharCode(0x202E);
      expect(
        cleanLinkName('  Test\u0000  \n handset$override '),
        'Test handset',
      );
    });

    test('keeps at most two combining marks after each character', () {
      final stacked = 'Mi TV${'\u0333' * 21}${'\u030D' * 22}';
      expect(cleanLinkName(stacked), 'Mi TV\u0333\u0333');
      expect(
        cleanLinkName('e\u0301\u0302\u0303 e\u0301'),
        'e\u0301\u0302 e\u0301',
      );
    });

    test('is cut to its characters, whole', () {
      final cleaned = cleanLinkName('é' * 100);
      expect(cleaned.runes, hasLength(maximumNameCharacters));
      expect(utf8.encode(cleaned).length, lessThanOrEqualTo(maximumNameBytes));
    });
  });

  group('this device\'s name', () {
    test('Android answers from the channel, cleaned', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => call.method == 'deviceName' ? ' Test  handset ' : null,
      );
      expect(await platformDeviceName(), 'Test handset');
    });

    test('a failing channel reads as no name', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => throw PlatformException(code: 'broken'),
      );
      expect(await platformDeviceName(), isEmpty);
    });

    test('another platform answers with the computer name', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      messenger.setMockMethodCallHandler(channel, (call) async {
        fail('asked ${call.method}');
      });
      expect(
        await platformDeviceName(computerName: () => 'TEST-PC'),
        'TEST-PC',
      );
    });
  });
}
