// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../core/utils/untrusted_input.dart'
    show
        clippedToLength,
        maximumDisplayedText,
        maximumDocumentLine,
        spellUnsafeCharacters;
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

final _url = RegExp(r'[A-Za-z][A-Za-z0-9+.\-]*://[^\s"\x27<>`]+');
final _uuid = RegExp(
  r'\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}\b',
);

/// A dotted quad, whole or half-masked by the engine (`203.0.*.*`, `10.x.x.x`),
/// as the core prints it.
final _ipv4 = RegExp(
  r'(?<![0-9A-Za-z.])(?:\d{1,3}|[*xX]{1,3})(?:\.(?:\d{1,3}|[*xX]{1,3})){3}(?![0-9A-Za-z])',
);

/// A run of hex digits and colons with at least one colon. A time of day is one
/// too, so a match is an address only when it has `::` or five colons.
final _ipv6 = RegExp(r'[0-9A-Fa-f:]*:[0-9A-Fa-f:.]*[0-9A-Fa-f:]');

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
  r'^(?:ss|ssr|vless|vmess|trojan|hysteria2|hy2|tuic|anytls|awg|wireguard|wg)$',
  caseSensitive: false,
);

final _secretField = RegExp(
  r'(?<![A-Za-z])((?:private|public|preshared|pre-shared|secret|auth)?[_-]?(?:key|password|passwd|pass|token|secret|psk|pbk|authorization|auth)["\x27]?\s*[:=]\s*)(?:"[^"]*"|\x27[^\x27]*\x27|(?:Bearer|Basic|Token)\s+[^\s,;"\x27&]+|[^\s,;"\x27&]+)',
  caseSensitive: false,
);

final _longToken = RegExp(r'(?<![A-Za-z0-9+/_=-])[A-Za-z0-9+/_=-]{32,}');

final _nameCharacter = RegExp(r'[A-Za-z0-9_-]');

/// A host-shaped token for O(1) lookup in the stored host set: ASCII labels
/// separated by dots, matching the original boundary rules (not preceded by
/// `[A-Za-z0-9_-]`, not followed by `[A-Za-z0-9_-]` or `\.[A-Za-z0-9]`).
final _hostToken = RegExp(r'[A-Za-z0-9_-]+(?:\.[A-Za-z0-9][A-Za-z0-9_-]*)*');
final _plainHost = RegExp(r'^[a-z0-9_-]+(?:\.[a-z0-9][a-z0-9_-]*)*$');

bool _isAsciiAlnum(int unit) =>
    (unit >= 0x30 && unit <= 0x39) ||
    (unit >= 0x41 && unit <= 0x5A) ||
    (unit >= 0x61 && unit <= 0x7A);

bool _isHostWordChar(int unit) =>
    _isAsciiAlnum(unit) || unit == 0x5F || unit == 0x2D;

int _lowerAscii(int unit) => unit >= 0x41 && unit <= 0x5A ? unit + 0x20 : unit;

/// Prefix trie over UTF-16 code units for matching thousands of arbitrary names
/// in O(text length) with leftmost, longest-match-first semantics.
class _NameTrie {
  _NameTrie(Set<String> names, {this.caseSensitive = true}) {
    for (final name in names) {
      if (name.isEmpty) continue;
      final first = _unit(name.codeUnitAt(0));
      var node =
          first < 128
              ? (_asciiRoot[first] ??= _TrieNode())
              : ((_nonAsciiRoot ??= <int, _TrieNode>{})[first] ??= _TrieNode());
      for (var i = 1; i < name.length; i++) {
        final unit = _unit(name.codeUnitAt(i));
        node = (node.children ??= <int, _TrieNode>{})[unit] ??= _TrieNode();
      }
      node.isTerminal = true;
    }
  }

  final bool caseSensitive;
  final List<_TrieNode?> _asciiRoot = List<_TrieNode?>.filled(128, null);
  Map<int, _TrieNode>? _nonAsciiRoot;

  int _unit(int codeUnit) => caseSensitive ? codeUnit : _lowerAscii(codeUnit);

  /// Replaces every leftmost, longest match bounded by [isBoundaryBefore] and
  /// [isBoundaryAfter] with [replacement]. Returns [input] unchanged when
  /// nothing matches.
  String replaceAll(
    String input,
    String replacement, {
    required bool Function(String text, int start) isBoundaryBefore,
    required bool Function(String text, int end) isBoundaryAfter,
  }) {
    final length = input.length;
    StringBuffer? out;
    var lastCopied = 0;
    var i = 0;

    while (i < length) {
      if (!isBoundaryBefore(input, i)) {
        i++;
        continue;
      }
      final first = _unit(input.codeUnitAt(i));
      var node = first < 128 ? _asciiRoot[first] : _nonAsciiRoot?[first];
      if (node == null) {
        i++;
        continue;
      }

      var bestEnd = -1;
      if (node.isTerminal && isBoundaryAfter(input, i + 1)) {
        bestEnd = i + 1;
      }
      var j = i + 1;
      while (j < length) {
        final children = node!.children;
        if (children == null) break;
        node = children[_unit(input.codeUnitAt(j))];
        if (node == null) break;
        j++;
        if (node.isTerminal && isBoundaryAfter(input, j)) {
          bestEnd = j;
        }
      }

      if (bestEnd != -1) {
        out ??= StringBuffer();
        out.write(input.substring(lastCopied, i));
        out.write(replacement);
        lastCopied = bestEnd;
        i = bestEnd;
      } else {
        i++;
      }
    }

    if (out == null) return input;
    out.write(input.substring(lastCopied));
    return out.toString();
  }
}

class _TrieNode {
  bool isTerminal = false;
  Map<int, _TrieNode>? children;
}

bool _proxyBoundaryBefore(String text, int start) =>
    start == 0 || !_isAsciiAlnum(text.codeUnitAt(start - 1));

bool _proxyBoundaryAfter(String text, int end) =>
    end == text.length || !_isAsciiAlnum(text.codeUnitAt(end));

bool _hostBoundaryBefore(String text, int start) =>
    start == 0 || !_isHostWordChar(text.codeUnitAt(start - 1));

bool _hostBoundaryAfter(String text, int end) {
  if (end == text.length) return true;
  final next = text.codeUnitAt(end);
  if (_isHostWordChar(next)) return false;
  if (next == 0x2E &&
      end + 1 < text.length &&
      _isAsciiAlnum(text.codeUnitAt(end + 1))) {
    return false;
  }
  return true;
}

/// Drops what follows a word in square brackets, nested brackets included:
/// mihomo writes `GROUP[leaf]`, and a leaf is the name of a server.
String _dropBracketedNames(String value) {
  final out = StringBuffer();
  var index = 0;
  while (index < value.length) {
    final character = value[index];
    if (character == '[' &&
        index > 0 &&
        _nameCharacter.hasMatch(value[index - 1])) {
      var depth = 0;
      var end = index;
      for (; end < value.length; end++) {
        if (value[end] == '[') depth++;
        if (value[end] == ']' && --depth == 0) break;
      }
      if (end < value.length) {
        index = end + 1;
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
  factory RecordRedactor({
    required Set<String> serverHosts,
    required Set<String> subscriptionHosts,
    required Set<String> proxyNames,
    required Set<String> poolProxyNames,
  }) {
    final plainHosts = <String>{};
    final ipv6Hosts = <String>{};
    final otherHosts = <String>{};
    var minHostLength = 0;

    for (final raw in [...serverHosts, ...subscriptionHosts]) {
      var host = raw.trim().toLowerCase();
      if (host.startsWith('[') && host.endsWith(']')) {
        host = host.substring(1, host.length - 1);
      }
      if (host.isEmpty) continue;
      if (_plainHost.hasMatch(host)) {
        plainHosts.add(host);
        if (minHostLength == 0 || host.length < minHostLength) {
          minHostLength = host.length;
        }
      } else if (host.contains(':')) {
        ipv6Hosts.add(host);
      } else {
        otherHosts.add(host);
      }
    }

    final cleanProxyNames = {
      for (final name in proxyNames)
        if (name.isNotEmpty) name,
    };

    return RecordRedactor._(
      storedHosts: plainHosts,
      minHostLength: minHostLength,
      storedIpv6Hosts: ipv6Hosts,
      storedOtherHosts: otherHosts,
      proxyNames: cleanProxyNames,
      poolProxyNames: Set<String>.of(poolProxyNames),
    );
  }

  RecordRedactor._({
    required Set<String> storedHosts,
    required int minHostLength,
    required Set<String> storedIpv6Hosts,
    required Set<String> storedOtherHosts,
    required Set<String> proxyNames,
    required Set<String> poolProxyNames,
  }) : _storedHosts = storedHosts,
       _minHostLength = minHostLength,
       _storedIpv6Hosts = storedIpv6Hosts,
       _storedOtherHosts = storedOtherHosts,
       _proxyNames = proxyNames,
       _poolProxyNames = poolProxyNames;

  final Set<String> _storedHosts;
  final int _minHostLength;
  final Set<String> _storedIpv6Hosts;
  final Set<String> _storedOtherHosts;

  /// Every name a stored link's proxy may carry (`mihomoProxyNames`): the
  /// remarks of the links, which name servers and never leave, cut from text.
  final Set<String> _proxyNames;

  /// What mihomo calls the live session's own pool (`VpnService.sessionPoolNames`),
  /// which decides whether an outbound reads as the pool.
  final Set<String> _poolProxyNames;

  late final _NameTrie? _proxyTrie =
      _proxyNames.isEmpty ? null : _NameTrie(_proxyNames);

  late final _NameTrie? _otherHostTrie =
      _storedOtherHosts.isEmpty
          ? null
          : _NameTrie(_storedOtherHosts, caseSensitive: false);

  /// A copy carrying only the plain sets so a worker isolate does not pay to
  /// copy built tries across the isolate boundary.
  RecordRedactor detached() => RecordRedactor._(
    storedHosts: _storedHosts,
    minHostLength: _minHostLength,
    storedIpv6Hosts: _storedIpv6Hosts,
    storedOtherHosts: _storedOtherHosts,
    proxyNames: _proxyNames,
    poolProxyNames: _poolProxyNames,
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
      text(raw).value.replaceAllMapped(_hostName, (match) {
        final host = match[0]!;
        final extension = host.substring(host.lastIndexOf('.') + 1);
        if (_fileExtensions.contains(extension.toLowerCase())) return host;
        return keep.contains(host.toLowerCase()) ? host : _hostMark;
      }),
    );
  }

  /// A record of the inspector: the source is dropped, the destination host and
  /// the rule stay, and the outbound is a tag, never the name of a server or
  /// group that the core resolved.
  /// [hideAppNames] is as for [log].
  SharedConnection connection(VpnConnEvent event, {bool hideAppNames = true}) {
    final rule = _hideStoredHosts(event.rule);
    return SharedConnection._(
      at: event.at,
      engine: event.engine,
      status: event.status,
      network: event.network,
      port: event.port,
      inbound: text(event.inbound, hideAppNames: hideAppNames).value,
      host: RedactedText._(_hideStoredHosts(event.host)),
      outbound: RedactedText._(_outboundTag(event)),
      rule: RedactedText._(hideAppNames ? _hideApps(rule) : rule),
    );
  }

  /// Free text from the core: a log message, a refusal's reason. App and
  /// process names are masked unless [hideAppNames] is false.
  RedactedText text(String raw, {bool hideAppNames = true}) {
    final proxyTrie = _proxyTrie;
    var out =
        proxyTrie == null
            ? raw
            : proxyTrie.replaceAll(
              raw,
              _proxyMark,
              isBoundaryBefore: _proxyBoundaryBefore,
              isBoundaryAfter: _proxyBoundaryAfter,
            );
    out = _dropBracketedNames(out);
    out = out.replaceAllMapped(_url, (m) => _urlHead(m[0]!));
    out = _hideStoredHosts(out);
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
    return RedactedText._(out);
  }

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
    var out = value;
    if (_storedHosts.isNotEmpty) {
      out = out.replaceAllMapped(_hostToken, (match) {
        final token = match[0]!;
        if (token.length < _minHostLength) return token;
        final lower = token.toLowerCase();
        if (_storedHosts.contains(lower)) return _serverMark;
        var dot = lower.indexOf('.');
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
    if (_storedIpv6Hosts.isNotEmpty) {
      out = out.replaceAllMapped(_ipv6, (match) {
        final found = match[0]!;
        final lead =
            found.startsWith(':') && !found.startsWith('::') ? ':' : '';
        final trail = found.endsWith(':') && !found.endsWith('::') ? ':' : '';
        final start = match.start + lead.length;
        final end = match.end - trail.length;
        if (start >= end) return found;
        if (!_hostBoundaryBefore(out, start) || !_hostBoundaryAfter(out, end)) {
          return found;
        }
        final address = found.substring(
          lead.length,
          found.length - trail.length,
        );
        if (_storedIpv6Hosts.contains(address.toLowerCase())) {
          return '$lead$_serverMark$trail';
        }
        return found;
      });
    }
    final otherHostTrie = _otherHostTrie;
    if (otherHostTrie != null) {
      out = otherHostTrie.replaceAll(
        out,
        _serverMark,
        isBoundaryBefore: _hostBoundaryBefore,
        isBoundaryAfter: _hostBoundaryAfter,
      );
    }
    return out;
  }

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
/// last `@`, as the core's own scrubbing reads it, and a share link is dropped
/// whole.
String _urlHead(String url) {
  final scheme = url.indexOf('://');
  if (_shareLinkScheme.hasMatch(url.substring(0, scheme))) return _linkMark;
  final rest = url.substring(scheme + 3);
  final authority = rest.substring(rest.lastIndexOf('@') + 1);
  var end = authority.length;
  for (final stop in ['/', '?', '#']) {
    final at = authority.indexOf(stop);
    if (at >= 0 && at < end) end = at;
  }
  return '${url.substring(0, scheme + 3)}${authority.substring(0, end)}';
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
