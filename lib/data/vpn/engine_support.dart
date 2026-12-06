// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../sources/flexible_base64.dart';
import '../sources/link_syntax.dart';
import '../sources/parsed_server.dart';
import '../sources/share_link_server.dart' show httpProxyPinIsReadable;
import '../sources/vmess_link.dart';
import 'xray_xhttp_extra.dart';

enum EngineMode { auto, xray, mihomo }

/// Mirrors the core's link matchers in `internal/pinger/xray.go`,
/// `internal/pinger/pinger.go` and `internal/mihomoconfig/mihomoconfig.go`. A
/// protocol listed here is only the first test: [xrayCarries] and
/// [mihomoCarries] hold the links of a listed protocol an engine still refuses.
const _supportedProtocols = <VpnEngine, Set<ServerProtocol>>{
  VpnEngine.xray: {
    ServerProtocol.vless,
    ServerProtocol.shadowsocks,
    ServerProtocol.trojan,
    ServerProtocol.vmess,
    ServerProtocol.socks,
    ServerProtocol.http,
  },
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
    // No http: a proxy of that kind carries no UDP, which mihomo would send
    // direct (`errHTTPProxyOnMihomo`), where xray drops it.
    ServerProtocol.socks,
  },
};

/// The DNS server schemes xray and mihomo read; a resolver with no scheme is a
/// plain address and always read.
/// mihomo's are `parseNameServer`'s (v1.19.33). xray's are its `NewServer`'s
/// together with what the core's `toXrayServer` hands it. `tls` stays in
/// xray's list though the core drops it: the app never drops DoT itself. A
/// scheme neither engine reads is taken by xray for a host name that never
/// resolves.
const _supportedResolverSchemes = <VpnEngine, Set<String>>{
  VpnEngine.xray: {
    'https',
    'h2c',
    'https+local',
    'h2c+local',
    'tcp',
    'tcp+local',
    'tls',
    'quic',
    'quic+local',
  },
  VpnEngine.mihomo: {
    'udp',
    'tcp',
    'tls',
    'http',
    'https',
    'quic',
    'system',
    'ts',
    'tailscale',
    'et',
    'easytier',
    'dhcp',
    'rcode',
  },
};

/// Whether [engine] reads [resolver] as a DNS server. One it cannot read fails
/// the whole connect on mihomo and never resolves on xray, so the session
/// leaves it out.
bool supportsResolver(VpnEngine engine, String resolver) {
  final schemes = _supportedResolverSchemes[engine]!;
  final separator = resolver.indexOf('://');
  if (separator < 0) return true;
  return schemes.contains(resolver.substring(0, separator).toLowerCase());
}

bool supportsProtocol(VpnEngine engine, ServerProtocol protocol) =>
    _supportedProtocols[engine]!.contains(protocol);

bool supportsAll(VpnEngine engine, Iterable<ServerProtocol> protocols) =>
    protocols.every((p) => supportsProtocol(engine, p));

VpnEngine? engineFor(EngineMode mode) => switch (mode) {
  EngineMode.auto => null,
  EngineMode.xray => VpnEngine.xray,
  EngineMode.mihomo => VpnEngine.mihomo,
};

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

  if (available.contains(VpnEngine.xray) &&
      supportsAll(VpnEngine.xray, wanted)) {
    return VpnEngine.xray;
  }
  if (available.contains(VpnEngine.mihomo) &&
      supportsAll(VpnEngine.mihomo, wanted)) {
    return VpnEngine.mihomo;
  }

  for (final engine in available) {
    if (supportsAll(engine, wanted)) return engine;
  }
  return null;
}

/// An unknown capability set reaches us as an empty one, so empty means every
/// engine is still a candidate rather than none. Getting this backwards turns
/// one failed capabilities read into a permanent refusal to connect.
Set<VpnEngine> candidateEngines(Set<VpnEngine> available) =>
    available.isEmpty ? VpnEngine.values.toSet() : available;

/// The engine that runs [servers] whole, null when none does. Under
/// [EngineMode.auto] an engine counts only when it carries every link, since
/// each refuses a link it cannot build rather than skipping it.
VpnEngine? engineForServers(
  List<ParsedServer> servers,
  Set<VpnEngine> available,
  EngineMode mode,
) {
  final candidates = candidateEngines(available);
  return selectEngine(
    protocols: servers.map((server) => server.protocol),
    available:
        mode == EngineMode.auto
            ? {
              for (final engine in candidates)
                if (engineCarriesAll(engine, servers)) engine,
            }
            : candidates,
    mode: mode,
  );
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

/// The transports xray refuses REALITY over.
const _xrayRealityRefusedTransports = {'ws', 'websocket', 'httpupgrade'};

const _plainTcpHeaders = {'', 'none'};

const _xraySecurities = {'', 'none', 'tls', 'reality'};

/// xray's VMess account reads any other cipher name as auto, and the core
/// refuses it instead (`internal/xrayconfig/vmess.go`).
const _xrayVmessCiphers = {'auto', 'aes-128-gcm', 'chacha20-poly1305'};

/// The Shadowsocks methods xray's outbound builds, aliases included
/// (`ssCiphers`, `internal/xrayconfig/transportsecurity.go`).
const _xrayShadowsocksMethods = {
  'aes-128-gcm',
  'aead_aes_128_gcm',
  'aes-256-gcm',
  'aead_aes_256_gcm',
  'chacha20-poly1305',
  'aead_chacha20_poly1305',
  'chacha20-ietf-poly1305',
  'xchacha20-poly1305',
  'aead_xchacha20_poly1305',
  'xchacha20-ietf-poly1305',
  '2022-blake3-aes-128-gcm',
  '2022-blake3-aes-256-gcm',
  '2022-blake3-chacha20-poly1305',
};

/// The IPv4 ranges from Go's `net.IP.IsPrivate`, `IsLoopback` and
/// `IsLinkLocalUnicast`, as used by the core's `isPublicHost`
/// (`internal/xrayconfig/transportsecurity.go`); IPv6 is in [_isPrivateIpv6].
const _privateIpv4Ranges = <(List<int>, int)>[
  ([10, 0, 0, 0], 8),
  ([127, 0, 0, 0], 8),
  ([169, 254, 0, 0], 16),
  ([172, 16, 0, 0], 12),
  ([192, 168, 0, 0], 16),
];

/// xray's `GetPrivateDomainMatcher` suffixes; a dotless name is private too.
const _privateDomainSuffixes = {
  'lan',
  'localdomain',
  'example',
  'invalid',
  'localhost',
  'test',
  'local',
  'home.arpa',
  'internal',
};

final _dotlessName = RegExp(r'^[a-z]([a-z0-9-]{0,61}[a-z0-9])?$');

bool _prefixMatches(List<int> bytes, List<int> network, int prefixLength) {
  for (var bit = 0; bit < prefixLength; bit += 8) {
    final index = bit ~/ 8;
    final mask =
        prefixLength - bit >= 8
            ? 0xff
            : (0xff << (8 - (prefixLength - bit))) & 0xff;
    if ((bytes[index] & mask) != (network[index] & mask)) return false;
  }
  return true;
}

bool _isPrivateIpv6(List<int> bytes) {
  final isLoopback =
      bytes[15] == 1 && bytes.take(15).every((byte) => byte == 0);
  return isLoopback ||
      (bytes[0] & 0xfe) == 0xfc ||
      (bytes[0] == 0xfe && (bytes[1] & 0xc0) == 0x80);
}

final _addressLiteralCharacters = RegExp(r'^[0-9a-fA-F.:]+$');

List<int>? _addressLiteralBytes(String literal) {
  // Go's net.ParseIP does not accept an IPv6 zone identifier.
  if (!_addressLiteralCharacters.hasMatch(literal)) return null;
  // Go refuses leading zeroes and an embedded NUL; Uri's parsers match it.
  try {
    return literal.contains(':')
        ? Uri.parseIPv6Address(literal)
        : Uri.parseIPv4Address(literal);
  } on FormatException {
    return null;
  }
}

/// The core checks its dial address; the app does not pre-resolve names, so a
/// name off xray's private list counts as public, and a name that resolves to a
/// private address goes to mihomo.
bool _isPrivateHost(String host) {
  final unbracketed =
      host.startsWith('[') && host.endsWith(']')
          ? host.substring(1, host.length - 1)
          : host;
  final bytes = _addressLiteralBytes(trimLikeGo(unbracketed));
  if (bytes != null) {
    final List<int> ipv4Bytes;
    if (bytes.length == 4) {
      ipv4Bytes = bytes;
    } else if (bytes[10] == 0xff &&
        bytes[11] == 0xff &&
        bytes.take(10).every((byte) => byte == 0)) {
      // Go's net.IP.To4 applies the IPv4 rules to ::ffff:0:0/96.
      ipv4Bytes = bytes.sublist(12);
    } else {
      return _isPrivateIpv6(bytes);
    }
    return _privateIpv4Ranges.any(
      (range) => _prefixMatches(ipv4Bytes, range.$1, range.$2),
    );
  }
  final name = host.toLowerCase().replaceFirst(RegExp(r'\.$'), '');
  return _dotlessName.hasMatch(name) ||
      _privateDomainSuffixes.any(
        (suffix) => name == suffix || name.endsWith('.$suffix'),
      );
}

/// The method of a `ss://` link in any of its three forms, null when the link
/// names none.
String? _shadowsocksMethod(String rawLink) {
  var body = trimLikeGo(rawLink);
  if (body.length < 5) return null;
  body = body.substring(5);
  final cut = body.indexOf(RegExp('[#?]'));
  if (cut >= 0) body = body.substring(0, cut);
  if (!body.contains('@')) body = decodeBase64Flexible(body) ?? '';
  final at = body.lastIndexOf('@');
  if (at <= 0) return null;
  var credentials = body.substring(0, at);
  if (!credentials.contains(':')) {
    credentials = decodeBase64Flexible(credentials) ?? '';
  }
  final colon = credentials.indexOf(':');
  if (colon <= 0) return null;
  return credentials.substring(0, colon);
}

bool _isTruthy(String value) {
  final flag = _normalised(value);
  return flag == '1' || flag == 'true';
}

/// A VMess link is also kept off xray by an alterId above 0, a cipher it lacks,
/// REALITY, and TLS with an `ech` switch where xray wants a config list; a
/// Shadowsocks link by a method outside xray's AEAD and 2022 list; a VLESS link
/// with neither TLS nor REALITY to a host xray does not call private.
///
/// xray refuses a TLS link that skips certificate verification, a transport it
/// has no mapping for (mKCP, HTTP/2, QUIC), a TCP header other than none, an
/// unknown security, and REALITY over WebSocket or HTTPUpgrade. It also refuses
/// malformed XHTTP `extra`, incomplete or mistyped download settings, and
/// `env:` references in download addresses or UDP hop ports. One refused link
/// fails its whole pool. mihomo carries most of them, so a group holding one
/// runs there unless [mihomoCarries] refuses it too.
///
/// The lists mirror the core's `sharelink.SkipsVerification`
/// (`internal/sharelink/sharelink.go`) and `buildStreamSettings`
/// (`internal/xrayconfig/xrayconfig.go`), and `ssCiphers`, `vmessCiphers` and
/// `requireTransportSecurity` (`internal/xrayconfig/transportsecurity.go`,
/// `vmess.go`, and the REALITY guard of `buildStreamSettings`): a second copy
/// of what the core decides, to be moved with it.
bool xrayCarries(ParsedServer server) {
  if (!supportsProtocol(VpnEngine.xray, server.protocol)) return false;
  // The app refuses at parse what the core's proxy link reader refuses; what
  // is left is xray's own check of an `https` proxy's certificate pin.
  if (server.protocol == ServerProtocol.socks) return true;
  if (server.protocol == ServerProtocol.http) {
    return httpProxyPinIsReadable(server.rawLink);
  }
  if (server.protocol == ServerProtocol.shadowsocks) {
    final method = _shadowsocksMethod(server.rawLink);
    return method != null &&
        _xrayShadowsocksMethods.contains(method.toLowerCase());
  }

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
    linkParameters = _linkParameters(server);
  }

  final transport = _normalised(linkParameters['type']);
  if (!_xrayTransports.contains(transport)) return false;
  if ((transport == 'xhttp' || transport == 'splithttp') &&
      !xrayTakesXhttpExtra(linkParameters['extra'])) {
    return false;
  }
  if (server.protocol == ServerProtocol.vless &&
      const {'', 'none'}.contains(_normalised(linkParameters['security'])) &&
      !_isPrivateHost(server.host)) {
    return false;
  }
  final header = (linkParameters['headerType'] ?? '').toLowerCase();
  if (!_plainTcpHeaders.contains(header)) return false;
  if (!_xraySecurities.contains(_normalised(linkParameters['security']))) {
    return false;
  }
  if (_normalised(linkParameters['security']) == 'reality' &&
      _xrayRealityRefusedTransports.contains(transport)) {
    return false;
  }
  return !_skipVerificationKeys.any(
    (key) => _isTruthy(linkParameters[key] ?? ''),
  );
}

String _normalised(String? value) => trimLikeGo(value ?? '').toLowerCase();

const _plainTcpTransports = {'', 'tcp', 'raw'};

const _mihomoTrojanTransports = {
  ..._plainTcpTransports,
  'ws',
  'websocket',
  'httpupgrade',
  'grpc',
};

const _mihomoVlessRealityTransports = {
  'tcp',
  'raw',
  'grpc',
  'xhttp',
  'h2',
  'http',
};

const _mihomoVlessSecurities = {'', 'none', 'tls', 'reality'};

const _mihomoTrojanRealityTransports = {..._plainTcpTransports, 'grpc'};

Map<String, String> _linkParameters(ParsedServer server) =>
    firstQueryValues(rawLinkQuery(server.rawLink));

const _encryptedClientHelloSwitches = {'', '0', 'false', '1', 'true'};

final _paddedStandardBase64 = RegExp(
  r'^(?:[A-Za-z0-9+/]{4})*(?:[A-Za-z0-9+/]{2}==|[A-Za-z0-9+/]{3}=)?$',
);

/// Whether mihomo's `applyCertChecks` (`internal/mihomoconfig/linkparams.go`)
/// takes the certificate options of [linkParameters]: a second copy, moved
/// with it.
bool _mihomoTakesCertChecks(Map<String, String> linkParameters) {
  final pinnedHash = linkParameters['pcs'] ?? '';
  final pin = pinnedHash.isEmpty ? (linkParameters['hpkp'] ?? '') : pinnedHash;
  if (pin.contains(',')) return false;
  if ((linkParameters['vcn'] ?? '').contains(',')) return false;
  if (_encryptedClientHelloSwitches.contains(
    _normalised(linkParameters['ech']),
  )) {
    return true;
  }
  final encryptedClientHello = trimLikeGo(linkParameters['ech'] ?? '');
  // Go's decoder skips line breaks.
  return _paddedStandardBase64.hasMatch(
    encryptedClientHello.replaceAll(RegExp(r'[\r\n]'), ''),
  );
}

/// Whether mihomo's builder takes [server]: a link of a protocol it lists that
/// its protocol builder then refuses comes back false.
///
/// The rules mirror the protocol builders in `internal/mihomoconfig/`: a second
/// copy of what the core decides, to be moved with it. The core reads
/// `security` and `type` trimmed and lower-cased, and an empty `type` as tcp.
bool mihomoCarries(ParsedServer server) {
  if (!supportsProtocol(VpnEngine.mihomo, server.protocol)) return false;
  switch (server.protocol) {
    case ServerProtocol.trojan:
      final linkParameters = _linkParameters(server);
      if (!_mihomoTakesCertChecks(linkParameters)) return false;
      final transport = _normalised(linkParameters['type']);
      if (!_mihomoTrojanTransports.contains(transport)) return false;
      if (_plainTcpTransports.contains(transport) &&
          !_plainTcpHeaders.contains(
            _normalised(linkParameters['headerType']),
          )) {
        return false;
      }
      if (_normalised(linkParameters['security']) != 'reality') return true;
      return (linkParameters['pbk'] ?? '').isNotEmpty &&
          _mihomoTrojanRealityTransports.contains(transport) &&
          (linkParameters['spx'] ?? '').isEmpty;
    case ServerProtocol.vless:
      final linkParameters = _linkParameters(server);
      final security = _normalised(linkParameters['security']);
      if (!_mihomoVlessSecurities.contains(security)) return false;
      if (security == 'tls') return _mihomoTakesCertChecks(linkParameters);
      if (security != 'reality') return true;
      final transport = _normalised(linkParameters['type']);
      return _mihomoVlessRealityTransports.contains(
        transport.isEmpty ? 'tcp' : transport,
      );
    case ServerProtocol.tuic:
    case ServerProtocol.anytls:
      return _mihomoTakesCertChecks(_linkParameters(server));
    case ServerProtocol.vmess:
      final vmess = readVmessLink(server.rawLink);
      if (vmess?.params['type'] == 'xhttp') return false;
      if (vmess == null || vmess.params['security'] != 'tls') return true;
      return _mihomoTakesCertChecks(vmess.params);
    case ServerProtocol.shadowsocks:
    case ServerProtocol.hysteria2:
    case ServerProtocol.wireguard:
    case ServerProtocol.amneziaWg:
    case ServerProtocol.socks:
      return true;
    case ServerProtocol.http:
      return false;
  }
}

bool engineCarries(VpnEngine engine, ParsedServer server) => switch (engine) {
  VpnEngine.xray => xrayCarries(server),
  VpnEngine.mihomo => mihomoCarries(server),
};

bool engineCarriesAll(VpnEngine engine, Iterable<ParsedServer> servers) =>
    servers.every((server) => engineCarries(engine, server));

/// mihomo has no `leastping`; `url-test` is its least-ping equivalent.
String balancerStrategyFor(VpnEngine engine) => switch (engine) {
  VpnEngine.xray => 'leastping',
  VpnEngine.mihomo => 'url-test',
};

String? storedBalancerStrategy(
  VpnEngine engine, {
  required String? xray,
  required String? mihomo,
}) => switch (engine) {
  VpnEngine.mihomo => mihomo,
  VpnEngine.xray => xray,
};

/// The engine whose strategies a setting under [mode] lists first: the pinned
/// one, xray's under Auto.
VpnEngine strategyEngineFor(EngineMode mode) =>
    engineFor(mode) ?? VpnEngine.xray;

/// The engines whose strategy rows the setting shows under [mode]: both under
/// Auto, the pinned engine's alone otherwise.
List<VpnEngine> strategyEnginesShown(EngineMode mode) => switch (mode) {
  EngineMode.auto => const [VpnEngine.xray, VpnEngine.mihomo],
  _ => [strategyEngineFor(mode)],
};

/// What the strategy setting of [engine] offers: null is the engine's own,
/// offered wherever the engine has a default that is not one of its names.
List<String?> balancerStrategyChoices(VpnEngine engine) {
  return [
    if (engine != VpnEngine.mihomo) null,
    ...balancerStrategiesFor(engine),
  ];
}

/// The choice of [balancerStrategyChoices] that [stored] stands for: a stored
/// name the engine does not list is replaced by the engine's own at connect, so
/// the setting shows that instead.
String? balancerStrategyInForce(VpnEngine engine, String? stored) {
  final choices = balancerStrategyChoices(engine);
  if (choices.contains(stored)) return stored;
  return choices.contains(null) ? null : balancerStrategyFor(engine);
}

/// The strategy a connect on [engine] runs, always a name.
String balancerStrategyRunning(VpnEngine engine, String? stored) =>
    balancerStrategyInForce(engine, stored) ?? balancerStrategyFor(engine);

/// The uTLS fingerprints [engine] lists, which a provider's own choice is held
/// to at connect.
List<String> fingerprintNames(VpnEngine engine) =>
    fingerprintsFor(engine).toList();

/// The names the TLS fingerprint setting offers under [mode]: the pinned
/// engine's own list, and under Auto the names both engines list, since either
/// may carry the connect.
List<String> tlsFingerprintChoices(EngineMode mode) {
  final pinned = engineFor(mode);
  if (pinned != null) return fingerprintNames(pinned);
  final mihomo = fingerprintNames(VpnEngine.mihomo).toSet();
  return [
    for (final name in fingerprintNames(VpnEngine.xray))
      if (mihomo.contains(name)) name,
  ];
}

/// The choice of [tlsFingerprintChoices] that [stored] stands for: a name the
/// engine does not list is not passed at connect, so the setting shows «From
/// the server», null, instead.
String? tlsFingerprintInForce(EngineMode mode, String? stored) =>
    tlsFingerprintChoices(mode).contains(stored) ? stored : null;
