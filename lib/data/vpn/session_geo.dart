// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/result.dart';
import '../geo/geo_pipeline.dart';
import '../repositories/rule_repository.dart' show RuleGroupWithRules;
import 'routing_rules_service.dart';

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

  /// A user's `block` or `proxy` rule without its file would leave traffic
  /// unguarded, so a failed build refuses the connect when one needs the file.
  bool get refusesConnect =>
      failure != null &&
      [
        ...inputs.geoip,
        ...inputs.geosite,
      ].any((file) => file.userMustHoldTags.isNotEmpty);

  List<RuleGroupWithRules> resolve(List<RuleGroupWithRules> groups) =>
      resolveGeoRules(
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
}

/// Slices the geo tags [groupsInForce] reference out of their source files into
/// a versioned directory. No geo rule in play builds nothing, and [pipeline] is
/// not asked for.
Future<SessionGeo> prepareSessionGeo({
  required GeoPipeline Function() pipeline,
  required List<RuleGroupWithRules> groupsInForce,
}) async {
  final inputs = resolveGeoInputs(groupsInForce);
  if (inputs.geoip.isEmpty && inputs.geosite.isEmpty) {
    return SessionGeo(inputs: inputs, included: groupsInForce);
  }
  final built = await pipeline().buildAssets(
    geoipFiles: inputs.geoip,
    geositeFiles: inputs.geosite,
  );
  return switch (built) {
    Ok(:final value) => SessionGeo(
      inputs: inputs,
      included: groupsInForce,
      assets: value,
    ),
    Err(:final failure) => SessionGeo(
      inputs: inputs,
      included: groupsInForce,
      failure: failure,
    ),
  };
}
