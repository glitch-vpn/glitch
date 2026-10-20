// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/sources/rule_values.dart';

part 'rule_draft_controller.g.dart';

/// The transient rule being edited inline, held apart from the stream-backed
/// [RoutingState] so a golden can seed it and the list keeps rebuilding from
/// the database underneath it. A null [editingRuleId] is a new rule not yet
/// written; a non-null one is the existing rule the row stands in for.
class RuleDraft {
  const RuleDraft({
    required this.kind,
    required this.value,
    required this.outcome,
    this.editingRuleId,
  });

  RuleDraft.forRule(RoutingRule rule)
    : editingRuleId = rule.id,
      kind = rule.kind,
      value = rule.value,
      outcome = rule.outcome;

  final int? editingRuleId;
  final RuleKind kind;
  final String value;
  final RuleOutcome outcome;

  bool get isNew => editingRuleId == null;

  /// The app/process entity is picked from an overlay, not typed, so the field
  /// is a select affordance rather than a text input.
  bool get picksEntity => kind == RuleKind.app || kind == RuleKind.process;

  bool get allowsReject => kind != RuleKind.app;

  /// Whether the confirm control commits: the same three checks the repository
  /// enforces in `_applicable`, so the button is dark exactly when the write
  /// would be refused — a non-empty value, no `app`→`reject`, and a matcher the
  /// routing core would accept.
  bool get canCommit {
    if (value.trim().isEmpty) return false;
    if (!allowsReject && outcome == RuleOutcome.reject) return false;
    return isWellFormedMatcher(kind, value);
  }

  /// The red inline state: a value has been entered but the core would not take
  /// it. An empty value is not invalid, only incomplete, so it stays calm.
  bool get isMalformed =>
      value.trim().isNotEmpty && !isWellFormedMatcher(kind, value);

  RuleDraft copyWith({RuleKind? kind, String? value, RuleOutcome? outcome}) =>
      RuleDraft(
        editingRuleId: editingRuleId,
        kind: kind ?? this.kind,
        value: value ?? this.value,
        outcome: outcome ?? this.outcome,
      );
}

/// The single open rule draft, or null when no row is being edited. Only one
/// draft exists at a time: opening another — a different row, or the add row —
/// replaces it.
@riverpod
class RuleDraftController extends _$RuleDraftController {
  @override
  RuleDraft? build() => null;

  void startNew() =>
      state = const RuleDraft(
        kind: RuleKind.domain,
        value: '',
        outcome: RuleOutcome.proxy,
      );

  void startEdit(RoutingRule rule) => state = RuleDraft.forRule(rule);

  /// `app` cannot reject, so switching to it pulls a `reject` outcome onto
  /// `proxy` rather than leaving the draft in a combination the segment control
  /// then has to forbid.
  void setKind(RuleKind kind) {
    final current = state;
    if (current == null) return;
    var next = current.copyWith(kind: kind);
    // The app/process entity is picked from the installed-apps sheet, so a value
    // typed under a text kind must not survive the switch and commit as a bogus
    // package or exe.
    if (next.picksEntity) next = next.copyWith(value: '');
    if (!next.allowsReject && next.outcome == RuleOutcome.reject) {
      next = next.copyWith(outcome: RuleOutcome.proxy);
    }
    state = next;
  }

  void setValue(String value) => state = state?.copyWith(value: value);

  void setOutcome(RuleOutcome outcome) =>
      state = state?.copyWith(outcome: outcome);

  void cancel() => state = null;
}
