// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/provider_name.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/glitch_options_menu.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/server_group.dart';
import '../../../i18n/translations.g.dart';
import 'no_servers_notice.dart';
import 'send_to_tv_from_options.dart';
import 'send_to_tv_step.dart' show subscriptionSendChoice;
import 'server_actions.dart';
import 'server_selection_panel.dart';
import 'subscription_details_body.dart';

/// A subscription with no servers on the Home that has no head for it: its
/// name, when it was last tried and is tried next, and its options. One of
/// several leads to the provider choice, where each has its own.
class EmptySubscriptionRow extends ConsumerWidget {
  const EmptySubscriptionRow({
    required this.providerId,
    this.oneOfSeveral = false,
    super.key,
  });

  final int providerId;
  final bool oneOfSeveral;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(serverGroupsProvider()).value ?? const [];
    final provider = groupIn(groups, ProviderGroupKey(providerId))?.provider;
    if (provider == null) return const SizedBox.shrink();

    final status = watchEmptySubscription(ref, providerId);
    final name = providerDisplayName(context.t, provider);
    return GlitchSettingsGroup(
      children: [
        GlitchSettingsRow(
          icon: context.tokens.icons.vpnLock,
          label: name,
          value: status?.triedText(context.t, ref.watch(currentMomentProvider)),
          trail: oneOfSeveral ? GlitchRowTrail.link : null,
          onTap:
              oneOfSeveral
                  ? () => unawaited(showServerSelection(context))
                  : null,
          control:
              oneOfSeveral
                  ? null
                  : GlitchOptionsMenu(
                    endAligned: true,
                    items: providerMenu(
                      context,
                      provider: provider,
                      subscription: status?.subscription,
                      onDetails:
                          () => unawaited(
                            showSubscriptionDetails(context, providerId),
                          ),
                      onSendToTv:
                          () => unawaited(
                            showSendToTv(
                              context,
                              subscriptionSendChoice(
                                ref.read(subscriptionRepositoryProvider),
                                providerId,
                                name,
                              ),
                            ),
                          ),
                      onDelete:
                          () => unawaited(
                            deleteProvider(context, ref, provider, name),
                          ),
                    ),
                  ),
        ),
      ],
    );
  }
}
