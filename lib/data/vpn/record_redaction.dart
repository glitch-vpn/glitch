// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:math' as math;

import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../core/utils/untrusted_input.dart'
    show
        clippedToLength,
        maximumDisplayedText,
        maximumDocumentLine,
        percentDecoded,
        spellUnsafeCharacters;
import '../repositories/proxy_settings.dart' show ProxyCredentials;
import 'host_spelling.dart';
import 'route_targets.dart';
import 'session_records.dart';

/// Text that went through [RecordRedactor]. The constructor is private to this
/// library, so a string that left the device as a record's field was redacted
/// on the way. A class rather than an extension type, since a cast or an
/// implementing extension type would forge one from any string.
final class RedactedText {
  const RedactedText._(this.value);

  final String value;

  @override
  bool operator ==(Object other) =>
      other is RedactedText && other.value == value;

  @override
  int get hashCode => value.hashCode;

  @override
  String toString() => value;
}

/// A log line as it may leave the device, redacted here or received from a
/// device that redacted it.
sealed class SharedLogLine {
  const SharedLogLine({required this.at, required this.level});

  final DateTime at;
  final VpnLogLevel level;
  String get componentText;
  String get messageText;

  Map<String, Object?> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'level': level.name,
    'component': componentText,
    'message': messageText,
  };
}

/// A log line this device redacted: its text is [RedactedText], which only
/// [RecordRedactor] makes.
final class RedactedLogLine extends SharedLogLine {
  const RedactedLogLine._({
    required super.at,
    required super.level,
    required this.component,
    required this.message,
  });

  final RedactedText component;
  final RedactedText message;

  @override
  String get componentText => component.value;

  @override
  String get messageText => message.value;
}

/// A line another device shared, as that device wrote it: the redaction was
/// that device's, and nothing here redacts the text a second time. Each unsafe
/// character of the received text is spelled out on the way in, so no instance
/// holds text that was not.
final class ReceivedLogLine extends SharedLogLine {
  ReceivedLogLine({
    required super.at,
    required super.level,
    required String component,
    required String message,
  }) : componentText = spellUnsafeCharacters(component),
       messageText = spellUnsafeCharacters(message);

  @override
  final String componentText;

  @override
  final String messageText;
}

/// A connection record as it may leave the device: the source address is not a
/// field of it.
final class SharedConnection {
  const SharedConnection._({
    required this.at,
    required this.engine,
    required this.status,
    required this.network,
    required this.port,
    required this.inbound,
    required this.host,
    required this.outbound,
    required this.rule,
  });

  final DateTime at;
  final String engine;
  final String status;
  final String network;
  final String port;
  final String inbound;
  final RedactedText host;
  final RedactedText outbound;
  final RedactedText rule;

  Map<String, Object?> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'engine': engine,
    'status': status,
    'network': network,
    'host': host.value,
    'port': port,
    'inbound': inbound,
    'outbound': outbound.value,
    'rule': rule.value,
  };
}

const _serverMark = '<server>';
const _ipMark = '<ip>';
const _idMark = '<id>';
const _secretMark = '<redacted>';
const _proxyMark = '<proxy>';
const _otherMark = '<other>';
const _linkMark = '<link>';
const _hostMark = '<host>';
const _userMark = '<user>';

/// A dotted host name: labels, then a letter-only or punycode top label.
final _hostName = RegExp(
  r'(?<![A-Za-z0-9_.-])(?:[A-Za-z0-9](?:[A-Za-z0-9-]*[A-Za-z0-9])?\.)+'
  r'(?:[A-Za-z]{2,63}|xn--[A-Za-z0-9-]{1,59})(?![A-Za-z0-9_-])',
);

/// Last labels of a file name an engine prints (`geoip.dat`), which never
/// name a host.
const _fileExtensions = {
  'dat', 'json', 'yaml', 'yml', 'mmdb', 'txt', 'log', 'db', 'so', 'dll', //
  'exe', 'go', 'conf', 'cfg', 'pem', 'crt', 'key', 'zip', 'gz', 'mrs', 'srs',
  'list', 'ini', 'toml', 'bin', 'apk', 'dylib', 'sqlite',
};

/// The scheme's length is bounded, so a long run of letters is read once. A
/// backslash at the end escapes the quote that follows and is no part of the link.
final _url = RegExp(
  r'(?:mihomo|xray)://[^\s"<>\x60]+|'
  r'[A-Za-z][A-Za-z0-9+.\-]{0,31}://[^\s"\x27<>`]*[^\s"\x27<>`\\]',
  caseSensitive: false,
);

/// The account's name in a path under Windows' `Users`, which may hold spaces
/// where a separator or the text's end follows it. With forward slashes a drive
/// stands before it, so an address's own `/users/` is not one.
final _accountInPath = RegExp(
  r'((?:(?<![A-Za-z])[A-Za-z]:[\\/]+|\\)Users[\\/]+)(?:[^\\/:*?"<>|\r\n]+(?=[\\/]|$)|[^\s\\/:*?"<>|]+)',
  caseSensitive: false,
);
final _uuid = RegExp(
  r'\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b',
);

/// A dotted quad, whole or half-masked by the engine (`203.0.*.*`, `10.x.x.x`),
/// as the core prints it.
final _ipv4 = RegExp(
  r'(?<![0-9A-Za-z.])(?:\d{1,3}|[*xX]{1,3})(?:\.(?:\d{1,3}|[*xX]{1,3})){3}(?![0-9A-Za-z])',
);

/// A run of hex digits and colons with at least one colon. A time of day is one
/// too, so a match is an address only when it has `::` or five colons. It starts where the
/// run does, so a long run with no colon is read once.
final _ipv6 = RegExp(
  r'(?<![0-9A-Fa-f:])[0-9A-Fa-f:]*:[0-9A-Fa-f:.]*[0-9A-Fa-f:]',
);

final _appInParentheses = RegExp(r'(?<=:\d{1,5})\([^()\n]*\)');

/// A rule's `ProcessName(chrome.exe)` and the regex forms, whose pattern may
/// hold one level of parentheses of its own.
final _appMatcher = RegExp(
  r'\b((?:Process|Package)(?:Name|Path)?(?:Regex|Wildcard)?|AppName|UID)'
  r'\((?:[^()\n]|\([^()\n]*\))*\)',
  caseSensitive: false,
);

/// The same rules written with a space, as mihomo's rule field prints them:
/// `ProcessName chrome.exe`.
final _appRuleField = RegExp(
  r'\b((?:Process|Package)(?:Name|Path)(?:Regex|Wildcard)?|UID)(\s+)[^\s,;)]+',
  caseSensitive: false,
);

/// mihomo's dial warning, `(match ProcessName/chrome.exe)`, whose payload may
/// hold spaces and runs to the parenthesis that is followed by the source.
final _appMatchPayload = RegExp(
  r'(\(match (?:(?:Process|Package)(?:Name|Path)(?:Regex|Wildcard)?|Uid)/).*?(?=\) )',
);

/// The same `Type/payload` pair outside the warning.
final _appRuleSlash = RegExp(
  r'(?<![A-Za-z0-9/_.-])((?:(?:Process|Package)(?:Name|Path)(?:Regex|Wildcard)?|Uid)/)[^\s,;)]+',
);

final _appField = RegExp(
  r'(?<![A-Za-z])((?:process|package|app)(?:[_ -]?(?:name|path))?\s*[:=]\s*)[^\s,;)]+',
  caseSensitive: false,
);

/// Link schemes whose whole address is a credential or a name.
final _shareLinkScheme = RegExp(
  r'^(?:mihomo|xray|ss|ssr|vless|vmess|trojan|hysteria2?|hy2?|mierus?|masque|tuic|anytls|awg|wireguard|wg|vpn|amneziawg)$',
  caseSensitive: false,
);

/// A quote may be escaped, in JSON that is a string of another JSON. One with
/// more backslashes than the opening quote is a part of the value, and a value
/// that no quote closes runs to the text's end.
final _secretField = RegExp(
  r'(?<![A-Za-z])((?:private|public|preshared|pre-shared|secret|auth)?[_-]?(?:key|password|passwd|pass|token|secret|psk|pbk|authorization|auth)\\*["\x27]?\s*[:=]\s*)(?:(\\*)(["\x27])[\s\S]*?(?:(?<!\\)(?!\2\\)\\*\3|$)|(?:Bearer|Basic|Token)\s+[^\s,;"\x27&]+|[^\s,;"\x27&]+)',
  caseSensitive: false,
);

final _longToken = RegExp(r'(?<![A-Za-z0-9+/_=-])[A-Za-z0-9+/_=-]{32,}');

final _nameCharacter = RegExp(r'[A-Za-z0-9_-]');

/// A host-shaped token for lookup in the stored host set: ASCII labels
/// separated by dots, not preceded by `[A-Za-z0-9_-]` and not followed by
/// `[A-Za-z0-9_-]` or `\.[A-Za-z0-9]`.
final _hostToken = RegExp(r'[A-Za-z0-9_-]+(?:\.[A-Za-z0-9][A-Za-z0-9_-]*)*');
final _plainHost = RegExp(r'^[a-z0-9_-]+(?:\.[a-z0-9][a-z0-9_-]*)*$');

/// A token that may be a host outside ASCII, as written or percent-encoded, as
/// Go writes one in a URL.
final _internationalHostToken = RegExp(
  r'[\p{L}\p{N}\p{M}\p{So}%_-]+(?:\.[\p{L}\p{N}\p{M}\p{So}%_-]+)*',
  unicode: true,
);
final _outsidePlainToken = RegExp(r'[%\u0080-\uFFFF]');

/// The most labels a DNS name holds.
const _mostHostLabels = 127;

/// The most characters DNS carries in a label.
const _longestHostLabel = 63;

final _pathRun = RegExp(r'/[^\s"\x27<>`]*');
final _pathSegment = RegExp('[^/|]+');
const _closingPunctuation = '),.:;]';

/// xray's gRPC lines, which quote a service name and a stream name.
final _grpcName = RegExp(r'(?<=\b(?:service|stream) name: `)[^`]+');

/// The names xray and the panels give a gRPC service by themselves.
const _commonGrpcNames = {'GunService', 'Tun', 'TunMulti'};

/// The authority Go's `x509` suspects, by the name in its certificate.
final _candidateAuthority = RegExp(
  r'(?<=candidate authority certificate ")(?:[^"\\]|\\.)*',
);

/// The parts of Go's `x509` errors that quote the names in the certificate a
/// server showed. They are the provider's, or whoever's it stands behind, and
/// no stored link holds them.
Iterable<_Span> _certificateNameSpans(String text) sync* {
  const validFor = 'certificate is valid for ';
  final valid = text.indexOf(validFor);
  if (valid >= 0) {
    final start = valid + validFor.length;
    final wanted = text.lastIndexOf(', not ');
    final end = wanted > start ? wanted : text.length;
    if (end > start) yield (start: start, end: end, mark: _serverMark);
  }
  const signFor = 'not authorized to sign for this name: ';
  final sign = text.indexOf(signFor);
  if (sign >= 0 && sign + signFor.length < text.length) {
    yield (start: sign + signFor.length, end: text.length, mark: _serverMark);
  }
  for (final match in _candidateAuthority.allMatches(text)) {
    if (match.end > match.start) {
      yield (start: match.start, end: match.end, mark: _serverMark);
    }
  }
}

bool _isAsciiAlnum(int unit) =>
    (unit >= 0x30 && unit <= 0x39) ||
    (unit >= 0x41 && unit <= 0x5A) ||
    (unit >= 0x61 && unit <= 0x7A);

/// Prefix trie over UTF-16 code units for matching thousands of arbitrary names
/// in O(text length) with leftmost, longest-match-first semantics.
class _NameTrie {
  _NameTrie(Set<String> names) {
    for (final name in names) {
      if (name.isEmpty) continue;
      final first = name.codeUnitAt(0);
      var node =
          first < 128
              ? (_asciiRoot[first] ??= _TrieNode())
              : ((_nonAsciiRoot ??= <int, _TrieNode>{})[first] ??= _TrieNode());
      for (var i = 1; i < name.length; i++) {
        final unit = name.codeUnitAt(i);
        node = (node.children ??= <int, _TrieNode>{})[unit] ??= _TrieNode();
      }
      node.isTerminal = true;
    }
  }

  final List<_TrieNode?> _asciiRoot = List<_TrieNode?>.filled(128, null);
  Map<int, _TrieNode>? _nonAsciiRoot;

  /// Every leftmost, longest match in [text] that [mayStart] and [mayEnd]
  /// allow, by default one with no letter or digit at either side of it.
  List<_Span> matchesIn(
    String text, {
    String mark = _proxyMark,
    bool Function(String text, int start) mayStart = _nameMayStart,
    bool Function(String text, int end) mayEnd = _nameMayEnd,
  }) {
    final length = text.length;
    final matches = <_Span>[];
    var i = 0;

    while (i < length) {
      if (!mayStart(text, i)) {
        i++;
        continue;
      }
      final first = text.codeUnitAt(i);
      var node = first < 128 ? _asciiRoot[first] : _nonAsciiRoot?[first];
      if (node == null) {
        i++;
        continue;
      }

      var bestEnd = -1;
      if (node.isTerminal && mayEnd(text, i + 1)) {
        bestEnd = i + 1;
      }
      var j = i + 1;
      while (j < length) {
        final children = node!.children;
        if (children == null) break;
        node = children[text.codeUnitAt(j)];
        if (node == null) break;
        j++;
        if (node.isTerminal && mayEnd(text, j)) {
          bestEnd = j;
        }
      }

      if (bestEnd != -1) {
        matches.add((start: i, end: bestEnd, mark: mark));
        i = bestEnd;
      } else {
        i++;
      }
    }
    return matches;
  }
}

/// A part of a text and what stands in its place.
typedef _Span = ({int start, int end, String mark});

String _replaceSpans(String text, List<_Span> spans) {
  if (spans.isEmpty) return text;
  final out = StringBuffer();
  var copied = 0;
  for (final span in spans) {
    out
      ..write(text.substring(copied, span.start))
      ..write(span.mark);
    copied = span.end;
  }
  out.write(text.substring(copied));
  return out.toString();
}

/// [spans] in order and apart. One inside another goes with it; two that only
/// overlap become one, and read as a server's name.
List<_Span> _mergedSpans(List<_Span> spans) {
  spans.sort((a, b) {
    final byStart = a.start.compareTo(b.start);
    return byStart != 0 ? byStart : b.end.compareTo(a.end);
  });
  final merged = <_Span>[];
  for (final span in spans) {
    if (merged.isEmpty || span.start >= merged.last.end) {
      merged.add(span);
    } else if (span.end > merged.last.end) {
      merged.last = (start: merged.last.start, end: span.end, mark: _proxyMark);
    }
  }
  return merged;
}

class _TrieNode {
  bool isTerminal = false;
  Map<int, _TrieNode>? children;
}

bool _nameMayStart(String text, int start) =>
    start == 0 || !_isAsciiAlnum(text.codeUnitAt(start - 1));

bool _nameMayEnd(String text, int end) =>
    end == text.length || !_isAsciiAlnum(text.codeUnitAt(end));

bool _isHostCharacter(int unit) =>
    _isAsciiAlnum(unit) || unit == 0x5F || unit == 0x2D;

bool _hostMayStart(String text, int start) =>
    start == 0 || !_isHostCharacter(text.codeUnitAt(start - 1));

bool _hostMayEnd(String text, int end) {
  if (end == text.length) return true;
  final next = text.codeUnitAt(end);
  if (_isHostCharacter(next)) return false;
  return next != 0x2E ||
      end + 1 == text.length ||
      !_isAsciiAlnum(text.codeUnitAt(end + 1));
}

final _asciiCapitals = RegExp('[A-Z]+');

/// [text] lowered in ASCII alone, so every position in it stays.
String _asciiLowered(String text) =>
    text.replaceAllMapped(_asciiCapitals, (match) => match[0]!.toLowerCase());

/// Whether the slash at [slash] opens a path: nothing touches it, or a host or
/// a port does. The one in `i/o`, `GeoSite/telegram` or the name of an engine's
/// module does not.
bool _opensPath(String text, int slash) {
  final earliest = math.max(0, slash - _longestHostLabel - 1);
  for (var index = slash - 1; index >= earliest; index--) {
    final unit = text.codeUnitAt(index);
    if (_isHostCharacter(unit)) continue;
    // `.`, `:`, `>` and `]`, which a host, a port and a mark hold.
    return index == slash - 1 ||
        unit == 0x2E ||
        unit == 0x3A ||
        unit == 0x3E ||
        unit == 0x5D;
  }
  return slash == 0;
}

/// One pattern for each login and password as given, and for `login:password`
/// in base64 with and without padding. A value is its own percent-encoding (it
/// holds only what a URL leaves alone). The longest alternative goes first, so
/// the padded form is cut whole.
RegExp? _credentialPatternOf(Iterable<ProxyCredentials> credentials) {
  final spellings = <String>{};
  for (final ProxyCredentials(:login, :password) in credentials) {
    spellings.addAll([login, password].where((value) => value.isNotEmpty));
    if (login.isEmpty || password.isEmpty) continue;
    final padded = base64.encode(utf8.encode('$login:$password'));
    spellings.addAll([padded, padded.replaceAll('=', '')]);
  }
  if (spellings.isEmpty) return null;
  final sorted =
      spellings.toList()..sort((a, b) => b.length.compareTo(a.length));
  // A mark matches first and is kept, so a value that spells one cuts nothing;
  // a value goes only where no letter or digit touches it.
  return RegExp(
    '<[a-z]+>|(?<![A-Za-z0-9])(?:${sorted.map(RegExp.escape).join('|')})(?![A-Za-z0-9])',
  );
}

/// Drops what follows a word in square brackets, nested brackets included:
/// mihomo writes `GROUP[leaf]`, and a leaf is the name of a server.
String _dropBracketedNames(String value) {
  final closings = <int, int>{};
  final open = <int>[];
  for (final bracket in RegExp(r'[\[\]]').allMatches(value)) {
    if (bracket[0] == '[') {
      open.add(bracket.start);
    } else if (open.isNotEmpty) {
      closings[open.removeLast()] = bracket.start;
    }
  }
  if (closings.isEmpty) return value;
  final out = StringBuffer();
  var index = 0;
  while (index < value.length) {
    final character = value[index];
    if (character == '[' &&
        index > 0 &&
        _nameCharacter.hasMatch(value[index - 1])) {
      final closing = closings[index];
      if (closing != null) {
        index = closing + 1;
        continue;
      }
    }
    out.write(character);
    index++;
  }
  return out.toString();
}

/// Turns the core's records into what may leave the device. Never the other
/// way: a screen draws the core's own records, and only what this makes is
/// shared or copied.
class RecordRedactor {
  /// Stands in while the stored servers are not all known: every non-empty
  /// text and host reads as the server mark.
  static final pendingStore = RecordRedactor._(
    storedHosts: const {},
    minHostLength: 0,
    storedNonPlainHosts: const {},
    storedPaths: const {},
    proxyNames: const {},
    poolProxyNames: const {},
    credentialPattern: null,
    maskEverything: true,
  );

  factory RecordRedactor({
    required Set<String> serverHosts,
    required Set<String> subscriptionHosts,
    required Set<String> proxyNames,
    required Set<String> poolProxyNames,
    Set<String> serverPaths = const {},
    Iterable<ProxyCredentials> proxyCredentials = const [],
  }) {
    final plainHosts = <String>{};
    final nonPlainHosts = <String>{};
    var minHostLength = 0;

    for (final raw in [...serverHosts, ...subscriptionHosts]) {
      var host = raw.trim().toLowerCase();
      if (host.startsWith('[') && host.endsWith(']')) {
        host = host.substring(1, host.length - 1);
      }
      if (host.isEmpty) continue;
      host = asciiHost(host);
      if (_plainHost.hasMatch(host)) {
        plainHosts.add(host);
        if (minHostLength == 0 || host.length < minHostLength) {
          minHostLength = host.length;
        }
      } else {
        nonPlainHosts.add(host);
      }
    }

    final cleanProxyNames = {
      for (final name in proxyNames)
        if (name.isNotEmpty) name,
    };

    return RecordRedactor._(
      storedHosts: plainHosts,
      minHostLength: minHostLength,
      storedNonPlainHosts: nonPlainHosts,
      storedPaths: {
        for (final part in serverPaths) ...{part, percentDecoded(part)},
      },
      proxyNames: cleanProxyNames,
      poolProxyNames: Set<String>.of(poolProxyNames),
      credentialPattern: _credentialPatternOf(proxyCredentials),
    );
  }

  RecordRedactor._({
    required Set<String> storedHosts,
    required int minHostLength,
    required Set<String> storedNonPlainHosts,
    required Set<String> storedPaths,
    required Set<String> proxyNames,
    required Set<String> poolProxyNames,
    required RegExp? credentialPattern,
    bool maskEverything = false,
  }) : _storedHosts = storedHosts,
       _minHostLength = minHostLength,
       _storedNonPlainHosts = storedNonPlainHosts,
       _storedPaths = storedPaths,
       _proxyNames = proxyNames,
       _poolProxyNames = poolProxyNames,
       _credentialPattern = credentialPattern,
       _maskEverything = maskEverything;

  final Set<String> _storedHosts;
  final int _minHostLength;
  final Set<String> _storedNonPlainHosts;

  /// The parts of the stored servers' paths, masked in a path alone: as words
  /// they stand all over a log.
  final Set<String> _storedPaths;
  final bool _maskEverything;

  /// Every spelling of the proxy logins and passwords a record may carry; null
  /// when there are none.
  final RegExp? _credentialPattern;

  /// Every name a stored link's proxy may carry (`mihomoProxyNames`): the
  /// remarks of the links, which name servers and never leave, cut from text.
  final Set<String> _proxyNames;

  /// What mihomo calls the live session's own pool (`VpnService.sessionPoolNames`),
  /// which decides whether an outbound reads as the pool.
  final Set<String> _poolProxyNames;

  late final int _longestStoredHost = _storedHosts.fold(
    0,
    (longest, host) => math.max(longest, host.length),
  );

  late final _NameTrie? _proxyTrie =
      _proxyNames.isEmpty ? null : _NameTrie(_proxyNames);

  late final _NameTrie? _nonPlainHostTrie =
      _storedNonPlainHosts.isEmpty ? null : _NameTrie(_storedNonPlainHosts);

  /// A copy carrying only the plain sets so a worker isolate does not pay to
  /// copy built tries across the isolate boundary.
  RecordRedactor detached() => RecordRedactor._(
    storedHosts: _storedHosts,
    minHostLength: _minHostLength,
    storedNonPlainHosts: _storedNonPlainHosts,
    storedPaths: _storedPaths,
    proxyNames: _proxyNames,
    poolProxyNames: _poolProxyNames,
    credentialPattern: _credentialPattern,
    maskEverything: _maskEverything,
  );

  /// A log line as it may leave the device. [hideAppNames] false lets the
  /// process or package behind a line leave as the screen shows it; every
  /// other redaction acts either way.
  RedactedLogLine log(VpnLog line, {bool hideAppNames = true}) =>
      RedactedLogLine._(
        at: line.at,
        level: line.level,
        component: text(line.component, hideAppNames: hideAppNames),
        message: text(line.message, hideAppNames: hideAppNames),
      );

  /// A log line for a file handed to a third party. [log] keeps destination
  /// hosts, which is the user's own log; here every host name is masked except
  /// [keepHosts], the ones the run itself asked for, since a full-device
  /// tunnel logs every app's connections.
  RedactedLogLine reportLog(VpnLog line, {required Set<String> keepHosts}) =>
      RedactedLogLine._(
        at: line.at,
        level: line.level,
        component: _clippedReportText(
          reportForm(line.component, keepHosts: keepHosts),
          maximumDisplayedText,
        ),
        message: _clippedReportText(
          reportForm(line.message, keepHosts: keepHosts),
          maximumDocumentLine,
        ),
      );

  /// Clipped after the redaction, so a cut never leaves half of a secret for
  /// the patterns to miss.
  RedactedText _clippedReportText(RedactedText redacted, int maximum) =>
      RedactedText._(clippedToLength(redacted.value, maximum: maximum));

  /// Free text for a file handed to a third party: [text], then every host
  /// name masked except [keepHosts].
  RedactedText reportForm(String raw, {required Set<String> keepHosts}) {
    final keep = {for (final host in keepHosts) host.trim().toLowerCase()};
    return RedactedText._(
      _cutCredentials(
        _redacted(raw, true).replaceAllMapped(_hostName, (match) {
          final host = match[0]!;
          final extension = host.substring(host.lastIndexOf('.') + 1);
          if (_fileExtensions.contains(extension.toLowerCase())) return host;
          return keep.contains(host.toLowerCase()) ? host : _hostMark;
        }),
      ),
    );
  }

  /// A record of the inspector: the source is dropped, the destination host and
  /// the rule stay, and the outbound is a tag, never the name of a server or
  /// group that the core resolved.
  /// [hideAppNames] is as for [log].
  SharedConnection connection(VpnConnEvent event, {bool hideAppNames = true}) {
    final rule = _hideStoredHosts(_hideAccount(event.rule));
    return SharedConnection._(
      at: event.at,
      engine: event.engine,
      status: event.status,
      network: event.network,
      port: event.port,
      inbound: text(event.inbound, hideAppNames: hideAppNames).value,
      host: RedactedText._(_hideStoredHosts(event.host)),
      outbound: RedactedText._(_outboundTag(event)),
      rule: RedactedText._(
        _cutCredentials(hideAppNames ? _hideApps(rule) : rule),
      ),
    );
  }

  /// Free text from the core: a log message, a refusal's reason. App and
  /// process names are masked unless [hideAppNames] is false.
  RedactedText text(String raw, {bool hideAppNames = true}) =>
      RedactedText._(_cutCredentials(_redacted(raw, hideAppNames)));

  /// [text] before the credentials go: they are cut last, after every pattern
  /// that needs the text as it came, and a report's host pass is one of them.
  String _redacted(String raw, bool hideAppNames) {
    if (_maskEverything && raw.isNotEmpty) {
      return _serverMark;
    }
    var out = _dropBracketedNames(_hideNamesLinksAndAccounts(raw));
    out = _hideStoredPaths(_hideStoredHosts(out));
    out = out.replaceAll(_uuid, _idMark);
    if (hideAppNames) out = _hideApps(out);
    out = out.replaceAllMapped(_secretField, (m) => '${m[1]}$_secretMark');
    out = out.replaceAll(_ipv4, _ipMark);
    out = out.replaceAllMapped(_ipv6, (m) {
      final found = m[0]!;
      // A lone colon at either end belongs to the text around the address.
      final lead = found.startsWith(':') && !found.startsWith('::') ? ':' : '';
      final trail = found.endsWith(':') && !found.endsWith('::') ? ':' : '';
      final address = found.substring(lead.length, found.length - trail.length);
      final colons = ':'.allMatches(address).length;
      if (!address.contains('::') && colons < 5) return found;
      return '$lead$_ipMark$trail';
    });
    out = out.replaceAll(_longToken, _secretMark);
    return out;
  }

  /// All are found in the text as it came and cut together: a provider
  /// chooses a server's name, and one that spells a part of a link or of a path
  /// would otherwise hide the rest of it from the other patterns.
  String _hideNamesLinksAndAccounts(String raw) => _replaceSpans(
    raw,
    _mergedSpans([
      ..._namesIn(raw),
      ..._certificateNameSpans(raw),
      for (final match in _grpcName.allMatches(raw))
        if (!_commonGrpcNames.contains(match[0]))
          (start: match.start, end: match.end, mark: _serverMark),
      for (final match in _url.allMatches(raw)) _linkSpan(match),
      for (final match in _accountInPath.allMatches(raw))
        (
          start: match.start + match[1]!.length,
          end: match.end,
          mark: _userMark,
        ),
    ]),
  );

  List<_Span> _namesIn(String text) => _proxyTrie?.matchesIn(text) ?? const [];

  _Span _linkSpan(Match match) {
    final link = _withoutClosingBrackets(match[0]!);
    final head = _urlHead(link);
    return (
      start: match.start,
      end: match.start + link.length,
      mark: _replaceSpans(head, _namesIn(head)),
    );
  }

  /// Last, so the patterns above see the text as it came; a mark already
  /// written stays.
  String _cutCredentials(String value) {
    final pattern = _credentialPattern;
    return pattern == null
        ? value
        : value.replaceAllMapped(
          pattern,
          (match) => match[0]!.startsWith('<') ? match[0]! : _secretMark,
        );
  }

  String _hideAccount(String value) =>
      value.replaceAllMapped(_accountInPath, (m) => '${m[1]}$_userMark');

  /// Which apps a user runs is theirs: the process behind a connection and a
  /// rule that matches one are masked.
  String _hideApps(String value) => value
      .replaceAllMapped(_appMatchPayload, (m) => '${m[1]}<app>')
      .replaceAllMapped(_appRuleSlash, (m) => '${m[1]}<app>')
      .replaceAllMapped(_appMatcher, (m) => '${m[1]}(<app>)')
      .replaceAllMapped(_appRuleField, (m) => '${m[1]}${m[2]}<app>')
      .replaceAll(_appInParentheses, '(<app>)')
      .replaceAllMapped(_appField, (m) => '${m[1]}<app>');

  String _hideStoredHosts(String value) {
    if (_maskEverything && value.isNotEmpty) return _serverMark;
    var out = value;
    final nonPlain = _nonPlainHostTrie;
    if (nonPlain != null) {
      out = _replaceSpans(
        out,
        nonPlain.matchesIn(
          _asciiLowered(out),
          mark: _serverMark,
          mayStart: _hostMayStart,
          mayEnd: _hostMayEnd,
        ),
      );
    }
    if (_storedHosts.isNotEmpty && _outsidePlainToken.hasMatch(out)) {
      out = out.replaceAllMapped(
        _internationalHostToken,
        (match) => _maskedInternationalHost(match[0]!),
      );
    }
    if (_storedHosts.isNotEmpty) {
      out = out.replaceAllMapped(_hostToken, (match) {
        final token = match[0]!;
        if (token.length < _minHostLength) return token;
        final lower = token.toLowerCase();
        if (_storedHosts.contains(lower)) return _serverMark;
        // No longer suffix can be a stored host.
        var dot = lower.indexOf(
          '.',
          math.max(0, lower.length - _longestStoredHost - 1),
        );
        while (dot >= 0) {
          final start = dot + 1;
          if (lower.length - start < _minHostLength) break;
          if (_storedHosts.contains(lower.substring(start))) {
            return '${token.substring(0, start)}$_serverMark';
          }
          dot = lower.indexOf('.', start);
        }
        return token;
      });
    }
    return out;
  }

  String _maskedInternationalHost(String token) {
    if (!_outsidePlainToken.hasMatch(token)) return token;
    final labels = token.split('.');
    final outsideCount = math.max(0, labels.length - _mostHostLabels);
    final asciiLabels = labels.skip(outsideCount).map(asciiHost).toList();
    for (var index = 0; index < asciiLabels.length; index++) {
      if (_storedHosts.contains(asciiLabels.sublist(index).join('.'))) {
        return [...labels.take(outsideCount + index), _serverMark].join('.');
      }
    }
    return token;
  }

  String _hideStoredPaths(String value) {
    if (_storedPaths.isEmpty) return value;
    return value.replaceAllMapped(
      _pathRun,
      (match) =>
          _opensPath(value, match.start) ? _maskedPath(match[0]!) : match[0]!,
    );
  }

  String _maskedPath(String run) {
    final queryStart = run.indexOf('?');
    final path = queryStart < 0 ? run : run.substring(0, queryStart);
    final masked = path.replaceAllMapped(
      _pathSegment,
      (match) => _maskedPathPart(match[0]!),
    );
    if (queryStart < 0) return masked;
    // The query goes with a path that is a server's.
    final query = run.substring(queryStart + 1);
    return '$masked?${masked == path ? _maskedPathPart(query) : _serverMark}';
  }

  /// [part], or the mark in place of what stands before the punctuation that
  /// closes it.
  String _maskedPathPart(String part) {
    if (_isStoredPath(part)) return _serverMark;
    var end = part.length;
    while (end > 0 && _closingPunctuation.contains(part[end - 1])) {
      end--;
    }
    return end < part.length && _isStoredPath(part.substring(0, end))
        ? '$_serverMark${part.substring(end)}'
        : part;
  }

  bool _isStoredPath(String part) =>
      _storedPaths.contains(part) ||
      _storedPaths.contains(percentDecoded(part));

  /// Only a tag the core spells itself goes out; anything else is a name.
  String _outboundTag(VpnConnEvent event) => switch (routeOutcomeOf(
    event,
    poolNames: _poolProxyNames,
  )) {
    ProxyOutcome(poolIndex: null) => 'proxy',
    ProxyOutcome(:final poolIndex) => 'proxy-$poolIndex',
    DirectOutcome() => 'direct',
    BlockOutcome() => 'block',
    NamedTargetOutcome(:final coreId) =>
      routeIdOfOutboundTag(event.outbound) == null ? coreId : event.outbound,
    InternalOutcome(:final tag) =>
      tag.isEmpty || internalOutboundTags.contains(tag) ? tag : _otherMark,
  };
}

/// A URL keeps its scheme, host and port: userinfo, path, query and fragment
/// are where a link carries its credentials and names. Userinfo runs to the
/// last `@` before the first `/`, `?` or `#`. An `@` after it leaves open where
/// the host stands, so none is kept. A share link is dropped whole.
String _urlHead(String url) {
  final scheme = url.indexOf('://');
  if (_shareLinkScheme.hasMatch(url.substring(0, scheme))) return _linkMark;
  final prefix = url.substring(0, scheme + 3);
  final rest = url.substring(scheme + 3);
  final authority = rest.split(RegExp('[/?#]')).first;
  final loginEnd = rest.lastIndexOf('@');
  if (loginEnd > authority.length) return '$prefix$_hostMark';
  return '$prefix${authority.substring(loginEnd + 1)}';
}

/// [link] without the brackets at its end that nothing in it opens: they close
/// what stands around the link, as in mihomo's `GROUP[leaf]`.
String _withoutClosingBrackets(String link) {
  var end = link.length;
  var unopened = ']'.allMatches(link).length - '['.allMatches(link).length;
  while (unopened > 0 && link[end - 1] == ']') {
    end--;
    unopened--;
  }
  return link.substring(0, end);
}

/// The lines as plain text, one per line, oldest first as given.
String shareText(Iterable<SharedLogLine> lines) => lines
    .map((line) {
      final source =
          line.componentText.isEmpty ? '' : '${line.componentText}: ';
      return '${line.at.toUtc().toIso8601String()} ${line.level.name} '
          '$source${line.messageText}';
    })
    .join('\n');

/// The most routes the Routing Inspector holds; the oldest go first.
const inspectorCapacity = 2000;

/// The routes as plain text, one per line.
String routesShareText(Iterable<SharedConnection> routes) => routes
    .map((route) {
      final rule = route.rule.value.isEmpty ? '' : ' [${route.rule.value}]';
      return '${route.at.toUtc().toIso8601String()} ${route.status} ${route.engine} '
          '${route.network} ${route.host.value}:${route.port} (${route.inbound}) -> '
          '${route.outbound.value}$rule';
    })
    .join('\n');

/// A record, or a list of them, as JSON. Anything that is not a [SharedLogLine]
/// or a [SharedConnection] is refused: Copy JSON has no other way to produce a
/// string.
String copyJson(Object record) {
  Object? encode(Object value) => switch (value) {
    SharedLogLine() => value.toJson(),
    SharedConnection() => value.toJson(),
    Iterable<Object>() => [for (final item in value) encode(item)],
    _ => throw ArgumentError.value(value, 'record', 'is not a shared record'),
  };
  return const JsonEncoder.withIndent('  ').convert(encode(record));
}
