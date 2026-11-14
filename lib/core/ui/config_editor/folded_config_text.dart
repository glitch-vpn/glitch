// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/painting.dart';

import '../../theme/glitch_colors.dart';
import 'config_editing_controller.dart';
import 'config_syntax.dart';

/// A config value with some of its blocks folded, drawn as text: the lines
/// that stay, a folded line ending in a muted `…` and, in JSON, the closing
/// bracket of its block (F2, *Config editor*). The value itself is never
/// touched; this is a projection of it.
class FoldedConfigText {
  FoldedConfigText({
    required String text,
    required List<(int, int)> bounds,
    required List<ConfigSyntaxSpan> spans,
    required this.visibleLines,
    required Map<int, int> ranges,
    required Set<int> folded,
    required bool json,
    required TextStyle style,
    required GlitchColors colors,
  }) {
    final plain = StringBuffer();
    final children = <InlineSpan>[];
    final mutedStyle = TextStyle(color: colors.mutedFg);

    void emitRange(int from, int to) {
      var cursor = from;
      for (var at = _firstEndingAfter(spans, from); at < spans.length; at++) {
        final span = spans[at];
        if (span.start >= to) break;
        final start = span.start < from ? from : span.start;
        final end = span.end > to ? to : span.end;
        if (start > cursor) {
          plain.write(text.substring(cursor, start));
          children.add(TextSpan(text: text.substring(cursor, start)));
        }
        final color = configSyntaxColor(colors, span.kind);
        plain.write(text.substring(start, end));
        children.add(
          TextSpan(
            text: text.substring(start, end),
            style: color == style.color ? null : TextStyle(color: color),
          ),
        );
        cursor = end;
      }
      if (cursor < to) {
        plain.write(text.substring(cursor, to));
        children.add(TextSpan(text: text.substring(cursor, to)));
      }
    }

    void emitMarker(String marker, TextStyle? markerStyle) {
      plain.write(marker);
      children.add(TextSpan(text: marker, style: markerStyle));
    }

    for (var at = 0; at < visibleLines.length; at++) {
      final line = visibleLines[at];
      if (at > 0) emitMarker('\n', null);
      final (start, end) = bounds[line];
      final closed = folded.contains(line) && ranges.containsKey(line);
      if (!closed) {
        emitRange(start, end);
        continue;
      }
      emitRange(start, _trimmedEnd(text, start, end));
      emitMarker(' …', mutedStyle);
      if (json) {
        final (closingStart, closingEnd) = bounds[ranges[line]!];
        var from = closingStart;
        while (from < closingEnd && _isBlank(text.codeUnitAt(from))) {
          from++;
        }
        emitMarker(' ', null);
        emitRange(from, _trimmedEnd(text, from, closingEnd));
      }
    }
    plainText = plain.toString();
    span = TextSpan(style: style, children: children);
  }

  /// The lines left on screen, as indexes of the value's own lines.
  final List<int> visibleLines;

  /// The text of [span] without its colours: what is measured for wrapping.
  late final String plainText;

  late final TextSpan span;

  static bool _isBlank(int unit) => unit == 0x20 || unit == 0x09;

  static int _trimmedEnd(String text, int start, int end) {
    var index = end;
    while (index > start && _isBlank(text.codeUnitAt(index - 1))) {
      index--;
    }
    return index;
  }

  /// The index of the first span that ends after [position]; the spans are in
  /// order and do not overlap.
  static int _firstEndingAfter(List<ConfigSyntaxSpan> spans, int position) {
    var low = 0;
    var high = spans.length;
    while (low < high) {
      final middle = (low + high) >> 1;
      if (spans[middle].end > position) {
        high = middle;
      } else {
        low = middle + 1;
      }
    }
    return low;
  }
}
