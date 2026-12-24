// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/result.dart';
import '../db/tables.dart' show CatchAll, RuleOutcome;
import '../geo/geo_file_waits.dart';
import '../geo/geo_pipeline.dart';
import '../repositories/rule_repository.dart' show RuleGroupWithRules;
import 'routing_plan.dart';
import 'routing_rules_service.dart';

/// What a person is told of a session that runs without some of its geo rules.
enum GeoWarning {
  /// Sites a rule sends through the VPN or the proxy go direct.
  sitesGoDirect,

  /// The device has no room for the files.
  notEnoughStorage,

  /// The app's own copy of a file is gone or damaged, or what lies where the
  /// session's files go lets none be written.
  filesDamaged,

  /// The files that are held could not be made ready.
  preparationFailed,
}

extension GeoFileWaitsInForce on GeoFileWaits {
  /// The rules a session on [scope] would take, were their files there.
  List<GeoWaitingRule> inForce(ServerScope scope) {
    final groupIds = {
      for (final entry in groupsInForce(groups: groups, scope: scope))
        entry.group.id,
    };
    return [
      for (final waiting in rules)
        if (groupIds.contains(waiting.group.id)) waiting,
    ];
  }
}

/// What a session's geo build leaves for the connect: the folder, and the tags
/// its files hold, which the session's geo rules are resolved against.
class SessionGeo {
  const SessionGeo({
    required this.inputs,
    required this.groups,
    required this.included,
    this.assets,
    this.failure,
  });

  final GeoInputs inputs;

  /// All the stored rule groups.
  final List<RuleGroupWithRules> groups;

  /// The rule groups the session reads.
  final List<RuleGroupWithRules> included;

  /// Null when nothing was built.
  final GeoAssets? assets;

  /// Why the pipeline could not produce the files the rules reference, or one of
  /// the app's own among them. Null when it did, or was not asked.
  final GeoPipelineFailure? failure;

  /// [groups] as the connect takes them. One that is not in force goes along,
  /// since the DNS is planned from all of them ([planDns]).
  List<RuleGroupWithRules> resolve() => resolveGeoRules(
    groups,
    inputs: inputs,
    geoipFiles: assets?.geoipFiles ?? const [],
    geositeFiles: assets?.geositeFiles ?? const [],
  );

  Set<int> get ruleIdsWithoutFile => geoRuleIdsWithoutFile(
    included,
    inputs: inputs,
    geoipFiles: assets?.geoipFiles ?? const [],
    geositeFiles: assets?.geositeFiles ?? const [],
  );

  /// Whether a download would bring the session a rule it goes without.
  bool get waitsForFile => switch (failure) {
    null => ruleIdsWithoutFile.isNotEmpty,
    GeoSourceNotFetched() || GeoBlobMissing() => true,
    GeoSourceUnavailable() ||
    GeoDatUnparseable() ||
    GeoSliceUnsound() ||
    GeoAssetsUnwritable() ||
    GeoFileNotPrepared() => false,
  };

  /// What to tell of a session that sends the traffic no rule takes by
  /// [catchAll]. What no download mends comes first. Rules that only wait for a
  /// download are told of where their sites go direct meanwhile; elsewhere Home
  /// and the rules' own rows say it.
  GeoWarning? warningUnder(CatchAll catchAll) {
    switch (failure) {
      case GeoFileNotPrepared(:final fault):
        return switch (fault) {
          GeoPreparationFault.storage => GeoWarning.notEnoughStorage,
          GeoPreparationFault.installation => GeoWarning.filesDamaged,
        };
      case GeoSourceUnavailable() ||
          GeoDatUnparseable() ||
          GeoSliceUnsound() ||
          GeoAssetsUnwritable():
        return GeoWarning.preparationFailed;
      // A file whose bytes are gone waits for a download as one never fetched.
      case null || GeoSourceNotFetched() || GeoBlobMissing():
        break;
    }

    final withoutFile = ruleIdsWithoutFile;
    final sitesGoDirect =
        catchAll == CatchAll.directAll &&
        included
            .expand((entry) => entry.rules)
            .any(
              (rule) =>
                  withoutFile.contains(rule.id) &&
                  (rule.outcome == RuleOutcome.proxy ||
                      rule.outcome == RuleOutcome.route),
            );
    return sitesGoDirect ? GeoWarning.sitesGoDirect : null;
  }
}

/// Builds the files this [scope] reads, using the same addresses as the loader.
Future<SessionGeo> prepareSessionGeo({
  required GeoPipeline Function() pipeline,
  required List<RuleGroupWithRules> groups,
  required ServerScope scope,
}) async {
  final included = groupsInForce(groups: groups, scope: scope);
  final inputs = resolveGeoInputs(included, allGroups: groups);
  if (inputs.geoip.isEmpty && inputs.geosite.isEmpty) {
    return SessionGeo(inputs: inputs, groups: groups, included: included);
  }
  final built = await pipeline().buildAssets(
    geoipFiles: inputs.geoip,
    geositeFiles: inputs.geosite,
  );
  return switch (built) {
    Ok(:final value) => SessionGeo(
      inputs: inputs,
      groups: groups,
      included: included,
      assets: value,
      failure: value.unprepared,
    ),
    Err(:final failure) => SessionGeo(
      inputs: inputs,
      groups: groups,
      included: included,
      failure: failure,
    ),
  };
}
