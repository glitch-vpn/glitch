// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// The core cuts the socks, http and WireGuard share links by hand
// (`internal/sharelink/sharelink.go`, `Split`), not with a URL parser, so this
// file does the same: `Uri` reads the authority of `http://a:b@good:80/@evil:80`
// as `good`, and the core dials `evil` or refuses the link. The app has to
// name the host the core dials, or refuse what the core refuses.

import 'dart:convert';

import 'link_syntax.dart';

/// Why [splitShareLink] took a link for no server.
enum ShareLinkRefusal {
  /// A control character, a bad percent escape, or an authority that reads two
  /// ways.
  malformed,

  /// No host, or a port that is not 1 to 65535.
  endpoint,
}

/// A share link cut as the core cuts it. [userInfo] and [fragment] are
/// percent-decoded with `+` kept; [host] has no IPv6 brackets and keeps its
/// escapes; [port] is 0 when the link names none.
class ShareLinkParts {
  const ShareLinkParts({
    required this.scheme,
    required this.userInfo,
    required this.host,
    required this.port,
    required this.path,
    required this.rawQuery,
    required this.fragment,
    required this.rawFragment,
  });

  /// Lowercased.
  final String scheme;
  final String userInfo;
  final String host;
  final int port;

  /// What follows the host and port as written, from the first `/`: the core
  /// drops it.
  final String path;
  final String rawQuery;
  final String fragment;

  /// The fragment as written, for a reader that decodes `+` and `%2B` apart.
  final String rawFragment;
}

sealed class ShareLinkSplit {
  const ShareLinkSplit();
}

final class ShareLinkCut extends ShareLinkSplit {
  const ShareLinkCut(this.parts);

  final ShareLinkParts parts;
}

final class ShareLinkRefused extends ShareLinkSplit {
  const ShareLinkRefused(this.refusal);

  final ShareLinkRefusal refusal;
}

/// The core's `sharelink.Split`: the fragment starts at the first `#`, the
/// query at the first `?` before it, and the userinfo runs to the last `@`
/// before the query. A userinfo holding `/` or `@` as written has to be bare
/// base64 of a login for a proxy, or of a 32-byte key for WireGuard.
ShareLinkSplit splitShareLink(String link) {
  const malformed = ShareLinkRefused(ShareLinkRefusal.malformed);
  const endpoint = ShareLinkRefused(ShareLinkRefusal.endpoint);

  final trimmed = trimLikeGo(link);
  final schemeEnd = trimmed.indexOf('://');
  if (schemeEnd < 0 || _hasControlCharacter(trimmed)) return malformed;

  final scheme = trimmed.substring(0, schemeEnd).toLowerCase();
  var rest = trimmed.substring(schemeEnd + 3);

  var rawFragment = '';
  final hash = rest.indexOf('#');
  if (hash >= 0) {
    rawFragment = rest.substring(hash + 1);
    rest = rest.substring(0, hash);
  }
  var rawQuery = '';
  final question = rest.indexOf('?');
  if (question >= 0) {
    rawQuery = rest.substring(question + 1);
    rest = rest.substring(0, question);
  }

  final fragment = unescapeShareText(rawFragment, plusIsSpace: false);
  if (fragment == null || _hasControlCharacter(fragment)) return malformed;
  final query = unescapeShareText(rawQuery, plusIsSpace: true);
  if (query == null || _hasControlCharacter(query)) return malformed;

  var userInfo = '';
  final at = rest.lastIndexOf('@');
  if (at >= 0) {
    final rawUserInfo = rest.substring(0, at);
    if ((rawUserInfo.contains('/') || rawUserInfo.contains('@')) &&
        !_readsAsBase64UserInfo(scheme, rawUserInfo)) {
      return malformed;
    }
    final decoded = unescapeShareText(rawUserInfo, plusIsSpace: false);
    if (decoded == null || _hasControlCharacter(decoded)) return malformed;
    userInfo = decoded;
    rest = rest.substring(at + 1);
  }

  final slash = rest.indexOf('/');
  final hostPort = slash < 0 ? rest : rest.substring(0, slash);
  final split = _splitHostPort(hostPort);
  final host = split?.$1 ?? hostPort.replaceAll(_bracketsAtEdges, '');
  final portText = split?.$2 ?? '';
  if (host.isEmpty) return endpoint;

  var port = 0;
  if (portText.isNotEmpty) {
    final parsed = parseDecimal(portText);
    if (parsed == null || !isValidPort(parsed)) return endpoint;
    port = parsed;
  }

  return ShareLinkCut(
    ShareLinkParts(
      scheme: scheme,
      userInfo: userInfo,
      host: host,
      port: port,
      path: slash < 0 ? '' : rest.substring(slash),
      rawQuery: rawQuery,
      fragment: fragment,
      rawFragment: rawFragment,
    ),
  );
}

final _bracketsAtEdges = RegExp(r'^[\[\]]+|[\[\]]+$');

/// Go's `net.SplitHostPort`, null where it fails.
(String, String)? _splitHostPort(String hostPort) {
  final lastColon = hostPort.lastIndexOf(':');
  if (lastColon < 0) return null;

  final String host;
  final int hostStart;
  final int portStart;
  if (hostPort.startsWith('[')) {
    final end = hostPort.indexOf(']');
    if (end < 0 || end + 1 == hostPort.length) return null;
    if (end + 1 != lastColon) return null;
    host = hostPort.substring(1, end);
    hostStart = 1;
    portStart = end + 1;
  } else {
    host = hostPort.substring(0, lastColon);
    if (host.contains(':')) return null;
    hostStart = 0;
    portStart = lastColon;
  }
  if (hostPort.substring(hostStart).contains('[') ||
      hostPort.substring(portStart).contains(']')) {
    return null;
  }
  return (host, hostPort.substring(lastColon + 1));
}

/// Go's `unicode.IsControl`: the C0 and C1 control characters.
bool _hasControlCharacter(String text) =>
    text.codeUnits.any((unit) => unit < 0x20 || (unit >= 0x7f && unit <= 0x9f));

final _base64UserInfo = RegExp(r'^[A-Za-z0-9+/_-]+={0,2}$');

/// Whether a userinfo holding `/` or `@` is v2rayNG's base64 one: bare base64
/// that decodes, for a proxy link, to a login that is valid UTF-8 with a `:`
/// and no control character, and for a WireGuard link to 32 bytes.
bool _readsAsBase64UserInfo(String scheme, String raw) {
  if (!_base64UserInfo.hasMatch(raw)) return false;
  final bytes = decodeShareBase64(raw);
  if (bytes == null) return false;
  switch (scheme) {
    case 'socks' || 'socks5' || 'socks5h' || 'http' || 'https':
      final String login;
      try {
        login = const Utf8Decoder().convert(bytes);
      } on FormatException {
        return false;
      }
      return login.contains(':') && !_hasControlCharacter(login);
    case 'wireguard' || 'wg':
      return bytes.length == 32;
  }
  return false;
}

/// Go's four base64 encodings, standard and URL alphabet, padded or not: an
/// input mixing the two alphabets, or padded to the wrong length, is none.
List<int>? decodeShareBase64(String input) {
  final body = input.replaceFirst(RegExp(r'=+$'), '');
  final padding = input.length - body.length;
  if (!_standardAlphabet.hasMatch(body) && !_urlAlphabet.hasMatch(body)) {
    return null;
  }
  final isWrongLength =
      padding > 0
          ? input.length % 4 != 0 || body.length % 4 != 4 - padding
          : body.length % 4 == 1;
  if (isWrongLength) return null;
  final standard = body.replaceAll('-', '+').replaceAll('_', '/');
  try {
    return base64.decode(standard.padRight((standard.length + 3) & ~3, '='));
  } on FormatException {
    return null;
  }
}

final _standardAlphabet = RegExp(r'^[A-Za-z0-9+/]*$');
final _urlAlphabet = RegExp(r'^[A-Za-z0-9_-]*$');

/// Go's `url.PathUnescape`, or `url.QueryUnescape` with [plusIsSpace]; null on
/// a bad escape. A byte that is not UTF-8 reads as U+FFFD, which is no control
/// character.
String? unescapeShareText(String text, {required bool plusIsSpace}) {
  if (!text.contains('%') && !(plusIsSpace && text.contains('+'))) return text;
  final bytes = <int>[];
  final runes = text.runes.toList();
  for (var index = 0; index < runes.length; index++) {
    final rune = runes[index];
    if (rune == 0x25) {
      if (index + 2 >= runes.length) return null;
      final digits = String.fromCharCodes(runes.sublist(index + 1, index + 3));
      if (!hexPair.hasMatch(digits)) return null;
      bytes.add(int.parse(digits, radix: 16));
      index += 2;
    } else if (rune == 0x2b && plusIsSpace) {
      bytes.add(0x20);
    } else {
      bytes.addAll(utf8.encode(String.fromCharCode(rune)));
    }
  }
  return utf8.decode(bytes, allowMalformed: true);
}

/// Go's `url.ParseQuery`, the first value of each key; null where it fails on a
/// `;` or a bad escape.
Map<String, String>? parseShareQuery(String rawQuery) {
  final values = <String, String>{};
  for (final pair in rawQuery.split('&')) {
    if (pair.isEmpty) continue;
    if (pair.contains(';')) return null;
    final equals = pair.indexOf('=');
    final key = unescapeShareText(
      equals < 0 ? pair : pair.substring(0, equals),
      plusIsSpace: true,
    );
    final value = unescapeShareText(
      equals < 0 ? '' : pair.substring(equals + 1),
      plusIsSpace: true,
    );
    if (key == null || value == null) return null;
    values.putIfAbsent(key, () => value);
  }
  return values;
}
