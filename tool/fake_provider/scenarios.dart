// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

/// Live overrides applied through `POST /control`.
///
/// Each field distinguishes omitted (keep the scenario's own value) from
/// explicitly cleared (suppress the header or fall back to default status).
class ControlOverrides {
  bool hasAnnounce = false;
  String? announce;
  bool announceBase64 = false;

  bool hasExpire = false;
  DateTime? expireAbsolute;
  Duration? expireOffset;

  bool hasStatus = false;
  int? status;

  bool hasResponseText = false;
  String? responseText;

  bool hasRetryAfter = false;
  int? retryAfterSeconds;

  bool hasRetryAfterDate = false;
  bool retryAfterAsHttpDate = false;

  bool hasTitle = false;
  String? title;

  bool hasUpdateInterval = false;
  int? updateIntervalHours;

  bool hasRouting = false;
  String? routing;

  bool hasRoutingEnabled = false;
  bool? routingEnabled;

  bool hasDelay = false;
  int? delayMs;

  ControlOverrides copy() =>
      ControlOverrides()
        ..hasAnnounce = hasAnnounce
        ..announce = announce
        ..announceBase64 = announceBase64
        ..hasExpire = hasExpire
        ..expireAbsolute = expireAbsolute
        ..expireOffset = expireOffset
        ..hasStatus = hasStatus
        ..status = status
        ..hasResponseText = hasResponseText
        ..responseText = responseText
        ..hasRetryAfter = hasRetryAfter
        ..retryAfterSeconds = retryAfterSeconds
        ..hasRetryAfterDate = hasRetryAfterDate
        ..retryAfterAsHttpDate = retryAfterAsHttpDate
        ..hasTitle = hasTitle
        ..title = title
        ..hasUpdateInterval = hasUpdateInterval
        ..updateIntervalHours = updateIntervalHours
        ..hasRouting = hasRouting
        ..routing = routing
        ..hasRoutingEnabled = hasRoutingEnabled
        ..routingEnabled = routingEnabled
        ..hasDelay = hasDelay
        ..delayMs = delayMs;

  void reset() {
    hasAnnounce = false;
    announce = null;
    announceBase64 = false;
    hasExpire = false;
    expireAbsolute = null;
    expireOffset = null;
    hasStatus = false;
    status = null;
    hasResponseText = false;
    responseText = null;
    hasRetryAfter = false;
    retryAfterSeconds = null;
    hasRetryAfterDate = false;
    retryAfterAsHttpDate = false;
    hasTitle = false;
    title = null;
    hasUpdateInterval = false;
    updateIntervalHours = null;
    hasRouting = false;
    routing = null;
    hasRoutingEnabled = false;
    routingEnabled = null;
    hasDelay = false;
    delayMs = null;
  }

  Map<String, Object?> toJson() => {
    if (hasAnnounce) 'announce': announce,
    if (hasAnnounce && announceBase64) 'announceBase64': true,
    if (hasExpire && expireAbsolute != null)
      'expireEpoch': expireAbsolute!.millisecondsSinceEpoch ~/ 1000,
    if (hasExpire && expireOffset != null)
      'expireSeconds': expireOffset!.inSeconds,
    if (hasExpire && expireAbsolute == null && expireOffset == null)
      'expire': null,
    if (hasStatus) 'status': status,
    if (hasResponseText) 'responseText': responseText,
    if (hasRetryAfter) 'retryAfter': retryAfterSeconds,
    if (hasRetryAfterDate)
      'retryAfterFormat': retryAfterAsHttpDate ? 'date' : 'seconds',
    if (hasTitle) 'title': title,
    if (hasUpdateInterval) 'updateIntervalHours': updateIntervalHours,
    if (hasRouting) 'routing': routing,
    if (hasRoutingEnabled) 'routingEnabled': routingEnabled,
    if (hasDelay) 'delayMs': delayMs,
  };
}

class LiveControlState {
  ControlOverrides global = ControlOverrides();
  final Map<String, ControlOverrides> byScenario = {};

  void resetAll() {
    global = ControlOverrides();
    byScenario.clear();
  }

  Map<String, Object?> toJson() => {
    'global': global.toJson(),
    'scenarios': {
      for (final entry in byScenario.entries) entry.key: entry.value.toJson(),
    },
  };
}

const Map<String, String> announcePresets = {
  'markdown':
      'Check *scheduled maintenance* on **Sunday** at '
      '[Status page](https://status.example.invalid/maintenance).',
  'lookalike':
      'Verify your plan at '
      '[Example VPN Docs](https://glitch-vpn.github.io.example-login.example/renew) '
      'before **Monday**.',
  'long':
      'Scheduled core upgrade across our European and Asian relays this '
      'weekend. Expect brief reconnects while nodes rotate keys and refresh '
      'routing tables across all regions. No action is needed in the app: '
      'existing subscriptions refresh automatically once maintenance wraps up, '
      'and traffic counters stay paused throughout the window. Check '
      '[Status page](https://status.example.invalid/upgrade) for live relay '
      'progress and regional timing details.',
  'one-word': 'Maintenance',
  'base64':
      'Check *scheduled maintenance* on **Sunday** — '
      '[Status page](https://status.example.invalid/maintenance).',
};

const String nativeRoutingProfileJson = '''
{
  "name": "Fake Provider Rules",
  "domainStrategy": "ipifnonmatch",
  "dns": {
    "servers": ["https://dns.example.invalid/dns-query"],
    "directServers": ["192.0.2.53"]
  },
  "reject": ["domain:ads.example.invalid"],
  "direct": ["domain:direct.example.invalid", "198.51.100.0/24"],
  "proxy": ["domain:proxy.example.invalid"]
}''';

const String legacyRoutingProfileJson = '''
{
  "Name": "Fake Legacy Rules",
  "DomainStrategy": "IPIfNonMatch",
  "RemoteDNSDomain": "https://dns.example.invalid/dns-query",
  "DomesticDNSIP": "192.0.2.53",
  "BlockSites": ["domain:ads.example.invalid"],
  "DirectSites": ["domain:direct.example.invalid"],
  "ProxySites": ["domain:proxy.example.invalid"]
}''';

const int defaultTrafficUpload = 12 * 1024 * 1024 * 1024;
const int defaultTrafficDownload = 38 * 1024 * 1024 * 1024;
const int defaultTrafficTotal = 100 * 1024 * 1024 * 1024;

class ProviderFixtureSet {
  const ProviderFixtureSet({
    required this.links,
    required this.clashYaml,
    required this.wireguardIni,
  });

  final List<String> links;
  final String clashYaml;
  final String wireguardIni;
}

/// Made-up servers strictly in RFC 5737 TEST-NET-1 (`192.0.2.0/24`) and
/// TEST-NET-2 (`198.51.100.0/24`), with random keys minted per server instance.
class FakeServerFixtures {
  FakeServerFixtures(Random random)
    : defaultSet = ProviderFixtureSet(
        links: _buildAllFormats(random),
        clashYaml: _buildDefaultClashYaml(random),
        wireguardIni: _buildWireguardIni(
          random,
          endpoint: '192.0.2.25:51820',
          address: '10.66.0.10/32',
          amnezia: true,
        ),
      ),
      providerA = ProviderFixtureSet(
        links: _buildProviderA(random),
        clashYaml: _buildProviderAClashYaml(random),
        wireguardIni: _buildWireguardIni(
          random,
          endpoint: '192.0.2.44:51820',
          address: '10.66.1.10/32',
          amnezia: false,
        ),
      ),
      providerB = ProviderFixtureSet(
        links: _buildProviderB(random),
        clashYaml: _buildProviderBClashYaml(random),
        wireguardIni: _buildWireguardIni(
          random,
          endpoint: '198.51.100.54:51820',
          address: '10.66.2.10/32',
          amnezia: true,
        ),
      ),
      providerC = ProviderFixtureSet(
        links: _buildProviderC(random),
        clashYaml: _buildProviderCClashYaml(random),
        wireguardIni: _buildWireguardIni(
          random,
          endpoint: '192.0.2.64:51820',
          address: '10.66.3.10/32',
          amnezia: false,
        ),
      );

  final ProviderFixtureSet defaultSet;
  final ProviderFixtureSet providerA;
  final ProviderFixtureSet providerB;
  final ProviderFixtureSet providerC;

  static List<String> _buildAllFormats(Random random) {
    final vlessUuid = _uuid(random);
    final vmessUuid = _uuid(random);
    final tuicUuid = _uuid(random);
    final trojanPassword = _secret(random);
    final shadowsocksPassword = _secret(random);
    final hysteriaPassword = _secret(random);
    final tuicPassword = _secret(random);
    final anytlsPassword = _secret(random);
    final socksPassword = _secret(random);
    final httpPassword = _secret(random);
    final realityKey = _base64UrlBytes(random, 32);
    final shortId = _hex(random, 4);

    final vmessPayload = base64.encode(
      utf8.encode(
        jsonEncode({
          'v': '2',
          'ps': '\u{1F1F3}\u{1F1F1} Amsterdam 02',
          'add': '192.0.2.12',
          'port': '443',
          'id': vmessUuid,
          'aid': '0',
          'scy': 'auto',
          'net': 'ws',
          'type': 'none',
          'host': 'vmess.example.invalid',
          'path': '/ws',
          'tls': 'tls',
          'sni': 'vmess.example.invalid',
        }),
      ),
    );

    final shadowsocksUserInfo = base64Url
        .encode(utf8.encode('aes-256-gcm:$shadowsocksPassword'))
        .replaceAll('=', '');

    final awgConfig = _buildWireguardIni(
      random,
      endpoint: '198.51.100.18:51820',
      address: '10.66.0.2/32',
      amnezia: true,
    );
    final awgPayload = base64Url
        .encode(utf8.encode(awgConfig))
        .replaceAll('=', '');

    final wireguardPrivateKey = Uri.encodeComponent(_wireguardKey(random));
    final wireguardPublicKey = Uri.encodeComponent(_wireguardKey(random));

    return [
      'vless://$vlessUuid@192.0.2.11:443'
          '?encryption=none&security=reality&type=tcp'
          '&sni=edge.example.invalid&pbk=$realityKey&sid=$shortId'
          '#${Uri.encodeComponent('\u{1F1E9}\u{1F1EA} Frankfurt 01')}',
      'vmess://$vmessPayload',
      'trojan://$trojanPassword@192.0.2.13:443'
          '?type=tcp&security=tls&sni=trojan.example.invalid'
          '#${Uri.encodeComponent('\u{1F1EC}\u{1F1E7} London 03')}',
      'ss://$shadowsocksUserInfo@198.51.100.14:8388'
          '#${Uri.encodeComponent('\u{1F1FA}\u{1F1F8} New York 04')}',
      'hysteria2://$hysteriaPassword@198.51.100.15:443'
          '?sni=hy2.example.invalid'
          '#${Uri.encodeComponent('\u{1F1EF}\u{1F1F5} Tokyo 05')}',
      'tuic://$tuicUuid:$tuicPassword@198.51.100.16:443'
          '?sni=tuic.example.invalid&congestion_control=bbr'
          '#${Uri.encodeComponent('\u{1F1F8}\u{1F1EC} Singapore 06')}',
      'anytls://$anytlsPassword@192.0.2.17:443'
          '?sni=anytls.example.invalid'
          '#${Uri.encodeComponent('\u{1F1EB}\u{1F1F7} Paris 07')}',
      'awg://$awgPayload#${Uri.encodeComponent('\u{1F1E8}\u{1F1ED} Zurich 08')}',
      'wireguard://$wireguardPrivateKey@192.0.2.19:51820'
          '?publickey=$wireguardPublicKey&address=10.66.0.3/32&mtu=1280'
          '#${Uri.encodeComponent('\u{1F1F8}\u{1F1EA} Stockholm 09')}',
      'socks5://fakeuser:$socksPassword@198.51.100.20:1080'
          '#${Uri.encodeComponent('\u{1F1E8}\u{1F1E6} Toronto 10')}',
      'https://fakeuser:$httpPassword@192.0.2.21:8443'
          '?sni=proxy.example.invalid'
          '#${Uri.encodeComponent('\u{1F1EB}\u{1F1EE} Helsinki 11')}',
      'mierus://fakeuser:${_secret(random)}@192.0.2.22'
          '?profile=${Uri.encodeQueryComponent('\u{1F1F3}\u{1F1F1} Amsterdam 12')}'
          '&port=443&protocol=TCP',
    ];
  }

  static String _buildWireguardIni(
    Random random, {
    required String endpoint,
    required String address,
    required bool amnezia,
  }) => [
    '[Interface]',
    'PrivateKey = ${_wireguardKey(random)}',
    'Address = $address',
    'DNS = 192.0.2.53',
    'MTU = 1280',
    if (amnezia) ...const [
      'Jc = 4',
      'Jmin = 40',
      'Jmax = 70',
      'S1 = 15',
      'S2 = 25',
      'H1 = 101',
      'H2 = 202',
      'H3 = 303',
      'H4 = 404',
    ],
    '',
    '[Peer]',
    'PublicKey = ${_wireguardKey(random)}',
    'AllowedIPs = 0.0.0.0/0, ::/0',
    'Endpoint = $endpoint',
    '',
  ].join('\n');

  static String _buildDefaultClashYaml(Random random) => '''
proxies:
  - name: "\u{1F1E9}\u{1F1EA} Clash Frankfurt"
    type: vless
    server: 192.0.2.31
    port: 443
    uuid: ${_uuid(random)}
    tls: true
    servername: clash-de.example.invalid
    network: tcp
  - name: "\u{1F1F3}\u{1F1F1} Clash Amsterdam"
    type: trojan
    server: 192.0.2.32
    port: 443
    password: ${_secret(random)}
    sni: clash-nl.example.invalid
  - name: "\u{1F1EF}\u{1F1F5} Clash Tokyo"
    type: ss
    server: 198.51.100.33
    port: 8388
    cipher: aes-256-gcm
    password: ${_secret(random)}
  - name: "\u{1F1F8}\u{1F1EC} Clash Singapore"
    type: hysteria2
    server: 198.51.100.34
    port: 443
    password: ${_secret(random)}
    sni: clash-sg.example.invalid
  - name: "\u{1F1E8}\u{1F1ED} Clash Zurich"
    type: wireguard
    server: 192.0.2.35
    port: 51820
    ip: 10.66.1.2
    private-key: ${_wireguardKey(random)}
    public-key: ${_wireguardKey(random)}
''';

  static String _buildProviderAClashYaml(Random random) => '''
proxies:
  - name: "\u{1F1E9}\u{1F1EA} Northwind DE-1"
    type: vless
    server: 192.0.2.41
    port: 443
    uuid: ${_uuid(random)}
    tls: true
    servername: de.northwind.example.invalid
    network: tcp
  - name: "\u{1F1F3}\u{1F1F1} Northwind NL-2"
    type: trojan
    server: 192.0.2.42
    port: 443
    password: ${_secret(random)}
    sni: nl.northwind.example.invalid
  - name: "\u{1F1FA}\u{1F1F8} Northwind US-3"
    type: hysteria2
    server: 192.0.2.43
    port: 443
    password: ${_secret(random)}
    sni: us.northwind.example.invalid
''';

  static String _buildProviderBClashYaml(Random random) => '''
proxies:
  - name: "\u{1F1EF}\u{1F1F5} Southstar JP-1"
    type: vless
    server: 198.51.100.51
    port: 443
    uuid: ${_uuid(random)}
    tls: true
    servername: jp.southstar.example.invalid
    network: ws
    ws-opts:
      path: /edge
  - name: "\u{1F1F8}\u{1F1EC} Southstar SG-2"
    type: tuic
    server: 198.51.100.52
    port: 443
    uuid: ${_uuid(random)}
    password: ${_secret(random)}
    sni: sg.southstar.example.invalid
  - name: "\u{1F1EC}\u{1F1E7} Southstar GB-3"
    type: anytls
    server: 198.51.100.53
    port: 443
    password: ${_secret(random)}
    sni: gb.southstar.example.invalid
''';

  static String _buildProviderCClashYaml(Random random) => '''
proxies:
  - name: "\u{1F1EB}\u{1F1F7} Westgate FR-1"
    type: vless
    server: 192.0.2.61
    port: 443
    uuid: ${_uuid(random)}
    tls: true
    servername: fr.westgate.example.invalid
    network: grpc
    grpc-opts:
      grpc-service-name: west
  - name: "\u{1F1F8}\u{1F1EA} Westgate SE-2"
    type: ss
    server: 198.51.100.62
    port: 8388
    cipher: aes-256-gcm
    password: ${_secret(random)}
  - name: "\u{1F1E8}\u{1F1E6} Westgate CA-3"
    type: wireguard
    server: 192.0.2.63
    port: 51820
    ip: 10.66.2.2
    private-key: ${_wireguardKey(random)}
    public-key: ${_wireguardKey(random)}
''';

  static List<String> _buildProviderA(Random random) => [
    'vless://${_uuid(random)}@192.0.2.41:443'
        '?encryption=none&security=tls&type=tcp&sni=de.northwind.example.invalid'
        '#${Uri.encodeComponent('\u{1F1E9}\u{1F1EA} Northwind DE-1')}',
    'trojan://${_secret(random)}@192.0.2.42:443'
        '?security=tls&sni=nl.northwind.example.invalid'
        '#${Uri.encodeComponent('\u{1F1F3}\u{1F1F1} Northwind NL-2')}',
    'hysteria2://${_secret(random)}@192.0.2.43:443'
        '?sni=us.northwind.example.invalid'
        '#${Uri.encodeComponent('\u{1F1FA}\u{1F1F8} Northwind US-3')}',
  ];

  static List<String> _buildProviderB(Random random) => [
    'vless://${_uuid(random)}@198.51.100.51:443'
        '?encryption=none&security=tls&type=ws&path=/edge'
        '&sni=jp.southstar.example.invalid'
        '#${Uri.encodeComponent('\u{1F1EF}\u{1F1F5} Southstar JP-1')}',
    'tuic://${_uuid(random)}:${_secret(random)}@198.51.100.52:443'
        '?sni=sg.southstar.example.invalid'
        '#${Uri.encodeComponent('\u{1F1F8}\u{1F1EC} Southstar SG-2')}',
    'anytls://${_secret(random)}@198.51.100.53:443'
        '?sni=gb.southstar.example.invalid'
        '#${Uri.encodeComponent('\u{1F1EC}\u{1F1E7} Southstar GB-3')}',
  ];

  static List<String> _buildProviderC(Random random) => [
    'vless://${_uuid(random)}@192.0.2.61:443'
        '?encryption=none&security=tls&type=grpc&serviceName=west'
        '&sni=fr.westgate.example.invalid'
        '#${Uri.encodeComponent('\u{1F1EB}\u{1F1F7} Westgate FR-1')}',
    'ss://${base64Url.encode(utf8.encode('aes-256-gcm:${_secret(random)}')).replaceAll('=', '')}'
        '@198.51.100.62:8388'
        '#${Uri.encodeComponent('\u{1F1F8}\u{1F1EA} Westgate SE-2')}',
    'wireguard://${Uri.encodeComponent(_wireguardKey(random))}@192.0.2.63:51820'
        '?publickey=${Uri.encodeComponent(_wireguardKey(random))}&address=10.66.2.2/32'
        '#${Uri.encodeComponent('\u{1F1E8}\u{1F1E6} Westgate CA-3')}',
  ];

  static String _uuid(Random random) {
    final bytes = _randomBytes(random, 16);
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex =
        [
          for (final byte in bytes) byte.toRadixString(16).padLeft(2, '0'),
        ].join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-'
        '${hex.substring(20)}';
  }

  static String _secret(Random random) => _base64UrlBytes(random, 18);

  static String _wireguardKey(Random random) =>
      base64.encode(_randomBytes(random, 32));

  static String _base64UrlBytes(Random random, int length) =>
      base64Url.encode(_randomBytes(random, length)).replaceAll('=', '');

  static String _hex(Random random, int byteCount) =>
      [
        for (final byte in _randomBytes(random, byteCount))
          byte.toRadixString(16).padLeft(2, '0'),
      ].join();

  static Uint8List _randomBytes(Random random, int length) {
    final bytes = Uint8List(length);
    for (var i = 0; i < length; i++) {
      bytes[i] = random.nextInt(256);
    }
    return bytes;
  }
}

/// Encodes a header value with `base64:` when [forceBase64] is set or when it
/// contains bytes outside printable ASCII, matching the app's `profile-title`
/// and `announce` decoders.
String encodeHeaderText(String value, {bool forceBase64 = false}) {
  final asciiOnly = value.codeUnits.every(
    (unit) => unit >= 0x20 && unit <= 0x7e,
  );
  if (!forceBase64 && asciiOnly) return value;
  return 'base64:${base64.encode(utf8.encode(value))}';
}
