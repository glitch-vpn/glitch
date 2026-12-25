// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/vpn/installed_apps_source.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/session_routing.dart';
import 'package:glitch/features/settings/application/held_routing_change.dart';

const applies = 'Applies';

/// [applies] that no press brought just now.
const appliesLate = 'Applies, late';

const dismissed = 'dismissed';

/// What the notice was asked to do, in order.
class SaidNotices implements HeldRoutingNotice {
  final List<String> said = [];

  @override
  void show({required bool late}) => said.add(late ? appliesLate : applies);

  @override
  void dismiss() => said.add(dismissed);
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
}) async => SessionRouting(
  scope: scope,
  digest: routingDigest(
    groups: await withoutIdleAppRules(
      await container.read(ruleRepositoryProvider).loadGroups(),
      container.read(installedAppsSourceProvider),
    ),
    scope: scope,
    preferences: await container.read(settingsRepositoryProvider).read(),
    runs: reachesNextSession,
  ),
);

/// A session on [scope] starts, takes the routing as the store holds it, and is
/// confirmed. The core's status stays the test's to report.
Future<void> startSession(
  ProviderContainer container, {
  ServerScope scope = const ProviderServers(1),
  List<int> servers = const [1],
}) async {
  final active = container.read(activeConnectionProvider);
  await active.started(
    servers,
    routing: await routingNow(container, scope: scope),
  );
  active.settled();
}
