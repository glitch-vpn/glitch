// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/platform_channels.dart';

/// The notices tapped in the system's shade, by `notices.id`: the one that
/// opened the app, and each one tapped while it runs.
abstract interface class TappedNoticeSource {
  /// The notice whose tap opened the app, once; null when none did.
  Future<int?> takeLaunchNotice();

  Stream<int> get tapped;
}

/// Android's shade, over [noticesChannel] (`Notices.kt`). No other platform
/// answers the channel.
class ChannelTappedNoticeSource implements TappedNoticeSource {
  ChannelTappedNoticeSource() {
    noticesChannel.setMethodCallHandler((call) async {
      if (call.method != 'opened') return;
      final noticeId = call.arguments;
      if (noticeId is int) _tapped.add(noticeId);
    });
  }

  final _tapped = StreamController<int>.broadcast();

  @override
  Stream<int> get tapped => _tapped.stream;

  @override
  Future<int?> takeLaunchNotice() async {
    try {
      return await noticesChannel.invokeMethod<int>('takeLaunchNotice');
    } on MissingPluginException {
      return null;
    }
  }
}

final tappedNoticeSourceProvider = Provider<TappedNoticeSource>(
  (ref) => ChannelTappedNoticeSource(),
);
