// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'clash_yaml.dart';
import 'link_parser.dart';

const maximumMihomoHops = 16;

final _folded = RegExp('[A-Z_\u017f\u212a]');
String mihomoKey(String key) => key.replaceAllMapped(
  _folded,
  (match) => switch (match[0]) {
    '_' => '-',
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
void checkMihomoEntry(ClashMap entry) {
  var remaining = maximumLinkLength;
  void visit(Object? value, int depth) {
    if (--remaining < 0) throw const FormatException('too long');
    if (value is Map || value is List) {
      if (depth > 32) throw const FormatException();
    }
    if (value is ClashMap) {
      final keys = <String>{};
      for (final item in value.entries) {
        final key = mihomoKey(item.key);
        if (!keys.add(key) ||
            _control.hasMatch(key) ||
            _unpaired.hasMatch(key) ||
            key == 'dialerproxy' ||
            (depth > 2 && key == 'dialer-proxy')) {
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

/// One outbound of a chain in the form's canonical JSON, without its name.
/// [entry] has passed [checkMihomoEntry] and names no other outbound.
String mihomoOutbound(ClashMap entry) {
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
        buffer.write(value.json);
      default:
        buffer.write(value);
    }
  }

  write({...entry}..removeWhere((key, _) => mihomoKey(key) == 'name'));
  return buffer.toString();
}

/// libglitchcore/docs/stored-outbound-links.md. Never include an outbound
/// or the resulting link in diagnostics.
String mihomoLink(List<ClashMap> chain, String name) {
  for (final hop in chain) {
    checkMihomoEntry(hop);
    if (hop.keys.any((key) => mihomoKey(key) == 'dialer-proxy')) {
      throw const FormatException();
    }
  }
  return mihomoLinkOf([for (final hop in chain) mihomoOutbound(hop)], name);
}

/// The link of a chain whose outbounds [mihomoOutbound] wrote.
String mihomoLinkOf(List<String> outbounds, String name) {
  if (outbounds.isEmpty ||
      outbounds.length > maximumMihomoHops ||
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
  final link = 'mihomo://$payload${fragment.isEmpty ? '' : '#$fragment'}';
  if (link.length > maximumLinkLength) throw const FormatException('too long');
  return link;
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
