// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/vpn/installed_apps_source.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/session_routing.dart';
import 'package:glitch/data/vpn/vpn_service.dart'
    show ConnectFailure, TunnelSetupFailed;
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch/features/settings/application/routing_reconnect.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

/// The reconnects the app asked for by itself, and what came of them.
class ReconnectsAsked implements HeldRoutingHost {
  ReconnectsAsked({this.rest = Duration.zero});

  /// How long the store rests after a write; null leaves the app's own time.
  final Duration? rest;

  int count = 0;

  /// Whether each was one that may cost no rule.
  final List<bool> keptRules = [];

  final List<ConnectFailure> failures = [];

  /// What each is answered. A refusal leaves the session as it was, and the app
  /// asks once for each change.
  Future<Result<void, ConnectFailure>?> Function() answer =
      () async => const Err(TunnelSetupFailed());

  @override
  bool handAtWork = false;

  @override
  void report(ConnectFailure failure) => failures.add(failure);

  /// Counts the asks.
  List<Override> get overrides => [
    if (rest case final rest?) changesRestProvider.overrideWithValue(rest),
    routingReconnectProvider.overrideWithValue(({bool keepsRules = false}) {
      count++;
      keptRules.add(keepsRules);
      return answer();
    }),
  ];
}

/// A device that has [packages].
class DeviceWithApps extends InstalledAppsSource {
  DeviceWithApps(this.packages);

  final Set<String> packages;

  @override
  Future<Result<Set<String>, InstalledAppsFailure>> installedPackages(
    Set<String> names,
  ) async => Ok(packages.intersection(names));
}

/// What a connect on [scope] would take of the routing now.
Future<SessionRouting> routingNow(
  ProviderContainer container, {
  ServerScope scope = const ProviderServers(1),
  List<int> servers = const [1],
  VpnEngine? engine,
}) async => SessionRouting(
  scope: scope,
  digest: routingDigest(
    groups: await withoutIdleAppRules(
      await container.read(ruleRepositoryProvider).loadGroups(),
      container.read(installedAppsSourceProvider),
    ),
    scope: scope,
    preferences: await container.read(settingsRepositoryProvider).read(),
    providers: await container.read(configRepositoryProvider).loadProviders(),
    serverIds: servers,
    mode: ConnectionMode.vpn,
    engine: engine,
    runs: reachesNextSession,
  ),
);

/// A session on [scope] starts, takes the routing as the store holds it, and is
/// confirmed. The core's status stays the test's to report.
Future<void> startSession(
  ProviderContainer container, {
  ServerScope scope = const ProviderServers(1),
  List<int> servers = const [1],
  ServerSelection? selection,
}) async {
  final active = container.read(activeConnectionProvider);
  await active.started(
    servers,
    selection: selection,
    routing: await routingNow(container, scope: scope, servers: servers),
  );
  active.settled();
}
