// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/tables.dart' show UpdateRouteChoice;
import 'package:glitch/data/geo/geo_fetch_result.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/geo/geo_refresh_failure.dart';
import 'package:glitch/data/net/response_policy.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/store_failure.dart';

void main() {
  group('reducing a refresh result', () {
    test('a fetched file is a success', () {
      final outcome = geoRefreshOutcome(
        const Ok(GeoFetched(1, sha256: 'abc', bytes: 10)),
      );
      expect(outcome, isA<Ok<void, GeoRefreshFailure>>());
    });

    test('an unchanged file is a success', () {
      final outcome = geoRefreshOutcome(const Ok(GeoNotModified(1)));
      expect(outcome, isA<Ok<void, GeoRefreshFailure>>());
    });

    test('a file refused for size names the size cause', () {
      final outcome = geoRefreshOutcome(
        const Ok(GeoRefusedTooLarge(1, bytes: 999)),
      );
      expect((outcome as Err).failure, isA<GeoRefreshTooLarge>());
    });

    test('a transport failure reads as unreachable', () {
      final outcome = geoRefreshOutcome(
        const Ok(
          GeoTransportFailed(
            1,
            TransportFailure.unreachable,
            chosenRoute: UpdateRouteChoice.server,
          ),
        ),
      );
      final failure = (outcome as Err).failure as GeoRefreshUnreachable;
      expect(failure.chosenRoute, UpdateRouteChoice.server);
    });

    test('a pipeline cause is carried through', () {
      final outcome = geoRefreshOutcome(const Err(GeoDatUnparseable(1)));
      final failure = (outcome as Err).failure;
      expect(failure, isA<GeoRefreshPipelineFailed>());
      expect(
        (failure as GeoRefreshPipelineFailed).failure,
        isA<GeoDatUnparseable>(),
      );
    });

    test(
      'a store failure reported as a fetch outcome folds into the pipeline cause',
      () {
        final outcome = geoRefreshOutcome(
          const Ok(GeoStoreFailed(1, StoreUnavailable(StoreUnwritable()))),
        );
        final failure = (outcome as Err).failure as GeoRefreshPipelineFailed;
        expect(failure.failure, isA<GeoSourceUnavailable>());
      },
    );
  });
}
