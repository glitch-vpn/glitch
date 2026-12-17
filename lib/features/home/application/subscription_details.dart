// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart'
    show ProviderListenableSelect;
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/repositories/active_connection.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/repositories/stored_configs.dart';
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

ProviderWithServers? _providerGroup(
  List<ProviderWithServers>? groups,
  int providerId,
) => groups?.where((group) => group.provider.id == providerId).firstOrNull;

@riverpod
FutureOr<VpnEngine> subscriptionPoolEngine(Ref ref, int providerId) {
  final source = ref.watch(
    configGroupsProvider.select((groups) {
      final group = _providerGroup(groups.value, providerId);
      return group == null
          ? null
          : StoredPoolSources(
            [group],
            favourites: false,
            routeNames: false,
            poolCap: autoPoolSize,
          );
    }),
  );
  if (source == null) return VpnEngine.xray;
  final group = source.groups.single;
  final preferences = ref.watch(preferencesProvider).value;
  final mode = preferences?.engineMode ?? EngineMode.auto;
  final available =
      ref.watch(availableEnginesProvider).value ?? const <VpnEngine>{};
  final verdicts = ref.watch(linkVerdictsProvider).value ?? LinkVerdicts.empty;
  final fingerprint = group.provider.fingerprint ?? preferences?.tlsFingerprint;
  final cache = ref.watch(storedLinkCacheProvider);
  VpnEngine engine() => autoPoolEngine(
    group.servers,
    mode,
    verdicts: verdicts,
    available: available,
    fingerprint: fingerprint,
    parse: cache.parse,
  );
  return group.servers.length > storedConfigPortion
      ? cache.ready.then((_) => engine())
      : engine();
}

/// Null while any of the stores is loading, and for a provider with no
/// subscription.
@riverpod
SubscriptionDetails? subscriptionDetails(Ref ref, int providerId) {
  final subscription = ref.watch(subscriptionsProvider).value?[providerId];
  final group = ref.watch(
    configGroupsProvider.select((groups) {
      final group = _providerGroup(groups.value, providerId);
      return group == null
          ? null
          : (
            count: group.servers.length,
            fingerprint: group.provider.fingerprint,
          );
    }),
  );
  final ruleGroups = ref.watch(ruleGroupsProvider).value;
  if (subscription == null || group == null || ruleGroups == null) return null;

  final profile =
      ruleGroups
          .where((candidate) => candidate.group.providerId == providerId)
          .firstOrNull
          ?.group;
  final engine =
      ref.watch(subscriptionPoolEngineProvider(providerId)).value ??
      VpnEngine.xray;

  return SubscriptionDetails(
    subscription: subscription,
    serverCount: group.count,
    geoipUrl: profile?.geoipUrl,
    geositeUrl: profile?.geositeUrl,
    throughVpnResolvers: dnsResolvers(profile?.dnsServers),
    bypassVpnResolvers: dnsResolvers(profile?.dnsDirectServers),
    fingerprint: group.fingerprint,
    fingerprintChoices: fingerprintNames(engine),
  );
}
