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
import '../../../i18n/translations.g.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/server_selection.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/vpn/link_verdicts.dart';
import '../../../data/live_session.dart';
import 'home_notifier.dart';
import 'live_node.dart';
import '../../../data/server_choice.dart';

part 'subscription_status.g.dart';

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
    providerName: displayedText(subscription.providerName),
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

/// The id of the provider whose servers alone make the pool of the choice; null where the
/// choice is no pool across providers, or its pool holds several providers'
/// servers. The pool is the one a connect would hand over.
@riverpod
int? soleProviderOfPool(Ref ref) {
  final selection = ref.watch(
    homeControllerProvider.select((home) => home.selection),
  );
  if (selection == null || !selection.poolsAcrossProviders) return null;
  final providers =
      ref
          .watch(
            storedPoolSourcesProvider(
              favourites:
                  selection == const SelectedBalancer(GroupKey.favourites),
            ),
          )
          ?.groups;
  final preferences = ref.watch(preferencesProvider).value;
  if (providers == null || preferences == null) return null;
  final pool = sessionPoolFor(
    selection,
    providers,
    available: ref.watch(availableEnginesProvider).value ?? const {},
    mode: preferences.engineMode,
    verdicts: ref.watch(linkVerdictsProvider).value ?? LinkVerdicts.empty,
    globalFingerprint: preferences.tlsFingerprint,
    parse: ref.watch(storedLinkCacheProvider).parse,
  );
  if (pool == null) return null;
  final scope = serverScopeOf(selection, pool);
  return pool.providers
      .map((provider) => provider.id)
      .where((id) => scope.isCoveredBy({id}))
      .firstOrNull;
}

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
              (beforeNodeIsNamed ? ref.watch(soleProviderOfPoolProvider) : null)
          : selectionIn(groups, home).provider?.id;

  return subscriptions[providerId];
}

/// The moment the bar's dates are counted from.
@riverpod
DateTime statusBarMoment(Ref ref) => ref.watch(currentMomentProvider);
