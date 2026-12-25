// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/result.dart';
import '../db/app_database.dart' show RoutingRule;
import '../db/tables.dart' show CatchAll, RuleOutcome;
import '../geo/geo_file_waits.dart';
import '../geo/geo_pipeline.dart';
import '../geo/geo_rule_validation.dart' show geoListTag;
import '../repositories/rule_repository.dart' show RuleGroupWithRules;
import 'routing_plan.dart';
import 'routing_rules_service.dart';
import 'session_routing.dart' show SessionRouting;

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
    return _warningWithout(
      included,
      catchAll,
      (rule) => withoutFile.contains(rule.id),
    );
  }

  /// The same for the lists the engine could not read ([names], as the core
  /// names them), which is known once the session is up.
  GeoWarning? warningWithoutLists(Set<String> names, CatchAll catchAll) {
    final given = lists;
    return _warningWithout(
      included,
      catchAll,
      (rule) => names.contains(given[_reads[rule.id]]),
    );
  }

  /// The [SessionRouting.geoLists] of the session.
  Map<String, String> get lists {
    final names = {
      for (final entry in resolve())
        for (final rule in entry.rules)
          if (readsGeoFile(rule))
            rule.id: '${rule.kind.name}:${geoListTag(rule.kind, rule.value)}',
    };
    return {
      for (final MapEntry(key: rule, value: read) in _reads.entries)
        if (names[rule] case final name?) read: name,
    };
  }

  /// What each geo rule reads, by its id.
  Map<int, String> get _reads => {
    for (final entry in included)
      for (final rule in entry.rules)
        if (readsGeoFile(rule)) rule.id: geoReadOf(entry.group, rule),
  };

  /// What this session would do to the geo rules in force in [running], for a
  /// change nobody pressed for. [out] are the lists the core names as unread in
  /// that one. Null where a list in force would not be given any more; a record
  /// that does not say counts as every one in force.
  ///
  /// `movesFile` says that one in force would come from another file, which only
  /// the core can tell to be readable. `mends` are the lists that are out and would
  /// come from another file, as the core names them, and `mayLack` the others that
  /// are not in force: still in the same file, or new to the session.
  ({bool movesFile, Set<String> mayLack, Set<String> mends})? against(
    SessionRouting? running, {
    required Set<String> out,
  }) {
    final before = running?.geoLists;
    final given = lists;
    bool inForce(String read) =>
        before == null ||
        before.containsKey(read) && !out.contains(before[read]);
    if (_reads.values.any(
      (read) => inForce(read) && !given.containsKey(read),
    )) {
      return null;
    }

    final kept = <String>{};
    final mayLack = <String>{};
    final mends = <String>{};
    for (final MapEntry(key: read, value: name) in given.entries) {
      (inForce(read)
              ? kept
              : before!.containsKey(read) && !out.contains(name)
              ? mends
              : mayLack)
          .add(name);
    }
    return (
      movesFile: given.entries.any(
        (list) => inForce(list.key) && before?[list.key] != list.value,
      ),
      // Two rules can read one file, by two addresses too.
      mayLack: mayLack.difference(kept),
      mends: mends.difference(kept),
    );
  }
}

GeoWarning? _warningWithout(
  List<RuleGroupWithRules> groups,
  CatchAll catchAll,
  bool Function(RoutingRule rule) isOut,
) {
  final sitesGoDirect =
      catchAll == CatchAll.directAll &&
      groups
          .expand((entry) => entry.rules)
          .any(
            (rule) =>
                isOut(rule) &&
                (rule.outcome == RuleOutcome.proxy ||
                    rule.outcome == RuleOutcome.route),
          );
  return sitesGoDirect ? GeoWarning.sitesGoDirect : null;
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
