// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../db/tables.dart' show GeoTagKind;
import '../geo/geo_file_tags.dart';
import '../repositories/stored_configs.dart';
import '../sources/vmess_link.dart';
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

  bool admits(VpnLogLevel level) => switch (this) {
    LogLevelChoice.off => false,
    LogLevelChoice.errors =>
      level == VpnLogLevel.error || level == VpnLogLevel.fatal,
    LogLevelChoice.info => level != VpnLogLevel.debug,
    LogLevelChoice.debug => true,
  };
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
/// [poolNames] are the names mihomo gave the live session's own pool
/// (`mihomoPoolNames`): a name there is the pool whatever it spells, so a
/// remark of `Direct` or `s5` steers nothing. Empty for a session on xray.
RouteOutcome routeOutcomeOf(
  VpnConnEvent event, {
  required Set<String> poolNames,
}) {
  // xray's tags carry no remarks, so a name can only be mihomo's.
  if (event.engine != 'mihomo') poolNames = const {};
  final tag = event.outbound.trim();
  if (tag.isEmpty) {
    return event.status == 'rejected'
        ? const BlockOutcome()
        : const InternalOutcome('');
  }
  if (poolNames.contains(tag) || poolNames.contains(event.outbound)) {
    return const ProxyOutcome(null);
  }
  final mihomo = _mihomoRoute.firstMatch(tag);
  if (mihomo != null) {
    final group = mihomo.group(1)!;
    if (poolNames.contains(group) || poolNames.contains(mihomo.group(2)!)) {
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

/// A stored link as naming a proxy reads it: its raw text and the name the app
/// stored for it.
typedef ProxyLink = ({String name, String rawLink});

/// What the core's mihomo config reserves (`reservedNames` in `mihomoconfig`):
/// the outbounds' names, the selector mihomo replaces and the balancer group.
/// A link whose remark is one of these is named `<remark> (2)` instead.
const _reservedProxyNames = {
  'DIRECT',
  'REJECT',
  'REJECT-DROP',
  'COMPATIBLE',
  'PASS',
  'PASS-RULE',
  'GLOBAL',
  'vpn',
};

String _fragmentOf(String rawLink) {
  final hash = rawLink.indexOf('#');
  return hash < 0 ? '' : rawLink.substring(hash + 1);
}

/// The remark with its percent-escapes decoded as Go's `url.Parse` does: bytes
/// that are not UTF-8 become U+FFFD. Null when an escape is truncated or not
/// hex, which `url.Parse` refuses. A link's `#remark` is whatever a provider
/// sent, and reading it must never throw.
String? _decodedRemark(String raw) {
  final bytes = <int>[];
  var position = 0;
  while (position < raw.length) {
    if (raw.codeUnitAt(position) == _percent) {
      final byte =
          position + 3 <= raw.length
              ? int.tryParse(
                raw.substring(position + 1, position + 3),
                radix: 16,
              )
              : null;
      if (byte == null) return null;
      bytes.add(byte);
      position += 3;
    } else {
      var end = raw.indexOf('%', position);
      if (end < 0) end = raw.length;
      bytes.addAll(utf8.encode(raw.substring(position, end)));
      position = end;
    }
  }
  return utf8.decode(bytes, allowMalformed: true);
}

const _percent = 0x25;

/// A vmess JSON link has no `#remark`: the core names the proxy by its `ps`,
/// written as is, and only commas become spaces. A vmess link the core's
/// reader cannot read has no name of its own.
String? _vmessName(String rawLink) {
  if (!rawLink.trim().toLowerCase().startsWith('vmess://')) return null;
  final name = readVmessLink(rawLink)?.name ?? '';
  return name.replaceAll(',', ' ').trim();
}

/// The remark the core names a link by, or empty when it falls back to
/// `proxy-N`: Go's `url.Parse` refuses a fragment that does not decode.
String _coreRemark(String rawLink) {
  final vmessName = _vmessName(rawLink);
  if (vmessName != null) return vmessName;
  final decoded = _decodedRemark(_fragmentOf(rawLink));
  return decoded == null ? '' : _sanitizedName(decoded);
}

typedef _PoolName = ({String name, bool fromRemark});

/// The names the core gives a pool's proxies, in the core's own order and
/// spelling (`ProxyNames`): a blank link is skipped but counts toward the
/// `proxy-N` index, and a name already taken, or reserved, gets ` (2)`, ` (3)`.
/// [fromRemark] is false for a `proxy-N` the core made up.
Iterable<_PoolName> _corePoolNames(Iterable<ProxyLink> links) sync* {
  final taken = {..._reservedProxyNames};
  final nextCounter = <String, int>{};
  var index = 0;
  for (final link in links) {
    final position = index++;
    if (link.rawLink.trim().isEmpty) continue;
    final remark = _coreRemark(link.rawLink);
    final base = remark.isEmpty ? 'proxy-$position' : remark;
    var candidate = base;
    if (taken.contains(base)) {
      var counter = nextCounter[base] ?? 2;
      do {
        candidate = '$base (${counter++})';
      } while (taken.contains(candidate));
      nextCounter[base] = counter;
    }
    taken.add(candidate);
    yield (name: candidate, fromRemark: remark.isNotEmpty);
  }
}

/// What mihomo calls the proxies of a connect whose pool is [links], for the
/// verdict of `routeOutcomeOf`. Only the live pool's own remarks: a name a
/// stored link merely might have, or one of mihomo's reserved names, would let
/// a remark of `DIRECT` or `rt-s5` read as the pool.
Set<String> mihomoPoolNames(Iterable<ProxyLink> links) => {
  for (final (:name, :fromRemark) in _corePoolNames(links))
    if (fromRemark) name,
};

/// Every name mihomo may give these links' proxies, for masking text: what
/// [mihomoPoolNames] reads, and the remark in its other spellings, raw and
/// decoded, and the stored name too. A name too many is safe, one too few is a
/// leak.
Set<String> mihomoProxyNames(Iterable<ProxyLink> links) {
  final stored = links.toList();
  final names = <String>{};
  for (final link in stored) {
    _addProxySpellings(names, link);
  }
  names.addAll(mihomoPoolNames(stored));
  return _proxyNamesWithoutReserved(names);
}

Future<Set<String>> mihomoProxyNamesInPortions(List<ProxyLink> links) async {
  final names = <String>{};
  for (final portion in links.slices(storedConfigPortion)) {
    for (final link in portion) {
      _addProxySpellings(names, link);
    }
    await nextStoredConfigPortion();
  }
  for (final portion in _corePoolNames(links).slices(storedConfigPortion)) {
    for (final (:name, :fromRemark) in portion) {
      if (fromRemark) names.add(name);
    }
    await nextStoredConfigPortion();
  }
  return _proxyNamesWithoutReserved(names);
}

void _addProxySpellings(Set<String> names, ProxyLink link) {
  final raw = _fragmentOf(link.rawLink);
  names
    ..add(_sanitizedName(_decodedRemark(raw) ?? raw))
    ..add(_sanitizedName(raw))
    ..add(raw)
    ..add(link.name)
    ..add(_sanitizedName(link.name));
}

Set<String> _proxyNamesWithoutReserved(Set<String> names) {
  // The core renames a link whose remark is reserved, so the reserved name
  // itself is never a proxy's and `using DIRECT` stays readable.
  return names..removeAll({'', ..._reservedProxyNames});
}

/// How the core refused a start or ended a session.
enum EngineRefusalKind {
  invalidOptions,
  invalidConfig,
  startFailed,
  geoFile,
  coreConflict,
  adapterHeld,
  tunnelNotPrepared,

  /// Android restarted the service while an app's VPN was up, and the restart
  /// takes none over.
  anotherVpnActive,
  administratorRightsNeeded,

  /// The session was up, and Windows' routes into its tunnel are gone.
  tunnelLost,
  other,
}

// Loading a file can fail before the engine sees a single byte of it.
final _geoipContent = RegExp(
  r'error unmarshal ip in geoip\.dat:|error when loading geoip: (?:invalid ip|not valid ipcidr range)|'
  r'\[geoip\] proto:',
);
final _geositeContent = RegExp(
  r'error unmarshal site in geosite\.dat:|'
  r'load geosite data error, (?:proto:|error parsing regexp:|invalid domain\b|unsupported domain type\b|failed to create domain matcher\b)',
);

GeoFileRefusal? refusedGeoFile(String? reason) {
  if (reason == null) return null;
  final text = reason.toLowerCase().trim().replaceFirst(_enginePrefix, '');
  if (!text.startsWith('failed to start:')) return null;
  final kind =
      _geoipContent.hasMatch(text)
          ? GeoTagKind.ip
          : _geositeContent.hasMatch(text)
          ? GeoTagKind.site
          : null;
  if (kind == null) return null;
  return (kind: kind, namespace: quotedGeoNamespace(text));
}

final _enginePrefix = RegExp(r'^\[[^\]]*\]\s*');

/// Reads the reason the plugin puts on `VpnStatus.error`: the core's
/// `[<engine>] <message>` (`Start rejected`, `invalid opts`, `invalid config`,
/// `Failed to start`, `Adapter held`, `Tunnel lost`), the plugin's own shapes
/// (`EngineStart=<code>`, `prepareTunnel failed`,
/// `prepareTunnel error: <code>`, `core conflict`,
/// `admin rights are required`) and
/// any other refusal text as [EngineRefusalKind.other]. Only a start failure
/// can identify a geo file in its cause.
///
/// The core can lose the tunnel of a start that has not connected yet. Only a
/// session known to have been up ([sessionWasUp]) reads as a lost tunnel.
EngineRefusalKind engineRefusalKindOf(
  String reason, {
  bool sessionWasUp = true,
}) {
  final text = reason.toLowerCase().trim().replaceFirst(_enginePrefix, '');
  if (text == 'preparetunnel error: another_vpn_active') {
    return EngineRefusalKind.anotherVpnActive;
  }
  if (text.startsWith('preparetunnel')) {
    return EngineRefusalKind.tunnelNotPrepared;
  }
  if (refusedGeoFile(reason) != null) {
    return EngineRefusalKind.geoFile;
  }
  if (text.startsWith('enginestart=') || text.startsWith('failed to start')) {
    return EngineRefusalKind.startFailed;
  }
  if (text.startsWith('start rejected') || text == 'core conflict') {
    return EngineRefusalKind.coreConflict;
  }
  if (text.startsWith('invalid opts')) return EngineRefusalKind.invalidOptions;
  if (text.startsWith('invalid config')) return EngineRefusalKind.invalidConfig;
  if (text.startsWith('adapter held')) return EngineRefusalKind.adapterHeld;
  if (text.startsWith('admin rights are required')) {
    return EngineRefusalKind.administratorRightsNeeded;
  }
  if (text.startsWith('tunnel lost') && sessionWasUp) {
    return EngineRefusalKind.tunnelLost;
  }
  return EngineRefusalKind.other;
}
