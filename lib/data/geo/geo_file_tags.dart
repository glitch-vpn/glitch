// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// One geo file a session reads and the tags the session takes from it.
class GeoFileTags {
  const GeoFileTags({required this.url, required this.tags});

  final String url;
  final Set<String> tags;
}
