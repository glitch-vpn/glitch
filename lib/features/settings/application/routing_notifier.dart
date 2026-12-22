// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/geo/geo_rule_validation.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/repositories/route_target.dart';
import '../../../data/repositories/rule_repository.dart';
import '../../../data/sources/rule_content.dart';
import '../../../data/sources/rule_values.dart';
import '../../../data/vpn/routing_rules_service.dart';

part 'routing_notifier.g.dart';

/// The rule kinds the editor offers on the running platform. The mapping lives
/// in the data layer ([offerableRuleKinds]); the screen watches this and never
/// looks at the platform itself.
@riverpod
List<RuleKind> offerableKinds(Ref ref) =>
    offerableRuleKinds(defaultRoutingPlatform());

/// One rule with the verdict of the geo check beside it. [geoStatus] is null for
/// a rule the check does not concern — anything that is not `geoip:`/`geosite:` —
/// and [GeoRuleStatus.unknownNoInventory] while the source behind it has not been
/// fetched, which the row draws as calm rather than red.
class RoutingRuleView {
  const RoutingRuleView({
    required this.rule,
    this.geoStatus,
    this.isMalformed = false,
    this.target,
  });

  final RoutingRule rule;
  final GeoRuleStatus? geoStatus;

  /// Whether the form would refuse the stored value as it stands.
  final bool isMalformed;

  /// What a `route` rule names; null for every other outcome.
  final RouteTarget? target;

  bool get isInvalid => isMalformed || geoStatus == GeoRuleStatus.tagMissing;
}

/// A group and its rules already joined to the geo verdict. The default group of
/// the user carries a null [label]; one made from a routing link carries the
/// name the user gave it; a delivered one is labelled by its profile or provider
/// and is read-only.
class RoutingGroupView {
  const RoutingGroupView({
    required this.group,
    required this.rules,
    this.label,
    this.providerName,
    this.subscriptionOrigin,
    this.serverGroupIds,
  });

  final RuleGroup group;
  final List<RoutingRuleView> rules;
  final String? label;

  /// The provider the group came from; null for a group of the user's own.
  final String? providerName;

  /// Where the provider's subscription is served from, which its resolvers are
  /// held to; null for a group of the user's own.
  final Uri? subscriptionOrigin;

  /// The providers a group of the user's own applies to; null is every server
  /// (`RuleGroupWithRules.serverGroupIds`).
  final Set<int>? serverGroupIds;

  /// The group as the repository holds it, for the planner and the preview.
  RuleGroupWithRules get source => RuleGroupWithRules(
    group: group,
    rules: [for (final view in rules) view.rule],
    providerName: providerName,
    subscriptionOrigin: subscriptionOrigin,
    serverGroupIds: serverGroupIds,
    targets: {
      for (final view in rules)
        if (view.target case final target?) view.rule.id: target,
    },
  );

  int get id => group.id;
  bool get enabled => group.enabled;
  bool get isProvider => group.providerId != null;
  bool get isDefault => group.isDefault;

  bool get isImported => !isProvider && !isDefault;

  /// A group of the user's own, which they may rename and delete.
  bool get isOwn => !isProvider && !isDefault;

  /// A group of the user's own with no server group ticked.
  bool get appliesNowhere => serverGroupIds?.isEmpty ?? false;

  int get leftOutEntries => group.droppedEntryCount;
}

/// The whole routing rule surface. "Not loaded" is the surrounding
/// [AsyncValue.loading]; a [userGroup] present with an empty [RoutingGroupView.rules]
/// is the distinct loaded-and-empty state the design draws with its add affordance.
class RoutingState {
  const RoutingState({required this.groups});

  /// One ordered list, by position: the order the router reads the groups in.
  final List<RoutingGroupView> groups;

  RoutingGroupView? groupById(int id) {
    for (final group in groups) {
      if (group.id == id) return group;
    }
    return null;
  }

  RoutingGroupView? get defaultGroup {
    for (final group in groups) {
      if (group.isDefault) return group;
    }
    return null;
  }

  List<RoutingGroupView> get importedGroups => [
    for (final group in groups)
      if (group.isImported) group,
  ];

  List<RoutingGroupView> get providerGroups => [
    for (final group in groups)
      if (group.isProvider) group,
  ];
}

/// Watches the rule groups and joins each to its geo verdict, then exposes the
/// two group-level mutations this screen drives. Catch-all and the override
/// switch are preferences, not rules, so they are read from [preferencesProvider]
/// and written through [settingsRepositoryProvider] by the screen directly.
@riverpod
class RoutingController extends _$RoutingController {
  @override
  Stream<RoutingState> build() {
    return ref.watch(ruleRepositoryProvider).watchGroups().map(_resolve);
  }

  RoutingState _resolve(List<RuleGroupWithRules> groups) => RoutingState(
    groups: [
      for (final group in groups)
        RoutingGroupView(
          group: group.group,
          label: group.label,
          providerName: group.providerName,
          subscriptionOrigin: group.subscriptionOrigin,
          serverGroupIds: group.serverGroupIds,
          rules: [
            for (final rule in group.rules)
              RoutingRuleView(
                rule: rule,
                geoStatus: recordedGeoStatus(rule),
                isMalformed: !isWellFormedMatcher(rule.kind, rule.value),
                target: group.targets[rule.id],
              ),
          ],
        ),
    ],
  );

  /// The stream re-emits from the write, so nothing here touches [state].
  Future<Result<RemovedRule, RepositoryFailure>> deleteRule(int ruleId) =>
      ref.read(ruleRepositoryProvider).deleteRule(ruleId);

  Future<Result<void, RepositoryFailure>> addRule({
    required int groupId,
    required RuleKind kind,
    required String value,
    required RuleOutcome outcome,
    RouteTarget? target,
  }) => ref
      .read(ruleRepositoryProvider)
      .addRule(
        groupId: groupId,
        kind: kind,
        value: value,
        outcome: outcome,
        target: target,
      );

  Future<Result<void, RepositoryFailure>> updateRule(
    int ruleId, {
    RuleKind? kind,
    String? value,
    RuleOutcome? outcome,
    RouteTarget? target,
  }) => ref
      .read(ruleRepositoryProvider)
      .updateRule(
        ruleId,
        kind: kind,
        value: value,
        outcome: outcome,
        target: target,
      );

  Future<Result<void, RepositoryFailure>> setGroupEnabled(
    int groupId, {
    required bool enabled,
  }) => ref.read(ruleRepositoryProvider).setGroupEnabled(groupId, enabled);

  Future<Result<void, RepositoryFailure>> setGroupAppliesToAllServers(
    int groupId,
  ) => ref.read(ruleRepositoryProvider).setGroupAppliesToAllServers(groupId);

  Future<Result<void, RepositoryFailure>> setGroupAppliesToServerGroups(
    int groupId,
    Set<int> providerIds,
  ) => ref
      .read(ruleRepositoryProvider)
      .setGroupAppliesToServerGroups(groupId, providerIds);

  Future<Result<void, RepositoryFailure>> toggleGroupServerGroup(
    int groupId,
    int providerId,
  ) => ref
      .read(ruleRepositoryProvider)
      .toggleGroupServerGroup(groupId, providerId);

  Future<Result<void, RepositoryFailure>> renameGroup(
    int groupId,
    String name, {
    required String defaultGroupTitle,
  }) => ref
      .read(ruleRepositoryProvider)
      .renameGroup(groupId, name, defaultGroupTitle: defaultGroupTitle);

  Future<Result<void, RepositoryFailure>> deleteGroup(int groupId) =>
      ref.read(ruleRepositoryProvider).deleteGroup(groupId);

  Future<Result<void, RepositoryFailure>> replaceGroupRules(
    int groupId,
    List<RuleSpec> rules,
  ) => ref.read(ruleRepositoryProvider).replaceGroupRules(groupId, rules);
}
