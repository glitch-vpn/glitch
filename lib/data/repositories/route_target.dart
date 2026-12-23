// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart' show listEquals;

import '../db/tables.dart';

/// One server of a chain. [serverId] is null once the server is gone, and in a
/// [RouteTarget.namedChain]; [label] is what the server was called when it was
/// chosen, or the name a profile gave.
class RouteHop {
  const RouteHop({required this.serverId, required this.label});

  final int? serverId;
  final String label;

  @override
  bool operator ==(Object other) =>
      other is RouteHop && other.serverId == serverId && other.label == label;

  @override
  int get hashCode => Object.hash(serverId, label);
}

/// What a `route` rule names, as stored. A reference that is null names a row
/// that was deleted: the target is [isMissing] and the connect blocks what the
/// rule matches.
class RouteTarget {
  const RouteTarget._({
    required this.kind,
    this.serverId,
    this.providerId,
    this.name = '',
    this.hops = const [],
  });

  const RouteTarget.server({required int? serverId, required String name})
    : this._(kind: RuleTargetKind.server, serverId: serverId, name: name);

  const RouteTarget.group({required int? providerId, required String name})
    : this._(kind: RuleTargetKind.group, providerId: providerId, name: name);

  const RouteTarget.chain(List<RouteHop> hops)
    : this._(kind: RuleTargetKind.chain, hops: hops);

  /// A chain of servers a provider's routing profile named, each looked up among
  /// that provider's servers by its name.
  RouteTarget.namedChain({
    required int? providerId,
    required List<String> names,
  }) : this._(
         kind: RuleTargetKind.chain,
         providerId: providerId,
         hops: [
           for (final name in names) RouteHop(serverId: null, label: name),
         ],
       );

  /// A server a provider's routing profile named, looked up among that
  /// provider's servers by [name].
  const RouteTarget.providerName({
    required int? providerId,
    required String name,
  }) : this._(
         kind: RuleTargetKind.providerName,
         providerId: providerId,
         name: name,
       );

  final RuleTargetKind kind;
  final int? serverId;
  final int? providerId;
  final String name;
  final List<RouteHop> hops;

  bool get isNamedChain => kind == RuleTargetKind.chain && providerId != null;

  /// Whether a stored reference was lost. A name no server answers to, or a
  /// group left with no servers, is only known at connect.
  bool get isMissing => switch (kind) {
    RuleTargetKind.server => serverId == null,
    RuleTargetKind.group || RuleTargetKind.providerName => providerId == null,
    RuleTargetKind.chain =>
      !isNamedChain && hops.any((hop) => hop.serverId == null),
  };

  /// Whether the target can be stored: a chain of two or three distinct
  /// servers or names, every other kind naming what it points at.
  bool get isWellFormed => switch (kind) {
    RuleTargetKind.server => serverId != null,
    RuleTargetKind.group => providerId != null,
    RuleTargetKind.providerName => providerId != null && name.trim().isNotEmpty,
    RuleTargetKind.chain =>
      hops.length >= minChainHops &&
          hops.length <= maxChainHops &&
          (isNamedChain
              ? hops.every((hop) => hop.label.trim().isNotEmpty) &&
                  hops.map((hop) => hop.label).toSet().length == hops.length
              : hops.every((hop) => hop.serverId != null) &&
                  hops.map((hop) => hop.serverId).toSet().length ==
                      hops.length),
  };

  @override
  bool operator ==(Object other) =>
      other is RouteTarget &&
      other.kind == kind &&
      other.serverId == serverId &&
      other.providerId == providerId &&
      other.name == name &&
      listEquals(other.hops, hops);

  @override
  int get hashCode =>
      Object.hash(kind, serverId, providerId, name, Object.hashAll(hops));
}
