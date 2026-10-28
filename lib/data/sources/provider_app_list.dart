// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// The most apps one response may list; the rest are refused.
const providerAppListLimit = 500;

/// Android's own ceiling on a package name's length.
const packageNameLimit = 255;

/// The longest list text that is read at all: the most apps, each at its
/// longest, and a comma between. A longer one is refused whole and unread.
const providerAppListTextLimit = providerAppListLimit * (packageNameLimit + 1);

/// The apps a provider's `per-app-proxy-mode` and `per-app-proxy-list` ask to
/// keep out of the tunnel, and the entries read from the list that are not
/// package names or lie past [providerAppListLimit].
class ProviderAppList {
  const ProviderAppList({this.bypassed = const [], this.refused = const []});

  static const none = ProviderAppList();

  final List<String> bypassed;
  final List<String> refused;
}

/// Only `bypass` acts: `on`, `off`, an unknown word and a missing mode all read
/// as no list, because a list the app misreads must tunnel more, never less.
///
/// The list is comma-separated; spaces and square brackets around an entry are
/// trimmed. Android's package grammar decides what an entry is: two or more
/// dot-joined segments, each a letter followed by letters, digits and `_`.
/// Every step is linear in the text, which is a stranger's.
ProviderAppList providerAppListFrom({String? mode, String? list}) {
  if (mode == null || mode.trim().toLowerCase() != 'bypass' || list == null) {
    return ProviderAppList.none;
  }
  if (list.length > providerAppListTextLimit) {
    return ProviderAppList(refused: [list.substring(0, packageNameLimit)]);
  }

  final bypassed = <String>[];
  final refused = <String>[];
  var start = 0;
  while (start <= list.length) {
    final comma = list.indexOf(',', start);
    final end = comma < 0 ? list.length : comma;
    final entry = _trimmed(list, start, end);
    start = end + 1;
    if (entry.isEmpty) continue;

    if (!_isPackageName(entry)) {
      refused.add(entry);
    } else if (bypassed.length >= providerAppListLimit) {
      refused.add(entry);
      break;
    } else if (!bypassed.contains(entry)) {
      bypassed.add(entry);
    }
  }
  return ProviderAppList(bypassed: bypassed, refused: refused);
}

/// [text] between [from] and [to] without the spaces and square brackets at
/// either edge, found by one scan from each side.
String _trimmed(String text, int from, int to) {
  var start = from;
  var end = to;
  while (start < end && _isEdge(text.codeUnitAt(start))) {
    start++;
  }
  while (end > start && _isEdge(text.codeUnitAt(end - 1))) {
    end--;
  }
  return text.substring(start, end);
}

bool _isEdge(int unit) => unit == 0x5b || unit == 0x5d || _isSpace(unit);

bool _isSpace(int unit) =>
    (unit >= 0x09 && unit <= 0x0d) ||
    unit == 0x20 ||
    unit == 0x85 ||
    unit == 0xa0 ||
    unit == 0x1680 ||
    (unit >= 0x2000 && unit <= 0x200a) ||
    unit == 0x2028 ||
    unit == 0x2029 ||
    unit == 0x202f ||
    unit == 0x205f ||
    unit == 0x3000;

bool _isPackageName(String value) =>
    value.length <= packageNameLimit && _packageName.hasMatch(value);

final _packageName = RegExp(
  r'^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$',
);
