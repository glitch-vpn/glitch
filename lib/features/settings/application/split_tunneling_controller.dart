// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/vpn/installed_apps_source.dart';

part 'split_tunneling_controller.g.dart';

/// Where an app stands against the outcome the picker is set to.
sealed class AppPlacement {
  const AppPlacement();
}

/// The group holds no rule for the app.
final class AppUnplaced extends AppPlacement {
  const AppUnplaced();
}

/// The group's rule for the app has the picker's outcome: the row is checked.
final class AppPlacedHere extends AppPlacement {
  const AppPlacedHere();
}

/// The group's rule for the app has the other outcome: ticking the row moves
/// it, and the row says which list it is in now.
final class AppPlacedElsewhere extends AppPlacement {
  const AppPlacedElsewhere(this.outcome);

  final RuleOutcome outcome;
}

/// One row of the split-tunnelling list.
class SplitTunnelingRow {
  const SplitTunnelingRow({required this.app, required this.placement});

  final PickableApp app;
  final AppPlacement placement;
}

/// The list the routing mode makes the useful one: in All through VPN the apps
/// that bypass it, in Selected only the apps that go through it.
RuleOutcome openingOutcome(CatchAll mode) => switch (mode) {
  CatchAll.proxyAll => RuleOutcome.direct,
  CatchAll.directAll => RuleOutcome.proxy,
};

/// The listing's apps with each one's placement, and the group's rule values
/// the listing does not carry (a hand-typed name, an app no longer installed)
/// that match [query], so a rule is never invisible and can be removed. On
/// Windows those names stand first, on Android after the listing. Rules of
/// other kinds are not read.
List<SplitTunnelingRow> splitTunnelingRows({
  required List<PickableApp> apps,
  required List<RoutingRule> rules,
  required RuleKind kind,
  required RuleOutcome outcome,
  String query = '',
}) {
  final held = {
    for (final rule in rules)
      if (rule.kind == kind) rule.value: rule.outcome,
  };
  AppPlacement placementOf(String value) => switch (held[value]) {
    null => const AppUnplaced(),
    final heldOutcome when heldOutcome == outcome => const AppPlacedHere(),
    final heldOutcome => AppPlacedElsewhere(heldOutcome),
  };

  final listed = {for (final app in apps) app.value};
  final needle = query.trim().toLowerCase();
  final listedRows = [
    for (final app in apps)
      SplitTunnelingRow(app: app, placement: placementOf(app.value)),
  ];
  final heldRows = [
    for (final value in held.keys)
      if (!listed.contains(value) && value.toLowerCase().contains(needle))
        SplitTunnelingRow(
          app: PickableApp(
            value: value,
            label: value,
            subtitle: null,
            iconKey: value,
          ),
          placement: placementOf(value),
        ),
  ];
  return kind == RuleKind.process
      ? [...heldRows, ...listedRows]
      : [...listedRows, ...heldRows];
}

/// Writes a group's app rules for the split-tunnelling picker: one rule per
/// app, and what a tap does is decided here, not in the sheet.
class SplitTunnelingController {
  const SplitTunnelingController(this._rules);

  final RuleRepository _rules;

  /// A tap on [value]: adds a rule where the group holds none, removes it where
  /// its outcome is [outcome], and moves it to [outcome] where it differs.
  Future<Result<void, RepositoryFailure>> toggle({
    required int groupId,
    required RuleKind kind,
    required String value,
    required RuleOutcome outcome,
    required List<RoutingRule> groupRules,
  }) {
    final existing =
        groupRules
            .where((rule) => rule.kind == kind && rule.value == value)
            .firstOrNull;
    if (existing == null) {
      return _rules.addRule(
        groupId: groupId,
        kind: kind,
        value: value,
        outcome: outcome,
      );
    }
    if (existing.outcome == outcome) return _rules.deleteRule(existing.id);
    return _rules.updateRule(existing.id, outcome: outcome);
  }
}

@riverpod
SplitTunnelingController splitTunnelingController(Ref ref) =>
    SplitTunnelingController(ref.watch(ruleRepositoryProvider));
