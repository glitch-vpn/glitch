// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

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

/// The name of the app's one balancer strategy as an Auto row's caption says
/// it: what a connect runs, the engine's own named when none is chosen.
String autoStrategyText(Translations t, AppPreferences? preferences) =>
    balancerStrategyText(
      balancerStrategyRunning(
        preferences?.engineMode ?? EngineMode.auto,
        preferences?.balancerStrategy,
      ),
      t,
    );
