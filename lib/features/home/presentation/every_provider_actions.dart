// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../data/data_providers.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import '../application/live_node.dart';
import 'ping_all_button.dart';
import 'server_actions.dart';

/// The pair of icon buttons over every provider, in K5's toolbar and in the
/// provider choice's header: reset refreshes every subscription, pulse pings
/// every server. The one that runs shows the loader in its place, and a press
/// on it stops it.
class EveryProviderActions extends ConsumerWidget {
  const EveryProviderActions({required this.spacing, super.key});

  final double spacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t.serverSelection;
    final groups = ref.watch(serverGroupsProvider()).value ?? const [];
    final hasServers = anyServers(groups);
    final canUpdate =
        hasServers ||
        groups.any((group) => group.kind.hasSubscription) &&
            !ref.watch(windowsKillSwitchHoldsProvider);
    final refreshing = ref.watch(
      homeControllerProvider.select((home) => home.refreshing.isNotEmpty),
    );
    final controller = ref.read(homeControllerProvider.notifier);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing,
      children: [
        if (canUpdate)
          Tooltip(
            message: translations.updateAll,
            excludeFromSemantics: true,
            child: GlitchButton.icon(
              icon: tokens.icons.refresh,
              semanticLabel: translations.updateAll,
              loading: refreshing,
              onPressed: () => refreshEverySubscription(context, controller),
            ),
          ),
        if (hasServers)
          PingAllButton(
            everyProvider: true,
            restingName: translations.pingAll,
            onPressed: () => measureEveryProviderPings(context, controller),
          ),
      ],
    );
  }
}
