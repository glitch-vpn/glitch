// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/tables.dart';
import 'link_syntax.dart';

/// The most apps one response may list; the rest are refused.
const providerAppListLimit = 500;

/// Android's own ceiling on a package name's length.
const packageNameLimit = 255;

/// The longest list text that is read at all: the most apps, each at its
/// longest, and a comma between. A longer one is refused whole and unread.
const providerAppListTextLimit = providerAppListLimit * (packageNameLimit + 1);

/// The apps a provider's `per-app-proxy-mode` and `per-app-proxy-list` name,
/// and the entries read from the list that are not package names or lie past
/// [providerAppListLimit].
class ProviderAppList {
  const ProviderAppList({
    this.apps = const [],
    this.outcome = RuleOutcome.direct,
    this.refused = const [],
  });

  static const none = ProviderAppList();

  final List<String> apps;

  /// What the list does to [apps]: proxy for `on` (they go through the
  /// tunnel where only chosen apps do), direct for `bypass` (they leave it).
  final RuleOutcome outcome;
  final List<String> refused;
}

/// `bypass` keeps the listed apps out of the tunnel, and `on` adds them to the
/// apps that go through it where only chosen ones do.
/// `off`, an unknown word and a missing mode read as no list: `off` is not an
/// explicit instruction, and a list the app misreads must not take apps out.
///
/// The list is comma-separated; spaces and square brackets around an entry are
/// trimmed. Android's package grammar decides what an entry is: two or more
/// dot-joined segments, each a letter followed by letters, digits and `_`.
/// Every step is linear in the text, which is a stranger's.
ProviderAppList providerAppListFrom({String? mode, String? list}) {
  final outcome = switch (mode?.trim().toLowerCase()) {
    'on' => RuleOutcome.proxy,
    'bypass' => RuleOutcome.direct,
    _ => null,
  };
  if (outcome == null || list == null) return ProviderAppList.none;
  if (list.length > providerAppListTextLimit) {
    return ProviderAppList(refused: [list.substring(0, packageNameLimit)]);
  }

  final apps = <String>[];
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
    } else if (apps.length >= providerAppListLimit) {
      refused.add(entry);
      break;
    } else if (!apps.contains(entry)) {
      apps.add(entry);
    }
  }
  return ProviderAppList(apps: apps, outcome: outcome, refused: refused);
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

bool _isEdge(int unit) => unit == 0x5b || unit == 0x5d || isGoSpace(unit);

bool _isPackageName(String value) =>
    value.length <= packageNameLimit && _packageName.hasMatch(value);

final _packageName = RegExp(
  r'^[A-Za-z][A-Za-z0-9_]*(\.[A-Za-z][A-Za-z0-9_]*)+$',
);
