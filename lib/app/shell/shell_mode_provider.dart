// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../core/layout/shell_mode.dart';
import '../../data/data_providers.dart';
import '../desktop_window.dart';
import '../television.dart';

part 'shell_mode_provider.g.dart';

/// A television gets its own shell. Otherwise the stored setting chooses
/// between the two desktop shells; the window's width is never read.
@Riverpod(keepAlive: true)
ShellMode shellMode(Ref ref) {
  if (ref.watch(isTelevisionProvider).value ?? false) {
    return ShellMode.television;
  }
  if (!hasDesktopWindow) return ShellMode.mobile;

  return switch (ref.watch(preferencesProvider).value?.desktopAdvanced) {
    true => ShellMode.desktopAdvanced,
    false => ShellMode.desktopSimple,
    null => ShellMode.desktopBeforeSettings,
  };
}
