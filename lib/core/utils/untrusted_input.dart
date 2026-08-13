// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// The only schemes the app dials or opens on its own. A subscription is free
/// to deliver `file:` or `data:`, and every other check here takes them.
///
/// Interior whitespace and control characters are refused before parsing:
/// `Uri.parse` folds a space, tab or bare CR into the path instead of failing,
/// so `https://host/a vless://…` parses with host `host` and would carry the
/// pasted config — key material — into the dialled address.
bool isFetchableUrl(String value) {
  final address = value.trim();
  if (_urlUnsafe.hasMatch(address)) return false;
  final url = Uri.tryParse(address);
  return url != null &&
      (url.scheme == 'http' || url.scheme == 'https') &&
      url.host.isNotEmpty;
}

final _urlUnsafe = RegExp(
  r'[\u0000-\u0020\u007f-\u00a0\u1680\u2000-\u200a\u2028\u2029\u202f\u205f\u3000\ufeff]',
);

/// Text the app did not write, made safe to draw beside text it did: the bidi
/// overrides reorder the words around whatever they land in, and the control
/// characters break a single-line box into several.
///
/// [maximum] counts code units rather than characters, because that is what
/// sqlite's own length check counts.
String clampedForDisplay(String value, {required int maximum}) {
  final buffer = StringBuffer();
  for (final unit in value.codeUnits) {
    if (_isBidiOverride(unit)) continue;
    buffer.writeCharCode(_isControl(unit) ? _space : unit);
  }

  final line = buffer.toString().replaceAll(_whitespaceRun, ' ').trim();
  if (line.length <= maximum) return line;

  // A cut between the halves of a surrogate pair leaves behind a code unit that
  // is not a character.
  final end = maximum - 1;
  final kept = _isHighSurrogate(line.codeUnitAt(end - 1)) ? end - 1 : end;
  return '${line.substring(0, kept)}…';
}

const _space = 0x20;

bool _isControl(int unit) => unit <= 0x1f || (unit >= 0x7f && unit <= 0x9f);

bool _isBidiOverride(int unit) =>
    (unit >= 0x202a && unit <= 0x202e) || (unit >= 0x2066 && unit <= 0x2069);

bool _isHighSurrogate(int unit) => unit >= 0xd800 && unit <= 0xdbff;

final _whitespaceRun = RegExp(r'\s+');
