// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

/// What the config editor colours (F2, *Config editor*). Plain text carries no
/// colour of its own and is never listed as a span.
enum ConfigSyntaxKind { section, key, punctuation, string, number, comment }

/// The three formats the editor reads. A link and unknown text are [plain].
enum ConfigFormat { ini, yaml, json, plain }

/// A coloured run of the text, `[start, end)` in UTF-16 units.
class ConfigSyntaxSpan {
  const ConfigSyntaxSpan(this.start, this.end, this.kind);

  final int start;
  final int end;
  final ConfigSyntaxKind kind;

  @override
  bool operator ==(Object other) =>
      other is ConfigSyntaxSpan &&
      other.start == start &&
      other.end == end &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(start, end, kind);

  @override
  String toString() => '$kind[$start,$end)';
}

/// Above either limit the whole value is plain text, with no message about it
/// (F2). The length is in bytes of UTF-8.
const maximumHighlightedLines = 2000;
const maximumHighlightedLength = 64 * 1024;

// A section's name holds no quote, brace or comma, which keeps `[{"a": 1}]` and
// `[1, 2]` JSON.
final _iniSection = RegExp(r'''^\s*\[[^\]\[{}"',]+\]\s*$''');
final _yamlKey = RegExp(r'''^\s*(?:-\s+)?[^\s:#'"{}\[\],][^:#]*:(?:\s|$)''');
final _yamlSection = RegExp(r'''^[^\s:#'"{}\[\],-][^:#]*:\s*$''');
final _commentLine = RegExp(r'^\s*[#;]');
final _literal = RegExp(
  r'^(?:-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?|true|false|null|~)$',
);

/// Which format [text] is, as the design's editor reads it: an INI opens with
/// a `[section]`, a JSON with a brace or a bracket, a YAML is mostly
/// `key: value` lines; a link or anything else is plain.
ConfigFormat detectConfigFormat(String text) {
  final meaningful = <String>[];
  _forEachLine(text, (start, end) {
    final line = text.substring(start, end);
    if (line.trim().isNotEmpty && !_commentLine.hasMatch(line)) {
      meaningful.add(line);
    }
  });
  if (meaningful.isEmpty) return ConfigFormat.plain;
  if (_iniSection.hasMatch(meaningful.first)) return ConfigFormat.ini;
  final lead = meaningful.first.trimLeft();
  if (lead.startsWith('{') || lead.startsWith('[')) return ConfigFormat.json;
  final keyed = meaningful.where(_yamlKey.hasMatch).length;
  return keyed > 0 && keyed * 2 >= meaningful.length
      ? ConfigFormat.yaml
      : ConfigFormat.plain;
}

/// The number of lines of [text]; a trailing newline starts one more, as the
/// editor shows it.
int countLines(String text) {
  var lines = 1;
  for (var index = 0; index < text.length; index++) {
    if (text.codeUnitAt(index) == 0x0A) lines++;
  }
  return lines;
}

/// Whether [text] is small enough to be coloured.
bool isHighlightable(String text) {
  if (text.length > maximumHighlightedLength) return false;
  if (countLines(text) > maximumHighlightedLines) return false;
  // A code unit is at least one byte and at most three: only text that might
  // cross the limit in bytes is encoded to be counted.
  return text.length * 3 <= maximumHighlightedLength ||
      utf8.encode(text).length <= maximumHighlightedLength;
}

/// The coloured runs of [text], in order and without overlap. Empty for a link,
/// unknown text and a value past the limits.
List<ConfigSyntaxSpan> highlightConfig(String text) {
  if (text.isEmpty || !isHighlightable(text)) return const [];
  final spans = <ConfigSyntaxSpan>[];
  switch (detectConfigFormat(text)) {
    case ConfigFormat.ini:
      _forEachLine(text, (start, end) => _iniLine(text, start, end, spans));
    case ConfigFormat.yaml:
      _forEachLine(text, (start, end) => _yamlLine(text, start, end, spans));
    case ConfigFormat.json:
      _forEachLine(
        text,
        (start, end) => _flowTokens(text, start, end, spans, json: true),
      );
    case ConfigFormat.plain:
      break;
  }
  return spans;
}

/// The `[start, end)` of every line of [text] in UTF-16 units, a carriage
/// return before a line feed left out; a trailing newline starts one more.
List<(int, int)> configLineBounds(String text) {
  final bounds = <(int, int)>[];
  _forEachLine(text, (start, end) => bounds.add((start, end)));
  return bounds;
}

void _forEachLine(String text, void Function(int start, int end) visit) {
  var from = 0;
  while (from <= text.length) {
    var to = text.indexOf('\n', from);
    if (to < 0) to = text.length;
    var end = to;
    if (end > from && text.codeUnitAt(end - 1) == 0x0D) end--;
    visit(from, end);
    if (to >= text.length) return;
    from = to + 1;
  }
}

void _add(
  List<ConfigSyntaxSpan> spans,
  int start,
  int end,
  ConfigSyntaxKind kind,
) {
  if (end > start) spans.add(ConfigSyntaxSpan(start, end, kind));
}

bool _isBlank(int unit) => unit == 0x20 || unit == 0x09;

int _skipBlank(String text, int from, int end) {
  var index = from;
  while (index < end && _isBlank(text.codeUnitAt(index))) {
    index++;
  }
  return index;
}

int _trimEnd(String text, int start, int end) {
  var index = end;
  while (index > start && _isBlank(text.codeUnitAt(index - 1))) {
    index--;
  }
  return index;
}

/// Where a comment starts on a line: a `#` that opens it or follows a blank, as
/// YAML and wg-quick read it. The line's end when there is none.
int _commentStart(String text, int start, int end) {
  for (var index = start; index < end; index++) {
    if (text.codeUnitAt(index) == 0x23 &&
        (index == start || _isBlank(text.codeUnitAt(index - 1)))) {
      return index;
    }
  }
  return end;
}

void _iniLine(String text, int start, int end, List<ConfigSyntaxSpan> spans) {
  final from = _skipBlank(text, start, end);
  if (from >= end) return;
  final lead = text.codeUnitAt(from);
  if (lead == 0x23 || lead == 0x3B) {
    _add(spans, from, end, ConfigSyntaxKind.comment);
    return;
  }
  final bodyEnd = _commentStart(text, start, end);
  final body = text.substring(start, bodyEnd);
  if (_iniSection.hasMatch(body)) {
    _add(spans, from, _trimEnd(text, from, bodyEnd), ConfigSyntaxKind.section);
  } else {
    final equals = text.indexOf('=', from);
    if (equals >= 0 && equals < bodyEnd) {
      _add(spans, from, _trimEnd(text, from, equals), ConfigSyntaxKind.key);
      _add(spans, equals, equals + 1, ConfigSyntaxKind.punctuation);
      _flowTokens(text, equals + 1, bodyEnd, spans);
    }
  }
  _add(spans, bodyEnd, end, ConfigSyntaxKind.comment);
}

void _yamlLine(String text, int start, int end, List<ConfigSyntaxSpan> spans) {
  final bodyEnd = _commentStart(text, start, end);
  final body = text.substring(start, bodyEnd);
  if (_yamlSection.hasMatch(body)) {
    // A top-level key with nothing after it heads a section, as [Peer] does.
    final colon = text.lastIndexOf(':', bodyEnd - 1);
    _add(spans, start, colon, ConfigSyntaxKind.section);
    _add(spans, colon, colon + 1, ConfigSyntaxKind.punctuation);
  } else {
    var from = _skipBlank(text, start, bodyEnd);
    if (from < bodyEnd &&
        text.codeUnitAt(from) == 0x2D &&
        (from + 1 >= bodyEnd || _isBlank(text.codeUnitAt(from + 1)))) {
      _add(spans, from, from + 1, ConfigSyntaxKind.punctuation);
      from++;
    }
    _flowTokens(text, from, bodyEnd, spans);
  }
  _add(spans, bodyEnd, end, ConfigSyntaxKind.comment);
}

/// One token of a JSON line, a YAML value or an INI value: a quoted string, a
/// bracket or a comma, a colon that ends a key, or a bare word (a colon inside
/// one, as in `https://` or `203.0.113.7:443`, belongs to it). Brackets, commas
/// and colons are punctuation, a word before a colon is a key, a literal is a
/// number, the rest is a string.
void _flowTokens(
  String text,
  int start,
  int end,
  List<ConfigSyntaxSpan> spans, {
  bool json = false,
}) {
  final tokens = <(int, int, bool)>[]; // start, end, punctuation
  var index = start;
  while (index < end) {
    final unit = text.codeUnitAt(index);
    if (_isBlank(unit)) {
      index++;
    } else if (unit == 0x22 || unit == 0x27) {
      var close = index + 1;
      while (close < end && text.codeUnitAt(close) != unit) {
        if (unit == 0x22 && text.codeUnitAt(close) == 0x5C) close++;
        close++;
      }
      close = close < end ? close + 1 : end;
      tokens.add((index, close, false));
      index = close;
    } else if (_isFlowPunctuation(text, index, end, json)) {
      tokens.add((index, index + 1, true));
      index++;
    } else {
      var close = index + 1;
      while (close < end &&
          !_isBlank(text.codeUnitAt(close)) &&
          !_isWordBreak(text.codeUnitAt(close)) &&
          !_isFlowPunctuation(text, close, end, json)) {
        close++;
      }
      tokens.add((index, close, false));
      index = close;
    }
  }

  for (var at = 0; at < tokens.length; at++) {
    final (from, to, punctuation) = tokens[at];
    if (punctuation) {
      _add(spans, from, to, ConfigSyntaxKind.punctuation);
      continue;
    }
    final colonFollows =
        at + 1 < tokens.length &&
        tokens[at + 1].$3 &&
        text.codeUnitAt(tokens[at + 1].$1) == 0x3A;
    _add(
      spans,
      from,
      to,
      colonFollows
          ? ConfigSyntaxKind.key
          : _literal.hasMatch(text.substring(from, to))
          ? ConfigSyntaxKind.number
          : ConfigSyntaxKind.string,
    );
  }
}

bool _isWordBreak(int unit) => unit == 0x22 || unit == 0x27;

/// `[ ] { } ,`, and a `:` that ends a key (before a blank or the line's end;
/// in JSON always).
bool _isFlowPunctuation(String text, int index, int end, bool json) {
  final unit = text.codeUnitAt(index);
  if (unit == 0x5B ||
      unit == 0x5D ||
      unit == 0x7B ||
      unit == 0x7D ||
      unit == 0x2C) {
    return true;
  }
  return unit == 0x3A &&
      (json || index + 1 >= end || _isBlank(text.codeUnitAt(index + 1)));
}
