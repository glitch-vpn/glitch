// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// The public loader resolves scalars and rejects a duplicate before the
// surrounding proxy can be named. Events retain tags, style and exact digits.
// ignore: implementation_imports
import 'package:yaml/src/event.dart';
// ignore: implementation_imports
import 'package:yaml/src/parser.dart';
import 'package:yaml/yaml.dart';

import 'payload_limit.dart';

/// The containers read inside one another. A server's document holds 32, and
/// what lies deeper is skipped, so that it costs the entry it stands in.
const clashMaxNesting = 64;

/// The most fields the merge keys of one mapping may bring.
const _mostMerged = 64 * 1024;

typedef ClashMap = Map<String, Object?>;

/// Stands in a map for a key written twice or one that does not read. No
/// document takes it, so it costs the entry it is in.
const unreadableKey = '\x00';

enum _Invalid { value }

Object? readClashYaml(String source) {
  final warn = yamlWarningCallback;
  // A diagnostic span can contain the whole subscription.
  yamlWarningCallback = (_, [_]) {};
  try {
    final reader = _Reader(Parser(_withWholeCharacters(source)));
    reader.parser.parse();
    if (reader.parser.parse().type != EventType.documentStart) return null;
    final root = reader.read(reader.parser.parse(), 0);
    if (reader.parser.parse().type != EventType.documentEnd ||
        reader.parser.parse().type != EventType.streamEnd) {
      return null;
    }
    return root;
  } on YamlException {
    return null;
  } on FormatException {
    return null;
  } on RangeError {
    return null;
  } on StackOverflowError {
    return null;
  } finally {
    yamlWarningCallback = warn;
  }
}

/// [source] with the characters that JSON escapes as two halves written out. A
/// YAML reader stops at such an escape, so one name cut through an emoji would
/// cost the list. Only a double-quoted text has escapes: elsewhere the same
/// letters are what the provider wrote.
String _withWholeCharacters(String source) {
  if (!_halfEscape.hasMatch(source)) return source;
  // Of the same length, so what is found here stands there in [source] too.
  final readable = source.replaceAllMapped(
    _escapes,
    (escape) =>
        escape[1] == null ? escape[0]! : r'\ufffd' * (escape[0]!.length ~/ 6),
  );
  final events = Parser(readable);
  final whole = StringBuffer();
  var end = 0;
  for (
    var event = events.parse();
    event.type != EventType.streamEnd;
    event = events.parse()
  ) {
    if (event is! ScalarEvent || event.style != ScalarStyle.DOUBLE_QUOTED) {
      continue;
    }
    final span = event.span;
    whole
      ..write(source.substring(end, span.start.offset))
      ..write(
        source
            .substring(span.start.offset, span.end.offset)
            .replaceAllMapped(_escapes, _character),
      );
    end = span.end.offset;
  }
  return '$whole${source.substring(end)}';
}

final _halfEscape = RegExp(r'\\u[dD][89a-fA-F]');

/// Every escape, so that a backslash an escape stands for starts none. The
/// halves are named: a pair, or one alone.
final _escapes = RegExp(
  r'\\(?:u([dD][89abAB][0-9a-fA-F]{2}\\u[dD][c-fC-F][0-9a-fA-F]{2}'
  r'|[dD][89a-fA-F][0-9a-fA-F]{2})|[^])',
);

String _character(Match escape) {
  final halves = escape[1]?.split(r'\u');
  if (halves == null) return escape[0]!;
  return halves.length == 2
      ? String.fromCharCodes([
        for (final digits in halves) int.parse(digits, radix: 16),
      ])
      : '\uFFFD';
}

class _Reader {
  _Reader(this.parser);
  final Parser parser;
  final _anchors = <String, Object?>{};
  final _merges = ImportExpansionBudget();

  Object? read(Event event, int depth) {
    if (event is AliasEvent) {
      return _anchors.containsKey(event.name)
          ? _anchors[event.name]
          : _Invalid.value;
    }
    final anchor = switch (event) {
      ScalarEvent() => event.anchor,
      MappingStartEvent() => event.anchor,
      SequenceStartEvent() => event.anchor,
      _ => throw const FormatException(),
    };
    Object? value;
    if (event is ScalarEvent) {
      value = _scalar(event);
    } else {
      if (depth >= clashMaxNesting) {
        _skipContainer();
        value = _Invalid.value;
      } else if (event is SequenceStartEvent) {
        final items = <Object?>[];
        for (
          var child = parser.parse();
          child.type != EventType.sequenceEnd;
          child = parser.parse()
        ) {
          items.add(read(child, depth + 1));
        }
        value = items;
      } else {
        value = _mapping(depth + 1);
      }
    }
    if (anchor != null) _anchors[anchor] = value;
    return value;
  }

  /// Passes over the rest of the container whose start was read last.
  void _skipContainer() {
    for (var open = 1; open > 0;) {
      switch (parser.parse().type) {
        case EventType.sequenceStart || EventType.mappingStart:
          open++;
        case EventType.sequenceEnd || EventType.mappingEnd:
          open--;
        default:
      }
    }
  }

  ClashMap _mapping(int depth) {
    final map = <String, Object?>{};
    Object? merge;
    var merged = false;
    var invalid = false;
    for (
      var event = parser.parse();
      event.type != EventType.mappingEnd;
      event = parser.parse()
    ) {
      final key = read(event, depth);
      final value = read(parser.parse(), depth);
      if (key == '<<' && event is ScalarEvent && event.tag == null) {
        if (merged) invalid = true;
        merged = true;
        merge = value;
      } else if (key is! String || map.containsKey(key)) {
        invalid = true;
      } else {
        map[key] = value;
      }
    }
    if (merged) {
      var fields = 0;
      for (final source in merge is List ? merge : [merge]) {
        if (source is! ClashMap ||
            (fields += 1 + source.length) > _mostMerged ||
            !_merges.tryTake(1 + source.length)) {
          invalid = true;
          break;
        }
        for (final entry in source.entries) {
          if (!map.containsKey(entry.key)) map[entry.key] = entry.value;
        }
      }
    }
    // Keep the name for a refusal, including when this map is merged.
    if (invalid) map[unreadableKey] = _Invalid.value;
    return map;
  }
}

Object? _scalar(ScalarEvent event) {
  final value = event.value;
  if (event.tag == 'tag:yaml.org,2002:str' ||
      (event.tag == '!' && event.style != ScalarStyle.PLAIN)) {
    return value;
  }
  if (event.tag != null) return _Invalid.value;
  return switch (value) {
    '' || '~' || 'null' || 'Null' || 'NULL' => null,
    'true' || 'True' || 'TRUE' => true,
    'false' || 'False' || 'FALSE' => false,
    _ when _nonFinite.hasMatch(value) => _Invalid.value,
    _ when _numericStart.hasMatch(value) => clashNumber(value),
    _ => value,
  };
}

final _nonFinite = RegExp(r'^(?:[+-]?\.inf|\.nan)$', caseSensitive: false);
final _numericStart = RegExp(r'^[+\-.\d]');
final _integer = RegExp(r'^([+-]?)(0[bBoOxX])?([a-fA-F0-9]+)$');
final _decimal = RegExp(r'^([+-]?)(\d*)(?:\.(\d*))?(?:[eE]([+-]?\d+))?$');
final _pointSeparator = RegExp(r'(?<=\d)_(?=\d)');

/// JSON keeps exact decimal digits. Dialer names use binary64 spelling.
class ClashDecimal {
  const ClashDecimal(this.json, this.number);
  final String json;
  final double number;

  String get name {
    final parts = number.toStringAsExponential().split('e');
    final exponent = int.parse(parts.last);
    return '${parts.first}E${exponent < 0 ? '-' : '+'}${exponent.abs().toString().padLeft(2, '0')}';
  }
}

Object clashNumber(String source) {
  final text = source.replaceAll(
    source.startsWith('.') ? _pointSeparator : '_',
    '',
  );
  final integer = _integer.firstMatch(text);
  if (integer != null) {
    final digits = integer[3]!;
    final radix = switch (integer[2]?.toLowerCase()) {
      '0x' => 16,
      '0o' => 8,
      '0b' => 2,
      _ => digits.startsWith('0') && digits.length > 1 ? 8 : 10,
    };
    final magnitude = digits.replaceFirst(RegExp('^0+'), '');
    if (magnitude.isEmpty) return 0;
    if (magnitude.length <= 64) {
      final value = BigInt.tryParse('${integer[1]}$magnitude', radix: radix);
      if (value != null && value.isValidInt) return value.toInt();
      if (value != null && integer[1]!.isEmpty && value.bitLength <= 64) {
        return value;
      }
    }
    if (integer[2] != null) return source;
  }
  final match = _decimal.firstMatch(text);
  if (match == null) return source;
  final number = double.tryParse(text);
  if (number == null || !number.isFinite) return source;
  final exponent = int.tryParse(match[4] ?? '0');
  if (exponent == null || exponent < -324 || exponent > 324) {
    return _Invalid.value;
  }
  final digits = match[2]! + (match[3] ?? '');
  final point = match[2]!.length + exponent;
  final whole = (point <= 0
          ? ''
          : digits.padRight(point, '0').substring(0, point))
      .replaceFirst(RegExp('^0+'), '');
  var end = digits.length;
  while (end > 0 && digits[end - 1] == '0') {
    end--;
  }
  final fraction =
      end == 0 || point >= end
          ? ''
          : point < 0
          ? '${'0' * -point}${digits.substring(0, end)}'
          : digits.substring(point, end);
  final zero = whole.isEmpty && fraction.isEmpty;
  if (!zero && number == 0) return _Invalid.value;
  final sign = !zero && number.isNegative ? '-' : '';
  final decimal =
      match[3] != null ||
      match[4] != null ||
      (match[2]!.startsWith('0') && match[2]!.length > 1);
  final suffix =
      fraction.isNotEmpty
          ? '.$fraction'
          : decimal
          ? '.0'
          : '';
  return ClashDecimal('$sign${whole.isEmpty ? '0' : whole}$suffix', number);
}
