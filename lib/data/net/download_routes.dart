// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart' show isLocalHost;
import '../db/tables.dart' show ProviderKind, UpdateRouteChoice;
import '../repositories/config_repository.dart';
import '../repositories/server_group.dart';
import '../repositories/server_selection.dart';
import '../repositories/settings_repository.dart';
import '../repositories/store_failure.dart';
import '../repositories/update_route_resetter.dart';
import '../vpn/engine_support.dart';
import '../vpn/routing_plan.dart' show RoutingDepth, routingDepthOf;
import '../vpn/vpn_service.dart';
import 'server_relay_routes.dart';
import 'update_route.dart';
import 'update_routes.dart';

/// The routes a download tries, as the user chose them.
///
/// `directly` is one route; under Standard it is followed by the owner's
/// servers when it does not connect, a provider's through that provider's and
/// the user's through the user's, so a provider's address never reaches another
/// provider's server. `proxy` is one route and never falls back. `server` goes
/// through the chosen server, or the best of the chosen pool by ping, and tries
/// the next one when a server does not connect: it carries every download of
/// every owner, and never falls back to a direct one. An address on the user's
/// own network is offered no server under any choice.
class DownloadRoutes implements UpdateRoutes {
  DownloadRoutes({
    required SettingsRepository settings,
    required ConfigRepository configs,
    required UpdateRouteResetter resetter,
    required ServerRelayRoutes relays,
    required VpnService vpn,
    DateTime Function() now = DateTime.now,
  }) : _settings = settings,
       _configs = configs,
       _resetter = resetter,
       _relays = relays,
       _vpn = vpn,
       _now = now;

  /// The most servers one download goes through before it gives up.
  static const maximumServerAttempts = 3;

  final SettingsRepository _settings;
  final ConfigRepository _configs;
  final UpdateRouteResetter _resetter;
  final ServerRelayRoutes _relays;
  final VpnService _vpn;
  final DateTime Function() _now;

  /// The ranking of a pool by ping, kept as long as a relay is, so the downloads
  /// of one refresh measure it once.
  final _rankings = <String, ({DateTime at, Future<List<String>> links})>{};

  @override
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url) async* {
    final AppPreferences preferences;
    try {
      await _resetter.launched;
      preferences = await _settings.read();
    } on StoreFailure {
      yield const UnusableUpdateRoute();
      return;
    }

    switch (preferences.updateRoute) {
      case UpdateRouteChoice.directly:
        yield const DirectUpdates();
        if (routingDepthOf(preferences) == RoutingDepth.standard &&
            !isLocalHost(url.host)) {
          yield* _throughBest(await _serversOwnedBy(owner), preferences);
        }
      case UpdateRouteChoice.proxy:
        yield switch (ProxyAddress.parse(preferences.updateProxy ?? '')) {
          Ok(:final value) => ProxiedUpdates(value),
          Err() => const UnusableUpdateRoute(),
        };
      case UpdateRouteChoice.server:
        if (isLocalHost(url.host)) {
          yield const UnusableUpdateRoute();
          return;
        }
        yield* _chosen(preferences.updateServer, preferences);
    }
  }

  Stream<UpdateRoute> _chosen(
    ServerSelection? selection,
    AppPreferences preferences,
  ) async* {
    final groups = await _groups();
    final List<String> links;
    switch (selection) {
      case SelectedServer(:final serverId):
        links = [
          for (final group in groups)
            for (final server in group.servers)
              if (server.id == serverId) server.rawLink,
        ];
      case SelectedBalancer(:final group):
        links = await _ranked([
          for (final server
              in serverGroupFor(group, groups)?.servers ?? const [])
            server.rawLink,
        ], preferences);
      case SelectedAllProviders():
        links = await _ranked([
          for (final group in groups)
            for (final server in group.servers) server.rawLink,
        ], preferences);
      case null:
        links = const [];
    }
    if (links.isEmpty) {
      yield const UnusableUpdateRoute();
      return;
    }
    yield* _through(links, preferences.engineMode);
  }

  Stream<UpdateRoute> _throughBest(
    List<String> links,
    AppPreferences preferences,
  ) async* {
    yield* _through(await _ranked(links, preferences), preferences.engineMode);
  }

  /// A relay per server, the next only when the one before it did not connect:
  /// a route is asked for again only after its download failed, which is when
  /// its relay stops being handed out.
  Stream<UpdateRoute> _through(
    List<String> links,
    EngineMode engineMode,
  ) async* {
    for (final link in links.take(maximumServerAttempts)) {
      final route = await _relays.routeThrough(link, engineMode);
      yield route;
      _relays.discard(route);
    }
  }

  Future<List<ProviderWithServers>> _groups() async {
    try {
      return await _configs.loadProviders();
    } on StoreFailure {
      return const [];
    }
  }

  Future<List<String>> _serversOwnedBy(UpdateOwner owner) async => [
    for (final group in await _groups())
      if (switch (owner) {
        ProviderOwner(:final providerId) => group.provider.id == providerId,
        UserOwner() => group.provider.kind == ProviderKind.manual,
      })
        for (final server in group.servers) server.rawLink,
  ];

  /// The links that answer, fastest first. Nothing answers when the core refuses
  /// the run.
  Future<List<String>> _ranked(List<String> links, AppPreferences preferences) {
    final distinct = links.toSet().toList();
    if (distinct.isEmpty) return Future.value(const []);

    final now = _now();
    _rankings.removeWhere(
      (_, ranking) =>
          now.difference(ranking.at) >= ServerRelayRoutes.reuseWindow,
    );
    final key =
        '${preferences.engineMode.name}\n${preferences.effectiveProbeAddress}\n'
        '${distinct.join('\n')}';
    return (_rankings[key] ??= (at: now, links: _rank(distinct, preferences)))
        .links;
  }

  Future<List<String>> _rank(
    List<String> links,
    AppPreferences preferences,
  ) async {
    try {
      switch (await _vpn.measurePings(
        links,
        engine: engineFor(preferences.engineMode),
        probeUrl: preferences.effectiveProbeAddress,
      )) {
        case Ok(:final value):
          final alive =
              value
                  .where(
                    (ping) =>
                        ping.alive &&
                        ping.index >= 0 &&
                        ping.index < links.length,
                  )
                  .toList()
                ..sort(
                  (a, b) =>
                      a.delayMs != b.delayMs
                          ? a.delayMs.compareTo(b.delayMs)
                          : a.index.compareTo(b.index),
                );
          return [for (final ping in alive) links[ping.index]];
        case Err():
          return const [];
      }
    } on Object {
      return const [];
    }
  }
}
