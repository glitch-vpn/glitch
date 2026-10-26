// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../sources/link_syntax.dart';
import '../sources/parsed_server.dart';
import '../sources/vmess_link.dart';

enum EngineMode { auto, xray, mihomo, awg }

/// Mirrors the core's link matchers in `internal/pinger/xray.go`,
/// `internal/pinger/pinger.go` and `internal/mihomoconfig/mihomoconfig.go`.
const _supportedProtocols = <VpnEngine, Set<ServerProtocol>>{
  VpnEngine.xray: {
    ServerProtocol.vless,
    ServerProtocol.shadowsocks,
    ServerProtocol.trojan,
    ServerProtocol.vmess,
  },
  VpnEngine.awg: {ServerProtocol.wireguard, ServerProtocol.amneziaWg},
  VpnEngine.mihomo: {
    ServerProtocol.vless,
    ServerProtocol.shadowsocks,
    ServerProtocol.trojan,
    ServerProtocol.hysteria2,
    ServerProtocol.tuic,
    ServerProtocol.anytls,
    ServerProtocol.vmess,
    ServerProtocol.wireguard,
    ServerProtocol.amneziaWg,
  },
};

bool supportsProtocol(VpnEngine engine, ServerProtocol protocol) =>
    _supportedProtocols[engine]!.contains(protocol);

bool supportsAll(VpnEngine engine, Iterable<ServerProtocol> protocols) =>
    protocols.every((p) => supportsProtocol(engine, p));

VpnEngine? engineFor(EngineMode mode) => switch (mode) {
  EngineMode.auto => null,
  EngineMode.xray => VpnEngine.xray,
  EngineMode.mihomo => VpnEngine.mihomo,
  EngineMode.awg => VpnEngine.awg,
};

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

  if (engineFor(mode) case final pinned?) {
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

const _skipVerificationKeys = {'allowInsecure', 'allow_insecure', 'insecure'};

const _xrayTransports = {
  '',
  'tcp',
  'raw',
  'ws',
  'websocket',
  'grpc',
  'httpupgrade',
  'xhttp',
  'splithttp',
};

const _xrayTcpHeaders = {'', 'none'};

const _xraySecurities = {'', 'none', 'tls', 'reality'};

/// xray's VMess account reads any other cipher name as auto, and the core
/// refuses it instead (`internal/xrayconfig/vmess.go`).
const _xrayVmessCiphers = {
  'auto',
  'aes-128-gcm',
  'chacha20-poly1305',
  'none',
  'zero',
};

bool _isTruthy(String value) {
  final flag = _normalised(value);
  return flag == '1' || flag == 'true';
}

/// A VMess link is also kept off xray by an alterId above 0, a cipher it lacks,
/// REALITY, and TLS with an `ech` switch where xray wants a config list.
///
/// xray refuses a TLS link that skips certificate verification, a transport it
/// has no mapping for (mKCP, HTTP/2, QUIC), a TCP header other than none and an
/// unknown security, and one refused link fails the whole pool it sits in.
/// mihomo carries all of them, so a group holding one runs there.
///
/// The lists mirror the core's `sharelink.SkipsVerification`
/// (`internal/sharelink/sharelink.go`) and `buildStreamSettings`
/// (`internal/xrayconfig/xrayconfig.go`), v0.2.0: a second copy of what the
/// core decides, to be moved with it.
bool xrayCarries(ParsedServer server) {
  if (!supportsProtocol(VpnEngine.xray, server.protocol)) return false;
  if (server.protocol == ServerProtocol.shadowsocks) return true;

  // Read off the link itself: `ParsedServer.transport` is a badge label that a
  // trojan link never sets, and the header and security have no field at all.
  // The keys are the core's, exact-case, and the first value of one wins.
  final Map<String, String> linkParameters;
  if (server.protocol == ServerProtocol.vmess) {
    final vmess = readVmessLink(server.rawLink);
    if (vmess == null || vmess.alterId > 0) return false;
    if (!_xrayVmessCiphers.contains(vmess.cipher.toLowerCase())) return false;
    linkParameters = vmess.params;
    final security = _normalised(linkParameters['security']);
    if (security == 'reality') return false;
    if (security == 'tls' && _isTruthy(linkParameters['ech'] ?? '')) {
      return false;
    }
  } else {
    linkParameters = firstQueryValues(
      Uri.tryParse(server.rawLink)?.query ?? '',
    );
  }

  if (!_xrayTransports.contains(_normalised(linkParameters['type']))) {
    return false;
  }
  final header = (linkParameters['headerType'] ?? '').toLowerCase();
  if (!_xrayTcpHeaders.contains(header)) return false;
  if (!_xraySecurities.contains(_normalised(linkParameters['security']))) {
    return false;
  }
  return !_skipVerificationKeys.any(
    (key) => _isTruthy(linkParameters[key] ?? ''),
  );
}

String _normalised(String? value) => trimLikeGo(value ?? '').toLowerCase();

bool xrayCarriesAll(Iterable<ParsedServer> servers) =>
    servers.every(xrayCarries);

/// mihomo has no `leastping`; `url-test` is its least-ping equivalent.
String balancerStrategyFor(VpnEngine engine) => switch (engine) {
  VpnEngine.xray => 'leastping',
  VpnEngine.awg => 'leastping',
  VpnEngine.mihomo => 'url-test',
};
