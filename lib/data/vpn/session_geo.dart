// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../core/result.dart';
import '../db/tables.dart' show CatchAll, RuleOutcome;
import '../geo/geo_file_tags.dart' show GeoFileRefusal, GeoFileSlice;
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
    required this.included,
    this.assets,
    this.failure,
  });

  final GeoInputs inputs;

  /// The rule groups the session reads.
  final List<RuleGroupWithRules> included;

  /// Null when nothing was built.
  final GeoAssets? assets;

  /// Why the pipeline could not produce the files the rules reference, or one of
  /// the app's own among them. Null when it did, or was not asked.
  final GeoPipelineFailure? failure;

  /// The rules the session takes, those that read a file in [without] left out
  /// as if it were missing.
  List<RuleGroupWithRules> resolve({Set<GeoFileRefusal> without = const {}}) {
    final namespaces = {for (final refusal in without) refusal.namespace};
    List<GeoFileSlice> remaining(List<GeoFileSlice>? files) => [
      for (final file in files ?? const <GeoFileSlice>[])
        namespaces.contains(file.namespace)
            ? const GeoFileSlice.skipped()
            : file,
    ];
    return resolveGeoRules(
      included,
      inputs: inputs,
      geoipFiles: remaining(assets?.geoipFiles),
      geositeFiles: remaining(assets?.geositeFiles),
    );
  }

  Set<int> get ruleIdsWithoutFile => geoRuleIdsWithoutFile(
    included,
    inputs: inputs,
    geoipFiles: assets?.geoipFiles ?? const [],
    geositeFiles: assets?.geositeFiles ?? const [],
  );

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

/// Builds the files this [scope] reads, using the same addresses as the loader,
/// without those in [refused], the namespaces this start has already failed over.
///
/// A file that an engine refused in an earlier session is left out where that
/// engine runs this one. The rules left decide the engine, so [engineFor] is
/// asked about the very rules the session takes.
Future<SessionGeo> prepareSessionGeo({
  required GeoPipeline Function() pipeline,
  required List<RuleGroupWithRules> groups,
  required ServerScope scope,
  Set<String> refused = const {},
  required Future<VpnEngine?> Function(List<RuleGroupWithRules> rules)
  engineFor,
}) async {
  final included = groupsInForce(groups: groups, scope: scope);
  final inputs = resolveGeoInputs(included, allGroups: groups);
  if (inputs.geoip.isEmpty && inputs.geosite.isEmpty) {
    return SessionGeo(inputs: inputs, included: included);
  }
  Future<SessionGeo> build(Set<String> refused) async {
    final built = await pipeline().buildAssets(
      geoipFiles: inputs.geoip,
      geositeFiles: inputs.geosite,
      refused: refused,
    );
    return switch (built) {
      Ok(:final value) => SessionGeo(
        inputs: inputs,
        included: included,
        assets: value,
        failure: value.unprepared,
      ),
      Err(:final failure) => SessionGeo(
        inputs: inputs,
        included: included,
        failure: failure,
      ),
    };
  }

  final geo = await build(refused);
  final without = await _refusedInSession(geo, engineFor);
  if (without.isEmpty) return geo;
  return build({...refused, for (final refusal in without) refusal.namespace});
}

/// The files of [geo] to go without. A file back in can bring a rule only the
/// other engine carries, so each is tried with the engine it leads to.
Future<Set<GeoFileRefusal>> _refusedInSession(
  SessionGeo geo,
  Future<VpnEngine?> Function(List<RuleGroupWithRules> rules) engineFor,
) async {
  final refusals = geo.assets?.refusals ?? const {};
  var without = refusals;
  var changed = refusals.isNotEmpty;
  while (changed) {
    changed = false;
    for (final refusal in without) {
      final fewer = without.difference({refusal});
      final engine = await engineFor(geo.resolve(without: fewer));
      if (refusals.difference(fewer).every((taken) => taken.engine != engine)) {
        without = fewer;
        changed = true;
      }
    }
  }
  return without;
}
