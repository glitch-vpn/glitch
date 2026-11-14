// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/result.dart';
import '../geo/geo_pipeline.dart';
import '../repositories/active_connection.dart';
import '../repositories/config_repository.dart' show ProviderWithServers;
import '../repositories/rule_repository.dart' show RuleGroupWithRules;
import '../repositories/server_selection.dart';
import 'routing_plan.dart';
import 'routing_rules_service.dart';

/// What a session's geo build leaves for the connect: the folder, and the tags
/// its files hold, which the session's geo rules are resolved against.
class SessionGeo {
  const SessionGeo({
    required this.inputs,
    required this.included,
    this.assets,
    this.buildFailed = false,
  });

  final GeoInputs inputs;

  /// The rule groups the session reads.
  final List<RuleGroupWithRules> included;

  /// Null when nothing was built.
  final GeoAssets? assets;

  /// The pipeline could not produce the files the rules reference.
  final bool buildFailed;

  /// A user's `block` or `proxy` rule without its file would leave traffic
  /// unguarded, so a failed build refuses the connect when one needs the file.
  bool get refusesConnect =>
      buildFailed &&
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
    Err() => SessionGeo(
      inputs: inputs,
      included: groupsInForce,
      buildFailed: true,
    ),
  };
}

/// The folder of geo files the session [selection] makes would read, or empty
/// when it reads none, nothing is selected or the files cannot be built.
Future<String> sessionGeoDirectory({
  required ServerSelection? selection,
  required List<ProviderWithServers> providers,
  required List<RuleGroupWithRules> ruleGroups,
  required RoutingDepth depth,
  required GeoPipeline Function() pipeline,
}) async {
  if (selection == null) return '';
  final pool = connectPoolFor(selection, providers);
  if (pool == null) return '';
  final geo = await prepareSessionGeo(
    pipeline: pipeline,
    groupsInForce: groupsInForce(
      groups: ruleGroups,
      scope:
          selection.choosesEveryProvider
              ? EveryProviderServers({
                for (final provider in pool.providers) provider.id,
              })
              : ProviderServers(pool.providers.first.id),
      depth: depth,
    ),
  );
  return geo.assets?.directory ?? '';
}
