// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/result.dart';
import '../db/tables.dart' show CatchAll, RuleOutcome;
import '../geo/geo_pipeline.dart';
import '../repositories/rule_repository.dart' show RuleGroupWithRules;
import 'routing_plan.dart';
import 'routing_rules_service.dart';

/// What a person is told of a session that runs without some of its geo rules.
enum GeoWarning {
  /// Sites a provider's rule sends through the VPN or the proxy go direct.
  sitesGoDirect,

  /// The files could not be made ready, or a rule of the user's own is left out.
  preparationFailed,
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

  /// Why the pipeline could not produce the files the rules reference. Null
  /// when it did, or was not asked.
  final GeoPipelineFailure? failure;

  /// A user's `block`, `proxy` or `route` rule without its file would leave
  /// traffic unguarded, so a failed build refuses the connect when one needs
  /// the file.
  bool get refusesConnect =>
      failure != null &&
      [
        ...inputs.geoip,
        ...inputs.geosite,
      ].any((file) => file.userMustHoldTags.isNotEmpty);

  List<RuleGroupWithRules> resolve() => resolveGeoRules(
    included,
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

  /// What to tell of a session that sends the traffic no rule takes by
  /// [catchAll]. A provider's rules that only wait for a download are told of
  /// where their sites go direct meanwhile; elsewhere Home and the rules'
  /// own rows say it.
  GeoWarning? warningUnder(CatchAll catchAll) {
    final withoutFile = ruleIdsWithoutFile;
    final leftOut = [
      for (final entry in included)
        for (final rule in entry.rules)
          if (withoutFile.contains(rule.id))
            (isOwn: entry.group.providerId == null, outcome: rule.outcome),
    ];

    final sitesGoDirect =
        catchAll == CatchAll.directAll &&
        leftOut.any(
          (rule) =>
              !rule.isOwn &&
              (rule.outcome == RuleOutcome.proxy ||
                  rule.outcome == RuleOutcome.route),
        );
    if (sitesGoDirect) return GeoWarning.sitesGoDirect;

    final buildFailed = switch (failure) {
      null || GeoSourceNotFetched() => false,
      GeoSourceUnavailable() ||
      GeoBlobMissing() ||
      GeoDatUnparseable() ||
      GeoTagWaiting() ||
      GeoSliceUnsound() ||
      GeoAssetsUnwritable() => true,
    };
    return buildFailed || leftOut.any((rule) => rule.isOwn)
        ? GeoWarning.preparationFailed
        : null;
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
    return SessionGeo(inputs: inputs, included: included);
  }
  final built = await pipeline().buildAssets(
    geoipFiles: inputs.geoip,
    geositeFiles: inputs.geosite,
  );
  return switch (built) {
    Ok(:final value) => SessionGeo(
      inputs: inputs,
      included: included,
      assets: value,
    ),
    Err(:final failure) => SessionGeo(
      inputs: inputs,
      included: included,
      failure: failure,
    ),
  };
}
