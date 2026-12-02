// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/layout/shell_mode.dart';
import '../data/data_providers.dart';
import '../data/db/tables.dart';
import 'desktop_window.dart';
import 'television.dart';

part 'home_style.g.dart';

/// The Home in force (K43): the stored style, [HomeStyle.button] until chosen
/// and while the preferences load. [HomeStyle.table] is the desktop's, and
/// reads as [HomeStyle.button] on every other shell. The shell is chosen from
/// this, so the device is read here, not the shell.
@Riverpod(keepAlive: true)
HomeStyle homeStyle(Ref ref) {
  final stored =
      ref.watch(preferencesProvider).value?.homeStyle ?? HomeStyle.button;
  final device =
      (ref.watch(isTelevisionProvider).value ?? false)
          ? ShellMode.television
          : hasDesktopWindow
          ? ShellMode.desktopSimple
          : ShellMode.mobile;
  return homeStyleOffered(stored, device) ? stored : HomeStyle.button;
}

/// Table is the desktop windows' alone; every other style is offered everywhere.
bool homeStyleOffered(HomeStyle style, ShellMode mode) => switch (mode) {
  ShellMode.desktopSimple || ShellMode.desktopAdvanced => true,
  ShellMode.mobile ||
  ShellMode.tablet ||
  ShellMode.television => style != HomeStyle.table,
};
