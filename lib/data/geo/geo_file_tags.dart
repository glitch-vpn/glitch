// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

/// One geo file a session reads and the tags the session takes from it.
class GeoFileTags {
  const GeoFileTags({required this.url, required this.tags});

  final String url;
  final Set<String> tags;
}

/// What a built pair holds of one geo file that was asked for: the
/// [namespace] its tags carry in the written file, null for a file that was
/// skipped, and the lower-cased [tags] of the written file that are its own.
/// [waiting] are the lower-cased codes asked for that the source lists but the
/// held file lacks until a download brings them. [refusedBy] is the engine that
/// did not start over the file in an earlier session.
class GeoFileSlice {
  const GeoFileSlice({
    required String this.namespace,
    required this.tags,
    this.waiting = const {},
    this.refusedBy,
  });

  const GeoFileSlice.skipped()
    : namespace = null,
      tags = const {},
      waiting = const {},
      refusedBy = null;

  final String? namespace;
  final Set<String> tags;
  final Set<String> waiting;
  final VpnEngine? refusedBy;
}

const _namespaceHexLength = 32;

/// `g`, the hex digits and `_`.
const _namespaceLength = 1 + _namespaceHexLength + 1;

/// The most bytes xray takes in a code, the namespace included.
const _codeByteLimit = 127;

/// The longest code a rule may name, so that its file's namespace in front of it
/// keeps the code within the limit. A rule on a longer one is refused where it is
/// written, since no file could hold it.
const maximumGeoCodeLength = _codeByteLimit - _namespaceLength;

/// The longest code moved into its file's namespace, in a rule or a merged file.
const maximumNamespacedGeoCodeLength = _codeByteLimit;

/// The namespace a file's tags carry in the merged file and in the rules sent
/// to the core: `g`, the first 32 hex digits (128 bits) of the file's SHA-256
/// and `_`. It comes from the content, not from a place in a list, because xray
/// keeps the matcher of a code for the life of the process and the same code in
/// a later session must name the same list.
String geoNamespaceOf(String sha256) =>
    'g${sha256.substring(0, _namespaceHexLength)}_';

/// The geo file an [engine] refused to start over, by its [namespace].
typedef GeoFileRefusal = ({String namespace, VpnEngine engine});

/// Where an engine says that it cannot use what a geo file holds. The second
/// half is mihomo's, which says the same of a file it could not open or read,
/// and that is no fault of the file's.
final _refusedFile = RegExp(
  r'error unmarshal (?:ip|site) in geo(?:ip|site)\.dat:(g[0-9a-f]{32}_)'
  r'|\[geo(?:ip|site),!?(g[0-9a-f]{32}_)[^\]]*\] error: '
  r'(?:load geosite data error, |\[geoip\] )'
  r'(?!(?:failed to decode geodata file: \S+ base error: )?'
  r'(?:failed to open |open |read |list |country code ))',
  caseSensitive: false,
);

/// The namespace of the geo file whose contents an engine's [reason] for not
/// starting blames, null when it blames none.
String? refusedGeoNamespace(String reason) {
  final match = _refusedFile.firstMatch(reason);
  return (match?[1] ?? match?[2])?.toLowerCase();
}

/// Whether [tag] can be written as a code the engines read: ASCII letters,
/// digits, `_`, `!` and `-`, no more than [longest]. By default that leaves room
/// for a namespace in front of it.
bool isGeoCodeTag(String tag, {int longest = maximumGeoCodeLength}) =>
    tag.isNotEmpty && tag.length <= longest && _geoCodeCharacters.hasMatch(tag);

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
