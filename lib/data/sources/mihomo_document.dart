// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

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
String mihomoLink(List<ClashMap> chain, String name) =>
    outboundLink(chain, name, mihomo: true);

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
