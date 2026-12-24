// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_file_tags.dart';
import 'package:glitch/data/geo/geo_pipeline.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/session_geo.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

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
    Set<String> refused = const {},
    Future<VpnEngine?> Function()? engine,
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
  final geoRuleGroup = ruleGroupWithRules(
    geoipUrl: 'https://example.test/geoip.dat',
    rules: [routingRule(1, RuleKind.geoip, 'ru', RuleOutcome.direct)],
  );
  final plainGroup = ruleGroupWithRules(
    rules: [routingRule(1, RuleKind.domain, 'a.example', RuleOutcome.direct)],
  );

  test('builds the files the geo rules in force name', () async {
    final pipeline = _Pipeline(_built);

    final geo = await prepareSessionGeo(
      pipeline: () => pipeline,
      scope: const ProviderServers(1),
      groups: [geoRuleGroup],
    );

    expect(geo.assets?.directory, '/geo/v1');
    expect(pipeline.builds, 1);
  });

  test('a scoped-out default shares its address without its rules', () async {
    const address = 'https://example.test/shared.dat';
    final groups = [
      ruleGroupWithRules(
        geoipUrl: address,
        serverGroupIds: {1},
        rules: [routingRule(1, RuleKind.geoip, 'de', RuleOutcome.reject)],
      ),
      ruleGroupWithRules(
        id: 2,
        provider: true,
        providerId: 2,
        rules: [routingRule(2, RuleKind.geoip, 'ru', RuleOutcome.direct)],
      ),
    ];
    final geo = await prepareSessionGeo(
      pipeline: () => _Pipeline(_built),
      groups: groups,
      scope: const ProviderServers(2),
    );
    expect(geo.inputs.geoip.single.url, address);
    expect(geo.inputs.geoip.single.tags, {'ru'});
  });

  test('builds nothing when no geo rule is in force', () async {
    final pipeline = _Pipeline(_built);

    final geo = await prepareSessionGeo(
      pipeline: () => pipeline,
      scope: const ProviderServers(1),
      groups: [plainGroup],
    );

    expect(geo.assets, isNull);
    expect(pipeline.builds, 0);
  });

  test('says why the files cannot be built', () async {
    final pipeline = _Pipeline(const Err(GeoAssetsUnwritable()));

    final geo = await prepareSessionGeo(
      pipeline: () => pipeline,
      scope: const ProviderServers(1),
      groups: [geoRuleGroup],
    );

    expect(geo.assets, isNull);
    expect(geo.failure, isA<GeoAssetsUnwritable>());
  });

  group('under direct-all', () {
    const notFetched = Err<GeoAssets, GeoPipelineFailure>(
      GeoSourceNotFetched(1),
    );

    Future<GeoWarning?> warningFor(
      RuleOutcome outcome, {
      Result<GeoAssets, GeoPipelineFailure> built = notFetched,
      CatchAll catchAll = CatchAll.directAll,
      bool own = false,
    }) async {
      final geo = await prepareSessionGeo(
        pipeline: () => _Pipeline(built),
        scope: const ProviderServers(2),
        groups: [
          ruleGroupWithRules(
            provider: !own,
            providerId: own ? null : 2,
            geoipUrl: 'https://example.test/geoip.dat',
            rules: [routingRule(1, RuleKind.geoip, 'ru', outcome)],
          ),
        ],
      );
      return geo.warningUnder(catchAll);
    }

    for (final (outcome, warning) in [
      (RuleOutcome.proxy, GeoWarning.sitesGoDirect),
      (RuleOutcome.route, GeoWarning.sitesGoDirect),
      (RuleOutcome.direct, null),
      (RuleOutcome.reject, null),
    ]) {
      for (final own in [true, false]) {
        test(
          '${own ? 'the user\'s own' : 'a provider\'s'} ${outcome.name} '
          'rule with no file yet warns of ${warning?.name ?? 'nothing'}',
          () async {
            expect(await warningFor(outcome, own: own), warning);
          },
        );
      }
    }

    test('a session that sends the rest through the VPN warns of '
        'nothing', () async {
      expect(
        await warningFor(RuleOutcome.proxy, catchAll: CatchAll.proxyAll),
        isNull,
      );
    });

    for (final failure in const <GeoPipelineFailure>[
      GeoSourceUnavailable(StoreUnavailable(StoreUnreadable())),
      GeoSliceUnsound(),
      GeoAssetsUnwritable(),
    ]) {
      test('${failure.runtimeType}, which no download mends, is told of before '
          'the sites that go direct', () async {
        expect(
          await warningFor(RuleOutcome.proxy, built: Err(failure), own: true),
          GeoWarning.preparationFailed,
        );
      });
    }

    for (final (fault, warning) in const [
      (GeoPreparationFault.storage, GeoWarning.notEnoughStorage),
      (GeoPreparationFault.installation, GeoWarning.filesDamaged),
    ]) {
      test(
        'a file of the app that could not be prepared, $fault, is told of by '
        'its cause',
        () async {
          expect(
            await warningFor(
              RuleOutcome.proxy,
              built: Err(GeoFileNotPrepared(fault)),
              own: true,
            ),
            warning,
          );
        },
      );
    }

    test('a category the file does not have warns of nothing', () async {
      const lacking = Ok<GeoAssets, GeoPipelineFailure>(
        GeoAssets(
          directory: '/geo/v1',
          hasGeoip: true,
          hasGeosite: false,
          geoipFiles: [GeoFileSlice(namespace: 'gabcdef012345_', tags: {})],
        ),
      );

      expect(await warningFor(RuleOutcome.proxy, built: lacking), isNull);
    });
  });
}
