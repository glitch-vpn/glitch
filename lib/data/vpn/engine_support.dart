// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../sources/parsed_server.dart';

enum EngineMode { auto, xray, mihomo, awg }

/// Mirrors the core's link matchers in `internal/pinger/xray.go`,
/// `internal/pinger/pinger.go` and `internal/mihomoconfig/mihomoconfig.go`.
const _supportedProtocols = <VpnEngine, Set<ServerProtocol>>{
  VpnEngine.xray: {
    ServerProtocol.vless,
    ServerProtocol.shadowsocks,
    ServerProtocol.trojan,
  },
  VpnEngine.awg: {ServerProtocol.wireguard, ServerProtocol.amneziaWg},
  VpnEngine.mihomo: {
    ServerProtocol.vless,
    ServerProtocol.shadowsocks,
    ServerProtocol.trojan,
    ServerProtocol.hysteria2,
    ServerProtocol.wireguard,
    ServerProtocol.amneziaWg,
  },
};

bool supportsProtocol(VpnEngine engine, ServerProtocol protocol) =>
    _supportedProtocols[engine]!.contains(protocol);

bool supportsAll(VpnEngine engine, Iterable<ServerProtocol> protocols) =>
    protocols.every((p) => supportsProtocol(engine, p));

/// [EngineMode.auto] never resolves to awg even for an all-WireGuard group:
/// awg is L3 and ignores routing and DNS entirely, while mihomo carries the
/// same links with both intact.
VpnEngine? selectEngine({
  required Iterable<ServerProtocol> protocols,
  required Set<VpnEngine> available,
  EngineMode mode = EngineMode.auto,
}) {
  final wanted = protocols.toSet();
  if (wanted.isEmpty || available.isEmpty) return null;

  if (mode != EngineMode.auto) {
    final pinned = switch (mode) {
      EngineMode.xray => VpnEngine.xray,
      EngineMode.mihomo => VpnEngine.mihomo,
      EngineMode.awg => VpnEngine.awg,
      EngineMode.auto => throw StateError('unreachable'),
    };
    return available.contains(pinned) ? pinned : null;
  }

  final preferred =
      supportsAll(VpnEngine.xray, wanted) ? VpnEngine.xray : VpnEngine.mihomo;

  if (available.contains(preferred)) return preferred;
  if (available.contains(VpnEngine.mihomo) &&
      supportsAll(VpnEngine.mihomo, wanted)) {
    return VpnEngine.mihomo;
  }

  for (final engine in available) {
    if (supportsAll(engine, wanted)) return engine;
  }
  return null;
}

/// mihomo has no `leastping`; `url-test` is its least-ping equivalent.
String balancerStrategyFor(VpnEngine engine) => switch (engine) {
  VpnEngine.xray => 'leastping',
  VpnEngine.awg => 'leastping',
  VpnEngine.mihomo => 'url-test',
};
