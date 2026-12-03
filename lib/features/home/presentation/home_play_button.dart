// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/reduce_motion.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/play_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/live_session.dart';
import '../application/home_notifier.dart';
import '../application/link_lost.dart';
import '../application/live_node.dart';
import 'connect_press.dart';
import 'permission_flow.dart';

/// Home with Play's button wired to the session: Play connects the selection
/// (Auto where none is chosen), Stop ends the session or the attempt. It takes
/// no tap with no servers and before the core's first status.
class HomePlayButton extends ConsumerWidget {
  const HomePlayButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(serverGroupsProvider()).value ?? const [];
    final idle = !anyServers(groups) || ref.watch(homeCollectingProvider);

    return PlayButton(
      phase: ref.watch(connectionPhaseProvider),
      reconnecting: ref.watch(linkLostProvider),
      still: ref.watch(reduceMotionProvider),
      onPressed: idle ? null : () => unawaited(_press(context, ref)),
    );
  }

  Future<void> _press(BuildContext context, WidgetRef ref) async {
    if (await endLiveSession(ref) || !context.mounted) return;

    final report = connectFailureReporter(context);
    final result = await connectThroughDisclosure(context, ref);
    if (result != null) report(result);
  }
}
