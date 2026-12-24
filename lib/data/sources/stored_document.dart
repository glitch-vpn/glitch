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

/// Decode strings with the JSON decoder, but keep exact number tokens. A
/// duplicate key, a container past [maximumDepth], a string or a number that is
/// not JSON or that no engine can hold is kept as something no document takes,
/// so that it costs its own server and not its neighbours.
Object? readDocumentJson(String json, {int maximumDepth = 32}) {
  final reader = _DocumentReader(json, maximumDepth);
  final value = reader.read(0);
  reader.skipSpace();
  if (reader.offset != json.length) throw const FormatException();
  return value;
}

const _unreadable = {unreadableKey: null};

final _container = RegExp(r'[\[{]');
final _space = RegExp(r'[ \t\r\n]*');
final _token = RegExp(r'[-+.\w]+');
final _number = RegExp(r'-?(?:0|[1-9]\d*)(?:\.\d+)?(?:[eE][+-]?\d+)?$');

class _DocumentReader {
  _DocumentReader(this.text, this.maximumDepth);
  final String text;
  final int maximumDepth;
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

  /// Null for a string that ends but does not decode.
  String? string() {
    final start = offset;
    if (!text.startsWith('"', start)) throw const FormatException();
    for (var end = start + 1; end < text.length; end++) {
      final unit = text.codeUnitAt(end);
      if (unit == 0x5c) {
        end++;
      } else if (unit == 0x22) {
        offset = end + 1;
        try {
          return jsonDecode(text.substring(start, offset)) as String;
        } on FormatException {
          return null;
        }
      }
    }
    throw const FormatException();
  }

  /// Passes over the container that starts here, whatever it holds.
  void _skipContainer() {
    var open = 0;
    do {
      if (offset >= text.length) throw const FormatException();
      switch (text.codeUnitAt(offset)) {
        case 0x22:
          string();
          continue;
        case 0x5b || 0x7b:
          open++;
        case 0x5d || 0x7d:
          open--;
      }
      offset++;
    } while (open > 0);
  }

  Object? read(int depth) {
    skipSpace();
    if (depth >= maximumDepth && text.startsWith(_container, offset)) {
      _skipContainer();
      return _unreadable;
    }
    if (take('{')) {
      final map = <String, Object?>{};
      if (take('}')) return map;
      do {
        skipSpace();
        final key = string();
        if (!take(':')) throw const FormatException();
        final value = read(depth + 1);
        map[key == null || map.containsKey(key) ? unreadableKey : key] = value;
      } while (take(','));
      if (!take('}')) throw const FormatException();
      return map;
    }
    if (take('[')) {
      final list = <Object?>[];
      if (take(']')) return list;
      do {
        list.add(read(depth + 1));
      } while (take(','));
      if (!take(']')) throw const FormatException();
      return list;
    }
    if (text.startsWith('"', offset)) return string() ?? _unreadable;
    final token =
        _token.matchAsPrefix(text, offset) ?? (throw const FormatException());
    offset = token.end;
    switch (token[0]!) {
      case 'true':
        return true;
      case 'false':
        return false;
      case 'null':
        return null;
      case final number when _number.matchAsPrefix(number) != null:
        final value = clashNumber(number);
        return value is String ? _unreadable : value;
      default:
        return _unreadable;
    }
  }
}
