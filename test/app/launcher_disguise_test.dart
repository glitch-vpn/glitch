// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/launcher_disguise.dart';
import 'package:glitch/core/launcher_identity.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('io.github.glitchvpn/launcher');
  const disguise = LauncherDisguise();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    messenger.setMockMethodCallHandler(channel, null);
  });

  test('every launch on Android 13 and later opts out of Recents snapshots', () {
    final activity =
        File(
          'android/app/src/main/kotlin/io/github/glitchvpn/glitch/MainActivity.kt',
        ).readAsStringSync();
    final creation =
        activity.split('override fun onCreate(').last.split('\n    }').first;
    expect(
      creation,
      matches(
        RegExp(
          r'super\.onCreate\(savedInstanceState\)\s+'
          r'if \(Build\.VERSION\.SDK_INT >= Build\.VERSION_CODES\.TIRAMISU\) \{\s+'
          r'setRecentsScreenshotEnabled\(false\)',
        ),
      ),
    );
    expect(activity, isNot(contains('FLAG_SECURE')));
  });

  test('read asks Android for the persisted identity', () async {
    messenger.setMockMethodCallHandler(channel, (call) async {
      expect(call.method, 'getIdentity');
      expect(call.arguments, isNull);
      return 'weather';
    });
    expect(await disguise.read(), LauncherIdentity.weather);
  });

  test(
    'every selection passes its identity and uses the native reply',
    () async {
      for (final identity in LauncherIdentity.values) {
        messenger.setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'setIdentity');
          expect(call.arguments, identity.name);
          return identity.name;
        });
        expect(await disguise.select(identity), identity);
      }
    },
  );

  test('unsupported platforms do not invoke the Android channel', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    var calls = 0;
    messenger.setMockMethodCallHandler(channel, (_) async {
      calls++;
      return 'camera';
    });
    expect(disguise.supported, isFalse);
    expect(await disguise.read(), LauncherIdentity.glitch);
    expect(
      await disguise.select(LauncherIdentity.camera),
      LauncherIdentity.glitch,
    );
    expect(calls, 0);
  });

  test(
    'invalid and absent native replies fail instead of selecting a default',
    () async {
      for (final reply in <String?>['unrecognized', null]) {
        messenger.setMockMethodCallHandler(channel, (_) async => reply);
        await expectLater(
          disguise.read(),
          throwsA(
            isA<PlatformException>().having(
              (error) => error.code,
              'code',
              'invalid_identity',
            ),
          ),
        );
      }
    },
  );

  test(
    'channel failure reaches the caller for localized presentation',
    () async {
      messenger.setMockMethodCallHandler(
        channel,
        (_) async => throw PlatformException(code: 'launcher_unavailable'),
      );
      await expectLater(
        disguise.select(LauncherIdentity.camera),
        throwsA(
          isA<PlatformException>().having(
            (error) => error.code,
            'code',
            'launcher_unavailable',
          ),
        ),
      );
    },
  );
}
