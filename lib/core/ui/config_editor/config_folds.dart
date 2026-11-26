// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'config_syntax.dart';

// The design's FLOW_TOKEN
// (`design/cross-platform/system/F2-config-editor.jsx`): a string, a bracket
// or comma, a colon that ends a key, a run of blanks, a bare word.
final _flowToken = RegExp(
  r'''"(?:[^"\\]|\\.)*"?|'[^']*'?|[\[\]{},]|:(?=\s|$)|\s+|(?:[^\[\]{},\s"':]|:(?!\s|$))+''',
);
final _yamlOpener = RegExp(r'''^\s*[^\s:#'"{}\[\],][^:#]*:\s*(?:#.*)?$''');
final _yamlListItem = RegExp(r'^\s*-(?:\s|$)');
final _yamlComment = RegExp(r'^\s*#');

/// The lines that open a block, each with the index of the last line its fold
/// hides (F2, *Config editor*, folding). Empty for INI, plain text and a value
/// past the highlighting limits: folding exists only where highlighting does.
Map<int, int> configFoldRanges(String text) {
  if (text.isEmpty || !isHighlightable(text)) return const {};
  final format = detectConfigFormat(text);
  if (format != ConfigFormat.json && format != ConfigFormat.yaml) {
    return const {};
  }
  final lines = [
    for (final (start, end) in configLineBounds(text))
      text.substring(start, end),
  ];
  final ranges = <int, int>{};
  for (var index = 0; index < lines.length; index++) {
    final last =
        format == ConfigFormat.json
            ? _jsonFoldEnd(lines, index)
            : _yamlFoldEnd(lines, index);
    if (last != null) ranges[index] = last;
  }
  return ranges;
}

/// A JSON line folds when its last token opens an object or an array whose
/// closing bracket stands lower, with a line between to hide.
int? _jsonFoldEnd(List<String> lines, int start) {
  final tokens = _flowToken
      .allMatches(lines[start])
      .map((match) => match[0]!)
      .where((token) => token.trim().isNotEmpty);
  if (tokens.isEmpty || (tokens.last != '{' && tokens.last != '[')) return null;
  var depth = 1;
  for (var index = start + 1; index < lines.length; index++) {
    for (final match in _flowToken.allMatches(lines[index])) {
      final token = match[0]!;
      if (token == '{' || token == '[') {
        depth++;
      } else if (token == '}' || token == ']') {
        depth--;
        if (depth == 0) return index > start + 1 ? index : null;
      }
    }
  }
  return null;
}

/// A YAML line folds over the block that belongs to it: a list item over the
/// lines indented deeper than its dash, a key with no value over the block
/// indented deeper than the key or its list at the key's own indent. Blank and
/// comment lines after the block stay out of it.
int? _yamlFoldEnd(List<String> lines, int start) {
  final isItem = _yamlListItem.hasMatch(lines[start]);
  if (!isItem && !_yamlOpener.hasMatch(lines[start])) return null;
  final ownIndent = _indentOf(lines[start]);
  int? end;
  for (var index = start + 1; index < lines.length; index++) {
    final line = lines[index];
    if (line.trim().isEmpty || _yamlComment.hasMatch(line)) continue;
    final indent = _indentOf(line);
    final inBlock =
        indent > ownIndent ||
        (!isItem && indent == ownIndent && _yamlListItem.hasMatch(line));
    if (!inBlock) break;
    end = index;
  }
  return end;
}

int _indentOf(String line) {
  var indent = 0;
  while (indent < line.length &&
      (line.codeUnitAt(indent) == 0x20 || line.codeUnitAt(indent) == 0x09)) {
    indent++;
  }
  return indent;
}

/// The lines left on screen once the lines in [folded] are folded, by index.
/// A fold that [ranges] does not hold is ignored, and a fold inside another
/// one's hidden lines hides with it.
List<int> visibleConfigLines({
  required int lineCount,
  required Map<int, int> ranges,
  required Set<int> folded,
}) {
  final visible = <int>[];
  var index = 0;
  while (index < lineCount) {
    visible.add(index);
    final last = folded.contains(index) ? ranges[index] : null;
    index = last == null ? index + 1 : last + 1;
  }
  return visible;
}
