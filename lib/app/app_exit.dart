// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/connection_info/application/inspector_recording.dart';

part 'app_exit.g.dart';

/// Leaves the app from inside it, as the TV Home's Exit does. The VPN service
/// shares the process, so a running Routing Inspector recording is stopped
/// first, or the core would keep emitting until the next launch.
@Riverpod(keepAlive: true)
Future<void> Function() appExit(Ref ref) => () async {
  ref.read(inspectorRecordingProvider.notifier).stop();
  await SystemNavigator.pop();
};
