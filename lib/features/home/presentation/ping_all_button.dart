// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../app/reduce_motion.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/ping_gauge.dart';
import '../../../data/ping_runs.dart';
import '../../../data/repositories/server_group.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';

/// An outlined row can be starred again, but only a running ping still
/// needs its button when the last star goes.
bool offersGroupPing(WidgetRef ref, ServerGroup group) =>
    group.hasPingCandidates ||
    ref.watch(
      homeControllerProvider.select((home) => home.pinging.contains(group.key)),
    );

/// Ping all, and F1's stop face while its run is open. The gauge and the
/// count are read here, so a window of results rebuilds this button and not
/// the list it stands in. A press calls [onPressed] in either face: the
/// controller stops the run that is open.
class PingAllButton extends ConsumerWidget {
  const PingAllButton({
    required this.onPressed,
    required this.restingName,
    this.group,
    this.everyProvider = false,
    this.labelled = false,
    this.focusNode,
    super.key,
  });

  /// The group's run. Null when [everyProvider] is the run over every server.
  final GroupKey? group;

  final bool everyProvider;

  /// Words beside the gauge («Stop»), holding the wider of the two labels.
  /// An icon button leaves this false.
  final bool labelled;

  /// The resting word on a labelled button, else the icon button's tooltip and
  /// accessibility name.
  final String restingName;

  final VoidCallback? onPressed;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final running = ref.watch(
      homeControllerProvider.select(
        (home) =>
            everyProvider
                ? home.pingingEveryProvider
                : group != null && home.pinging.contains(group),
      ),
    );
    final progress = ref.watch(
      pingRunsProvider.select(
        (view) => everyProvider ? view.every : view.progress[group],
      ),
    );
    final translations = context.t.serverSelection;
    final measured = progress?.measured ?? 0;
    final total = progress?.total ?? 0;
    final counts = NumberFormat.decimalPattern(
      Localizations.localeOf(context).toString(),
    );
    final runningName = translations.stopPing(
      measured: counts.format(measured),
      total: counts.format(total),
    );
    final name = running ? runningName : restingName;
    final gauge = PingGauge(
      measured: measured,
      total: total,
      still: ref.watch(reduceMotionProvider),
    );
    final icon = context.tokens.icons.measurePing;
    final button =
        labelled
            ? GlitchButton.secondary(
              label: running ? translations.stop : restingName,
              reserveLabel: running ? restingName : translations.stop,
              icon: icon,
              iconChild: running ? gauge : null,
              semanticLabel: running ? runningName : null,
              focusNode: focusNode,
              onPressed: onPressed,
            )
            : GlitchButton.icon(
              icon: icon,
              iconChild: running ? gauge : null,
              semanticLabel: name,
              focusNode: focusNode,
              onPressed: onPressed,
            );
    return labelled && !running
        ? button
        : Tooltip(message: name, excludeFromSemantics: true, child: button);
  }
}
