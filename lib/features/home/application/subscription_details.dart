// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/server_group.dart';
import '../../../data/repositories/subscription_repository.dart';
import '../../../data/sources/dns_editor_text.dart';
import '../../../data/sources/parse_failure.dart';
import '../../../data/vpn/engine_support.dart';
import '../../../data/vpn/link_verdicts.dart';

part 'subscription_details.g.dart';

/// Follows the subscription for as long as a screen has it open, including
/// joins that happen while the store is still publishing the previous one.
@riverpod
class OpenSubscription extends _$OpenSubscription {
  @override
  SubscriptionWithProvider? build(int providerId) {
    final joins = ref.watch(configRepositoryProvider).subscriptionJoins.listen((
      change,
    ) {
      if (change.removed != providerId) return;
      providerId = change.kept;
      state = ref.read(subscriptionsProvider).value?[providerId];
    });
    ref.onDispose(joins.cancel);
    ref.listen(
      subscriptionsProvider,
      (_, rows) => state = rows.value?[providerId],
    );
    return ref.read(subscriptionsProvider).value?[providerId];
  }
}

/// What a subscription's details draw: the subscription's own facts, the
/// routing profile its last response named and the provider's own TLS
/// fingerprint. The subscription's address is not here: it is a credential, read
/// on its own when the user reveals or copies it.
class SubscriptionDetails {
  const SubscriptionDetails({
    required this.subscription,
    required this.serverCount,
    this.refused = const [],
    required this.geoipUrl,
    required this.geositeUrl,
    required this.throughVpnResolvers,
    required this.bypassVpnResolvers,
    required this.fingerprint,
    required this.fingerprintChoices,
  });

  final SubscriptionWithProvider subscription;
  final int serverCount;
  final List<ParseFailure> refused;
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

ProviderWithServers? _providerGroup(
  List<ProviderWithServers>? groups,
  int providerId,
) => groups?.where((group) => group.provider.id == providerId).firstOrNull;

@riverpod
VpnEngine subscriptionPoolEngine(Ref ref, int providerId) {
  final preferences = ref.watch(preferencesProvider).value;
  return autoPoolEngine(
    ref.watch(autoChoicePoolProvider(ProviderGroupKey(providerId))).value,
    preferences?.engineMode ?? EngineMode.auto,
    verdicts: ref.watch(linkVerdictsProvider).value ?? LinkVerdicts.empty,
    available: ref.watch(availableEnginesProvider).value ?? const {},
    globalFingerprint: preferences?.tlsFingerprint,
  );
}

/// Null while any of the stores is loading, and for a provider with no
/// subscription.
@riverpod
SubscriptionDetails? subscriptionDetails(Ref ref, int providerId) {
  final subscription = ref.watch(openSubscriptionProvider(providerId));
  if (subscription == null) return null;
  providerId = subscription.providerId;
  final group = ref.watch(
    configGroupsProvider.select((groups) {
      final group = _providerGroup(groups.value, providerId);
      return group == null
          ? null
          : (
            count:
                group.servers.where((server) => !server.pendingRemoval).length,
            fingerprint: group.provider.fingerprint,
          );
    }),
  );
  final ruleGroups = ref.watch(ruleGroupsProvider).value;
  if (group == null || ruleGroups == null) return null;

  final profile =
      ruleGroups
          .where((candidate) => candidate.group.providerId == providerId)
          .firstOrNull
          ?.group;
  final engine = ref.watch(subscriptionPoolEngineProvider(providerId));
  final scheduler = ref.watch(refreshSchedulerProvider);

  return SubscriptionDetails(
    subscription: subscription,
    serverCount: group.count,
    refused: ref.watch(
      fetchingSubscriptionsProvider.select(
        (_) => scheduler.refusedOf(providerId),
      ),
    ),
    geoipUrl: profile?.geoipUrl,
    geositeUrl: profile?.geositeUrl,
    throughVpnResolvers: dnsResolvers(profile?.dnsServers),
    bypassVpnResolvers: dnsResolvers(profile?.dnsDirectServers),
    fingerprint: group.fingerprint,
    fingerprintChoices: fingerprintNames(engine),
  );
}
