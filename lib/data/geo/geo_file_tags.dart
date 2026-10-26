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
