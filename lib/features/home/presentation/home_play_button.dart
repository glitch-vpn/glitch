// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/reduce_motion.dart';
import '../../../core/ui/play_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/connect_cause.dart';
import '../../../data/live_session.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';
import '../application/live_node.dart';
import 'connect_press.dart';

/// Home with Play's button wired to the session: Play connects the selection
/// (Auto where none is chosen), Stop ends the session or the attempt. It takes
/// no tap before the core's first status, and none with no servers unless a
/// session runs.
class HomePlayButton extends ConsumerWidget {
  const HomePlayButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(serverGroupsProvider()).value ?? const [];
    final idle =
        (!anyServers(groups) && !watchSessionLive(ref)) ||
        ref.watch(homeCollectingProvider);

    return PlayButton(
      phase: ref.watch(connectControlPhaseProvider),
      reconnecting: ref.watch(linkLostProvider),
      // With no network nothing is being tried.
      still:
          ref.watch(reduceMotionProvider) ||
          ref.watch(connectCauseProvider) is NoNetwork,
      onPressed: idle ? null : () => unawaited(_press(context, ref)),
    );
  }

  Future<void> _press(BuildContext context, WidgetRef ref) async {
    if (await endLiveSession(ref) || !context.mounted) return;

    await connectSelection(context, ref);
  }
}
