// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/connect_look_provider.dart';
import '../../../app/reduce_motion.dart';
import '../../../core/ui/connect_button.dart';
import '../../../core/ui/connect_looks/mascot_look.dart';
import '../../../data/connect_cause.dart';
import '../../../data/live_session.dart';
import '../application/link_lost.dart';

part 'home_connect.g.dart';

/// Pins the randomness of Connect's look, so a picture of Home repeats. Only a
/// test pins it (`docs/code-style.md` §5.7); the app is unseeded.
@riverpod
int? connectSeed(Ref ref) => null;

/// Connect on Home on every shell (K40): the one control, wearing the look
/// `connectLookProvider` names, standing still under Reduce motion.
class HomeConnect extends ConsumerWidget {
  const HomeConnect({
    required this.phase,
    this.onPressed,
    this.dimmed = false,
    this.animate = true,
    this.slotWidth = MascotLook.defaultWidth,
    this.remoteFocus,
    super.key,
  });

  final ConnectionPhase phase;
  final VoidCallback? onPressed;
  final bool dimmed;

  final bool animate;

  final double slotWidth;
  final FocusNode? remoteFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ConnectButton(
    phase: phase,
    reconnecting: ref.watch(linkLostProvider),
    look: ref.watch(connectLookProvider),
    dimmed: dimmed,
    animate: animate,
    // With no network nothing is being tried.
    still:
        ref.watch(reduceMotionProvider) ||
        ref.watch(connectCauseProvider) is NoNetwork,
    seed: ref.watch(connectSeedProvider),
    slotWidth: slotWidth,
    remoteFocus: remoteFocus,
    onPressed: onPressed,
  );
}
