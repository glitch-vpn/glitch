// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'clash_yaml.dart' show ClashMap, unreadableKey;
import 'flexible_base64.dart';
import 'link_parser.dart' show isRawWireguardConfig;
import 'link_syntax.dart';
import 'mihomo_document.dart';
import 'stored_document.dart';
import 'vmess_link.dart';

/// Whether every setting [link] writes is one known to have the core ask no DNS
/// server the link names and dial through nothing else. A setting not listed
/// here, one that does not read and a form not read here all answer no: what the
/// core makes of them is not known.
///
/// An XHTTP download with an address of its own and a TUIC server with an `ip`
/// pass: the core connects to that address as well.
bool holdsOnlyHarmlessSettings(String link) {
  final text = trimLikeGo(link);
  if (isDocumentLink(text)) {
    final document = StoredDocument.read(text);
    return document != null &&
        _isHarmless(
          document.chain,
          document.mihomo ? _mihomoSettings : _xraySettings,
          mihomo: document.mihomo,
        );
  }
  if (isRawWireguardConfig(text)) return _isHarmlessConfig(text);

  final schemeEnd = text.indexOf('://');
  if (schemeEnd < 0) return false;
  switch (text.substring(0, schemeEnd).toLowerCase()) {
    case 'awg':
      final config = _payloadOf(text, schemeEnd);
      return config != null && _isHarmlessConfig(config);
    case 'vmess' when isVmessJsonLink(text):
      return _isHarmlessJson(_payloadOf(text, schemeEnd), _linkSettings) ??
          false;
    case 'wireguard' || 'wg':
      return firstQueryValues(rawLinkQuery(text)).keys.every(
        (key) => _wireguardSettings.contains(trimLikeGo(key).toLowerCase()),
      );
    case 'vless' ||
        'vmess' ||
        'trojan' ||
        'ss' ||
        'hysteria2' ||
        'hy2' ||
        'hysteria' ||
        'tuic' ||
        'anytls' ||
        'mierus' ||
        'socks' ||
        'socks5' ||
        'socks5h' ||
        'http' ||
        'https':
      return _isHarmless(
        firstQueryValues(rawLinkQuery(text)),
        _linkSettings,
        mihomo: false,
      );
    default:
      return false;
  }
}

String? _payloadOf(String link, int schemeEnd) {
  final hash = link.indexOf('#');
  return decodeBase64Flexible(
    trimLikeGo(link.substring(schemeEnd + 3, hash < 0 ? null : hash)),
  );
}

bool _isHarmlessConfig(String config) => config
    .split('\n')
    .map(trimLikeGo)
    .where((line) => line.isNotEmpty && !line.startsWith(RegExp('[#;[]')))
    .every(
      (line) => _wireguardSettings.contains(
        trimLikeGo(line.split('=').first).toLowerCase(),
      ),
    );

/// Null where [json] does not read as JSON.
bool? _isHarmlessJson(String? json, Set<String> names) {
  if (json == null) return null;
  try {
    return _isHarmless(readDocumentJson(json), names, mihomo: false);
  } on FormatException {
    return null;
  }
}

/// A field named twice is not harmless: Go joins the two, and what the first
/// said may stand.
bool _isHarmless(Object? written, Set<String> names, {required bool mihomo}) {
  // A list in place of recursion: the depth is the provider's to choose.
  final pending = [written];
  while (pending.isNotEmpty) {
    switch (pending.removeLast()) {
      case final List<Object?> items:
        pending.addAll(items);
      case final ClashMap fields:
        for (final MapEntry(:key, :value) in fields.entries) {
          if (key == unreadableKey) return false;
          if (value == null) continue;
          switch (documentKey(key, mihomo: mihomo)) {
            // The names of headers are the provider's, and none is a setting.
            case 'headers':
            case 'ws-headers' when mihomo:
              break;
            case 'ech-opts' when mihomo:
              if (value is! ClashMap || _asksForEchKey(value)) return false;
              pending.add(value);
            case 'ech' || 'echconfiglist' when !mihomo:
              if (_isEchLookup(value)) return false;
            case 'extra' || 'fm' || 'finalmask' when !mihomo:
              if (value is! String) {
                pending.add(value);
              } else if (!_isHarmlessText(value)) {
                return false;
              }
            case 'plugin' when value is String && !mihomo:
              if (!_isHarmlessPlugin(value)) return false;
            case final name when names.contains(name):
              pending.add(value);
            default:
              return false;
          }
        }
    }
  }
  return true;
}

/// Whether [value], settings a link holds as text, is harmless. The core takes
/// the JSON as it stands, or decoded once more where Go does not read it so.
/// [readDocumentJson] reads some that Go does not, so which of the two the core
/// takes is not known here: every one that reads has to be harmless.
bool _isHarmlessText(String value) {
  final text = trimLikeGo(value);
  if (text.isEmpty) return true;
  final readings =
      [
        text,
        unescapeShareText(text, plusIsSpace: true),
      ].map((json) => _isHarmlessJson(json, _xraySettings)).nonNulls;
  return readings.isNotEmpty && readings.every((isHarmless) => isHarmless);
}

/// A Shadowsocks plugin as SIP002 writes it: its name, then its settings.
bool _isHarmlessPlugin(String plugin) =>
    trimLikeGo(plugin).isEmpty ||
    _plugins.contains(plugin.split(';').first) &&
        plugin
            .split(';')
            .skip(1)
            .where((setting) => setting.isNotEmpty)
            .every(
              (setting) => _pluginSettings.contains(
                trimLikeGo(setting.split('=').first),
              ),
            );

/// Whether mihomo asks for the key: not plainly switched off, with none given.
bool _asksForEchKey(ClashMap options) =>
    (options.field('enable', mihomo: true) ?? false) != false &&
    _isEchLookup(switch (options.field('config', mihomo: true)) {
      final key? when '$key'.trim().isNotEmpty => key,
      _ => '1',
    });

/// Whether [ech], a link's setting, is anything but none and a key given with it.
bool _isEchLookup(Object? ech) {
  final value = trimLikeGo('${ech ?? ''}').toLowerCase();
  // A query left unescaped turns the plus sign of a key into a space.
  return !const {'', '0', 'false', 'none'}.contains(value) &&
      (const {'1', 'true'}.contains(value) || !_echKey.hasMatch(value));
}

final _echKey = RegExp(r'^[a-z0-9+/ ]+=*$');

Set<String> _words(String text) => text.trim().split(RegExp(r'\s+')).toSet();

const _plugins = {
  'simple-obfs',
  'obfs-local',
  'obfs',
  'v2ray-plugin',
  'shadow-tls',
};

final _pluginSettings = _words('''
  alpn fast-open fingerprint host mode mux name-cert-verify obfs obfs-host
  obfs-uri password path skip-cert-verify tls version
''');

/// Of a WireGuard link and of a config. Its `dns` is asked inside the tunnel.
final _wireguardSettings = _words('''
  address allowedips contentpaddingaddition disablecookies dns endpoint h1
  h2 h3 h4 headerprotectionkey i1 i2 i3 i4 i5 ip itime j1 j2 j3 jc jmax jmin
  keepalive keepalivetimeout listenport localaddress maxhandshakeattempts
  mtu peerpub peerpublickey persistentkeepalive pk presharedkey privatekey
  psk pub publickey randomtrailers rejectaftertime rekeyaftertime
  rekeytimeout reserved s1 s2 s3 s4 table
''');

/// Of the links with a query and of v2rayN's JSON, which holds XHTTP's settings
/// beside its own. The core does not read `class`, `fastopen`, `hiddify`,
/// `prefix`, `reduce_rtt` and `verify_cert`, which panels write.
final _linkSettings = _xraySettings.union(
  _words('''
    add aid allow_insecure bbr-profile class congestion_control cs disable_sni
    down downmbps ed eh fastopen fp fragment group handshake-mode headertype
    hiddify hop-interval hop_interval hopinterval hpkp insecure maxpacketsize
    minpacketsize mport mporthopint multiplexing net noises obfs
    obfs-max-packet-size obfs-min-packet-size obfs-password outline
    packet-encoding packetencoding pbk pcs peer pinsha256 pqv prefix profile
    ps quicsecurity reduce_rtt remarks scy sid sil sit skip-cert-verify sni
    spx tfo tls traffic-pattern udp-relay-mode udp_relay_mode up upmbps v vcn
    verify_cert x_padding_bytes
  '''),
);

/// Of an Xray outbound, lower-cased: the core's
/// `internal/xrayconfig/testdata/document_settings.txt` without what a server
/// alone reads, what names a file, an interface, another outbound or an address
/// to ask, and WireGuard; and with `scMaxConcurrentPosts` and `tcpNoDelay`, which
/// panels write and Xray does not read.
final _xraySettings = _words('''
  address allowinsecure alpn alterid args ascii auth authority bbrprofile
  brutaldisablelosscompensation brutaldown brutalup buildchain bytes capture
  certificate certificates ciphersuites client clients cmaxreusetimes
  concurrency congestion curvepreferences custom_table custom_tables
  customtable customtables cwndmultiplier debug delay delays
  disablechromeparrot disablegso disablepathmtudiscovery disablestatelessreset
  disablesystemroot domainstrategy downlinkcapacity downloadsettings email
  enabled enablesessionresumption encryption errors experiments fingerprint
  flow from grpcsettings happyeyeballs header health_check_timeout
  heartbeatperiod hkeepaliveperiod hmaxrequesttimes hmaxreusablesecs host
  httpupgradesettings hysteriasettings id idle_timeout
  initconnectionreceivewindow initial_windows_size initstreamreceivewindow
  interleave interval kcpsettings keepaliveperiod key left length lengths
  level mark maxclientver maxconcurrency maxconcurrenttry
  maxconnectionreceivewindow maxconnections maxidletimeout maxincomingstreams
  maxsendingwindow maxsplit maxstreamreceivewindow maxtimediff maxversion
  metadata method minclientver minversion mldsa65verify mode mtu multimode
  multiplex mux network nogrpcheader noise nosseheader ocspstapling
  onetimeloading op packet packets packetsize padding_max padding_min
  paddingmax paddingmin pass password path penetrate permit_without_stream
  pinnedpeercertificatechainsha256 pinnedpeercertsha256 port ports
  prioritizeipv6 protocol publickey quicparams rand randrange rawsettings
  realitysettings reason rejectunknownsni request reset response reuse right
  scmaxbufferedposts scmaxconcurrentposts scmaxeachpostbytes
  scminpostsintervalms script scstreamupserversecs security seed seqkey
  seqplacement server servermaxheaderbytes servername servernames servers
  servicename sessionidkey sessionidlength sessionidplacement sessionidtable
  settings shortid shortids show sockopt spiderx splithttpsettings status
  streamsettings tcp tcpcongestion tcpfastopen tcpkeepaliveidle
  tcpkeepaliveinterval tcpmaxseg tcpmptcp tcpnodelay tcpsettings
  tcpusertimeout tcpwindowclamp testpre testseed tlssettings to transform
  trustedxforwardedfor trydelayms tti type u64 udp udphop udpidletimeout uot
  uotversion uplinkcapacity uplinkchunksize uplinkdatakey uplinkdataplacement
  uplinkhttpmethod usage user user_agent users usesystemca v6only value
  verifypeercertbyname verifypeercertinnames version vnext wssettings
  xhttpsettings xmux xpaddingbytes xpaddingheader xpaddingkey xpaddingmethod
  xpaddingobfsmode xpaddingplacement xudpconcurrency xudpproxyudp443 xver
''');

/// Of a mihomo proxy, lower-cased with dashes: the core's
/// `internal/mihomoconfig/testdata/document_options.txt` without what the core
/// refuses.
final _mihomoSettings = _words('''
  alpn alterid authenticated-length bbr-profile c-max-reuse-times
  certificate cipher client-fingerprint client-metadata config
  congestion-controller cwnd disable-mtu-discovery disable-reuse disable-sni
  down download-settings early-data-header-name enable enabled encryption
  fast-open fingerprint flow force-tls12 global-padding grpc-opts
  grpc-service-name grpc-user-agent h-keep-alive-period h-max-request-times
  h-max-reusable-secs h2-opts handshake-mode handshake-timeout
  heartbeat-interval hop-interval host http-opts idle-session-check-interval
  idle-session-timeout initial-connection-receive-window
  initial-stream-receive-window ip ip-version jls-opts max-concurrency
  max-connection-receive-window max-connections max-datagram-frame-size
  max-early-data max-open-streams max-stream-receive-window max-streams
  max-udp-relay-packet-size method min-idle-session min-streams mode mptcp
  multiplexing mux name name-cert-verify network no-grpc-header obfs
  obfs-max-packet-size obfs-min-packet-size obfs-param obfs-password
  only-tcp packet-addr packet-encoding padding password path ping-interval
  plugin plugin-opts port port-range ports private-key protocol
  protocol-param public-key query-server-name reality-opts recv-window
  recv-window-conn reduce-rtt request-timeout restls-opts restls-script
  reuse-settings routing-mark sc-max-each-post-bytes
  sc-min-posts-interval-ms seq-key seq-placement server servername
  session-key session-length session-placement session-table shadow-tls-opts
  short-id skip-cert-verify smux sni ss-opts statistic
  support-x25519mlkem768 tfo tls token traffic-pattern transport type udp
  udp-mtu udp-over-stream udp-over-stream-version udp-over-tcp
  udp-over-tcp-version udp-relay-mode up uplink-chunk-size uplink-data-key
  uplink-data-placement uplink-http-method username uuid v2ray-http-upgrade
  v2ray-http-upgrade-fast-open version version-hint ws-opts x-padding-bytes
  x-padding-header x-padding-key x-padding-method x-padding-obfs-mode
  x-padding-placement xhttp-opts xudp
''');
