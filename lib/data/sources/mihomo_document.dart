// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'clash_document.dart' show isSwitchedOn;
import 'clash_yaml.dart';
import 'link_parser.dart';

const maximumDocumentHops = 16;

final _folded = RegExp('[A-Z_\u017f\u212a]');
String mihomoKey(String key) => documentKey(key, mihomo: true);
String documentKey(String key, {required bool mihomo}) => key.replaceAllMapped(
  _folded,
  (match) => switch (match[0]) {
    '_' => mihomo ? '-' : '_',
    '\u017f' => 's',
    '\u212a' => 'k',
    _ => match[0]!.toLowerCase(),
  },
);

extension DocumentFields on ClashMap {
  /// Whether the core runs this mihomo proxy over REALITY. One without a key is
  /// none, and the core refuses one on another protocol, with TLS turned off and
  /// over HTTP/3. Where nothing is said of TLS it turns TLS on.
  bool get runsReality {
    Object? option(String name) => field(name, mihomo: true);
    String word(String name) => '${option(name) ?? ''}'.toLowerCase();
    final options = option('reality-opts');
    if (options is! ClashMap ||
        '${options.field('public-key', mihomo: true) ?? ''}'.isEmpty) {
      return false;
    }
    final tls = option('tls');
    final hasLayer = switch (word('type')) {
      'trojan' => true,
      'vless' || 'vmess' => tls == null || isSwitchedOn(tls),
      _ => false,
    };
    final network = word('network');
    final isHttp3 = switch (option('alpn')) {
      'h3' || ['h3'] => network == 'xhttp',
      _ => false,
    };
    return hasLayer && !isHttp3 && carriesReality(network);
  }

  /// Whether this Xray stream runs over REALITY.
  bool get isRealityStream =>
      '${field('security')}'.toLowerCase() == 'reality' &&
      carriesReality('${field('method') ?? field('network') ?? ''}');

  /// The stream of its own that this Xray stream downloads over. An `extra`
  /// stands for all of the settings around it.
  ClashMap? get downloadStream {
    final network = '${field('method') ?? field('network')}'.toLowerCase();
    if (network != 'xhttp' && network != 'splithttp') return null;
    final settings = field('xhttpsettings') ?? field('splithttpsettings');
    if (settings is! ClashMap) return null;
    final extra = settings.field('extra');
    final download = (extra is ClashMap ? extra : settings).field(
      'downloadsettings',
    );
    return download is ClashMap ? download : null;
  }

  /// The settings of a second connection that a mihomo proxy downloads over.
  ClashMap? get downloadSettings {
    Object? option(String name) => field(name, mihomo: true);
    if ('${option('type')}'.toLowerCase() != 'vless' ||
        '${option('network')}'.toLowerCase() != 'xhttp') {
      return null;
    }
    final xhttp = option('xhttp-opts');
    final settings =
        xhttp is ClashMap
            ? xhttp.field('download-settings', mihomo: true)
            : null;
    return settings is ClashMap ? settings : null;
  }

  /// That connection as a proxy of its own, with what it takes from this one.
  ClashMap? get downloadProxy {
    final settings = downloadSettings;
    if (settings == null) return null;
    return {
      for (final MapEntry(:key, :value) in entries)
        if (_sharedWithDownload.contains(mihomoKey(key))) mihomoKey(key): value,
      if (runsReality) 'tls': true,
      for (final MapEntry(:key, :value) in settings.entries)
        if (value != null) mihomoKey(key): value,
      'type': 'vless',
      'network': 'xhttp',
      // It has no download of its own.
      'xhttp-opts': null,
    };
  }

  String? keyOf(String name, {bool mihomo = false}) {
    if (containsKey(name)) return name;
    for (final key in keys) {
      if (documentKey(key, mihomo: mihomo) == name) return key;
    }
    return null;
  }

  Object? field(String name, {bool mihomo = false}) =>
      this[keyOf(name, mihomo: mihomo)];

  /// Whether [name] stands here once, with no other key said twice.
  bool saysOnce(String name, {bool mihomo = false}) =>
      !containsKey(unreadableKey) &&
      keys.where((key) => documentKey(key, mihomo: mihomo) == name).length == 1;

  ClashMap object(String name) => switch (field(name)) {
    final ClashMap map => map,
    [final ClashMap first, ...] => first,
    _ => const {},
  };
}

/// Whether an engine runs REALITY over the transport [network], TCP where it is
/// empty. The core refuses it over any other.
bool carriesReality(String network) => const {
  ...{'', 'tcp', 'raw', 'grpc', 'xhttp', 'splithttp', 'h2', 'http'},
}.contains(network.trim().toLowerCase());

const _sharedWithDownload = {
  ...{'tls', 'reality-opts', 'alpn', 'encryption'},
  ...{'skip-cert-verify', 'fingerprint', 'name-cert-verify', 'servername'},
};

/// [entry] with a quoted port read as decimal, where the engines take a leading
/// zero for octal or refuse the text: every form of a server dials the same one.
ClashMap withPlainPorts(ClashMap entry, {required bool mihomo}) => {
  for (final MapEntry(:key, :value) in entry.entries)
    key: switch ((documentKey(key, mihomo: mihomo), value)) {
      ('port', final String port) => int.tryParse(port.trim()) ?? 0,
      ('settings', final ClashMap held) => withPlainPorts(held, mihomo: mihomo),
      ('vnext' || 'servers' || 'peers', final List<Object?> held) => [
        for (final item in held)
          item is ClashMap ? withPlainPorts(item, mihomo: mihomo) : item,
      ],
      _ => value,
    },
};

final _control = RegExp(r'[\x00-\x1f\x7f-\x9f]');
final _forbiddenName = RegExp(r'[\x00-\x1f\x7f-\x9f\u2028\u2029]');
final _unpaired = RegExp(r'[\uD800-\uDFFF]', unicode: true);
String cleanMihomoName(String name) => name.replaceAll(_forbiddenName, '');

String mihomoName(Object? value) => switch (value) {
  null => '',
  String() || int() || BigInt() => value.toString(),
  ClashDecimal() => value.name,
  _ => throw const FormatException(),
};

/// Validate before removing names or resolving references. A shared YAML
/// node costs its full size at each occurrence.
void checkMihomoEntry(ClashMap entry) =>
    _checkEntry(entry, mihomo: true, allowReference: true);

/// The same for an Xray outbound, its references already resolved.
void checkXrayEntry(ClashMap entry) => _checkEntry(entry, mihomo: false);

void _checkEntry(
  ClashMap entry, {
  required bool mihomo,
  bool allowReference = false,
}) {
  var remaining = maximumLinkLength;
  void visit(Object? value, int depth) {
    if (--remaining < 0) throw const FormatException('too long');
    if (value is Map || value is List) {
      if (depth > 32) throw const FormatException();
    }
    if (value is ClashMap) {
      final keys = <String>{};
      for (final item in value.entries) {
        final key = documentKey(item.key, mihomo: mihomo);
        if (!keys.add(key) ||
            _control.hasMatch(key) ||
            _unpaired.hasMatch(key) ||
            key == 'dialerproxy' ||
            ((!allowReference || depth > 2) && key == 'dialer-proxy')) {
          throw const FormatException();
        }
        remaining -= key.length;
        visit(item.value, depth + 1);
      }
    } else if (value is List) {
      for (final child in value) {
        visit(child, depth + 1);
      }
    } else if (value is String) {
      remaining -= value.length;
      if (_unpaired.hasMatch(value)) throw const FormatException();
    } else if (value is ClashDecimal) {
      remaining -= value.json.length;
    } else if (value != null &&
        value is! bool &&
        value is! int &&
        value is! BigInt) {
      throw const FormatException();
    }
    if (remaining < 0) throw const FormatException('too long');
  }

  visit(entry, 2);
}

/// libglitchcore/docs/stored-outbound-links.md. Never include an outbound
/// or the resulting link in diagnostics.
String outboundLink(List<ClashMap> chain, String name, {required bool mihomo}) {
  for (final hop in chain) {
    _checkEntry(hop, mihomo: mihomo);
  }
  return documentLink(
    [for (final hop in chain) outboundJson(hop, mihomo: mihomo)],
    name,
    mihomo: mihomo,
  );
}

/// One outbound of a chain in the form's canonical JSON, without its name.
/// [entry] has passed the check of its dialect and names no other outbound.
String outboundJson(ClashMap entry, {required bool mihomo}) => documentJson(
  {...entry}..removeWhere(
    (key, _) => documentKey(key, mihomo: mihomo) == (mihomo ? 'name' : 'tag'),
  ),
  mihomo: mihomo,
);

/// The link of a chain whose outbounds [outboundJson] wrote.
String documentLink(
  List<String> outbounds,
  String name, {
  required bool mihomo,
}) {
  if (outbounds.isEmpty ||
      outbounds.length > maximumDocumentHops ||
      _unpaired.hasMatch(name)) {
    throw const FormatException();
  }
  // Base64 only grows the text, so a chain past the limit is not encoded.
  if (outbounds.fold(0, (length, outbound) => length + outbound.length) >
      maximumLinkLength) {
    throw const FormatException('too long');
  }
  final payload = base64Url
      .encode(utf8.encode('[${outbounds.join(',')}]'))
      .replaceAll('=', '');
  final fragment = Uri.encodeComponent(cleanMihomoName(name));
  final link =
      '${mihomo ? 'mihomo' : 'xray'}://$payload${fragment.isEmpty ? '' : '#$fragment'}';
  if (link.length > maximumLinkLength) throw const FormatException('too long');
  return link;
}

/// One outbound of a chain as the document holds it, and the name of the next.
typedef DocumentHop = ({ClashMap outbound, String json, String? next});

/// The chains among the outbounds of one configuration.
class DocumentChains {
  DocumentChains(this.targets, this.write);

  /// The outbounds by name, null where a name is a group's or stands twice.
  final Map<String, ClashMap?> targets;
  final DocumentHop Function(ClashMap outbound) write;
  final _written = Map<ClashMap, DocumentHop?>.identity();

  /// [server] and what it dials through, nearest first, each written once
  /// however many servers dial through it.
  List<DocumentHop> from(ClashMap server) {
    final chain = <DocumentHop>[];
    var length = 0;
    ClashMap? outbound = server;
    while (outbound != null) {
      final hop = _written.putIfAbsent(outbound, () => _hopOf(outbound!));
      if (hop == null || chain.length >= maximumDocumentHops) {
        throw const FormatException();
      }
      length += hop.json.length;
      // What base64 makes of it is a third longer.
      if (length > maximumLinkLength * 3 ~/ 4) {
        throw const FormatException('too long');
      }
      chain.add(hop);
      if (hop.next == null) return chain;
      outbound = targets[hop.next];
    }
    throw const FormatException();
  }

  DocumentHop? _hopOf(ClashMap outbound) {
    try {
      return write(outbound);
    } on FormatException {
      return null;
    }
  }
}

String documentJson(Object? document, {required bool mihomo}) {
  final buffer = StringBuffer();
  void write(Object? value) {
    if (buffer.length > maximumLinkLength) {
      throw const FormatException('too long');
    }
    switch (value) {
      case ClashMap():
        final keys = value.keys.toList()..sort(_compareKeys);
        buffer.write('{');
        for (final key in keys) {
          if (key != keys.first) buffer.write(',');
          write(key);
          buffer.write(':');
          write(value[key]);
        }
        buffer.write('}');
      case List():
        buffer.write('[');
        for (var index = 0; index < value.length; index++) {
          if (index > 0) buffer.write(',');
          write(value[index]);
        }
        buffer.write(']');
      case String():
        buffer.write('"');
        buffer.write(
          value.replaceAllMapped(_escape, (match) {
            final character = match[0]!;
            if (character == '"' || character == r'\') return '\\$character';
            return '\\u${character.codeUnitAt(0).toRadixString(16).toUpperCase().padLeft(4, '0')}';
          }),
        );
        buffer.write('"');
      case ClashDecimal():
        final decimal = value.json;
        buffer.write(
          !mihomo && decimal.endsWith('.0')
              ? decimal.substring(0, decimal.length - 2)
              : decimal,
        );
      default:
        buffer.write(value);
    }
  }

  write(document);
  return buffer.toString();
}

final _escape = RegExp(r'["\\\x00-\x1f\x7f-\x9f\u2028\u2029]');

// Scalar order is UTF-8 order, unlike String.compareTo above U+FFFF.
int _compareKeys(String left, String right) {
  final leftRunes = left.runes.iterator;
  final rightRunes = right.runes.iterator;
  while (leftRunes.moveNext()) {
    if (!rightRunes.moveNext()) return 1;
    if (leftRunes.current != rightRunes.current) {
      return leftRunes.current.compareTo(rightRunes.current);
    }
  }
  return rightRunes.moveNext() ? -1 : 0;
}
