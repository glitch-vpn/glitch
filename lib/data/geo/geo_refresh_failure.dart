// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/result.dart';
import '../db/tables.dart' show UpdateRouteChoice;
import 'geo_fetch_result.dart';
import 'geo_pipeline.dart';

/// Why a manual geo-database refresh did not leave a fresh file behind. It folds
/// [GeoPipeline.refreshSource]'s two channels — an honest fetch outcome and a
/// pipeline cause — into one type the UI can localise, and carries no URL: a geo
/// address can hold a token that authorises the fetch, so it is key material.
sealed class GeoRefreshFailure {
  const GeoRefreshFailure();
}

/// The file was over the size ceiling and was not stored.
final class GeoRefreshTooLarge extends GeoRefreshFailure {
  const GeoRefreshTooLarge();
}

/// The fetch never produced a usable body — a transient transport failure.
final class GeoRefreshUnreachable extends GeoRefreshFailure {
  const GeoRefreshUnreachable({this.chosenRoute});

  final UpdateRouteChoice? chosenRoute;
}

/// The bytes arrived but could not be turned into a usable source: the store
/// refused it, or the file would not parse.
final class GeoRefreshPipelineFailed extends GeoRefreshFailure {
  const GeoRefreshPipelineFailed(this.failure);

  final GeoStoringFailure failure;
}

/// The file is held and the engine of the last session could not read a list of
/// it: for a person the same as a file that does not parse.
const geoListUnread = GeoRefreshPipelineFailed(GeoDatUnparseable(null));

/// Reduces a refresh result to the one thing the UI surfaces: a fetch that
/// crossed the wire or was already current is a success, everything else names
/// its cause.
Result<void, GeoRefreshFailure> geoRefreshOutcome(
  Result<GeoFetchResult, GeoStoringFailure> result,
) => switch (result) {
  Err(:final failure) => Err(GeoRefreshPipelineFailed(failure)),
  Ok(:final value) => switch (value) {
    GeoFetched() || GeoNotModified() => const Ok(null),
    GeoRefusedTooLarge() => const Err(GeoRefreshTooLarge()),
    GeoTransportFailed(:final chosenRoute) => Err(
      GeoRefreshUnreachable(chosenRoute: chosenRoute),
    ),
    GeoUnparseable(:final sourceId) => Err(
      GeoRefreshPipelineFailed(GeoDatUnparseable(sourceId)),
    ),
    GeoStoreFailed(:final failure) => Err(
      GeoRefreshPipelineFailed(GeoSourceUnavailable(failure)),
    ),
  },
};
