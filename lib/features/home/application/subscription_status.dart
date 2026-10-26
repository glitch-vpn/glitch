// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/format/deadline.dart';
import '../../../core/l10n/subscription_text.dart';
import '../../../core/ui/subscription_status_bar.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/subscription_repository.dart';
import 'home_notifier.dart';
import 'server_choice.dart';

part 'subscription_status.g.dart';

/// The subscription K4's bar speaks for. The bar is one line, so it names one
/// subscription: the one the selected provider is, else the provider used last
/// that has one, else any. Null when no subscription exists, which draws no bar.
SubscriptionWithProvider? pickStatusSubscription({
  required Map<int, SubscriptionWithProvider> subscriptions,
  required List<ProviderWithServers> providersByLastUse,
  required int? selectedProviderId,
}) {
  if (subscriptions.isEmpty) return null;
  if (subscriptions[selectedProviderId] case final selected?) return selected;
  for (final group in providersByLastUse) {
    if (subscriptions[group.provider.id] case final used?) return used;
  }
  return subscriptions.values.first;
}

/// What K4 draws of one subscription, its deadline in the form of [slot].
SubscriptionStatus statusOf(
  SubscriptionWithProvider subscription,
  Translations$subscription$en labels,
  DateTime now,
  DeadlineSlot slot,
) {
  final usage = usageOf(subscription);
  final resolve = slot == DeadlineSlot.bar ? barDeadline : noteDeadline;
  return SubscriptionStatus(
    providerName: subscription.providerName,
    usage: usage,
    deadline: resolve(
      expiresAt: subscription.expiresAt,
      resetsAt: subscription.refillAt,
      now: now,
      usage: usage,
    ),
    stateLine: subscription.state.line(labels),
  );
}

@riverpod
SubscriptionWithProvider? statusBarSubscription(Ref ref) {
  final subscriptions = ref.watch(subscriptionsProvider).value ?? const {};
  final groups = ref.watch(providersByLastUseProvider).value ?? const [];
  final selection = ref.watch(homeControllerProvider);

  final selectedProviderId =
      selection.selectedBalancerProviderId ??
      groups
          .where(
            (group) => group.servers.any(
              (server) => server.id == selection.selectedServerId,
            ),
          )
          .firstOrNull
          ?.provider
          .id;

  return pickStatusSubscription(
    subscriptions: subscriptions,
    providersByLastUse: groups,
    selectedProviderId: selectedProviderId,
  );
}

/// The moment the bar's dates are counted from. The widgets read no clock, and a
/// test overrides this one.
@riverpod
DateTime statusBarMoment(Ref ref) => DateTime.now();
