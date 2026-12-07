// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/sources/dns_editor_text.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/vpn/link_verdicts.dart';

part 'subscription_details.g.dart';

/// What a subscription's details draw: the subscription's own facts, the
/// routing profile its last response named and the provider's own TLS
/// fingerprint. The subscription's address is not here: it is a credential, read
/// on its own when the user reveals or copies it.
class SubscriptionDetails {
  const SubscriptionDetails({
    required this.subscription,
    required this.serverCount,
    required this.geoipUrl,
    required this.geositeUrl,
    required this.throughVpnResolvers,
    required this.bypassVpnResolvers,
    required this.fingerprint,
    required this.fingerprintChoices,
  });

  final SubscriptionWithProvider subscription;
  final int serverCount;
  final String? geoipUrl;
  final String? geositeUrl;
  final List<String> throughVpnResolvers;
  final List<String> bypassVpnResolvers;

  /// The provider's own choice, null for the one in the settings.
  final String? fingerprint;

  /// What the engine that carries the provider's servers lists.
  final List<String> fingerprintChoices;
}

@riverpod
Stream<List<RuleGroupWithRules>> ruleGroups(Ref ref) =>
    ref.watch(ruleRepositoryProvider).watchGroups();

/// Null while any of the stores is loading, and for a provider with no
/// subscription.
@riverpod
SubscriptionDetails? subscriptionDetails(Ref ref, int providerId) {
  final subscription = ref.watch(subscriptionsProvider).value?[providerId];
  final group =
      ref
          .watch(configGroupsProvider)
          .value
          ?.where((candidate) => candidate.provider.id == providerId)
          .firstOrNull;
  final ruleGroups = ref.watch(ruleGroupsProvider).value;
  if (subscription == null || group == null || ruleGroups == null) return null;

  final profile =
      ruleGroups
          .where((candidate) => candidate.group.providerId == providerId)
          .firstOrNull
          ?.group;
  final preferences = ref.watch(preferencesProvider).value;
  final engine = autoPoolEngine(
    group.servers,
    preferences?.engineMode ?? EngineMode.auto,
    available: ref.watch(availableEnginesProvider).value ?? const {},
    verdicts: ref.watch(linkVerdictsProvider).value ?? LinkVerdicts.empty,
    fingerprint: group.provider.fingerprint ?? preferences?.tlsFingerprint,
  );

  return SubscriptionDetails(
    subscription: subscription,
    serverCount: group.servers.length,
    geoipUrl: profile?.geoipUrl,
    geositeUrl: profile?.geositeUrl,
    throughVpnResolvers: dnsResolvers(profile?.dnsServers),
    bypassVpnResolvers: dnsResolvers(profile?.dnsDirectServers),
    fingerprint: group.provider.fingerprint,
    fingerprintChoices: fingerprintNames(engine),
  );
}
