// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../i18n/translations.g.dart';
import '../application/home_notifier.dart';
import 'server_actions.dart';

/// The pair of icon buttons over every provider, in K5's toolbar and in the
/// provider choice's header: reset refreshes every subscription, pulse pings
/// every server. The one that runs shows the loader in its place and blocks a
/// second start.
class EveryProviderActions extends ConsumerWidget {
  const EveryProviderActions({required this.spacing, super.key});

  final double spacing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t.serverSelection;
    final refreshing = ref.watch(
      homeControllerProvider.select((home) => home.refreshing.isNotEmpty),
    );
    final pinging = ref.watch(
      homeControllerProvider.select(
        (home) => home.pingingEveryProvider || home.pinging.isNotEmpty,
      ),
    );
    final controller = ref.read(homeControllerProvider.notifier);

    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: spacing,
      children: [
        Tooltip(
          message: translations.updateAll,
          child: GlitchButton.icon(
            icon: tokens.icons.refresh,
            semanticLabel: translations.updateAll,
            loading: refreshing,
            onPressed: () => refreshEverySubscription(context, controller),
          ),
        ),
        Tooltip(
          message: translations.pingAll,
          child: GlitchButton.icon(
            icon: tokens.icons.measurePing,
            semanticLabel: translations.pingAll,
            loading: pinging,
            onPressed: () => measureEveryProviderPings(context, controller),
          ),
        ),
      ],
    );
  }
}
