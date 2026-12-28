// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/format/deadline.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/subscription_status_bar.dart';
import '../../../core/utils/untrusted_input.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/live_session.dart';
import 'home_notifier.dart';
import 'live_node.dart';
import '../../../data/server_choice.dart';

part 'subscription_status.g.dart';

/// What K4 draws of one subscription. A geo file note takes the deadline's
/// place when [slot] is null.
SubscriptionStatus statusOf(
  SubscriptionWithProvider subscription,
  Translations$subscription$en labels,
  DeadlineSlot? slot,
  DateTime now,
) => SubscriptionStatus(
  providerName: displayedText(subscription.providerName),
  usage: usageOf(subscription),
  deadline: slot == null ? null : _deadlineOf(subscription, slot, now),
  stateLine: subscription.line(labels, now),
);

/// The deadline K4 draws of [subscription] at [now], in the form of [slot]; null
/// where its state is said in place of the figures.
SubscriptionDeadline? _deadlineOf(
  SubscriptionWithProvider subscription,
  DeadlineSlot slot,
  DateTime now,
) {
  if (subscription.state != SubscriptionState.ok) return null;
  final resolve = slot == DeadlineSlot.bar ? barDeadline : noteDeadline;
  return resolve(
    expiresAt: subscription.expiresAt,
    resetsAt: subscription.refillAt,
    now: now,
    usage: usageOf(subscription),
  );
}

/// The moments that can change a subscription's status.
List<DateTime?> deadlineMoments(SubscriptionWithProvider subscription) =>
    switch (subscription.state) {
      SubscriptionState.ok => [subscription.expiresAt, subscription.refillAt],
      SubscriptionState.paymentRequired => [subscription.expiresAt],
      _ => [subscription.noServers?.expiresAt],
    };

SubscriptionStatus watchStatus(
  WidgetRef ref,
  SubscriptionWithProvider subscription,
  Translations$subscription$en labels,
  DeadlineSlot? slot,
) => watchDated(
  ref,
  deadlineMoments(subscription),
  (now) => statusOf(subscription, labels, slot, now),
);

/// The subscription K4's bar speaks for: the one of the selection's provider,
/// which under Auto across every provider is the provider of the node a live
/// session is on. Before the core names a node, a pool of one provider speaks
/// for it where [beforeNodeIsNamed], as the desktop's bar does. Null draws no
/// bar: no selection, a provider without a subscription, or a pool whose node
/// is not named.
@riverpod
SubscriptionWithProvider? statusBarSubscription(
  Ref ref, {
  required bool beforeNodeIsNamed,
}) {
  final subscriptions = ref.watch(subscriptionsProvider).value ?? const {};
  final groups = ref.watch(serverGroupsProvider()).value ?? const [];
  final home = ref.watch(homeControllerProvider);

  final providerId =
      home.selection?.poolsAcrossProviders ?? false
          ? liveNode(
                live: ref.watch(liveConnectionProvider),
                selectedProvider: null,
                selectedServer: null,
                balancerSelected: true,
              )?.provider?.id ??
              (beforeNodeIsNamed
                  ? ref
                      .watch(choiceScopeProvider(home.selection))
                      ?.soleProviderId
                  : null)
          : selectionIn(groups, home).provider?.id;

  return subscriptions[providerId];
}
