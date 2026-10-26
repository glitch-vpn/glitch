// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../data/repositories/settings_repository.dart';
import '../../data/vpn/engine_support.dart';
import '../../i18n/translations.g.dart';

/// The core names strategies as raw strings and the set differs per engine, so
/// an unknown name renders as itself rather than as a missing translation.
String balancerStrategyText(String? strategy, Translations t) =>
    switch (strategy) {
      null => t.balancer.kDefault,
      'leastping' => t.balancer.leastping,
      'random' => t.balancer.random,
      'roundrobin' => t.balancer.roundrobin,
      'url-test' => t.balancer.urlTest,
      'fallback' => t.balancer.fallback,
      'load-balance' => t.balancer.loadBalance,
      'load-balance-hash' => t.balancer.loadBalanceHash,
      final other => other,
    };

/// The name of the balancer strategy as an Auto row's caption says it: what a
/// connect on [engine], the one the row's pool runs on, runs, that engine's own
/// named when none is chosen.
String autoStrategyText(
  Translations t,
  AppPreferences? preferences,
  VpnEngine engine,
) => balancerStrategyText(
  balancerStrategyRunning(
    engine,
    storedBalancerStrategy(
      engine,
      xray: preferences?.xrayBalancerStrategy,
      mihomo: preferences?.mihomoBalancerStrategy,
    ),
  ),
  t,
);
