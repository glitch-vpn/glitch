// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../core/layout/shell_mode.dart';
import '../data/data_providers.dart';

part 'play_home.g.dart';

/// Whether the person chose Home with Play (K42): the server list on Home and a
/// Play button in place of Connect. Off until chosen, and while the preferences
/// load.
@Riverpod(keepAlive: true)
bool playHome(Ref ref) =>
    ref.watch(preferencesProvider).value?.playHome ?? false;

/// The layout Home with Play takes in a window, K42's three: the phone's page
/// in one scroll, the tablet held upright (LB1) and the desktop's Standard
/// window (LS1).
enum PlayHomeLayout {
  phone,
  portrait,
  desktop;

  /// The layout of the window [context] draws in, or null where Home with Play
  /// is not built: the television, the desktop's Advanced window, and the
  /// tablet's own shell, which already lists the servers on Home (K36).
  /// The Settings row that chooses Home with Play stands where this is not null.
  ///
  /// A window of the phone's shell whose shortest side holds the tablet's
  /// minimum height ([ShellMode.tabletMinimum], K36) is a tablet turned upright.
  static PlayHomeLayout? of(BuildContext context) => switch (context
      .shellMode) {
    ShellMode.mobile =>
      MediaQuery.sizeOf(context).shortestSide < ShellMode.tabletMinimum.height
          ? phone
          : portrait,
    ShellMode.desktopSimple => desktop,
    ShellMode.tablet ||
    ShellMode.desktopAdvanced ||
    ShellMode.television => null,
  };

  bool get playsInBottomBar => this != desktop;
}
