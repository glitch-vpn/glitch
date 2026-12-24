// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// One run of a notice's text with the style the provider's markup gave it.
/// [link] is an address that is safe to hand to the browser; any other scheme
/// leaves the link's text as an ordinary run.
class NoticeSpan {
  const NoticeSpan(
    this.text, {
    this.bold = false,
    this.italic = false,
    this.link,
  });

  final String text;
  final bool bold;
  final bool italic;
  final String? link;

  bool sameStyleAs(NoticeSpan other) =>
      bold == other.bold && italic == other.italic && link == other.link;

  @override
  bool operator ==(Object other) =>
      other is NoticeSpan && text == other.text && sameStyleAs(other);

  @override
  int get hashCode => Object.hash(text, bold, italic, link);

  @override
  String toString() =>
      'NoticeSpan($text${bold ? ', bold' : ''}${italic ? ', italic' : ''}'
      '${link == null ? '' : ', $link'})';
}

/// Reads the three marks a provider's notice understands, and nothing else:
/// `*italic*` or `_italic_`, `**bold**` or `__bold__`, and `[text](address)`.
/// Italic and bold nest in each other and in a link's text. A mark with no
/// partner, or a link whose scheme is not http or https, stays as text, and an
/// address written bare is not a link.
List<NoticeSpan> parseNoticeMarkup(String raw) =>
    _merge(_parse(raw, bold: false, italic: false, allowLink: true));

/// [raw] as text with no markup: the marks gone, a link as its text. For
/// places that cannot draw spans or warn before a link opens, such as Android's
/// shade.
String plainNoticeText(String raw) =>
    parseNoticeMarkup(raw).map((span) => span.text).join();

/// [raw] with its line breaks as spaces, for a screen that does not scroll and
/// whose height they would spend.
String noticeWithoutBreaks(String raw) =>
    raw.trim().replaceAll(RegExp(r'\s+'), ' ');

/// A stretch of a notice's plain text a platform draws in bold, italic or both,
/// counted in UTF-16 code units from the start of the text.
class NoticeStyleRange {
  const NoticeStyleRange(
    this.start,
    this.end, {
    this.bold = false,
    this.italic = false,
  });

  final int start;
  final int end;
  final bool bold;
  final bool italic;

  Map<String, Object> toMap() => {
    'start': start,
    'end': end,
    'bold': bold,
    'italic': italic,
  };

  @override
  bool operator ==(Object other) =>
      other is NoticeStyleRange &&
      start == other.start &&
      end == other.end &&
      bold == other.bold &&
      italic == other.italic;

  @override
  int get hashCode => Object.hash(start, end, bold, italic);

  @override
  String toString() => 'NoticeStyleRange($start, $end, $bold, $italic)';
}

/// [raw] as plain text with the ranges that were bold or italic, for a platform
/// that draws styled text itself and takes no markup, since the provider's text
/// is untrusted (Android's shade makes spans from them). A link is its text,
/// unstyled.
({String text, List<NoticeStyleRange> ranges}) styledPlainNoticeText(
  String raw,
) {
  final text = StringBuffer();
  final ranges = <NoticeStyleRange>[];
  for (final span in parseNoticeMarkup(raw)) {
    final start = text.length;
    text.write(span.text);
    if (span.bold || span.italic) {
      ranges.add(
        NoticeStyleRange(
          start,
          text.length,
          bold: span.bold,
          italic: span.italic,
        ),
      );
    }
  }
  return (text: text.toString(), ranges: ranges);
}

/// Whether [address] is one the browser may be handed: http or https, with a
/// host.
bool isOpenableNoticeAddress(String address) {
  final uri = Uri.tryParse(address);
  return uri != null &&
      uri.host.isNotEmpty &&
      (uri.isScheme('http') || uri.isScheme('https'));
}

List<NoticeSpan> _parse(
  String text, {
  required bool bold,
  required bool italic,
  required bool allowLink,
}) {
  final spans = <NoticeSpan>[];
  final plain = StringBuffer();

  void flush() {
    if (plain.isEmpty) return;
    spans.add(NoticeSpan(plain.toString(), bold: bold, italic: italic));
    plain.clear();
  }

  var i = 0;
  while (i < text.length) {
    final char = text[i];

    if (char == '[' && allowLink) {
      final link = _readLink(text, i);
      if (link != null) {
        flush();
        final inner = _parse(
          link.label,
          bold: bold,
          italic: italic,
          allowLink: false,
        );
        if (isOpenableNoticeAddress(link.address)) {
          spans.addAll(
            inner.map(
              (span) => NoticeSpan(
                span.text,
                bold: span.bold,
                italic: span.italic,
                link: link.address,
              ),
            ),
          );
        } else {
          spans.addAll(inner);
        }
        i = link.end;
        continue;
      }
    }

    if (char == '*' || char == '_') {
      final isDouble = i + 1 < text.length && text[i + 1] == char;
      final marker = isDouble ? char + char : char;
      final close = _closing(text, i, marker);
      if (close != null) {
        flush();
        spans.addAll(
          _parse(
            text.substring(i + marker.length, close),
            bold: bold || isDouble,
            italic: italic || !isDouble,
            allowLink: allowLink,
          ),
        );
        i = close + marker.length;
        continue;
      }
      // A double mark with no partner may still open a single one.
      if (isDouble) {
        final single = _closing(text, i, char);
        if (single != null && single > i + 1) {
          plain.write(char);
          i++;
          continue;
        }
      }
      plain.write(marker);
      i += marker.length;
      continue;
    }

    plain.write(char);
    i++;
  }
  flush();
  return spans;
}

/// The index where the [marker] opened at [open] closes, or null. The mark
/// opens only before a non-blank and closes only after one, so `2 * 3 * 4`
/// stays text, and an underscore opens or closes only at a word's edge, so
/// `snake_case_name` does too. Of a run of the mark's character the last ones
/// close, which lets `***both***` read as bold around italic.
int? _closing(String text, int open, String marker) {
  final char = marker[0];
  final start = open + marker.length;
  if (start >= text.length || _blank(text[start])) return null;
  if (char == '_' && open > 0 && _wordChar(text[open - 1])) return null;

  for (var j = start; j + marker.length <= text.length; j++) {
    if (text[j] == '[') {
      final link = _readLink(text, j);
      if (link != null) {
        j = link.end - 1;
        continue;
      }
    }
    if (!text.startsWith(marker, j)) continue;
    if (j == start) continue;
    if (_blank(text[j - 1])) continue;
    final after = j + marker.length;
    final runContinues = after < text.length && text[after] == char;
    if (marker.length == 1) {
      // A single mark is not half of a double one.
      if (runContinues || text[j - 1] == char) continue;
    } else if (runContinues) {
      continue;
    }
    if (char == '_' && after < text.length && _wordChar(text[after])) continue;
    return j;
  }
  return null;
}

({String label, String address, int end})? _readLink(String text, int open) {
  var depth = 0;
  var labelEnd = -1;
  for (var j = open; j < text.length; j++) {
    if (text[j] == '[') depth++;
    if (text[j] == ']') {
      depth--;
      if (depth == 0) {
        labelEnd = j;
        break;
      }
    }
  }
  if (labelEnd < 0 || labelEnd == open + 1) return null;
  if (labelEnd + 1 >= text.length || text[labelEnd + 1] != '(') return null;

  var parens = 0;
  for (var j = labelEnd + 1; j < text.length; j++) {
    final char = text[j];
    if (_blank(char)) return null;
    if (char == '(') parens++;
    if (char == ')') {
      parens--;
      if (parens == 0) {
        final address = text.substring(labelEnd + 2, j);
        if (address.isEmpty) return null;
        return (
          label: text.substring(open + 1, labelEnd),
          address: address,
          end: j + 1,
        );
      }
    }
  }
  return null;
}

bool _blank(String char) => char.trim().isEmpty;

final _word = RegExp(r'[\p{L}\p{N}]', unicode: true);
bool _wordChar(String char) => _word.hasMatch(char);

List<NoticeSpan> _merge(List<NoticeSpan> spans) {
  final merged = <NoticeSpan>[];
  for (final span in spans) {
    if (span.text.isEmpty) continue;
    if (merged.isNotEmpty && merged.last.sameStyleAs(span)) {
      final last = merged.removeLast();
      merged.add(
        NoticeSpan(
          last.text + span.text,
          bold: last.bold,
          italic: last.italic,
          link: last.link,
        ),
      );
    } else {
      merged.add(span);
    }
  }
  return merged;
}
