// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show PingResult, VpnEngine;
import 'package:glitch_vpn_core/vpn_status_channel.dart' show VpnStatus;

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart' show isLocalHost;
import '../db/app_database.dart' show SavedServer;
import '../db/tables.dart' show ProviderKind, UpdateRouteChoice;
import '../geo/geo_defaults.dart' show isBuiltInGeoAddress;
import '../repositories/active_connection.dart'
    show LiveSavedServer, resolveLiveConnection, storedServersOf;
import '../repositories/config_repository.dart';
import '../repositories/server_group.dart' show sourcesToPool;
import '../repositories/server_selection.dart';
import '../repositories/settings_repository.dart';
import '../repositories/store_failure.dart';
import '../repositories/update_route_resetter.dart';
import '../sources/share_link_server.dart' show carriesPastKillSwitch;
import '../vpn/engine_support.dart';
import '../vpn/vpn_service.dart';
import 'server_relay_routes.dart';
import 'update_route.dart';
import 'update_routes.dart';

/// How the Windows kill switch and the session let a download leave.
enum DownloadsOut {
  /// By the way the person chose and every one after it.
  freely,

  /// Into the tunnel alone: its link is lost, and nothing goes round it.
  intoTunnel,

  /// The switch holds, and the core's service opens relays to encrypted servers
  /// past it.
  throughServers,

  none,
}

/// The routes a download tries, as the user chose them.
///
/// `directly`, which a person who chose nothing has, is the device's own network
/// and, when that fails, the owner's servers: a provider's
/// address goes through that provider's and the user's through the user's, so a
/// provider's address never reaches another provider's server. A built-in geo address says nothing of the
/// user or of a provider, so any server may carry the user's download of it:
/// theirs first, then the others, none pinged, each download taking up after the
/// servers that failed the one before or answered it with no file. `proxy` is one
/// route and never falls back. `server` goes through the chosen server, or
/// through the chosen pool, and tries another when a server fails: it
/// carries every download of every owner, and never falls back to a direct one. An
/// address on the user's own network is offered no server under any choice.
///
/// Of a pool of any size [maximumCandidates] are pinged together, the likeliest
/// to work, and the first that answers is taken: a download needs a server that
/// works, not the best one. When it fails the rest are asked again. Where none
/// answers the next are asked, [maximumAsked] at the most, unless the person is
/// to be asked next. Turns of those never tried alternate with turns of those
/// that gave nothing: a pool whose likeliest servers are blocked is gone through
/// download by download, and one asked without a network, which looks the same,
/// has the servers that work asked again by the second turn. Those never tried
/// go by the last ping. So do the first eight of those that gave nothing, and
/// behind them the longest ago asked come first. A server known to work stands in
/// front of both.
///
/// Each server is pinged and gone through on the engine a connect to it alone
/// would take, and one that no engine allowed here carries is passed over.
///
/// [downloadsOut] is asked before every step. With [DownloadsOut.throughServers]
/// a server counts only where [carriesPastKillSwitch], `proxy` has no route, and
/// `directly` has the provider's own servers where somebody pressed
/// ([ProviderOwner.throughItsServers]).
class DownloadRoutes extends UpdateRoutes {
  DownloadRoutes({
    required SettingsRepository settings,
    required ConfigRepository configs,
    required UpdateRouteResetter resetter,
    required ServerRelayRoutes relays,
    required VpnService vpn,
    DownloadsOut Function() downloadsOut = _freely,
    DateTime Function() now = DateTime.now,
    Stopwatch Function() newStopwatch = Stopwatch.new,
  }) : _settings = settings,
       _configs = configs,
       _resetter = resetter,
       _relays = relays,
       _vpn = vpn,
       _downloadsOut = downloadsOut,
       _now = now,
       _newStopwatch = newStopwatch;

  static DownloadsOut _freely() => DownloadsOut.freely;

  /// The most servers one download goes through before it gives up.
  static const maximumServerAttempts = 3;

  /// The most servers pinged together: the least the core runs at once.
  static const maximumCandidates = 8;

  /// The most servers one download asks where the person is not asked next.
  static const maximumAsked = 6 * maximumCandidates;

  /// How long the pings of one download take in all where the person is not
  /// asked next. The tries of the servers that answer are not counted: each has
  /// the time any download has.
  static const maximumAskingTime = Duration(seconds: 30);

  /// How long one ping run is waited for. The core ends its own sooner.
  static const _runLimit = Duration(seconds: 10);

  final SettingsRepository _settings;
  final ConfigRepository _configs;
  final UpdateRouteResetter _resetter;
  final ServerRelayRoutes _relays;
  final VpnService _vpn;
  final DownloadsOut Function() _downloadsOut;
  final DateTime Function() _now;
  final Stopwatch Function() _newStopwatch;

  /// Which of some candidates answered first, kept as long as a relay is, so the
  /// downloads of one refresh ask them once. A run that found none is kept only
  /// while it is under way: the network may be back by the next press.
  final _firstAnswers = <String, ({DateTime at, Future<_Answer> answer})>{};

  /// The ping runs under way, each with the answer it is to find.
  final _pinging = <StreamSubscription<PingResult>, Completer<_Answer>>{};

  /// The servers that did not answer or failed a download, the longest ago
  /// first, each with how often in a row and when it last did.
  final _gaveNothing = <String, ({int times, DateTime at})>{};

  /// The servers downloads went through, each until it fails one.
  final _carried = <String>{};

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
    final out = _downloadsOut();
    if (out == DownloadsOut.none) return;
    final pastKillSwitch = out == DownloadsOut.throughServers;

    switch (preferences.updateRoute) {
      case UpdateRouteChoice.directly:
        if (pastKillSwitch) {
          if (owner case ProviderOwner(
            :final throughItsServers?,
          ) when !isLocalHost(url.host)) {
            yield* _throughFirstToAnswer(
              await _serversOwnedBy(owner),
              preferences,
              out,
              beforeQuestion: throughItsServers,
            );
          }
          return;
        }
        yield const DirectUpdates();
        if (!isLocalHost(url.host)) {
          if (owner is UserOwner && isBuiltInGeoAddress(url)) {
            yield* _throughAnyServerInTurn(url, preferences.engineMode, out);
          } else {
            yield* _throughFirstToAnswer(
              await _serversOwnedBy(owner),
              preferences,
              out,
            );
          }
        }
      case UpdateRouteChoice.proxy:
        if (pastKillSwitch) return;
        yield switch (ProxyAddress.parse(preferences.updateProxy ?? '')) {
          Ok(:final value) => ProxiedUpdates(value),
          Err() => const UnusableUpdateRoute(UpdateRouteChoice.proxy),
        };
      case UpdateRouteChoice.server:
        if (isLocalHost(url.host)) {
          yield const UnusableUpdateRoute();
          return;
        }
        yield* _chosen(preferences.updateServer, preferences, out);
    }
  }

  Stream<UpdateRoute> _chosen(
    ServerSelection? selection,
    AppPreferences preferences,
    DownloadsOut out,
  ) async* {
    final servers = switch (selection) {
      null => const <SavedServer>[],
      final chosen => _serversOf(storedServersOf(chosen, await _groups())),
    };
    if (!_mayPassTunnel(out)) return;
    final routes =
        selection?.pinnedServerId == null
            ? _throughFirstToAnswer(servers, preferences, out)
            : _through(
              _carrying(servers, out).map((server) => server.rawLink),
              preferences.engineMode,
              out,
            );
    var isAnyTried = false;
    await for (final route in routes) {
      isAnyTried = true;
      yield route;
    }
    if (!isAnyTried && _mayPassTunnel(out)) {
      yield const UnusableUpdateRoute(UpdateRouteChoice.server);
    }
  }

  /// Every saved server [sourcesToPool] takes, the user's own first, beginning
  /// after the one a download last failed through: servers that cannot reach the
  /// address do not stand in front of the others for ever, and one that carried
  /// it stays first.
  Stream<UpdateRoute> _throughAnyServerInTurn(
    Uri url,
    EngineMode engineMode,
    DownloadsOut out,
  ) async* {
    final groups = sourcesToPool(await _groups());
    final own = groups.where(
      (group) => group.provider.kind == ProviderKind.manual,
    );
    final links =
        {
          for (final server in [..._serversOf(own), ..._serversOf(groups)])
            server.rawLink,
        }.toList();
    final start = links.indexOf(_builtInGeoFailedThrough) + 1;
    yield* _through(
      [...links.skip(start), ...links.take(start)],
      engineMode,
      out,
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

  /// Whether a download that began with [out] may go through one more server.
  bool _mayPassTunnel(DownloadsOut out) {
    final now = _downloadsOut();
    return out == DownloadsOut.throughServers
        ? now == out
        : now == DownloadsOut.freely;
  }

  /// A relay per server, the next only when the one before it failed.
  Stream<UpdateRoute> _through(
    Iterable<String> links,
    EngineMode engineMode,
    DownloadsOut out, {
    void Function(String link)? onTaken,
    void Function(String link)? onFailed,
  }) async* {
    final engines = await _vpn.enginesCarrying(links, engineMode);
    for (final link in links
        .where(engines.containsKey)
        .take(maximumServerAttempts)) {
      if (!_mayPassTunnel(out)) return;
      onTaken?.call(link);
      yield* _throughOne(link, engines[link]!, out);
      if (!_mayPassTunnel(out)) return;
      onFailed?.call(link);
    }
  }

  /// The servers that answer a ping first, each asked for only when the one
  /// before it failed. With [beforeQuestion] the person is asked once that time
  /// is over, so pings, relays and connections all go by it.
  Stream<UpdateRoute> _throughFirstToAnswer(
    List<SavedServer> servers,
    AppPreferences preferences,
    DownloadsOut out, {
    ServerSearch? beforeQuestion,
  }) async* {
    if (servers.isEmpty || !_mayPassTunnel(out)) return;
    beforeQuestion?.resume();
    final asking = _newStopwatch();
    Duration timeToAsk() =>
        beforeQuestion?.left ?? maximumAskingTime - asking.elapsed;

    final engines = await _vpn
        .enginesCarrying(
          servers.map((server) => server.rawLink),
          preferences.engineMode,
        )
        .timeout(timeToAsk(), onTimeout: () => const {});
    final turns = await _turnsOf(
      [
        for (final server in servers)
          if (engines.containsKey(server.rawLink)) server,
      ],
      out,
      most: beforeQuestion == null ? maximumAsked : maximumCandidates,
    );
    var triesLeft = maximumServerAttempts;
    for (final (links: candidates, :gaveNothing) in turns) {
      while (candidates.isNotEmpty) {
        final time = timeToAsk();
        if (time <= Duration.zero || !_mayPassTunnel(out)) return;
        final key = _keyOf(candidates, preferences);
        asking.start();
        final answer = await _firstToAnswer(key, [
          for (final link in candidates) (link, engines[link]!),
        ], preferences).timeout(time, onTimeout: () => _noAnswer);
        asking.stop();
        if (answer.isCutShort || !_mayPassTunnel(out)) return;
        final link = answer.link;
        if (link == null) break;

        candidates.remove(link);
        triesLeft--;
        beforeQuestion?.beginTry(
          last:
              triesLeft == 0 ||
              candidates.isEmpty && identical(candidates, turns.last.links),
        );
        _carried.add(link);
        final before = _gaveNothing.remove(link);
        yield* _throughOne(link, engines[link]!, out, search: beforeQuestion);
        _carried.remove(link);
        _firstAnswers.remove(key);
        if (!_mayPassTunnel(out)) return;
        _setBehind(link, times: (before?.times ?? 0) + 1);
        if (triesLeft == 0) return;
        beforeQuestion?.resume();
        // Servers that answer every ping and bring nothing would take all the
        // tries of each download.
        if (gaveNothing && !identical(candidates, turns.last.links)) break;
      }
    }
  }

  /// The route through [link] on [engine]. The stream goes on past a route only when its
  /// download failed, and is cancelled when it came. The service has few relays
  /// to give past the kill switch, so there none is kept for the next download.
  Stream<UpdateRoute> _throughOne(
    String link,
    VpnEngine engine,
    DownloadsOut out, {
    ServerSearch? search,
  }) async* {
    final keepsRelay = out != DownloadsOut.throughServers;
    final opening = _relays.routeThrough(link, engine);
    var isLate = false;
    final route =
        search == null
            ? await opening
            : await opening.timeout(
              search.leftForTry,
              onTimeout: () {
                isLate = true;
                return const UnusableUpdateRoute(UpdateRouteChoice.server);
              },
            );
    if (isLate) {
      unawaited(opening.then((late) => _relays.letGo(late, failed: true)));
    }
    var failed = false;
    try {
      if (!_mayPassTunnel(out)) return;
      yield switch (route) {
        RelayedUpdates(:final proxy) when search != null => RelayedUpdates(
          proxy,
          search: search,
        ),
        _ => route,
      };
      failed = true;
    } finally {
      _relays.letGo(route, failed: failed, kept: keepsRelay);
    }
  }

  Future<List<ProviderWithServers>> _groups() async {
    try {
      return await _configs.loadProviders();
    } on StoreFailure {
      return const [];
    }
  }

  Future<List<SavedServer>> _serversOwnedBy(UpdateOwner owner) async =>
      _serversOf(
        sourcesToPool(
          (await _groups())
              .where(
                (group) => switch (owner) {
                  ProviderOwner(:final providerId) =>
                    group.provider.id == providerId,
                  UserOwner() => group.provider.kind == ProviderKind.manual,
                },
              )
              .toList(),
        ),
      );

  List<SavedServer> _serversOf(Iterable<ProviderWithServers> groups) => [
    for (final group in groups) ...group.servers,
  ];

  Iterable<SavedServer> _carrying(
    Iterable<SavedServer> servers,
    DownloadsOut out,
  ) =>
      out == DownloadsOut.throughServers
          ? servers.where(
            (server) => carriesPastKillSwitch(server.protocol, server.rawLink),
          )
          : servers;

  /// The links of [servers] to ask, [maximumCandidates] at a time and [most] in
  /// all. The two kinds of turn alternate, those not tried first. They go in the
  /// order of [likeliestServersFirst], and those that gave nothing only for their
  /// first turn, since ones blocked for good would stand in front of the rest
  /// every time: the longest ago asked follow. The kinds share no turn: the first
  /// that answers is taken, and that could be one that answers every ping and
  /// brings no download.
  /// Where [most] is one turn, the downloads alternate.
  Future<List<_Turn>> _turnsOf(
    List<SavedServer> servers,
    DownloadsOut out, {
    required int most,
  }) async {
    final connectedTo = await _connectedTo();
    final selected = await _selectedLink();
    final byLink = <String, SavedServer>{};
    for (final server in likeliestServersFirst(
      servers,
      isUsedLast:
          (server) =>
              _carried.contains(server.rawLink) ||
              server.rawLink == connectedTo ||
              server.rawLink == selected,
    )) {
      byLink.putIfAbsent(server.rawLink, () => server);
    }
    List<String> asked(Iterable<String> links) => [
      for (final server in _carrying(
        links.map((link) => byLink[link]!),
        out,
      ).take(most))
        server.rawLink,
    ];

    final known = {
      for (final MapEntry(key: link, value: server) in byLink.entries)
        if (link == connectedTo || _isKnownToWork(server)) link,
    };
    Iterable<String> untried() =>
        byLink.keys.where((link) => !_gaveNothing.containsKey(link));
    if (asked(untried()).isEmpty) {
      // All had their turn, so they begin anew.
      byLink.keys.forEach(_gaveNothing.remove);
    }
    bool isBehind(String link) =>
        _gaveNothing.containsKey(link) && !known.contains(link);
    final front = asked(byLink.keys.whereNot(isBehind));
    final silent = byLink.keys.where(isBehind);
    final behind = asked({
      ...asked(silent).take(maximumCandidates),
      ..._gaveNothing.keys.where(silent.toSet().contains),
    });

    // Of a pool that has some behind, the last to give nothing tells which kind
    // was asked last.
    final isBehindNext =
        most <= maximumCandidates &&
        asked(known).isEmpty &&
        behind.isNotEmpty &&
        _gaveNothing.entries
                .lastWhere((entry) => byLink.containsKey(entry.key))
                .value
                .times ==
            1;
    List<_Turn> turnsOf(List<String> links, {required bool gaveNothing}) => [
      for (final turn in links.slices(maximumCandidates))
        (links: turn, gaveNothing: gaveNothing),
    ];
    final kinds = [
      turnsOf(front, gaveNothing: false),
      turnsOf(behind, gaveNothing: true),
    ];
    final turns = <_Turn>[];
    var left = most;
    for (var round = 0; round * maximumCandidates < most; round++) {
      for (final kind in isBehindNext ? kinds.reversed : kinds) {
        if (left == 0 || round >= kind.length) continue;
        final (:links, :gaveNothing) = kind[round];
        turns.add((links: links.take(left).toList(), gaveNothing: gaveNothing));
        left -= turns.last.links.length;
      }
    }
    return turns;
  }

  /// Whether [server] brought a download or answered a ping after it last gave
  /// nothing. One that carried is known still after one silence, which a missing
  /// network explains.
  bool _isKnownToWork(SavedServer server) {
    final carried = _carried.contains(server.rawLink);
    final silence = _gaveNothing[server.rawLink];
    if (silence == null) return carried;
    return carried && silence.times == 1 ||
        server.alive == true &&
            (server.lastPingAt?.isAfter(silence.at) ?? false);
  }

  /// The link of the server chosen for the VPN, null where a group is or none.
  /// Another subscription may hold the same link in a row of its own.
  Future<String?> _selectedLink() async {
    try {
      final selection = await _settings.readSelection();
      if (selection?.pinnedServerId == null) return null;
      return _serversOf(
        storedServersOf(selection!, await _groups()),
      ).firstOrNull?.rawLink;
    } on StoreFailure {
      return null;
    }
  }

  /// The link of the server the running session is on, null where there is none
  /// or the core names none.
  Future<String?> _connectedTo() async {
    if (_vpn.status.status != VpnStatus.connected) return null;
    try {
      final live = resolveLiveConnection(
        _vpn.serverSelection,
        await _settings.readConnectedServerIds(),
        await _groups(),
      );
      return live is LiveSavedServer ? live.server.rawLink : null;
    } on StoreFailure {
      return null;
    }
  }

  void _setBehind(String link, {required int times}) {
    _gaveNothing
      ..remove(link)
      ..[link] = (times: times, at: _now());
  }

  /// Ends the pings under way and forgets what every earlier run found: one cut
  /// short would leave the next download without a server.
  void stopPinging() {
    _firstAnswers.clear();
    for (final MapEntry(key: run, value: found) in _pinging.entries) {
      run.cancel().ignore();
      if (!found.isCompleted) found.complete(_cutShort);
    }
    _pinging.clear();
  }

  String _keyOf(List<String> links, AppPreferences preferences) => [
    preferences.engineMode.name,
    preferences.effectiveProbeAddress,
    ...[...links]..sort(),
  ].join('\n');

  Future<_Answer> _firstToAnswer(
    String key,
    List<_CarriedLink> servers,
    AppPreferences preferences,
  ) {
    final now = _now();
    _firstAnswers.removeWhere(
      (_, known) => now.difference(known.at) >= ServerRelayRoutes.reuseWindow,
    );
    if (_firstAnswers[key] case final known?) return known.answer;

    final run = _ask(servers, preferences);
    _firstAnswers[key] = (at: now, answer: run);
    unawaited(
      run.then((answer) {
        if (answer.link == null && identical(_firstAnswers[key]?.answer, run)) {
          _firstAnswers.remove(key);
        }
      }),
    );
    return run;
  }

  /// Pings [servers] together and ends the pings with the first that answers. Where
  /// none does, one the core could not measure may answer all the same. Where
  /// there is neither, all of them gave nothing.
  Future<_Answer> _ask(
    List<_CarriedLink> servers,
    AppPreferences preferences,
  ) async {
    final found = Completer<_Answer>();
    var fallback = _noAnswer;
    void settle(_Answer answer) {
      if (!found.isCompleted) found.complete(answer);
    }

    final run = _vpn
        .measurePingsOnEngines(
          servers,
          probeUrl: preferences.effectiveProbeAddress,
        )
        .listen(
          (ping) {
            if (ping.index < 0 || ping.index >= servers.length) return;
            final answer = (link: servers[ping.index].$1, isCutShort: false);
            if (ping.alive) {
              settle(answer);
            } else if (!ping.wasMeasured && fallback.link == null) {
              fallback = answer;
            }
          },
          onError: (Object _) => settle(_cutShort),
          onDone: () => settle(fallback),
          cancelOnError: true,
        );
    _pinging[run] = found;
    final limit = Timer(_runLimit, () => settle(fallback));
    final answer = await found.future;
    limit.cancel();
    if (_pinging.remove(run) != null) run.cancel().ignore();
    if (answer == _noAnswer) {
      for (final (link, _) in servers) {
        _setBehind(link, times: (_gaveNothing[link]?.times ?? 0) + 1);
      }
    }
    return answer;
  }
}

/// A server's link and the engine that carries it.
typedef _CarriedLink = (String link, VpnEngine engine);

/// Servers pinged together, and whether they gave nothing the last time.
typedef _Turn = ({List<String> links, bool gaveNothing});

/// What a ping run found: the server to go through, or none. One that was
/// stopped or refused says nothing of its servers.
typedef _Answer = ({String? link, bool isCutShort});

const _Answer _noAnswer = (link: null, isCutShort: false);
const _Answer _cutShort = (link: null, isCutShort: true);

/// [servers] with the likeliest to work first: the ones used last, then those
/// that answered their last ping, the fastest first, then the rest, those that
/// failed it behind those never asked. Within each, a server of a host not yet
/// named goes before another of one that is: what closes a host closes all its
/// servers.
@visibleForTesting
List<SavedServer> likeliestServersFirst(
  Iterable<SavedServer> servers, {
  required bool Function(SavedServer server) isUsedLast,
}) {
  final used = <SavedServer>[];
  final answered = <SavedServer>[];
  final unknown = <SavedServer>[];
  final failed = <SavedServer>[];
  for (final server in servers) {
    final group =
        isUsedLast(server)
            ? used
            : switch (server.alive) {
              true => answered,
              null => unknown,
              false => failed,
            };
    group.add(server);
  }
  answered.sort((a, b) => (a.lastPingMs ?? 0).compareTo(b.lastPingMs ?? 0));

  final named = <String, int>{};
  List<SavedServer> byHost(Iterable<SavedServer> group) {
    final turns = <int, List<SavedServer>>{};
    for (final server in group) {
      final turn = named.update(server.host, (n) => n + 1, ifAbsent: () => 0);
      (turns[turn] ??= []).add(server);
    }
    return [for (final turn in turns.keys.toList()..sort()) ...turns[turn]!];
  }

  return [
    ...byHost(used),
    ...byHost(answered),
    ...byHost(unknown.followedBy(failed)),
  ];
}
