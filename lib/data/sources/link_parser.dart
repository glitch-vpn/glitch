// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'flexible_base64.dart';
import 'link_syntax.dart';
import 'parse_failure.dart';
import 'parsed_server.dart';
import 'share_link.dart' show splitHostPort;
import 'share_link_server.dart';
import 'vmess_link.dart';
import 'wireguard_config.dart';

sealed class LinkParseResult {
  const LinkParseResult();
}

final class LinkParsed extends LinkParseResult {
  const LinkParsed(this.server);

  final ParsedServer server;
}

final class LinkFailed extends LinkParseResult {
  const LinkFailed(this.failure);

  final ParseFailure failure;
}

class BlobParseResult {
  const BlobParseResult({required this.servers, required this.failures});

  final List<ParsedServer> servers;
  final List<ParseFailure> failures;

  bool get isEmpty => servers.isEmpty;
}

/// Schemes of proxy links this app does not read but a provider may still
/// serve: a line of one is the provider's own and is counted as skipped, where
/// a line of any other unread scheme is a page and not a link.
const unsupportedProxySchemes = {
  'ssr',
  'hysteria',
  'hy',
  'socks4',
  'socks4a',
  'snell',
  'naive',
  'brook',
  'juicity',
  'mieru',
};

/// The longest link read.
const maximumLinkLength = 64 * 1024;

/// Whether [input] is a WireGuard or AmneziaWG config file rather than a link.
bool isRawWireguardConfig(String input) => input.contains('[Interface]');

/// The `awg://` link that carries [config], which the core reads in place of
/// the raw file and which, unlike it, has somewhere to carry a [name].
String awgLinkFor(String config, {String? name}) {
  final payload = base64Url.encode(utf8.encode(config)).replaceAll('=', '');
  return 'awg://$payload${name == null ? '' : '#${Uri.encodeComponent(name)}'}';
}

LinkParseResult parseLink(String input, {String? wireguardConfigName}) {
  if (input.length > maximumLinkLength) {
    return LinkFailed(MalformedLink(redactEntry(input), 'too long'));
  }

  final trimmed = input.trim();
  if (trimmed.isEmpty) {
    return const LinkFailed(UnsupportedScheme('<empty>', ''));
  }

  if (isRawWireguardConfig(trimmed)) {
    return _parseWireguardIni(
      // A file keeps its end. Its start is read as a link's is, so the address
      // shown and the one the core dials come from the same text.
      wireguardConfigName == null ? trimmed : input.trimLeft(),
      wireguardConfigName: wireguardConfigName,
    );
  }

  final schemeEnd = trimmed.indexOf('://');
  if (schemeEnd <= 0) {
    return LinkFailed(UnsupportedScheme(redactEntry(trimmed), ''));
  }

  // The schemes of this switch are also listed in `relabelLink`.
  final scheme = trimmed.substring(0, schemeEnd).toLowerCase();
  return switch (scheme) {
    'vless' => _parseAuthorityLink(
      trimmed,
      ServerProtocol.vless,
      requireCredential: true,
    ),
    'trojan' => _parseAuthorityLink(
      trimmed,
      ServerProtocol.trojan,
      defaultPort: 443,
      requireCredential: true,
    ),
    'hysteria2' || 'hy2' => _parseAuthorityLink(
      trimmed,
      ServerProtocol.hysteria2,
      defaultPort: 443,
    ),
    'vmess' => _parseVmess(trimmed),
    'tuic' => _parseAuthorityLink(
      trimmed,
      ServerProtocol.tuic,
      defaultPort: 443,
      requireCredential: true,
    ),
    'anytls' => _parseAuthorityLink(
      trimmed,
      ServerProtocol.anytls,
      defaultPort: 443,
      requireCredential: true,
    ),
    'ss' => _parseShadowsocks(trimmed),
    'awg' => _parseAwgLink(trimmed),
    'wireguard' || 'wg' => readWireguardLink(trimmed),
    'socks' ||
    'socks5' ||
    'socks5h' ||
    'http' ||
    'https' => readProxyLink(trimmed),
    _ => LinkFailed(
      UnsupportedScheme(redactEntry(trimmed), schemeOrEmpty(scheme)),
    ),
  };
}

/// [defaultPort] is what a link that names no port means, as the Trojan,
/// Hysteria2, TUIC and AnyTLS link formats give one; without it, a link with no
/// port is refused. [requireCredential] refuses a link with no secret in its
/// userinfo, as the core does for VLESS, Trojan, TUIC and AnyTLS.
LinkParseResult _parseAuthorityLink(
  String link,
  ServerProtocol protocol, {
  int? defaultPort,
  bool requireCredential = false,
}) {
  final uri = Uri.tryParse(link);
  if (uri == null || !hasWellFormedAuthority(link)) {
    return LinkFailed(MalformedLink(redactEntry(link), 'not a valid URI'));
  }
  // `Uri` drops an explicit port 0 as if none was given, which the core
  // refuses rather than reading as the default.
  final port =
      _zeroPort.hasMatch(link) ? 0 : (uri.hasPort ? uri.port : defaultPort);
  if (uri.host.isEmpty || port == null || !isValidPort(port)) {
    return LinkFailed(MissingEndpoint(redactEntry(link)));
  }
  if (requireCredential && _credentialOf(uri, protocol).isEmpty) {
    return LinkFailed(MalformedLink(redactEntry(link), 'no credential'));
  }

  final declaredTransport = switch (protocol) {
    ServerProtocol.vless || ServerProtocol.trojan =>
      trimLikeGo(
        firstQueryValues(rawLinkQuery(link))['type'] ?? '',
      ).toLowerCase().nullIfEmpty,
    _ => null,
  };
  final transport =
      declaredTransport ?? (protocol == ServerProtocol.vless ? 'tcp' : null);

  final host = hostInCoreSpelling(uri.host);
  final (:name, :countryCode) = splitCountryFlag(
    decodeLinkFragment(uri.fragment) ?? '',
  );

  return LinkParsed(
    ParsedServer(
      rawLink: link,
      protocol: protocol,
      name: name.nullIfEmpty ?? hostAndPort(host, port),
      host: host,
      port: port,
      transport: transport,
      countryCode: countryCode,
    ),
  );
}

/// AnyTLS takes the whole userinfo as the password; the others read the
/// username: VLESS's and TUIC's id, Trojan's password.
String _credentialOf(Uri uri, ServerProtocol protocol) =>
    protocol == ServerProtocol.anytls
        ? uri.userInfo
        : uri.userInfo.split(':').first;

final _zeroPort = RegExp(r'^[^/?#]*://[^/?#]*:0+(?=[/?#]|$)');

LinkParseResult _parseVmess(String link) {
  final vmess = readVmessLink(link);
  if (vmess == null) {
    return LinkFailed(MalformedLink(redactEntry(link), 'unreadable link'));
  }
  if (vmess.host.isEmpty || vmess.id.isEmpty) {
    return LinkFailed(MissingEndpoint(redactEntry(link)));
  }

  final (:name, :countryCode) = splitCountryFlag(vmess.name);

  return LinkParsed(
    ParsedServer(
      rawLink: link,
      protocol: ServerProtocol.vmess,
      name: name.nullIfEmpty ?? hostAndPort(vmess.host, vmess.port),
      host: vmess.host,
      port: vmess.port,
      transport: vmess.params['type'],
      countryCode: countryCode,
    ),
  );
}

final _bareIpv6Host = RegExp(
  r'^(ss://[^/?]*@)([0-9a-f:.]*:[0-9a-f:.]*):(\d+)(?=[/?]|$)',
  caseSensitive: false,
);

/// An IPv6 address written without its brackets ends at the last colon, as the
/// core's URL parser reads it.
String _bracketBareIpv6Host(String head) =>
    head.replaceFirstMapped(_bareIpv6Host, (match) {
      final isAddress = InternetAddress.tryParse(match[2]!) != null;
      return isAddress ? '${match[1]}[${match[2]}]:${match[3]}' : match[0]!;
    });

/// SIP002's `ss://userinfo@host:port/?plugin=…#name`, the userinfo base64 or,
/// as SIP022 asks, percent-encoded, and the older
/// `ss://BASE64(method:pass@host:port)`, read as the core reads them
/// (`sharelink.ParseShadowsocks`).
LinkParseResult _parseShadowsocks(String link) {
  LinkFailed malformed(String reason) =>
      LinkFailed(MalformedLink(redactEntry(link), reason));

  final hash = link.indexOf('#');
  final fragment = hash < 0 ? '' : link.substring(hash + 1);
  final escaped = _escapeUserInfoSlashes(
    hash < 0 ? link : link.substring(0, hash),
  );
  if (escaped == null) return malformed('two hosts');
  final head = _bracketBareIpv6Host(escaped);
  final question = head.indexOf('?');
  final body = head.substring(
    'ss://'.length,
    question < 0 ? head.length : question,
  );

  if (_controlCharacter.hasMatch(head)) return malformed('not a valid URI');

  final slash = body.indexOf('/');
  final authority = slash < 0 ? body : body.substring(0, slash);
  final at = authority.lastIndexOf('@');

  final String method;
  final String password;
  final (String, String)? endpoint;
  if (at >= 0) {
    final path = slash < 0 ? '' : body.substring(slash);
    if (!hasWellFormedAuthority(head) ||
        unescapeShareText(path, plusIsSpace: false) == null) {
      return malformed('not a valid URI');
    }
    (method, password) = _sip002Credentials(authority.substring(0, at));
    final written = splitHostPort(authority.substring(at + 1));
    endpoint =
        written == null ? null : (hostInCoreSpelling(written.$1), written.$2);
  } else {
    // Dart's decoder reads an escaped padding, which the core's URL parser
    // refuses.
    final decoded = body.contains('%') ? null : decodeBase64Flexible(body);
    final payloadAt = decoded?.lastIndexOf('@') ?? -1;
    if (decoded == null || payloadAt <= 0) {
      return malformed('undecodable payload');
    }
    (method, password) = _cutAtColon(decoded.substring(0, payloadAt));
    // The core does not percent-decode the host of a payload.
    endpoint = splitHostPort(decoded.substring(payloadAt + 1));
  }

  final host = endpoint?.$1 ?? '';
  final port = endpoint == null ? null : parseDecimal(endpoint.$2);
  if (host.isEmpty || port == null || !isValidPort(port)) {
    return LinkFailed(MissingEndpoint(redactEntry(link)));
  }
  // The method "none" takes no password.
  if (method.isEmpty || (password.isEmpty && method != 'none')) {
    return malformed('no credential');
  }
  if (queryValues(rawLinkQuery(link), 'plugin').any((v) => v.isNotEmpty)) {
    return LinkFailed(UnsupportedServer(redactEntry(link)));
  }

  final (:name, :countryCode) = splitCountryFlag(
    decodeLinkFragment(fragment) ?? '',
  );

  return LinkParsed(
    ParsedServer(
      rawLink: link,
      protocol: ServerProtocol.shadowsocks,
      name: name.nullIfEmpty ?? hostAndPort(host, port),
      host: host,
      port: port,
      countryCode: countryCode,
    ),
  );
}

final _controlCharacter = RegExp(r'[\x00-\x1f\x7f]');

/// Escapes a `/` that panels write in the userinfo, in standard base64 or in a
/// 2022 key, which would otherwise start the path. Null where an `@` after a
/// `/` ends no such userinfo: the link names two hosts
/// (`sharelink.escapeUserInfoSlashes`).
String? _escapeUserInfoSlashes(String head) {
  final start = 'ss://'.length;
  final authority = head.substring(start).split('?').first;
  final at = authority.lastIndexOf('@');
  final userInfo = at < 0 ? '' : authority.substring(0, at);
  if (!userInfo.contains('/')) return head;
  if (!_slashedUserInfo.hasMatch(userInfo)) return null;
  return '${head.substring(0, start)}${userInfo.replaceAll('/', '%2F')}'
      '${head.substring(start + at)}';
}

/// A userinfo holding a `/` as written: `method:password` with no `@` before
/// the `/`, or bare base64. Neither can hide a host that a URL parser shows.
final _slashedUserInfo = RegExp(
  r'^(?:[A-Za-z0-9_-]+:[^@]*/[^/]*|(?:[A-Za-z0-9+/_=-]|%[0-9A-Fa-f]{2})+)$',
);

/// The method and password of a SIP002 userinfo: `method:password` with each
/// part percent-encoded, or the base64 of the two.
(String, String) _sip002Credentials(String userInfo) {
  String unescape(String text) =>
      unescapeShareText(text, plusIsSpace: false) ?? '';
  if (userInfo.contains(':')) {
    final (method, password) = _cutAtColon(userInfo);
    return (unescape(method), unescape(password));
  }
  return _cutAtColon(decodeBase64Flexible(unescape(userInfo)) ?? '');
}

(String, String) _cutAtColon(String text) {
  final colon = text.indexOf(':');
  return colon < 0
      ? (text, '')
      : (text.substring(0, colon), text.substring(colon + 1));
}

LinkParseResult _parseAwgLink(String link) {
  var payload = link.substring('awg://'.length);

  var fragment = '';
  final hash = payload.indexOf('#');
  if (hash >= 0) {
    fragment = payload.substring(hash + 1);
    payload = payload.substring(0, hash);
  }

  final ini = decodeBase64Flexible(payload);
  if (ini == null || _encodedByteOrderMark.hasMatch(payload)) {
    return LinkFailed(MalformedLink(redactEntry(link), 'undecodable payload'));
  }

  return _parseWireguardIni(
    ini,
    rawLink: link,
    name: decodeLinkFragment(fragment),
  );
}

/// The base64 of a leading byte order mark. Dart drops the mark as it decodes,
/// while the core keeps it and so does not read the section it stands before.
final _encodedByteOrderMark = RegExp(r'^\s*77u[/_]');

LinkParseResult _parseWireguardIni(
  String ini, {
  String? rawLink,
  String? name,
  String? wireguardConfigName,
}) {
  final stored = rawLink ?? ini;
  final config = readWireguardIni(ini);
  if (config == null) {
    return LinkFailed(MissingEndpoint(redactEntry(stored)));
  }

  final (name: displayName, :countryCode) = splitCountryFlag(name ?? '');

  return LinkParsed(
    ParsedServer(
      rawLink: stored,
      protocol:
          config.isAmnezia
              ? ServerProtocol.amneziaWg
              : ServerProtocol.wireguard,
      name:
          wireguardConfigName ??
          displayName.nullIfEmpty ??
          hostAndPort(config.host, config.port),
      host: config.host,
      port: config.port,
      countryCode: countryCode,
    ),
  );
}

/// [Uri.fragment] returns the fragment still percent-encoded, unlike
/// `queryParameters` and `pathSegments`, and server names are routinely
/// `%F0%9F%87%B3…`.
///
/// The sharing standard mandates `encodeURIComponent`, which writes a space as
/// `%20` and a plus as `%2B`, so a bare `+` cannot come from a conforming
/// producer at all — it comes from a panel that built the fragment with form
/// encoding, where it means a space. Substituting before decoding is what keeps
/// `%2B` a plus, and a fragment that already spells a space out is left alone,
/// since a producer encoding spaces the standard way had no reason to
/// form-encode this one character.
String? decodeLinkFragment(String fragment) {
  if (fragment.trim().isEmpty) return null;

  final source =
      _standardSpace.hasMatch(fragment)
          ? fragment
          : fragment.replaceAll('+', ' ');

  try {
    final decoded = Uri.decodeComponent(source).trim();
    return decoded.isEmpty ? null : decoded;
  } on FormatException {
    // A malformed escape reaches `utf8.decode` inside `decodeComponent`, which
    // throws where a bad name should only cost its own decoding: one unreadable
    // entry must never take the batch it arrived with.
    return source.trim();
  } on ArgumentError {
    return source.trim();
  }
}

/// Separators a provider puts between a flag and the name, with their spaces.
final _leadingDelimiters = RegExp(r'^[\s|\-–—·:/]+');

final _standardSpace = RegExp('%20| ');

/// Matches only regional-indicator flags, not country words or two-letter
/// prefixes, which produce false positives such as "US" inside "RUSSIA".
///
/// The pair is cut out of the name because the country icon already draws it,
/// and so is the delimiter that followed a leading flag; a second flag and
/// every other emoji stay as text.
({String name, String? countryCode}) splitCountryFlag(String raw) {
  const firstRegionalIndicator = 0x1F1E6;
  const lastRegionalIndicator = 0x1F1FF;

  bool isRegionalIndicator(int rune) =>
      rune >= firstRegionalIndicator && rune <= lastRegionalIndicator;

  final runes = raw.runes.toList(growable: false);
  for (var i = 0; i < runes.length - 1; i++) {
    if (!isRegionalIndicator(runes[i]) || !isRegionalIndicator(runes[i + 1])) {
      continue;
    }

    final before = String.fromCharCodes(runes.take(i));
    final after = String.fromCharCodes(runes.skip(i + 2));
    final head = before.trimRight();
    final tail = after.trimLeft();
    final spaced = head.length < before.length || tail.length < after.length;
    final joined = (spaced ? '$head $tail' : '$head$tail').trim();
    // A name that is only a flag keeps the empty result the caller already
    // handles; a delimiter left alone after the flag goes with it.
    final name =
        head.isEmpty ? joined.replaceFirst(_leadingDelimiters, '') : joined;

    return (
      name: name,
      countryCode: String.fromCharCodes([
        runes[i] - firstRegionalIndicator + 0x61,
        runes[i + 1] - firstRegionalIndicator + 0x61,
      ]),
    );
  }

  return (name: raw, countryCode: null);
}

extension on String {
  String? get nullIfEmpty => isEmpty ? null : this;
}
