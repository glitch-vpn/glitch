// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'link_label.dart';
import 'parsed_server.dart';
import 'stored_document.dart';

/// The links of [saved] that [answer] words anew, as saved link to new link.
///
/// A link the answer dropped pairs with a new one when both read the same
/// without their names ([_renamed]). What pairs with none is then asked of
/// [ParsedServer.formerLink], so that a server saved before its entry was kept
/// whole is found too.
Map<String, String> pairRefreshedServers(
  Iterable<String> saved,
  Iterable<ParsedServer> answer,
) {
  final savedLinks = saved.toSet();
  final formerLinks = {
    for (final server in answer)
      server.rawLink: server.formerLink ?? server.rawLink,
  };
  final dropped = {
    for (final link in savedLinks)
      if (!formerLinks.containsKey(link)) link: linkWithoutName(link),
  };
  formerLinks.removeWhere((link, _) => savedLinks.contains(link));
  if (dropped.isEmpty || formerLinks.isEmpty) return {};

  // No older version saved a document, so these are not its links.
  if (savedLinks.any(isDocumentLink)) {
    return _renamed(dropped, formerLinks.keys);
  }

  // A text that is also the former one of another entry is left to the second
  // question, which sees both.
  final claimed = {
    for (final MapEntry(key: link, value: former) in formerLinks.entries)
      if (former != link) linkWithoutName(former),
  };
  final paired = _renamed({
    for (final MapEntry(key: link, value: nameless) in dropped.entries)
      if (!claimed.contains(nameless)) link: nameless,
  }, formerLinks.keys);
  dropped.removeWhere((link, _) => paired.containsKey(link));
  for (final link in paired.values) {
    formerLinks.remove(link);
  }

  // Entries that were saved as one link go by the first of them.
  final byFormer = <String, String>{};
  for (final MapEntry(key: link, value: former) in formerLinks.entries) {
    byFormer.putIfAbsent(former, () => link);
  }
  for (final link in savedLinks) {
    final reworded = byFormer.remove(link);
    if (reworded != null && dropped.remove(link) != null) {
      paired[link] = reworded;
    }
  }
  final renamed = _renamed(dropped, byFormer.keys);
  return paired
    ..addAll(renamed.map((link, former) => MapEntry(link, byFormer[former]!)));
}

/// The links of [dropped], each with its text without the name, that [added]
/// holds under another name. That text has to belong to exactly one of either
/// side: with two, which became which is a guess, and a wrong guess would point
/// the user's selection and rules at another server.
Map<String, String> _renamed(
  Map<String, String> dropped,
  Iterable<String> added,
) {
  Map<String, List<String>> grouped(Iterable<MapEntry<String, String>> links) {
    final groups = <String, List<String>>{};
    for (final MapEntry(key: link, value: nameless) in links) {
      groups.putIfAbsent(nameless, () => []).add(link);
    }
    return groups;
  }

  final answers = grouped([
    for (final link in added) MapEntry(link, linkWithoutName(link)),
  ]);
  return {
    for (final MapEntry(key: nameless, value: links)
        in grouped(dropped.entries).entries)
      if (links.length == 1 && answers[nameless]?.length == 1)
        links.single: answers[nameless]!.single,
  };
}
