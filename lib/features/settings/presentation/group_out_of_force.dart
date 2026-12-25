// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../data/repositories/rule_repository.dart'
    show RuleGroupWithRules;
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_reconnect.dart';
import '../application/rule_support.dart';

/// Under the name of a group that is switched on and not in force: why, in the
/// warning's text shade, and for a provider's group the link to that provider's
/// Auto, where its rules are, unless a connect on it would fail.
class GroupOutOfForce extends ConsumerWidget {
  const GroupOutOfForce({
    required this.group,
    required this.reach,
    this.onPicked,
    super.key,
  });

  final RuleGroupWithRules group;
  final GroupReach reach;
  final VoidCallback? onPicked;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing.outOfForce;
    final providerId = group.group.providerId;
    final providerAuto =
        providerId == null
            ? null
            : SelectedBalancer(ProviderGroupKey(providerId));
    final carried = ref.watch(selectionReachProvider(providerAuto))?.engine;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          reach.everyProviderAuto
              ? labels.everyProviderAuto
              : labels.chosenServers,
          style: tokens.typography.bodyS.copyWith(
            color: tokens.colors.warningFg,
          ),
        ),
        if (providerAuto != null && carried != null)
          GlitchButton.link(
            label: labels.providerAuto,
            onPressed:
                () => ref.read(serverPickProvider)(
                  context,
                  ref,
                  providerAuto,
                  onPicked: onPicked,
                ),
          ),
      ],
    );
  }
}
