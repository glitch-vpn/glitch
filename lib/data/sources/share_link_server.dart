// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// Reads the links the core cuts by hand: socks and http proxies
// (`internal/proxylink/proxylink.go`) and WireGuard URIs
// (`internal/awgconfig/wireguardlink.go`). A link the core refuses is refused
// here, since a saved link the core cannot run fails the whole connect.

import 'dart:convert';
import 'dart:io' show InternetAddress, InternetAddressType;

import 'document_server.dart';
import 'harmless_settings.dart';
import 'link_parser.dart'
    show
        LinkFailed,
        LinkParseResult,
        LinkParsed,
        decodeLinkFragment,
        shadowsocksCipher,
        splitCountryFlag;
import 'link_syntax.dart';
import 'mihomo_document.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'share_link.dart';
import 'vmess_link.dart';

LinkParseResult _failed(ParseFailure failure) => LinkFailed(failure);

LinkParseResult _refused(String link, ShareLinkRefusal refusal) =>
    _failed(switch (refusal) {
      ShareLinkRefusal.malformed => MalformedLink(
        redactEntry(link),
        'not a valid link',
      ),
      ShareLinkRefusal.endpoint => MissingEndpoint(redactEntry(link)),
    });

/// The name a link's fragment gives, read as every other link's is, so that the
/// name [relabelLink] writes comes back unchanged.
String _nameOf(ShareLinkParts parts) =>
    decodeLinkFragment(parts.rawFragment) ?? '';

ServerProtocol? proxyProtocolOfScheme(String scheme) => switch (scheme) {
  'socks' || 'socks5' || 'socks5h' => ServerProtocol.socks,
  'http' || 'https' => ServerProtocol.http,
  _ => null,
};

/// Whether [link] has the shape of an `http(s)://` proxy link and a login or a
/// name as well, which is what tells a pasted server from a subscription
/// address or a captive portal's page.
bool namesHttpProxyServer(String link) =>
    _httpProxyHasLoginOrName(link) == true;

/// Whether [link] has the shape of an `http(s)://` proxy link and neither a
/// login nor a name.
bool isBareHttpAddress(String link) => _httpProxyHasLoginOrName(link) == false;

/// Null when [link] is no `http(s)://` proxy link.
bool? _httpProxyHasLoginOrName(String link) {
  final read = readProxyLink(link);
  if (read is! LinkParsed || read.server.protocol != ServerProtocol.http) {
    return null;
  }
  return switch (splitShareLink(link)) {
    ShareLinkCut(:final parts) =>
      parts.userInfo.isNotEmpty || _nameOf(parts).isNotEmpty,
    ShareLinkRefused() => null,
  };
}

/// The scheme of [link], lower-cased, as an [UnsupportedScheme] names it.
UnsupportedScheme unreadHttpEntry(String link) => UnsupportedScheme(
  redactEntry(link),
  link.substring(0, link.indexOf('://')).toLowerCase(),
);

const _skipVerificationKeys = ['allowInsecure', 'insecure', 'allow_insecure'];

/// The `socks://`, `socks5://`, `socks5h://`, `http://` and `https://` proxy of
/// the core's `proxylink.Parse`, with a port required and `socks4://` unread.
///
/// An `http(s)://` line is taken for a server only in the shape a proxy link
/// has: a port, no path and no query but `sni` and `pcs`. Any other
/// `http(s)://` text is a page, and comes back as an [UnsupportedScheme].
LinkParseResult readProxyLink(String link) {
  final trimmed = trimLikeGo(link);
  return switch (splitShareLink(trimmed)) {
    // A web address the core cannot cut is a page, not a broken proxy link: a
    // malformed link would clear a signed subscription's list.
    ShareLinkRefused() when _isHttpScheme(trimmed) => _failed(
      unreadHttpEntry(trimmed),
    ),
    ShareLinkRefused(:final refusal) => _refused(trimmed, refusal),
    ShareLinkCut(:final parts) => _proxyLinkOf(trimmed, parts),
  };
}

bool _isHttpScheme(String link) {
  final lower = link.toLowerCase();
  return lower.startsWith('http://') || lower.startsWith('https://');
}

LinkParseResult _proxyLinkOf(String trimmed, ShareLinkParts parts) {
  final protocol = proxyProtocolOfScheme(parts.scheme);
  if (protocol == null) {
    return _failed(
      UnsupportedScheme(redactEntry(trimmed), schemeOrEmpty(parts.scheme)),
    );
  }
  final isTls = parts.scheme == 'https';
  final isHttp = protocol == ServerProtocol.http;
  final page = _failed(
    UnsupportedScheme(redactEntry(trimmed), schemeOrEmpty(parts.scheme)),
  );

  if (parts.port == 0) {
    return isHttp ? page : _failed(MissingEndpoint(redactEntry(trimmed)));
  }
  if (isHttp && parts.path.isNotEmpty && parts.path != '/') return page;

  if (!_hasReadableCredentials(parts.userInfo)) {
    return _failed(MalformedLink(redactEntry(trimmed), 'unreadable login'));
  }

  if (isTls || isHttp) {
    final query = parseShareQuery(parts.rawQuery);
    if (query == null) {
      return isTls
          ? _failed(MalformedLink(redactEntry(trimmed), 'malformed query'))
          : page;
    }
    if (isTls && _skipsVerification(query)) {
      return _failed(MalformedLink(redactEntry(trimmed), 'skips verification'));
    }
    if (query.keys.any((key) => key != 'sni' && key != 'pcs')) return page;
  }

  final name = splitCountryFlag(_nameOf(parts));
  return LinkParsed(
    ParsedServer(
      rawLink: trimmed,
      protocol: protocol,
      name: name.name.isEmpty ? hostAndPort(parts.host, parts.port) : name.name,
      host: parts.host,
      port: parts.port,
      countryCode: name.countryCode,
    ),
  );
}

bool _skipsVerification(Map<String, String> query) =>
    _skipVerificationKeys.any((key) => _isSet(query[key]));

/// The core's `flagSet`.
bool _isSet(String? value) =>
    const {'1', 'true'}.contains(trimLikeGo(value ?? '').toLowerCase());

/// `proxylink.credentials`: a userinfo with no `:` has to be the base64 of one
/// that has.
bool _hasReadableCredentials(String userInfo) {
  if (userInfo.isEmpty || userInfo.contains(':')) return true;
  final bytes = decodeShareBase64(trimLikeGo(userInfo));
  return bytes != null &&
      bytes.contains(0x3a) &&
      !hasControlCharacter(utf8.decode(bytes, allowMalformed: true));
}

/// What the core's `awgconfig.linkToINI` reads of a `wireguard://` or `wg://`
/// link: v2rayNG's and v2rayN's keys (`publickey`, `presharedkey`, `address`,
/// `mtu`, `reserved`, `dns`) and Hiddify's (`privatekey` or `pk`,
/// `peerpublickey`, `peerpub` or `pub`, `ip` or `localaddress`, `allowedips`,
/// `psk`, `keepalive`), plus the AmneziaWG keys, any of which makes the link AmneziaWG.
LinkParseResult readWireguardLink(String link) {
  final trimmed = trimLikeGo(link);
  return switch (splitShareLink(trimmed)) {
    ShareLinkRefused(:final refusal) => _refused(trimmed, refusal),
    ShareLinkCut(:final parts) => _wireguardLinkOf(trimmed, parts),
  };
}

LinkParseResult _wireguardLinkOf(String trimmed, ShareLinkParts parts) {
  if (parts.port == 0) return _failed(MissingEndpoint(redactEntry(trimmed)));

  final query = _wireguardQuery(parts.rawQuery);
  if (query == null || !_isReadableWireguardQuery(parts, query)) {
    return _failed(MalformedLink(redactEntry(trimmed), 'unreadable link'));
  }

  final name = splitCountryFlag(_nameOf(parts));
  return LinkParsed(
    ParsedServer(
      rawLink: trimmed,
      protocol:
          _amneziaKeys.any((key) => (query[key] ?? '').isNotEmpty)
              ? ServerProtocol.amneziaWg
              : ServerProtocol.wireguard,
      name: name.name.isEmpty ? hostAndPort(parts.host, parts.port) : name.name,
      host: parts.host,
      port: parts.port,
      countryCode: name.countryCode,
    ),
  );
}

const _amneziaKeys = [
  'jc',
  'jmin',
  'jmax',
  's1',
  's2',
  's3',
  's4',
  'h1',
  'h2',
  'h3',
  'h4',
  'i1',
  'i2',
  'i3',
  'i4',
  'i5',
];

/// `linkQuery`: keys folded to lower case, the first occurrence of each
/// winning even when empty, values with `+` kept (a base64 key is written with
/// it unescaped as often as not) except in `i1` to `i5`, where it is a space.
Map<String, String>? _wireguardQuery(String rawQuery) {
  final query = <String, String>{};
  for (final pair in rawQuery.split('&')) {
    final equals = pair.indexOf('=');
    final rawKey = equals < 0 ? pair : pair.substring(0, equals);
    final rawValue = equals < 0 ? '' : pair.substring(equals + 1);
    final key = unescapeShareText(rawKey, plusIsSpace: false);
    var value = unescapeShareText(rawValue, plusIsSpace: false);
    if (key == null || value == null) return null;

    final folded = trimLikeGo(key).toLowerCase();
    if (_isInitialPacketKey.hasMatch(folded)) {
      value = value.replaceAll('+', ' ');
    }
    if (folded.isNotEmpty && !query.containsKey(folded)) {
      query[folded] = trimLikeGo(value);
    }
  }
  return query;
}

final _isInitialPacketKey = RegExp(r'^i[1-5]$');

String? _firstOf(Map<String, String> query, List<String> keys) {
  for (final key in keys) {
    final value = query[key];
    if (value != null && value.isNotEmpty) return value;
  }
  return null;
}

bool _isReadableWireguardQuery(
  ShareLinkParts parts,
  Map<String, String> query,
) {
  final privateKey =
      parts.userInfo.isNotEmpty
          ? parts.userInfo
          : _firstOf(query, const ['privatekey', 'pk']) ?? '';
  if (!_isKey(privateKey)) return false;
  if (!_isKey(
    _firstOf(query, const ['publickey', 'peerpublickey', 'pub', 'peerpub']) ??
        '',
  )) {
    return false;
  }
  if (!_areAddresses(
    _firstOf(query, const ['address', 'ip', 'localaddress']) ?? '',
  )) {
    return false;
  }
  final mtu = query['mtu'] ?? '';
  if (mtu.isNotEmpty) {
    final value = parseDecimal(mtu);
    if (value == null || value <= 0) return false;
  }
  final presharedKey = _firstOf(query, const ['presharedkey', 'psk']);
  if (presharedKey != null && !_isKey(presharedKey)) return false;
  final keepalive = query['keepalive'] ?? '';
  if (keepalive.isNotEmpty && !_isRange(keepalive)) return false;
  final reserved = query['reserved'] ?? '';
  return reserved.isEmpty || parseReservedBytes(reserved) != null;
}

List<String> _list(String value) =>
    value.split(_listSeparator).where((part) => part.isNotEmpty).toList();

/// `awgconfig.KeyBytes`: 32 bytes as 64 hex digits (with an optional `hex:` or
/// `0x`) or as standard base64, padded or not, or unpadded URL base64.
bool _isKey(String value) {
  var key = trimLikeGo(value);
  if (key.startsWith('hex:')) key = key.substring(4);
  if (key.startsWith('0x')) key = key.substring(2);

  if (_hexDigits.hasMatch(key) && key.length.isEven) return key.length == 64;
  if (key.contains('=') && _urlOnlyCharacter.hasMatch(key)) return false;
  return decodeShareBase64(key)?.length == 32;
}

final _hexDigits = RegExp(r'^[0-9a-fA-F]*$');
final _listSeparator = RegExp('[, ]');
final _urlOnlyCharacter = RegExp('[-_]');
final _prefixLength = RegExp(r'^(?:0|[1-9][0-9]*)$');
final _decimalDigits = RegExp(r'^[0-9]+$');
final _threeBytesBase64 = RegExp(r'^[A-Za-z0-9+/]{4}$');

const _ipv4Octet = r'(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])';
final _ipv4 = RegExp('^$_ipv4Octet(?:\\.$_ipv4Octet){3}\$');

/// Go's `netip.ParseAddr`: an IPv4 without leading zeros, or an IPv6, which
/// may carry a zone after `%`. IPv6 parsing is [InternetAddress.tryParse]'s,
/// which takes at least what `netip` takes.
bool _isAddress(String text, {bool allowZone = false}) {
  if (_ipv4.hasMatch(text)) return true;
  final zone = text.indexOf('%');
  if (zone >= 0 && (!allowZone || zone == text.length - 1)) return false;
  final address = zone < 0 ? text : text.substring(0, zone);
  return address.contains(':') &&
      InternetAddress.tryParse(address)?.type == InternetAddressType.IPv6;
}

bool _areAddresses(String value) {
  for (final field in _list(value)) {
    final slash = field.indexOf('/');
    if (slash < 0) {
      if (!_isAddress(field, allowZone: true)) return false;
      continue;
    }
    final address = field.substring(0, slash);
    final bits = field.substring(slash + 1);
    final longest = address.contains(':') ? 128 : 32;
    final isLength =
        _prefixLength.hasMatch(bits) &&
        (int.tryParse(bits) ?? longest + 1) <= longest;
    if (!_isAddress(address) || !isLength) return false;
  }
  return true;
}

/// `awgconfig.CheckRange`: `lo` or `lo-hi`, both unsigned 32-bit, lo <= hi.
bool _isRange(String value) {
  final dash = value.indexOf('-');
  final low = _unsigned32(dash < 0 ? value : value.substring(0, dash));
  if (low == null) return false;
  if (dash < 0) return true;
  final high = _unsigned32(value.substring(dash + 1));
  return high != null && high >= low;
}

int? _unsigned32(String text) {
  if (!_decimalDigits.hasMatch(text)) return null;
  final value = int.tryParse(text);
  return value != null && value <= 0xffffffff ? value : null;
}

/// Whether an http-protocol link is an `https://` proxy, a proxy over TLS.
bool isTlsProxyLink(ServerProtocol protocol, String rawLink) =>
    protocol == ServerProtocol.http &&
    trimLikeGo(rawLink).toLowerCase().startsWith('https://');

/// The link's settings under the URI form's keys, for protocols that choose
/// their TLS layer.
Map<String, String>? proxyLinkParameters(
  ServerProtocol protocol,
  String rawLink,
) => switch (protocol) {
  ServerProtocol.vless ||
  ServerProtocol.trojan => firstQueryValues(rawLinkQuery(rawLink)),
  ServerProtocol.vmess => readVmessLink(rawLink)?.params,
  _ => null,
};

/// The link's named TLS layer, if configurable, and whether it is cleartext.
({String? security, bool isUnencrypted}) proxyLinkProtection(
  ServerProtocol protocol,
  String rawLink,
) {
  if (documentProtection(protocol, rawLink) case final protection?) {
    return (
      security: protection.security,
      isUnencrypted: protection.isUnencrypted,
    );
  }
  final parameters = proxyLinkParameters(protocol, rawLink);
  final security = switch (_linkOption(parameters?['security'])) {
    'reality' when carriesReality(parameters?['type'] ?? '') => 'reality',
    'tls' => 'tls',
    _ when protocol == ServerProtocol.trojan => 'tls',
    _ => null,
  };
  const noEncryption = {'', 'none'};
  final isUnencrypted = switch (protocol) {
    ServerProtocol.socks => true,
    ServerProtocol.http => !isTlsProxyLink(protocol, rawLink),
    ServerProtocol.vless =>
      security == null &&
          noEncryption.contains(_linkOption(parameters?['encryption'])),
    _ => false,
  };
  final download = _downloadProtection(protocol, parameters);
  return (
    security: download != null && download.security == null ? null : security,
    isUnencrypted: isUnencrypted || (download?.isUnencrypted ?? false),
  );
}

/// What protects the connection that the `extra` of an XHTTP link downloads
/// over, null where it has none of its own.
DocumentProtection? _downloadProtection(
  ServerProtocol protocol,
  Map<String, String>? parameters,
) {
  final extra = parameters?['extra'];
  if (extra == null) return null;
  return streamDownloadProtection(protocol, {
    'network': _linkOption(parameters?['type']),
    'xhttpsettings': {'extra': readXhttpExtra(extra)},
  }, _linkOption(parameters?['encryption']));
}

bool isUnencryptedProxyLink(ServerProtocol protocol, String rawLink) =>
    proxyLinkProtection(protocol, rawLink).isUnencrypted;

/// Whether a download may go through the server of [rawLink] past the Windows
/// kill switch with nobody asked, where nothing leaves but the encrypted
/// connections to the addresses the link gives the server, a download address of
/// its own among them, and the lookups of their names. Two kinds do not carry:
///
/// - the network on the way would read whom the download is from;
/// - the link holds a setting not known to be harmless
///   ([holdsOnlyHarmlessSettings]), such as an ECH key to be asked for from
///   whatever DNS server it names, or a form the service never opens, such as an
///   Xray document with WireGuard.
bool carriesPastKillSwitch(ServerProtocol protocol, String rawLink) =>
    !_sendsInTheClear(protocol, rawLink) && holdsOnlyHarmlessSettings(rawLink);

/// Whether the network on the way to the server reads which host a connection
/// through it is for: the core's `pinger.SendsInTheClear`.
bool _sendsInTheClear(ServerProtocol protocol, String rawLink) =>
    isUnencryptedProxyLink(protocol, rawLink) ||
    const {
          ServerProtocol.shadowsocks,
          ServerProtocol.shadowsocksR,
        }.contains(protocol) &&
        const {'', 'none', 'plain', 'dummy'}.contains(
          _linkOption(documentCipher(rawLink) ?? shadowsocksCipher(rawLink)),
        );

String _linkOption(String? value) => trimLikeGo(value ?? '').toLowerCase();

/// Whether [rawLink] has the core connect without checking the server's
/// certificate, as `mihomoconfig`'s `hysteriaProxy`, `tuicProxy` and
/// `applyCertChecks` read it; the xray engine refuses such a link. A link that pins the
/// certificate or names the one to verify is still checked, and REALITY
/// authenticates the server by its key.
bool skipsCertificateCheck(ServerProtocol protocol, String rawLink) {
  if (documentProtection(protocol, rawLink) case final protection?) {
    return protection.skipsCheck;
  }
  switch (protocol) {
    case ServerProtocol.hysteria || ServerProtocol.hysteria2:
      final query = firstQueryValues(rawLinkQuery(rawLink));
      if (query['pinSHA256'] case final pin? when pin.isNotEmpty) {
        query['pcs'] = pin;
      }
      return _skipsUnpinned(query);
    case ServerProtocol.tuic:
      // mihomo skips the check on a TUIC link that sends no server name.
      final query = firstQueryValues(rawLinkQuery(rawLink));
      return (_skipsVerification(query) || _isSet(query['disable_sni'])) &&
          !_pinsCertificate(query);
    case ServerProtocol.anytls:
      return _skipsUnpinned(firstQueryValues(rawLinkQuery(rawLink)));
    case ServerProtocol.vless || ServerProtocol.vmess:
      final parameters = proxyLinkParameters(protocol, rawLink);
      return parameters != null &&
              _linkOption(parameters['security']) == 'tls' &&
              _skipsUnpinned(parameters) ||
          (_downloadProtection(protocol, parameters)?.skipsCheck ?? false);
    case ServerProtocol.trojan:
      final parameters = firstQueryValues(rawLinkQuery(rawLink));
      final isReality =
          _linkOption(parameters['security']) == 'reality' &&
          carriesReality(parameters['type'] ?? '');
      return !isReality && _skipsUnpinned(parameters) ||
          (_downloadProtection(protocol, parameters)?.skipsCheck ?? false);
    case ServerProtocol.shadowsocks ||
        ServerProtocol.shadowsocksR ||
        ServerProtocol.mieru ||
        ServerProtocol.socks ||
        ServerProtocol.http ||
        ServerProtocol.wireguard ||
        ServerProtocol.amneziaWg:
      return false;
  }
}

bool _skipsUnpinned(Map<String, String> query) =>
    _skipsVerification(query) && !_pinsCertificate(query);

bool _pinsCertificate(Map<String, String> query) {
  final pin = query['pcs'] ?? '';
  return trimLikeGo(pin.isEmpty ? query['hpkp'] ?? '' : pin).isNotEmpty ||
      trimLikeGo(query['vcn'] ?? '').isNotEmpty;
}

/// WireGuard's three reserved header bytes, written as `a,b,c` or as the base64
/// of the three bytes; null when they are neither.
List<int>? parseReservedBytes(String value) {
  final parts = _list(value);
  if (parts.length == 3) {
    final bytes = [
      for (final part in parts)
        if (_decimalDigits.hasMatch(part)) int.tryParse(part) ?? 256,
    ];
    return bytes.length == 3 && bytes.every((byte) => byte < 256)
        ? bytes
        : null;
  }
  final text = trimLikeGo(value);
  if (!_threeBytesBase64.hasMatch(text)) return null;
  return base64.decode(text);
}
