// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/device_network.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/subscription_details.dart';
import 'package:glitch/features/home/presentation/tv/tv_focus_hub.dart';
import 'package:glitch/i18n/translations.g.dart';

import 'fixtures.dart';
import 'home_harness.dart';
import 'no_servers_store.dart';
import 'pump_screen.dart';
import 'tv_harness.dart';

// What a provider tile's options and a subscription's Details are driven
// through (TV55 to TV57, TV63 to TV65): Example VPN and SecureNet as
// subscriptions held by the store, so Delete and Interval write for real.

const exampleRoutingUrl = 'https://panel.glitch.example/api/v2/routing/default';
const exampleGeoipUrl =
    'https://github.com/glitch-vpn/geo/releases/latest/download/geoip.dat';
const exampleGeositeUrl =
    'https://github.com/glitch-vpn/geo/releases/latest/download/geosite.dat';

final exampleTileSpot =
    TvSpot(TvZone.tile, const ProviderGroupKey(2)).toString();
final secureNetTileSpot =
    TvSpot(TvZone.tile, const ProviderGroupKey(3)).toString();

class TvProviders {
  TvProviders(this.store, this.groups);

  final AppDatabase store;
  final StreamController<List<ProviderWithServers>> groups;

  /// What the store holds once a provider has gone: the groups the shelf reads.
  Future<void> without(int providerId, List<ProviderWithServers> shown) async =>
      groups.add([
        for (final group in shown)
          if (group.provider.id != providerId) group,
      ]);
}

/// Home with Example VPN (provider 2), SecureNet (3) and, unless [withOwn] is
/// false, the user's own servers. Updates answer through
/// `CountingRefresh`, which the caller resets.
Future<TvProviders> pumpTvProviders(
  WidgetTester tester, {
  ThemeVariant variant = ThemeVariant.dark,
  bool withOwn = true,
  NoServersStore? rows,
  DeviceNetwork network = const UnknownDeviceNetwork(),
  SubscriptionState state = SubscriptionState.ok,
}) async {
  final store = inMemoryStore();
  for (final (id, name) in [(2, 'Example VPN'), (3, 'SecureNet VPN')]) {
    await store
        .into(store.providers)
        .insert(
          ProvidersCompanion.insert(
            id: Value(id),
            name: name,
            kind: ProviderKind.subscription,
          ),
        );
    await store
        .into(store.subscriptions)
        .insert(
          SubscriptionsCompanion.insert(
            providerId: Value(id),
            url: 'https://panel.glitch.example/sub/$id-made-up',
          ),
        );
  }
  final groups = StreamController<List<ProviderWithServers>>();
  addTearDown(groups.close);
  groups.add([...homeGroups().take(withOwn ? 3 : 2)]);
  await pumpHomeOver(
    tester,
    groupsStream: groups.stream,
    selection: null,
    variant: variant,
    db: store,
    noServersStore: rows,
    network: network,
    subscriptions: {
      2: subscriptionWithProvider(
        providerId: 2,
        state: state,
        providerName: 'Example VPN',
        subscriptionHost: 'panel.glitch.example',
        lastSuccessAt: DateTime(2026, 8, 26, 8, 40),
        autoroutingUrl: exampleRoutingUrl,
        supportUrl: 'https://glitch.example/support',
        webPageUrl: 'https://glitch.example/account',
      ),
      3: subscriptionWithProvider(
        providerId: 3,
        providerName: 'SecureNet VPN',
        lastSuccessAt: DateTime(2026, 8, 26, 8, 40),
      ),
    },
    extraOverrides: [
      homeControllerProvider.overrideWith(CountingRefresh.new),
      ruleGroupsProvider.overrideWith(
        (ref) => Stream.value([
          ruleGroupWithRules(
            provider: true,
            providerId: 2,
            geoipUrl: exampleGeoipUrl,
            geositeUrl: exampleGeositeUrl,
            dnsServers: '["https://dns.glitch.example/dns-query"]',
            dnsDirectServers: '["77.88.8.8"]',
          ),
        ]),
      ),
    ],
  );
  return TvProviders(store, groups);
}

/// The D-pad on the tile at [spot], walked to along the shelf.
Future<void> focusTile(WidgetTester tester, String spot) async {
  for (var step = 0; step < 20 && focusedSpot() != spot; step++) {
    await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
  }
  expect(focusedSpot(), spot);
  await settleTv(tester);
}

/// Details chosen from the Example VPN tile's menu, and the frames its screen
/// takes to open.
Future<void> openGlitchDetails(WidgetTester tester) async {
  await focusTile(tester, exampleTileSpot);
  await openTileMenu(tester);
  await chooseInMenu(tester, AppLocale.en.translations.serverSelection.details);
  await pumpFrames(tester, frames: 12);
}

/// A long OK on the tile the D-pad stands on, released: its menu is open.
Future<void> openTileMenu(WidgetTester tester) async {
  await holdOk(tester);
  await releaseOk(tester);
}
