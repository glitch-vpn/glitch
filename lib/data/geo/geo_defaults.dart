// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/tables.dart' show GeoTagKind;
import 'built_in_geo_codes.dart';

/// A geo file read where no group names another. The app carries one release of
/// it whole, and fetches a newer one from [url].
final class BuiltInGeoFile {
  const BuiltInGeoFile({
    required this.kind,
    required this.codes,
    required this.renewEvery,
    required this.url,
    required this.asset,
    required this.sha256,
    required this.bytes,
    required this.released,
  });

  final GeoTagKind kind;

  /// The lower-cased categories of the carried release that have entries.
  final Set<String> codes;

  /// How long after one look for a newer release the next one is due.
  final Duration renewEvery;

  /// Where its latest release is published, the same in every version of the
  /// app.
  final String url;

  /// The carried file, gzip inside. Its ending is not `.gz`, which Android's
  /// packaging unpacks and drops.
  final String asset;

  /// The digest and the size of the carried file, unpacked.
  final String sha256;
  final int bytes;

  /// When the carried release was made.
  final DateTime released;

  Uri get publishedDigest => Uri.parse('$url.sha256sum');
}

// What follows the address in both is written by tool/renew_geo.py.
final builtInGeoip = BuiltInGeoFile(
  kind: GeoTagKind.ip,
  codes: builtInGeoipCodes,
  // Its source is a monthly set, and each release is 23 MB.
  renewEvery: const Duration(days: 30),
  url: 'https://github.com/v2fly/geoip/releases/latest/download/geoip.dat',
  asset: 'assets/geo/geoip.dat.packed',
  // Release 202612050636.
  sha256: 'abfb82e23d03573848fd58c2504813a95ad409abec6e2b234f287a69bae54579',
  bytes: 23429025,
  released: DateTime.utc(2026, 12, 5, 6, 36),
);

final builtInGeosite = BuiltInGeoFile(
  kind: GeoTagKind.site,
  codes: builtInGeositeCodes,
  renewEvery: const Duration(days: 7),
  url:
      'https://github.com/v2fly/domain-list-community/releases/latest/download/dlc.dat',
  asset: 'assets/geo/geosite.dat.packed',
  // Release 20261225063247.
  sha256: '9a60e8efd815e15e9a66680877410e1e051658424f2d47992c5e81e3ef409cff',
  bytes: 2455572,
  released: DateTime.utc(2026, 12, 25, 6, 32, 47),
);

final builtInGeoFiles = [builtInGeoip, builtInGeosite];

/// The file the app carries for [url], null when [url] is any other address.
BuiltInGeoFile? builtInGeoFileAt(String url) => _builtInGeoFiles[url];

final _builtInGeoFiles = {for (final file in builtInGeoFiles) file.url: file};

final _builtInGeoAddresses = {
  for (final file in _builtInGeoFiles.values) ...[
    file.url,
    '${file.publishedDigest}',
  ],
};

/// Whether [url] is one a built-in file or its published digest is fetched
/// from.
bool isBuiltInGeoAddress(Uri url) => _builtInGeoAddresses.contains('$url');
