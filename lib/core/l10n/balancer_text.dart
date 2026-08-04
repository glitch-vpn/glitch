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
