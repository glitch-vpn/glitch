// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import 'route_targets.dart';

/// The Logs screen's level control. [verbosity] is what the core's
/// `setLogsVerbosity` takes.
enum LogLevelChoice {
  off(-1),
  errors(0),
  info(1),
  debug(2);

  const LogLevelChoice(this.verbosity);

  final int verbosity;
}

/// Where the core sent one connection, in the app's own terms.
sealed class RouteOutcome {
  const RouteOutcome();
}

/// The session's pool. [poolIndex] is the pool's balancer member when the
/// engine names one (xray `proxy-N`), else null.
final class ProxyOutcome extends RouteOutcome {
  const ProxyOutcome(this.poolIndex);

  final int? poolIndex;
}

final class DirectOutcome extends RouteOutcome {
  const DirectOutcome();
}

final class BlockOutcome extends RouteOutcome {
  const BlockOutcome();
}

/// A server, group or chain a rule named. [coreId] is the id `resolveRoutes`
/// handed the core (`s12`, `g3`, `n7`, `c9`).
final class NamedTargetOutcome extends RouteOutcome {
  const NamedTargetOutcome(this.coreId);

  final String coreId;
}

/// A tag of the core's own plumbing (`exitecho`, `dns-out`), or one this app
/// does not know.
final class InternalOutcome extends RouteOutcome {
  const InternalOutcome(this.tag);

  final String tag;
}

final _poolTag = RegExp(r'^proxy(?:-(\d+))?$');
final _mihomoRoute = RegExp(r'^([^\[\]]+)\[(.*)\]$');

/// Reads [VpnConnEvent.outbound] in either engine's spelling: xray's tags
/// (`proxy`, `proxy-N`, `direct`, `block`, `rt-s5`, ...) and mihomo's
/// `GROUP[leaf]`, `DIRECT`, `REJECT`.
RouteOutcome routeOutcomeOf(VpnConnEvent event) {
  final tag = event.outbound.trim();
  if (tag.isEmpty) {
    return event.status == 'rejected'
        ? const BlockOutcome()
        : const InternalOutcome('');
  }
  switch (tag.toLowerCase()) {
    case 'direct':
      return const DirectOutcome();
    case 'block' || 'reject' || 'reject-drop':
      return const BlockOutcome();
  }
  final pool = _poolTag.firstMatch(tag);
  if (pool != null) return ProxyOutcome(int.tryParse(pool.group(1) ?? ''));
  final named = routeIdOfOutboundTag(tag);
  if (named != null) return NamedTargetOutcome(named);
  if (internalOutboundTags.contains(tag)) return InternalOutcome(tag);

  final mihomo = _mihomoRoute.firstMatch(tag);
  if (mihomo != null) {
    final group = mihomo.group(1)!;
    if (isRouteId(group)) return NamedTargetOutcome(group);
    final leaf = _poolTag.firstMatch(mihomo.group(2)!);
    return ProxyOutcome(int.tryParse(leaf?.group(1) ?? ''));
  }
  if (isRouteId(tag)) return NamedTargetOutcome(tag);
  return InternalOutcome(tag);
}

/// How the core said a start was refused.
enum EngineRefusalKind {
  invalidOptions,
  invalidConfig,
  startFailed,
  coreConflict,
  tunnelNotPrepared,
  other,
}

final _invalidOptions = RegExp(r'invalid[ _-]?options?');
final _invalidConfig = RegExp(r'invalid[ _-]?config');

/// Reads the reason the plugin puts on `VpnStatus.error`: its own shapes
/// (`EngineStart=<code>`, `prepareTunnel error: <code>`,
/// `<step> failed: <Type>`) and the core's engine-error text.
EngineRefusalKind engineRefusalKindOf(String reason) {
  final text = reason.toLowerCase();
  if (text.startsWith('preparetunnel')) {
    return EngineRefusalKind.tunnelNotPrepared;
  }
  if (text.startsWith('enginestart=')) return EngineRefusalKind.startFailed;
  if (text.contains('conflict')) return EngineRefusalKind.coreConflict;
  if (_invalidOptions.hasMatch(text)) return EngineRefusalKind.invalidOptions;
  if (_invalidConfig.hasMatch(text)) return EngineRefusalKind.invalidConfig;
  return EngineRefusalKind.other;
}
