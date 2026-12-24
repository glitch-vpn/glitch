// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'clash_yaml.dart';
import 'link_parser.dart' show maximumLinkLength;
import 'mihomo_document.dart';

final _scheme = RegExp(r'^(mihomo|xray)://', caseSensitive: false);
bool isDocumentLink(String link) => _scheme.hasMatch(link);
final _payload = RegExp(r'^[a-zA-Z0-9_-]+$');
final _fragment = RegExp(r"^(?:[a-zA-Z0-9_.!~*'()-]|%[0-9A-Fa-f]{2})*$");

class StoredDocument {
  StoredDocument._(this.mihomo, this.chain, this.name, this.link);
  final bool mihomo;
  final List<ClashMap> chain;
  final String name;
  final String link;

  static StoredDocument? read(String link) {
    final scheme = _scheme.firstMatch(link);
    if (scheme == null || link.length > maximumLinkLength) return null;
    final mihomo = scheme[1]!.toLowerCase() == 'mihomo';
    final hash = link.indexOf('#');
    final encoded = link.substring(scheme.end, hash < 0 ? null : hash);
    final fragment = hash < 0 ? '' : link.substring(hash + 1);
    if (!_payload.hasMatch(encoded) || !_fragment.hasMatch(fragment)) {
      return null;
    }
    try {
      final name = Uri.decodeComponent(fragment);
      if (cleanMihomoName(name) != name) return null;
      final bytes = base64Url.decode(base64Url.normalize(encoded));
      if (base64Url.encode(bytes).replaceAll('=', '') != encoded) return null;
      final parsed = readDocumentJson(utf8.decode(bytes));
      if (parsed is! List || parsed.any((item) => item is! ClashMap)) {
        return null;
      }
      final chain = parsed.cast<ClashMap>();
      final canonical = outboundLink(chain, name, mihomo: mihomo);
      for (final hop in chain) {
        hop.removeWhere(
          (key, _) =>
              documentKey(key, mihomo: mihomo) == (mihomo ? 'name' : 'tag'),
        );
      }
      return StoredDocument._(mihomo, chain, name, canonical);
    } on FormatException {
      return null;
    } on ArgumentError {
      return null;
    }
  }
}

/// Decode strings with the JSON decoder, but keep exact number tokens and
/// reject duplicate decoded keys before a map can overwrite them.
Object? readDocumentJson(String json) {
  final reader = _DocumentReader(json);
  final value = reader.read(0);
  reader.skipSpace();
  if (reader.offset != json.length) throw const FormatException();
  return value;
}

final _space = RegExp(r'[ \t\r\n]*');
final _string = RegExp(r'"(?:[^"\\]|\\.)*"');
final _number = RegExp(r'-?(?:0|[1-9]\d*)(?:\.\d+)?(?:[eE][+-]?\d+)?');

class _DocumentReader {
  _DocumentReader(this.text);
  final String text;
  int offset = 0;

  void skipSpace() {
    offset = _space.matchAsPrefix(text, offset)!.end;
  }

  bool take(String token) {
    skipSpace();
    if (!text.startsWith(token, offset)) return false;
    offset += token.length;
    return true;
  }

  String string() {
    final token =
        _string.matchAsPrefix(text, offset) ?? (throw const FormatException());
    offset = token.end;
    return jsonDecode(token[0]!) as String;
  }

  Object? read(int depth) {
    if (take('{')) {
      if (depth >= 32) throw const FormatException();
      final map = <String, Object?>{};
      if (take('}')) return map;
      do {
        skipSpace();
        final key = string();
        if (map.containsKey(key) || !take(':')) throw const FormatException();
        map[key] = read(depth + 1);
      } while (take(','));
      if (!take('}')) throw const FormatException();
      return map;
    }
    if (take('[')) {
      if (depth >= 32) throw const FormatException();
      final list = <Object?>[];
      if (take(']')) return list;
      do {
        list.add(read(depth + 1));
      } while (take(','));
      if (!take(']')) throw const FormatException();
      return list;
    }
    if (take('true')) return true;
    if (take('false')) return false;
    if (take('null')) return null;
    if (text.startsWith('"', offset)) return string();
    final token =
        _number.matchAsPrefix(text, offset) ?? (throw const FormatException());
    offset = token.end;
    final value = clashNumber(token[0]!);
    if (value is String) throw const FormatException();
    return value;
  }
}
