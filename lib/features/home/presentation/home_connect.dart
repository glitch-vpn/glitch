// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/reduce_motion.dart';
import '../../../core/ui/connect_button.dart';
import '../../../core/ui/power_button.dart';
import '../../../data/live_session.dart';
import '../../../i18n/translations.g.dart';
import 'connect_press.dart';

/// Connect on Home on every shell (K40).
class HomeConnect extends ConsumerWidget {
  const HomeConnect({
    required this.phase,
    this.onPressed,
    this.dimmed = false,
    this.animate = true,
    this.mascotSeed,
    this.mascotWidth = ConnectButton.defaultMascotWidth,
    this.remoteFocus,
    super.key,
  });

  final ConnectionPhase phase;
  final VoidCallback? onPressed;
  final bool dimmed;

  final bool animate;
  final int? mascotSeed;
  final double mascotWidth;
  final FocusNode? remoteFocus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (ref.watch(reduceMotionProvider)) {
      return PowerButton(
        phase: phase,
        size: PowerButtonSize.fromMascotWidth(mascotWidth),
        dimmed: dimmed,
        animate: animate,
        remoteFocus: remoteFocus,
        onPressed: onPressed,
      );
    }
    return ConnectButton(
      phase: phase,
      label: visorLabel(context.t, phase),
      dimmed: dimmed,
      animate: animate,
      mascotSeed: mascotSeed,
      mascotWidth: mascotWidth,
      remoteFocus: remoteFocus,
      onPressed: onPressed,
    );
  }
}
