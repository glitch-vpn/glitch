// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'desktop_window.dart';
import 'shell/shell_mode_provider.dart';

part 'window_sizer.g.dart';

/// Holds the window to the shell the user chose. The window opens before a
/// database exists, so it opens at the simple frame and grows once the stored
/// shell arrives — an advanced user sees it grow rather than a wrong-sized
/// first frame of content.
///
/// Watched from the composition root; nothing else reads it. The resize
/// reports its own failure, so nothing waits on it.
@Riverpod(keepAlive: true)
void windowSizer(Ref ref) {
  unawaited(resizeToShell(ref.watch(shellModeProvider)));
}
