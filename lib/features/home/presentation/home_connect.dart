// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/connect_look_provider.dart';
import '../../../core/ui/connect_button.dart';
import '../../../data/live_session.dart';

/// Connect on Home on every shell (K40): the one control, wearing the look
/// `connectLookProvider` names.
class HomeConnect extends ConsumerWidget {
  const HomeConnect({
    required this.phase,
    this.onPressed,
    this.dimmed = false,
    this.animate = true,
    this.seed,
    this.slotWidth = defaultSlotWidth,
    this.remoteFocus,
    super.key,
  });

  /// F4's D on the simple and mobile shells; `MascotLook.defaultWidth` is the
  /// same number, for its padding step and its label.
  static const defaultSlotWidth = 217.0;

  final ConnectionPhase phase;
  final VoidCallback? onPressed;
  final bool dimmed;

  final bool animate;
  final int? seed;

  /// F4's D, the width of the slot Connect stands in.
  final double slotWidth;
  final FocusNode? remoteFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ConnectButton(
    phase: phase,
    look: ref.watch(connectLookProvider),
    dimmed: dimmed,
    animate: animate,
    seed: seed,
    slotWidth: slotWidth,
    remoteFocus: remoteFocus,
    onPressed: onPressed,
  );
}
