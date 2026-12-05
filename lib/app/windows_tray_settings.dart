// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/result.dart';
import '../data/repositories/repository_failure.dart';
import '../data/repositories/store_failure.dart';

part 'windows_tray_settings.g.dart';

bool get supportsWindowsTray => defaultTargetPlatform == TargetPlatform.windows;

const windowsTrayChannel = MethodChannel('io.github.glitchvpn/windows_tray');

typedef WindowsTraySettings =
    ({bool minimizeOnClose, bool launchAtSignIn, bool firstCloseNotified});

const defaultWindowsTraySettings = (
  minimizeOnClose: true,
  launchAtSignIn: false,
  firstCloseNotified: false,
);

enum WindowsTraySwitch { minimizeOnClose, launchAtSignIn }

/// Windows owns these preferences. In particular, the startup entry itself is
/// the value of Launch at sign-in; there is no second copy in the app database.
@Riverpod(keepAlive: true)
class WindowsTrayPreferences extends _$WindowsTrayPreferences {
  @override
  Future<WindowsTraySettings> build() async {
    final stored = await windowsTrayChannel.invokeMapMethod<String, bool>(
      'readSettings',
    );
    return (
      minimizeOnClose:
          stored?['minimizeOnClose'] ??
          defaultWindowsTraySettings.minimizeOnClose,
      launchAtSignIn:
          stored?['launchAtSignIn'] ??
          defaultWindowsTraySettings.launchAtSignIn,
      firstCloseNotified:
          stored?['firstCloseNotified'] ??
          defaultWindowsTraySettings.firstCloseNotified,
    );
  }

  Future<Result<void, RepositoryFailure>> set(
    WindowsTraySwitch setting,
    bool enabled,
  ) => guardedWrite(() async {
    await windowsTrayChannel.invokeMethod<void>(switch (setting) {
      WindowsTraySwitch.minimizeOnClose => 'setMinimizeOnClose',
      WindowsTraySwitch.launchAtSignIn => 'setLaunchAtSignIn',
    }, enabled);
    state = AsyncData(await build());
    return const Ok(null);
  });
}
