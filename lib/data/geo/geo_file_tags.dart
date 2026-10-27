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
/// to the core: `g` and the first 32 hex digits (128 bits) of the file's
/// SHA-256, then `_`.
/// It names the file by its content, not its place in a list, because xray
/// keeps the matcher of a code for the life of the process: the same code in a
/// later session must name the same list. Every file keeps its own namespace, so
/// a tag only ever resolves against the file its group names.
String geoNamespaceOf(String sha256) => 'g${sha256.substring(0, 32)}_';

/// Whether [tag] can be written as a code the engines read: ASCII letters,
/// digits, `_`, `!` and `-`, and short enough to sit under the 128-byte limit
/// once a namespace (34 bytes) is in front of it.
bool isGeoCodeTag(String tag) =>
    tag.isNotEmpty && tag.length <= 93 && _geoCodeCharacters.hasMatch(tag);

final _geoCodeCharacters = RegExp(r'^[A-Za-z0-9_!-]+$');

/// The index of the first file whose namespace another file with different
/// content already holds, or null. Two sources must never share a namespace, or
/// a tag of one would be read as a tag of the other.
int? indexOfNamespaceClash(List<({String namespace, String sha256})> files) {
  final shaOfNamespace = <String, String>{};
  for (final (index, file) in files.indexed) {
    final known = shaOfNamespace.putIfAbsent(file.namespace, () => file.sha256);
    if (known != file.sha256) return index;
  }
  return null;
}
