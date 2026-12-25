// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/tables.dart' show UpdateRouteChoice;
import '../net/response_policy.dart';
import '../repositories/repository_failure.dart';

/// The outcome of fetching one geo source, one case per real cause. Every case
/// names the source by id — never its URL, which authorises the fetch and is
/// treated as key material — so a result can be logged without leaking it.
sealed class GeoFetchResult {
  const GeoFetchResult(this.sourceId);

  final int sourceId;
}

/// A body crossed the wire and its wanted categories were stored. [sha256] is
/// the held file's address and [bytes] its length, not the download's; when the
/// digest equals the one already held the cut did not change, but the file was
/// still downloaded, so this is not [GeoNotModified].
final class GeoFetched extends GeoFetchResult {
  const GeoFetched(super.sourceId, {required this.sha256, required this.bytes});

  final String sha256;
  final int bytes;

  @override
  String toString() => 'GeoFetched($sourceId, $bytes bytes)';
}

/// The file is unchanged and no body was transferred — a matching digest sidecar
/// or a `304` on the conditional request.
final class GeoNotModified extends GeoFetchResult {
  const GeoNotModified(super.sourceId);
}

/// The file was over [maximumGeoBytes] and was not stored. [bytes] is the size
/// that refused it, for telling the user which file and why.
final class GeoRefusedTooLarge extends GeoFetchResult {
  const GeoRefusedTooLarge(super.sourceId, {required this.bytes});

  final int bytes;

  @override
  String toString() => 'GeoRefusedTooLarge($sourceId, $bytes bytes)';
}

/// The fetch never produced a usable body. All transport failures are transient;
/// the reason is coarse on purpose and carries no address or raw error string.
final class GeoTransportFailed extends GeoFetchResult {
  const GeoTransportFailed(super.sourceId, this.failure, {this.chosenRoute});

  final UpdateRouteChoice? chosenRoute;

  final TransportFailure failure;
}

/// The download is not a well-formed geo list, so nothing was cut from it and
/// the file held before stands.
final class GeoUnparseable extends GeoFetchResult {
  const GeoUnparseable(super.sourceId);
}

/// The bytes arrived but could not be recorded — the blob would not write, or the
/// source row was pruned while the request was in flight. Carries the typed store
/// failure, never the exception behind it.
final class GeoStoreFailed extends GeoFetchResult {
  const GeoStoreFailed(super.sourceId, this.failure);

  final RepositoryFailure failure;
}
