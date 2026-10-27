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

/// The tag [tag] of the file at [fileIndex] in its half's list, as it is named
/// in the merged file and in the rules sent to the core: `g<index>_<tag>`.
/// Every file keeps its own namespace, so a tag only ever resolves against the
/// file its group names. The index is a run of digits and the prefix ends at the
/// first `_` after it, so two namespaced tags are equal only when file and tag
/// are. Letters, digits, `-` and `_` only, as the core takes a code.
String geoTagInFile(int fileIndex, String tag) => 'g${fileIndex}_$tag';
