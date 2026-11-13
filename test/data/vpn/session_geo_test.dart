// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/geo/geo_file_tags.dart';
import 'package:glitch_vpn/data/geo/geo_pipeline.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/server_selection.dart';
import 'package:glitch_vpn/data/vpn/routing_plan.dart';
import 'package:glitch_vpn/data/vpn/session_geo.dart';

import '../../support/fixtures.dart';

/// Answers `buildAssets` with a fixed result and counts the asks.
class _Pipeline implements GeoPipeline {
  _Pipeline(this._result);

  final Result<GeoAssets, GeoPipelineFailure> _result;
  int builds = 0;

  @override
  Future<Result<GeoAssets, GeoPipelineFailure>> buildAssets({
    List<GeoFileTags> geoipFiles = const [],
    List<GeoFileTags> geositeFiles = const [],
  }) async {
    builds++;
    return _result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const _built = Ok<GeoAssets, GeoPipelineFailure>(
  GeoAssets(directory: '/geo/v1', hasGeoip: true, hasGeosite: false),
);

void main() {
  final providers = [
    ProviderWithServers(
      provider: manualProvider,
      servers: [savedServer(1, 's1')],
    ),
  ];
  final geoRuleGroup = ruleGroupWithRules(
    geoipUrl: 'https://example.test/geoip.dat',
    rules: [routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.direct)],
  );

  Future<String> directory(
    _Pipeline pipeline, {
    ServerSelection? selection = const SelectedServer(1),
    bool withGeoRule = true,
  }) => sessionGeoDirectory(
    selection: selection,
    providers: providers,
    ruleGroups: [if (withGeoRule) geoRuleGroup],
    depth: RoutingDepth.standard,
    pipeline: () => pipeline,
  );

  test(
    'names the folder the pipeline built for the selection geo rules',
    () async {
      final pipeline = _Pipeline(_built);

      expect(await directory(pipeline), '/geo/v1');
      expect(pipeline.builds, 1);
    },
  );

  test('is empty, and builds nothing, when no geo rule is in force', () async {
    final pipeline = _Pipeline(_built);

    expect(await directory(pipeline, withGeoRule: false), '');
    expect(pipeline.builds, 0);
  });

  test('is empty when nothing is selected', () async {
    final pipeline = _Pipeline(_built);

    expect(await directory(pipeline, selection: null), '');
    expect(pipeline.builds, 0);
  });

  test('is empty when the files cannot be built', () async {
    final pipeline = _Pipeline(const Err(GeoAssetsUnwritable()));

    expect(await directory(pipeline), '');
  });
}
