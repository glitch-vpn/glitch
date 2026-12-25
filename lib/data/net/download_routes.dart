// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show PingResult;

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart' show isLocalHost;
import '../db/tables.dart' show ProviderKind, UpdateRouteChoice;
import '../geo/geo_defaults.dart' show isBuiltInGeoAddress;
import '../repositories/config_repository.dart';
import '../repositories/server_group.dart';
import '../repositories/server_selection.dart';
import '../repositories/settings_repository.dart';
import '../repositories/store_failure.dart';
import '../repositories/update_route_resetter.dart';
import '../vpn/engine_support.dart';
import '../vpn/vpn_service.dart';
import 'server_relay_routes.dart';
import 'update_route.dart';
import 'update_routes.dart';

/// The routes a download tries, as the user chose them.
///
/// `directly`, which a person who chose nothing has, is the device's own network
/// and, when that fails, the owner's servers, the best by ping: a provider's
/// address goes through that provider's and the user's through the user's, so a
/// provider's address never reaches another provider's server. A built-in geo address says nothing of the
/// user or of a provider, so any server may carry the user's download of it:
/// theirs first, then the others, none pinged, each download taking up after the
/// servers that failed the one before or answered it with no file. `proxy` is one
/// route and never falls back. `server` goes through the chosen server, or the
/// best of the chosen pool by ping, and tries the next one when a server fails: it
/// carries every download of every owner, and never falls back to a direct one. An
/// address on the user's own network is offered no server under any choice.
///
/// Where [mayDial] is false there is no route at all. The Windows kill switch
/// stops the app's own connections, but the service pings the servers past it.
/// Where [mayPassTunnel] is false no server is pinged or gone through.
class DownloadRoutes extends UpdateRoutes {
  DownloadRoutes({
    required SettingsRepository settings,
    required ConfigRepository configs,
    required UpdateRouteResetter resetter,
    required ServerRelayRoutes relays,
    required VpnService vpn,
    bool Function() mayDial = _always,
    bool Function() mayPassTunnel = _always,
    DateTime Function() now = DateTime.now,
  }) : _settings = settings,
       _configs = configs,
       _resetter = resetter,
       _relays = relays,
       _vpn = vpn,
       _mayDial = mayDial,
       _mayPassTunnel = mayPassTunnel,
       _now = now;

  static bool _always() => true;

  /// The most servers one download goes through before it gives up.
  static const maximumServerAttempts = 3;

  final SettingsRepository _settings;
  final ConfigRepository _configs;
  final UpdateRouteResetter _resetter;
  final ServerRelayRoutes _relays;
  final VpnService _vpn;
  final bool Function() _mayDial;
  final bool Function() _mayPassTunnel;
  final DateTime Function() _now;

  /// The ranking of a pool by ping, kept as long as a relay is, so the downloads
  /// of one refresh measure it once.
  final _rankings = <String, ({DateTime at, Future<List<String>> links})>{};

  /// The ping runs under way, each with what its end completes: whether it was
  /// left to end by itself.
  final _pinging = <StreamSubscription<PingResult>, Completer<bool>>{};

  /// The server a built-in geo download last failed through, empty before any
  /// has.
  var _builtInGeoFailedThrough = '';

  /// The server the last download of each built-in address went through, absent
  /// when it went through none.
  final _builtInGeoWentThrough = <Uri, String>{};

  @override
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url) async* {
    _builtInGeoWentThrough.remove(url);
    final AppPreferences preferences;
    try {
      await _resetter.launched;
      preferences = await _settings.read();
    } on StoreFailure {
      yield const UnusableUpdateRoute();
      return;
    }
    if (!_mayDial()) return;

    switch (preferences.updateRoute) {
      case UpdateRouteChoice.directly:
        yield const DirectUpdates();
        if (!isLocalHost(url.host)) {
          if (owner is UserOwner && isBuiltInGeoAddress(url)) {
            yield* _throughAnyServerInTurn(url, preferences.engineMode);
          } else {
            final owned = await _serversOwnedBy(owner);
            yield* _through(
              await _ranked(owned, preferences),
              preferences.engineMode,
            );
          }
        }
      case UpdateRouteChoice.proxy:
        yield switch (ProxyAddress.parse(preferences.updateProxy ?? '')) {
          Ok(:final value) => ProxiedUpdates(value),
          Err() => const UnusableUpdateRoute(UpdateRouteChoice.proxy),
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
    if (!_mayPassTunnel()) return;
    if (links.isEmpty) {
      yield const UnusableUpdateRoute(UpdateRouteChoice.server);
      return;
    }
    yield* _through(links, preferences.engineMode);
  }

  /// Every saved server, the user's own first, beginning after the one a
  /// download last failed through: servers that cannot reach the address do not
  /// stand in front of the others for ever, and one that carried it stays first.
  Stream<UpdateRoute> _throughAnyServerInTurn(
    Uri url,
    EngineMode engineMode,
  ) async* {
    final groups = await _groups();
    final links =
        {
          ..._linksOf(
            groups.where((group) => group.provider.kind == ProviderKind.manual),
          ),
          ..._linksOf(groups),
        }.toList();
    final start = links.indexOf(_builtInGeoFailedThrough) + 1;
    yield* _through(
      [...links.skip(start), ...links.take(start)],
      engineMode,
      onTaken: (link) => _builtInGeoWentThrough[url] = link,
      onFailed: (link) => _builtInGeoFailedThrough = link,
    );
  }

  @override
  void broughtNoFile(Uri url) {
    if (_builtInGeoWentThrough[url] case final link?) {
      _builtInGeoFailedThrough = link;
    }
  }

  /// A relay per server, the next only when the one before it failed: a route
  /// is asked for again only after its download failed, which is when its relay
  /// stops being handed out.
  Stream<UpdateRoute> _through(
    Iterable<String> links,
    EngineMode engineMode, {
    void Function(String link)? onTaken,
    void Function(String link)? onFailed,
  }) async* {
    for (final link in links.take(maximumServerAttempts)) {
      if (!_mayPassTunnel()) return;
      final route = await _relays.routeThrough(link, engineMode);
      if (!_mayPassTunnel()) return;
      onTaken?.call(link);
      yield route;
      _relays.discard(route);
      onFailed?.call(link);
    }
  }

  Future<List<ProviderWithServers>> _groups() async {
    try {
      return await _configs.loadProviders();
    } on StoreFailure {
      return const [];
    }
  }

  Future<List<String>> _serversOwnedBy(UpdateOwner owner) async => _linksOf(
    (await _groups()).where(
      (group) => switch (owner) {
        ProviderOwner(:final providerId) => group.provider.id == providerId,
        UserOwner() => group.provider.kind == ProviderKind.manual,
      },
    ),
  );

  List<String> _linksOf(Iterable<ProviderWithServers> groups) => [
    for (final group in groups)
      for (final server in group.servers) server.rawLink,
  ];

  /// Ends the pings under way and forgets every ranking, which one cut short
  /// would leave empty for the next download.
  void stopPinging() {
    _rankings.clear();
    for (final MapEntry(key: run, value: ended) in _pinging.entries) {
      run.cancel().ignore();
      ended.complete(false);
    }
    _pinging.clear();
  }

  /// The links that answer, fastest first, then those the core could not measure,
  /// which may answer all the same. None when the core refuses the run.
  Future<List<String>> _ranked(List<String> links, AppPreferences preferences) {
    final distinct = links.toSet().toList();
    if (distinct.isEmpty || !_mayPassTunnel()) return Future.value(const []);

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
    final measured = <PingResult>[];
    final ended = Completer<bool>();
    final run = _vpn
        .measurePings(
          links,
          engine: engineFor(preferences.engineMode),
          probeUrl: preferences.effectiveProbeAddress,
        )
        .listen(
          measured.add,
          onError: (Object _) => ended.complete(false),
          onDone: () => ended.complete(true),
          cancelOnError: true,
        );
    _pinging[run] = ended;
    final whole = await ended.future;
    _pinging.remove(run);
    if (!whole) return const [];
    final alive =
        measured
            .where(
              (ping) =>
                  ping.alive && ping.index >= 0 && ping.index < links.length,
            )
            .toList()
          ..sort(
            (a, b) =>
                a.delayMs != b.delayMs
                    ? a.delayMs.compareTo(b.delayMs)
                    : a.index.compareTo(b.index),
          );
    return [
      for (final ping in alive) links[ping.index],
      for (final ping in measured)
        if (!ping.wasMeasured && ping.index >= 0 && ping.index < links.length)
          links[ping.index],
    ];
  }
}
