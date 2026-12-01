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

/// Whether the window is one Home with Play is built for: the phone's shell on
/// a window that is a phone's in either orientation. A window whose shortest
/// side holds the tablet's minimum height ([ShellMode.tabletMinimum], K36) is a
/// tablet turned upright, and the desktop's Standard window has a layout of its
/// own (K42's LB1 and LS1); both keep the mascot Home.
bool playHomeFits(BuildContext context) =>
    context.shellMode == ShellMode.mobile &&
    MediaQuery.sizeOf(context).shortestSide < ShellMode.tabletMinimum.height;
