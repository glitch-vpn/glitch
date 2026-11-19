// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The links the OS hands to the app: the one it was started with, and each one
/// that arrives while it runs. Values are raw; the listener keeps what the app
/// answers for.
abstract interface class OsLinkSource {
  /// The link the process was started with, once; null when there was none.
  Future<String?> takeInitialLink();

  Stream<String> get links;
}

/// Android's `onNewIntent` and Windows' forwarded second instance, both over
/// one channel the runner answers (`MainActivity.kt`, `flutter_window.cpp`).
class ChannelOsLinkSource implements OsLinkSource {
  ChannelOsLinkSource() {
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'link') return;
      final link = call.arguments;
      if (link is String) _links.add(link);
    });
  }

  // Named also in MainActivity.kt and windows/runner/flutter_window.cpp.
  static const _channel = MethodChannel('io.github.glitchvpn/links');

  final _links = StreamController<String>.broadcast();

  @override
  Stream<String> get links => _links.stream;

  @override
  Future<String?> takeInitialLink() async {
    try {
      return await _channel.invokeMethod<String>('takeInitialLink');
    } on MissingPluginException {
      return null;
    }
  }
}

final osLinkSourceProvider = Provider<OsLinkSource>(
  (ref) => ChannelOsLinkSource(),
);
