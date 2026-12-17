// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:collection/collection.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../core/result.dart';
import '../repositories/stored_configs.dart'
    show nextStoredConfigPortion, storedConfigPortion;
import '../sources/parsed_server.dart';

/// The core check yielded no complete set of verdicts for the batch.
final class LinkCheckRefused implements Exception {
  const LinkCheckRefused();
}

/// How long one batch may take. Past this the check is refused and dropped
/// from the in-flight set, so a later check can ask again.
const linkCheckTimeout = Duration(seconds: 15);

typedef LinkCheckBatch =
    Future<Result<List<LinkCheckResult>, LinkCheckRefused>> Function(
      List<String> links, {
      String fingerprint,
    });

/// The uTLS fingerprint [engine] accepts when a session asks for [wanted]:
/// [wanted] when [engine] lists it, empty otherwise so the link's own
/// stands.
String effectiveFingerprintFor(VpnEngine engine, String? wanted) {
  final name = wanted ?? '';
  return name.isNotEmpty && fingerprintsFor(engine).contains(name) ? name : '';
}

/// The distinct per-engine fingerprints the core must judge a link under when a
/// session asks for any of [wanted].
Set<String> effectiveFingerprintsFor(Iterable<String?> wanted) => {
  for (final name in wanted)
    for (final engine in VpnEngine.values)
      effectiveFingerprintFor(engine, name),
};

/// The core's per-engine verdicts for links, keyed by `(rawLink, fingerprint)`
/// where an empty fingerprint means the link's own stands.
class LinkVerdicts {
  const LinkVerdicts._(this._entries);

  static const empty = LinkVerdicts._({});

  factory LinkVerdicts.of(Map<(String, String), LinkCheckResult> entries) =>
      LinkVerdicts._(Map.unmodifiable(entries));

  final Map<(String, String), LinkCheckResult> _entries;

  /// The verdict of [engine] for [rawLink] under a pool's [fingerprint],
  /// reading only the fingerprint [engine] itself accepts. Null until the core
  /// has answered for that `(rawLink, fingerprint)`.
  LinkEngineVerdict? verdictOf(
    VpnEngine engine,
    String rawLink, {
    String? fingerprint,
  }) {
    final effective = effectiveFingerprintFor(engine, fingerprint);
    final result = _entries[(rawLink, effective)];
    if (result == null) return null;
    return switch (engine) {
      VpnEngine.xray => result.xray,
      VpnEngine.mihomo => result.mihomo,
    };
  }

  /// Whether [engine] carries [rawLink] in a single-outbound build under
  /// [fingerprint]; null until the core has answered.
  bool? carries(VpnEngine engine, String rawLink, {String? fingerprint}) =>
      verdictOf(engine, rawLink, fingerprint: fingerprint)?.carried;

  /// Whether [engine] carries [rawLink] as a hop after the first in a chain;
  /// null until the core has answered. Named hops keep the link's own
  /// fingerprint, so this reads `laterHop` apart from `carried`.
  bool? carriesLaterHop(
    VpnEngine engine,
    String rawLink, {
    String? fingerprint,
  }) => verdictOf(engine, rawLink, fingerprint: fingerprint)?.laterHop;
}

/// Builds the `(fingerprint -> links)` batches a connect must have answered
/// before choosing an engine and resolving routes: [pool] links under each
/// engine's accepted form of [wantedFingerprint], and [routeTargets] under the
/// link's own fingerprint (neither engine applies the session fingerprint to
/// named route targets).
Map<String, Set<String>> verdictBatchesForConnect({
  required List<ParsedServer> pool,
  List<ParsedServer> routeTargets = const [],
  String? wantedFingerprint,
}) {
  final batches = <String, Set<String>>{};
  if (pool.isNotEmpty) {
    final poolLinks = {for (final server in pool) server.rawLink};
    for (final fingerprint in effectiveFingerprintsFor([wantedFingerprint])) {
      batches.putIfAbsent(fingerprint, () => <String>{}).addAll(poolLinks);
    }
  }
  if (routeTargets.isNotEmpty) {
    batches.putIfAbsent('', () => <String>{}).addAll([
      for (final server in routeTargets) server.rawLink,
    ]);
  }
  return batches;
}

/// In-memory cache of the core's verdicts for this process, keyed by
/// `(link, fingerprint)`. Batches uncached links per fingerprint, shares
/// in-flight checks across overlapping callers, and never caches a failure.
class LinkVerdictCache {
  LinkVerdictCache(this._check);

  final LinkCheckBatch _check;
  final _cache = <(String, String), LinkCheckResult>{};
  final _inFlight =
      <(String, String), Future<Result<void, LinkCheckRefused>>>{};
  final _cached = StreamController<void>.broadcast();

  LinkVerdicts get snapshot => LinkVerdicts.of(_cache);

  /// Fires when a batch has been stored, including one a connect asked for.
  Stream<void> get onCached => _cached.stream;

  /// Ensures verdicts are cached for every link of [links] under each engine's
  /// accepted form of [fingerprints].
  Future<Result<LinkVerdicts, LinkCheckRefused>> ensure(
    Iterable<String> links, {
    Iterable<String?> fingerprints = const [null],
  }) {
    final distinct = links.toSet();
    if (distinct.isEmpty) return Future.value(Ok(snapshot));
    return ensureBatches({
      for (final fingerprint in effectiveFingerprintsFor(fingerprints))
        fingerprint: distinct,
    });
  }

  /// Ensures verdicts are cached for every `(link, fingerprint)` in
  /// [linksByFingerprint], asking the core in one batch per fingerprint for the
  /// pairs not already cached or in flight.
  Future<Result<LinkVerdicts, LinkCheckRefused>> ensureBatches(
    Map<String, Set<String>> linksByFingerprint,
  ) async {
    final pending = <Future<Result<void, LinkCheckRefused>>>{};
    for (final MapEntry(key: fingerprint, value: links)
        in linksByFingerprint.entries) {
      final missing = <String>[];
      for (final link in links) {
        final key = (link, fingerprint);
        if (_cache.containsKey(key)) continue;
        final running = _inFlight[key];
        if (running != null) {
          pending.add(running);
        } else {
          missing.add(link);
        }
      }
      if (missing.isNotEmpty) pending.add(_startBatch(missing, fingerprint));
    }

    for (final outcome in await Future.wait(pending)) {
      if (outcome case Err(:final failure)) return Err(failure);
    }
    return Ok(snapshot);
  }

  /// The future is recorded before the check runs, so a check that throws as
  /// it is called still leaves the in-flight set in its own finally.
  Future<Result<void, LinkCheckRefused>> _startBatch(
    List<String> links,
    String fingerprint,
  ) {
    final flight = Completer<Result<void, LinkCheckRefused>>();
    for (final link in links) {
      _inFlight[(link, fingerprint)] = flight.future;
    }
    unawaited(_fetchBatch(links, fingerprint, flight));
    return flight.future;
  }

  Future<void> _fetchBatch(
    List<String> links,
    String fingerprint,
    Completer<Result<void, LinkCheckRefused>> flight,
  ) async {
    try {
      final results = <LinkCheckResult>[];
      for (final portion in links.slices(storedConfigPortion)) {
        final checked = await _check(
          portion,
          fingerprint: fingerprint,
        ).timeout(linkCheckTimeout);
        switch (checked) {
          case Ok(:final value) when value.length == portion.length:
            results.addAll(value);
          case Ok():
            flight.complete(const Err(LinkCheckRefused()));
            return;
          case Err(:final failure):
            flight.complete(Err(failure));
            return;
        }
        if (links.length > storedConfigPortion) await nextStoredConfigPortion();
      }
      for (var index = 0; index < links.length; index++) {
        _cache[(links[index], fingerprint)] = results[index];
      }
      if (!_cached.isClosed) _cached.add(null);
      flight.complete(const Ok(null));
    } on Object {
      if (!flight.isCompleted) {
        flight.complete(const Err(LinkCheckRefused()));
      }
    } finally {
      for (final link in links) {
        _inFlight.remove((link, fingerprint));
      }
    }
  }
}

/// The links to judge under each fingerprint, equal when those pairs match.
/// [Map] equality is identity, and a provider notifies on that.
class LinkCheckBatches {
  LinkCheckBatches(Map<String, Set<String>> byFingerprint)
    : byFingerprint = {
        for (final MapEntry(:key, :value) in byFingerprint.entries)
          key: Set.unmodifiable(value),
      };

  final Map<String, Set<String>> byFingerprint;

  /// [Set]'s own `==` is identity, so the batches compare by the links they hold.
  static const _equality = MapEquality<String, Set<String>>(
    values: SetEquality<String>(),
  );

  bool get isEmpty => byFingerprint.isEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LinkCheckBatches &&
          _equality.equals(byFingerprint, other.byFingerprint);

  @override
  int get hashCode => _equality.hash(byFingerprint);
}
