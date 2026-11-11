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
///
/// [proxyNames] are the names mihomo gave the session's own proxies, which come
/// from the links' `#remark`: a name there is the pool whatever it spells, so a
/// remark of `Direct` or `s5` steers nothing. Empty for a session on xray.
RouteOutcome routeOutcomeOf(
  VpnConnEvent event, {
  required Set<String> proxyNames,
}) {
  // xray's tags carry no remarks, so a name can only be mihomo's.
  if (event.engine != 'mihomo') proxyNames = const {};
  final tag = event.outbound.trim();
  if (tag.isEmpty) {
    return event.status == 'rejected'
        ? const BlockOutcome()
        : const InternalOutcome('');
  }
  if (proxyNames.contains(tag) || proxyNames.contains(event.outbound)) {
    return const ProxyOutcome(null);
  }
  final mihomo = _mihomoRoute.firstMatch(tag);
  if (mihomo != null) {
    final group = mihomo.group(1)!;
    if (proxyNames.contains(group) || proxyNames.contains(mihomo.group(2)!)) {
      return const ProxyOutcome(null);
    }
    final id = routeIdOfOutboundTag(group) ?? (isRouteId(group) ? group : null);
    if (id != null) return NamedTargetOutcome(id);
    final leaf = _poolTag.firstMatch(mihomo.group(2)!);
    return ProxyOutcome(int.tryParse(leaf?.group(1) ?? ''));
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
  if (isRouteId(tag)) return NamedTargetOutcome(tag);
  return InternalOutcome(tag);
}

/// Commas and plus signs are what the core turns into spaces in a remark.
String _sanitizedName(String name) =>
    name.replaceAll(',', ' ').replaceAll('+', ' ').trim();

/// The remark as written when it is not valid percent-encoding (a truncated
/// escape, a non-hex one, bytes that are not UTF-8): a link's `#remark` is
/// whatever a provider sent, and naming it must never throw.
String _decodedRemark(String raw) {
  try {
    return Uri.decodeComponent(raw);
  } on ArgumentError {
    return raw;
  } on FormatException {
    return raw;
  }
}

/// The names mihomo may give these links' proxies, as the core's `ProxyNames`
/// derives them: the `#remark` decoded, commas and plus signs read as spaces,
/// and a counter on the second and later of one name. It adds the raw and the
/// stored spelling too: a name too many is safe, one too few is a leak.
Set<String> mihomoProxyNames(Iterable<({String name, String rawLink})> links) {
  final names = <String>{};
  final uses = <String, int>{};
  for (final link in links) {
    final hash = link.rawLink.indexOf('#');
    final raw = hash < 0 ? '' : link.rawLink.substring(hash + 1);
    final decoded = _decodedRemark(raw);
    final primary = _sanitizedName(decoded);
    names.addAll({
      primary,
      _sanitizedName(raw),
      raw,
      link.name,
      _sanitizedName(link.name),
    });
    final unique = primary.isNotEmpty ? primary : _sanitizedName(link.name);
    if (unique.isNotEmpty) uses[unique] = (uses[unique] ?? 0) + 1;
  }
  uses.forEach((name, count) {
    for (var counter = 2; counter <= count; counter++) {
      names.add('$name ($counter)');
    }
  });
  return names..remove('');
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
