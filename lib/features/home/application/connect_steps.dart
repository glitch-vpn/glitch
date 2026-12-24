// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/connect_cause.dart';
import '../../../data/vpn/vpn_service.dart';

part 'connect_steps.g.dart';

/// The steps from a failed connect that lead out of Home, where this device can
/// take them. Home never imports what they open: the app wires them
/// (`lib/app/connect_steps.dart`).
typedef ConnectSteps =
    Map<
      ConnectStep,
      void Function(BuildContext context, ConnectFailure failure)
    >;

@Riverpod(keepAlive: true)
ConnectSteps connectSteps(Ref ref) => const {};

/// Presses of the cause's button in the tray's menu, each a number of its own.
/// The shell takes the step, since most of them open something in the window.
@Riverpod(keepAlive: true)
class ConnectStepRequests extends _$ConnectStepRequests {
  @override
  int build() => 0;

  void ask() => state++;
}
