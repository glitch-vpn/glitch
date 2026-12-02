// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/layout/shell_mode.dart';
import '../desktop_window.dart';
import '../television.dart';

part 'device_shell.g.dart';

/// The shell the device itself draws: the television's, the phone's, or the
/// desktop's Standard window ([ShellMode.desktopBeforeSettings]), which the
/// Home style then widens to the Advanced one. Read by what the shell is
/// chosen from, so a new kind of device is added here once.
@Riverpod(keepAlive: true)
ShellMode deviceShell(Ref ref) {
  if (ref.watch(isTelevisionProvider).value ?? false) {
    return ShellMode.television;
  }
  return hasDesktopWindow ? ShellMode.desktopBeforeSettings : ShellMode.mobile;
}
