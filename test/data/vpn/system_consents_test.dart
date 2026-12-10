// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/system_consents.dart';
import 'package:glitch/data/vpn/system_kill_switch.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const consents = MethodChannel('io.github.glitchvpn/notifications');
  const notices = MethodChannel('io.github.glitchvpn/notices');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  late List<String> calls;

  /// Answers the two channels as Android would: [allowed] is the app-wide
  /// switch and [channels] the channels the system holds, by id.
  void android({bool allowed = true, Map<String, String> channels = const {}}) {
    calls = [];
    messenger.setMockMethodCallHandler(consents, (call) async {
      calls.add('notifications.${call.method}');
      return switch (call.method) {
        'areAllowed' => allowed,
        _ => null,
      };
    });
    messenger.setMockMethodCallHandler(notices, (call) async {
      calls.add('notices.${call.method}:${call.arguments ?? ''}');
      return switch (call.method) {
        'channelStates' => channels,
        _ => null,
      };
    });
  }

  tearDown(() {
    messenger.setMockMethodCallHandler(consents, null);
    messenger.setMockMethodCallHandler(notices, null);
  });

  final consentsOnAndroid = PlatformSystemConsents(isAndroid: true);

  group('the channels as the system holds them', () {
    test('read each one that exists', () async {
      android(
        channels: {
          'glitch_vpn_core': 'silent',
          'announcements': 'off',
          'app_updates': 'sound',
        },
      );

      expect(await consentsOnAndroid.channelSounds(), {
        NoticeChannel.vpnStatus: ChannelSound.silent,
        NoticeChannel.announcements: ChannelSound.off,
        NoticeChannel.appUpdates: ChannelSound.sound,
      });
    });

    test('leave out a channel not made yet', () async {
      android(channels: {'announcements': 'silent'});

      final sounds = await consentsOnAndroid.channelSounds();

      expect(sounds.keys, [NoticeChannel.announcements]);
    });

    test(
      'are all off while the notifications are blocked as a whole',
      () async {
        android(allowed: false, channels: {'announcements': 'sound'});

        final sounds = await consentsOnAndroid.channelSounds();

        expect(sounds.keys, NoticeChannel.values);
        expect(sounds.values.toSet(), {ChannelSound.off});
      },
    );

    test('are none below Android 8, which has no channels', () async {
      android();

      expect(await consentsOnAndroid.channelSounds(), isEmpty);
    });

    test('are none off Android', () async {
      android(channels: {'announcements': 'silent'});

      expect(
        await PlatformSystemConsents(isAndroid: false).channelSounds(),
        {},
      );
      expect(calls, isEmpty);
    });
  });

  group('a tap on a channel', () {
    test('opens that channel\'s page', () async {
      android(channels: {'announcements': 'silent'});

      await consentsOnAndroid.openChannelSettings(NoticeChannel.announcements);

      expect(calls.last, 'notices.openChannel:{id: announcements}');
    });

    test(
      'opens the app\'s settings while the notifications are blocked',
      () async {
        android(allowed: false, channels: {'announcements': 'silent'});

        await consentsOnAndroid.openChannelSettings(
          NoticeChannel.announcements,
        );

        expect(calls.last, 'notifications.openSettings');
        expect(
          calls.any((call) => call.startsWith('notices.openChannel')),
          isFalse,
        );
      },
    );

    test('opens the app\'s settings for a channel not made yet', () async {
      android(channels: {'announcements': 'silent'});

      await consentsOnAndroid.openChannelSettings(NoticeChannel.vpnStatus);

      expect(calls.last, 'notifications.openSettings');
    });

    test('opens the app\'s settings below Android 8', () async {
      android();

      await consentsOnAndroid.openChannelSettings(NoticeChannel.appUpdates);

      expect(calls.last, 'notifications.openSettings');
    });
  });

  test(
    'the exemption dialog is asked only when the system will show it',
    () async {
      messenger.setMockMethodCallHandler(systemSettingsChannel, (call) async {
        expect(call.method, 'canRequestBatteryExemption');
        return false;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(systemSettingsChannel, null),
      );

      expect(await consentsOnAndroid.canRequestBatteryExemption(), isFalse);
      expect(
        await PlatformSystemConsents(
          isAndroid: false,
        ).canRequestBatteryExemption(),
        isFalse,
      );
    },
  );
}
