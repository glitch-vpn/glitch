// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// The most apps one response may list; the rest are refused.
const providerAppListLimit = 500;

/// Android's own ceiling on a package name's length.
const packageNameLimit = 255;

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
ProviderAppList providerAppListFrom({String? mode, String? list}) {
  if (mode == null || mode.trim().toLowerCase() != 'bypass' || list == null) {
    return ProviderAppList.none;
  }

  final bypassed = <String>[];
  final refused = <String>[];
  for (final raw in list.split(',')) {
    final entry = raw.replaceAll(_edges, '');
    if (entry.isEmpty) continue;
    if (!_isPackageName(entry) || bypassed.length >= providerAppListLimit) {
      refused.add(entry);
    } else if (!bypassed.contains(entry)) {
      bypassed.add(entry);
    }
  }
  return ProviderAppList(bypassed: bypassed, refused: refused);
}

bool _isPackageName(String value) =>
    value.length <= packageNameLimit && _packageName.hasMatch(value);

final _edges = RegExp(r'^[\s\[\]]+|[\s\[\]]+$');
final _packageName = RegExp(
  r'^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$',
);
