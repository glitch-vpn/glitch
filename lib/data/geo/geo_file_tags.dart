// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// One geo file a session reads and the tags the session takes from it.
///
/// [userTags] are the ones of [tags] the user's own rules name: a user's rule
/// resolves against the file it names and no other, so when that file cannot be
/// read the build fails rather than let a provider's file stand in for it.
class GeoFileTags {
  const GeoFileTags({
    required this.url,
    required this.tags,
    this.userTags = const {},
  });

  final String url;
  final Set<String> tags;
  final Set<String> userTags;
}

/// The namespace a file's tags carry in the merged file and in the rules sent
/// to the core: `g` and the first 12 hex digits of the file's SHA-256, then `_`.
/// It names the file by its content, not its place in a list, because xray
/// keeps the matcher of a code for the life of the process: the same code in a
/// later session must name the same list. Every file keeps its own namespace, so
/// a tag only ever resolves against the file its group names.
String geoNamespaceOf(String sha256) => 'g${sha256.substring(0, 12)}_';

/// Whether [tag] can be written as a code the engines read: ASCII letters,
/// digits, `_`, `!` and `-`, and short enough to sit under the 128-byte limit
/// once a namespace is in front of it.
bool isGeoCodeTag(String tag) =>
    tag.isNotEmpty && tag.length <= 100 && _geoCodeCharacters.hasMatch(tag);

final _geoCodeCharacters = RegExp(r'^[A-Za-z0-9_!-]+$');
