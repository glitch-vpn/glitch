// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/subscription_details.dart';

import 'fixtures.dart';

/// A subscription's details as a made-up provider's last response left them,
/// the way SecureNet's are drawn on the pages.
SubscriptionDetails securenetDetails({
  int providerId = 1,
  String? fingerprint,
}) => SubscriptionDetails(
  subscription: subscriptionWithProvider(
    providerId: providerId,
    providerName: 'SecureNet VPN',
    subscriptionHost: 'sub.securenet.io',
    lastSuccessAt: DateTime(2026, 8, 26, 9, 12),
    autoroutingUrl: 'https://sub.securenet.io/routing/profile.json',
  ),
  serverCount: 30,
  geoipUrl: 'https://sub.securenet.io/geo/geoip.dat',
  geositeUrl: 'https://sub.securenet.io/geo/geosite.dat',
  throughVpnResolvers: const ['tls://dns.securenet.io'],
  bypassVpnResolvers: const ['1.1.1.1'],
  fingerprint: fingerprint,
  fingerprintChoices: const [
    'chrome',
    'firefox',
    'safari',
    'ios',
    'android',
    'edge',
    'random',
  ],
);

/// The details of the subscription the add stepper's step 4 draws (AS10).
SubscriptionDetails spellboxDetails({
  int providerId = 1,
  AddedSubscription? added,
  bool hideTraffic = false,
}) => SubscriptionDetails(
  subscription: subscriptionWithProvider(
    providerId: added?.providerId ?? providerId,
    providerName: added?.name ?? 'Spellbox VPN',
    state: added?.state ?? SubscriptionState.ok,
    trafficDown: added?.trafficUsed,
    trafficTotal: added?.trafficTotal,
    hideTraffic: hideTraffic,
    refillAt: added?.refillAt,
    expiresAt: added?.expiresAt,
    subscriptionHost: 'spellbox.io',
    lastSuccessAt: DateTime(2026, 8, 26, 13, 4),
    autoroutingUrl: 'https://spellbox.io/routing/default.json',
  ),
  serverCount: added?.serverCount ?? 15,
  refused: added?.refused ?? const [],
  geoipUrl: 'https://cdn.spellbox.io/geo/geoip.dat',
  geositeUrl: 'https://cdn.spellbox.io/geo/geosite.dat',
  throughVpnResolvers: const ['https://dns.spellbox.io/dns-query'],
  bypassVpnResolvers: const ['77.88.8.8'],
  fingerprint: null,
  fingerprintChoices: securenetDetails().fingerprintChoices,
);

/// Hands [details] to the body of [providerId] without the stores behind it.
Override detailsOverride(SubscriptionDetails details) =>
    subscriptionDetailsProvider(
      details.subscription.providerId,
    ).overrideWithValue(details);

/// Hands the body of [providerId] what [details] holds, nothing until a test
/// sets it: the details of a store's stream arrive after the screen is drawn.
Override lateDetailsOverride(
  int providerId,
  ValueNotifier<SubscriptionDetails?> details,
) => subscriptionDetailsProvider(providerId).overrideWith((ref) {
  void changed() => ref.invalidateSelf();
  details.addListener(changed);
  ref.onDispose(() => details.removeListener(changed));
  return details.value;
});
