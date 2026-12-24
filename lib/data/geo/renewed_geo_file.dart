// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:path/path.dart' as p;

import '../db/app_database.dart';
import 'geo_defaults.dart';

/// Where the whole newer release of [file] lies packed, [digest] being that of
/// its content unpacked. It is beside the database and not in the cache, which
/// the system can clear.
File renewedGeoFile(Directory support, BuiltInGeoFile file, String digest) =>
    File(
      p.join(
        renewedGeoFolder(support).path,
        '${renewedGeoFilePrefix(file)}$digest.packed',
      ),
    );

Directory renewedGeoFolder(Directory support) =>
    Directory(p.join(support.path, 'geo'));

String renewedGeoFilePrefix(BuiltInGeoFile file) => '${file.kind.name}-';

/// Whether [source], the row of [file]'s address, names a fetched release that
/// is newer than the carried one: it was still the latest once that one was out.
bool renewedIsNewer(GeoSource source, BuiltInGeoFile file) =>
    source.sha256 != null &&
    !(source.fetchedAt?.isBefore(file.released) ?? true);

/// Whether a session reads the fetched release of a file and not the carried
/// one. [carried] and [renewed] are what each has of the categories that the
/// rules ask for. The newer one serves, unless it lacks a category while the
/// other has every one that either of them has. The two are never mixed, which
/// could say of a site what neither release says.
bool renewedServes({
  required Set<String> carried,
  required Set<String> renewed,
  required bool renewedIsNewer,
}) {
  final either = carried.union(renewed).length;
  final newer = renewedIsNewer ? renewed : carried;
  final older = renewedIsNewer ? carried : renewed;
  final olderServes = newer.length < either && older.length == either;
  return renewedIsNewer != olderServes;
}
