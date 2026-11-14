// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/app_icon.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_picked.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/route_target.dart';
import '../../../data/sources/rule_content.dart';
import '../../../data/sources/rule_text.dart';
import '../../../data/sources/rule_values.dart';
import '../../../data/vpn/routing_rules_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';
import '../application/routing_notifier.dart';
import '../application/rule_support.dart';
import '../application/rule_view_mode_controller.dart';
import '../application/typed_rule.dart';
import '../../../core/ui/route_target_line.dart';
import 'route_target_panel.dart';
import 'routing_changes.dart';
import 'rule_form_sheet.dart';
import 'rule_labels.dart';
import 'rule_type_choices.dart';
import '../../../core/ui/glitch_focus_group.dart';

enum _Filter { all, errors, unsupported }

/// K16's Rules: a section, not a card. On the desktop a 32 line — the overline,
/// the search, «Table | Text» — over the filters, the table and an input row
/// that is always open; on the phone «Add rule» over the filters and rows that
/// open a sheet, with a long press that starts a selection.
class RoutingRulesSection extends ConsumerStatefulWidget {
  const RoutingRulesSection({required this.group, super.key});

  final RoutingGroupView group;

  @override
  ConsumerState<RoutingRulesSection> createState() =>
      _RoutingRulesSectionState();
}

class _RoutingRulesSectionState extends ConsumerState<RoutingRulesSection> {
  _Filter _filter = _Filter.all;
  String _search = '';
  final Set<int> _selected = {};
  bool _selecting = false;
  RoutingRule? _editing;

  RoutingGroupView get _group => widget.group;

  /// A rule that names a target that is gone is an error: it blocks what it
  /// matches.
  bool _isError(RoutingRuleView view, Map<int, RuleSupportState> support) =>
      view.isInvalid ||
      support[view.rule.id] == RuleSupportState.targetMissing ||
      (view.target?.isMissing ?? false);

  bool _isUnsupported(
    RoutingRuleView view,
    Map<int, RuleSupportState> support,
  ) => switch (support[view.rule.id] ?? RuleSupportState.supported) {
    RuleSupportState.supported || RuleSupportState.targetMissing => false,
    RuleSupportState.notCarried || RuleSupportState.geoFileMissing => true,
  };

  @override
  void didUpdateWidget(RoutingRulesSection old) {
    super.didUpdateWidget(old);
    if (old.group.id != widget.group.id) {
      _selected.clear();
      _selecting = false;
    } else {
      final ids = {for (final view in _group.rules) view.rule.id};
      _selected.removeWhere((id) => !ids.contains(id));
      if (_selected.isEmpty && context.shellMode.isDesktop == false) {
        _selecting = false;
      }
    }
  }

  void _toggleSelected(int id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
    if (_selected.isEmpty) _selecting = false;
  });

  void _startSelecting(int id) => setState(() {
    _selecting = true;
    _selected.add(id);
  });

  void _cancelSelection() => setState(() {
    _selecting = false;
    _selected.clear();
  });

  Future<void> _setOutcome(RuleOutcome outcome) async {
    final report = repositoryFailureReporter(context);
    final controller = ref.read(routingControllerProvider.notifier);
    for (final view in _group.rules) {
      if (!_selected.contains(view.rule.id)) continue;
      report(await controller.updateRule(view.rule.id, outcome: outcome));
    }
    if (mounted) announceRoutingChange(context, ref);
  }

  Future<void> _deleteSelected() async {
    final report = repositoryFailureReporter(context);
    final controller = ref.read(routingControllerProvider.notifier);
    final removed = <RoutingRule>[];
    for (final view in _group.rules) {
      if (!_selected.contains(view.rule.id)) continue;
      final result = await controller.deleteRule(view.rule.id);
      report(result);
      if (result is Ok) removed.add(view.rule);
    }
    if (!mounted) return;
    _cancelSelection();
    announceRuleRemoved(context, ref, removed);
  }

  Future<void> _deleteOne(RoutingRule rule) async {
    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(routingControllerProvider.notifier)
        .deleteRule(rule.id);
    report(result);
    if (result is Ok && mounted) announceRuleRemoved(context, ref, [rule]);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;
    final desktop = context.shellMode.isDesktop;
    final mode = ref.watch(ruleViewModeControllerProvider(_group.id));
    final report = ref.watch(ruleSupportProvider);
    final support = report.states;

    final errors = _group.rules.where((view) => _isError(view, support)).length;
    final unsupported =
        _group.rules.where((view) => _isUnsupported(view, support)).length;
    final shown = [
      for (final view in _group.rules)
        if (switch (_filter) {
              _Filter.all => true,
              _Filter.errors => _isError(view, support),
              _Filter.unsupported => _isUnsupported(view, support),
            } &&
            (_search.isEmpty ||
                view.rule.value.toLowerCase().contains(_search.toLowerCase())))
          view,
    ];

    final viewSwitch = GlitchSegmented<RuleViewMode>(
      selected: mode,
      onSelected:
          ref.read(ruleViewModeControllerProvider(_group.id).notifier).select,
      options: [
        GlitchSegment(value: RuleViewMode.table, label: labels.viewMode.table),
        GlitchSegment(value: RuleViewMode.text, label: labels.viewMode.text),
      ],
    );

    final header =
        desktop
            ? Row(
              spacing: tokens.metrics.spacingSm,
              children: [
                Expanded(child: GlitchSectionTitle(labels.rulesLabel)),
                if (mode == RuleViewMode.table)
                  SizedBox(
                    width: 240 * tokens.metrics.scale,
                    child: GlitchField(
                      type: GlitchFieldType.search,
                      controller: _searchController,
                      compact: true,
                      messageLine: false,
                      placeholder: context.t.common.search,
                      onChanged: (text) => setState(() => _search = text),
                    ),
                  ),
                viewSwitch,
              ],
            )
            : Row(
              children: [
                Expanded(child: GlitchSectionTitle(labels.rulesLabel)),
                viewSwitch,
              ],
            );

    final children = <Widget>[header];

    if (mode == RuleViewMode.text) {
      children.add(_RulesText(group: _group));
    } else {
      final selecting = desktop ? _selected.isNotEmpty : _selecting;
      if (selecting) {
        children.add(
          _SelectionBar(
            count: _selected.length,
            onCancel: desktop ? null : _cancelSelection,
            onOutcome: _setOutcome,
            onDelete: _deleteSelected,
          ),
        );
      } else {
        children.addAll([
          if (!desktop)
            GlitchButton.secondary(
              label: labels.addRule,
              icon: tokens.icons.add,
              block: true,
              onPressed: () => showRuleForm(context, ref, groupId: _group.id),
            ),
          _FilterChips(
            filter: _filter,
            errors: errors,
            unsupported: unsupported,
            total: _group.rules.length,
            onSelected: (filter) => setState(() => _filter = filter),
          ),
        ]);
      }

      children.add(
        _RuleRows(
          rules: shown,
          group: _group,
          support: support,
          engines: report.engines,
          selected: _selected,
          showCheckboxes: desktop || _selecting,
          onToggle: _toggleSelected,
          onLongPress: _startSelecting,
          onDelete: _deleteOne,
          onEdit: (rule) => setState(() => _editing = rule),
        ),
      );
      if (desktop) {
        children.add(
          _RuleInputRow(
            key: ValueKey(_editing?.id ?? -1),
            group: _group,
            editing: _editing,
            onDone: () => setState(() => _editing = null),
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: children,
    );
  }

  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({
    required this.filter,
    required this.errors,
    required this.unsupported,
    required this.total,
    required this.onSelected,
  });

  final _Filter filter;
  final int errors;
  final int unsupported;
  final int total;
  final ValueChanged<_Filter> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing.filter;

    Widget chip(_Filter value, String label, int count) => _Chip(
      label: '$label $count',
      picked: filter == value,
      onTap: () => onSelected(value),
    );

    return Wrap(
      spacing: tokens.metrics.spacing2xs,
      runSpacing: tokens.metrics.spacing2xs,
      children: [
        chip(_Filter.all, labels.all, total),
        chip(_Filter.errors, labels.errors, errors),
        chip(_Filter.unsupported, labels.unsupported, unsupported),
      ],
    );
  }
}

/// A 24 chip: picked is `accent-bg-green` with its ring and label in
/// `accent-green`, the others `strong-muted`.
class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.picked, required this.onTap});

  final String label;
  final bool picked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final pickedLook = GlitchPicked(colors);
    final ring = picked ? pickedLook.ring : colors.strongMuted;
    final text = picked ? pickedLook.text : colors.strongMuted;

    return GlitchSurface(
      calm: picked ? pickedLook.fill : colors.bg,
      hovered: picked ? pickedLook.fill : colors.surface,
      pressed: picked ? pickedLook.fill : colors.surface2,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
          ),
      ring: ring,
      child: SizedBox(
        height: tokens.metrics.controlCompact,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingXs),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: tokens.typography.labelS.copyWith(color: text),
            ),
          ),
        ),
      ),
    );
  }
}

/// «3 selected» and the actions that apply to the checked rules, each in its
/// outbound's accent, Delete in `danger`.
class _SelectionBar extends StatelessWidget {
  const _SelectionBar({
    required this.count,
    required this.onOutcome,
    required this.onDelete,
    this.onCancel,
  });

  final int count;
  final ValueChanged<RuleOutcome> onOutcome;
  final VoidCallback onDelete;
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.routing;

    Widget action(
      String label,
      Color fill,
      Color text,
      VoidCallback onTap,
    ) => GlitchSurface(
      calm: fill,
      hovered: fill,
      pressed: fill,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
          ),
      child: SizedBox(
        height: tokens.metrics.controlCompact,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingXs),
          child: Center(
            widthFactor: 1,
            child: Text(
              label,
              style: tokens.typography.labelS.copyWith(color: text),
            ),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                labels.selected(count: count),
                style: tokens.typography.label.copyWith(color: colors.fg),
              ),
            ),
            if (onCancel case final cancel?)
              GlitchButton.secondary(
                label: context.t.common.cancel,
                size: GlitchButtonSize.compact,
                onPressed: cancel,
              ),
          ],
        ),
        Wrap(
          spacing: tokens.metrics.spacing2xs,
          runSpacing: tokens.metrics.spacing2xs,
          children: [
            action(
              labels.outcome.direct,
              colors.accentBgBlue,
              colors.fg,
              () => onOutcome(RuleOutcome.direct),
            ),
            action(
              labels.outcome.proxy,
              colors.accentBgGreen,
              colors.fg,
              () => onOutcome(RuleOutcome.proxy),
            ),
            action(
              labels.outcome.block,
              colors.accentBgPink,
              colors.fg,
              () => onOutcome(RuleOutcome.reject),
            ),
            action(
              context.t.common.delete,
              colors.surface2,
              colors.danger,
              onDelete,
            ),
          ],
        ),
      ],
    );
  }
}

class _RuleRows extends ConsumerWidget {
  const _RuleRows({
    required this.rules,
    required this.group,
    required this.support,
    required this.engines,
    required this.selected,
    required this.showCheckboxes,
    required this.onToggle,
    required this.onLongPress,
    required this.onDelete,
    required this.onEdit,
  });

  final List<RoutingRuleView> rules;
  final RoutingGroupView group;
  final Map<int, RuleSupportState> support;
  final Map<int, VpnEngine> engines;
  final Set<int> selected;
  final bool showCheckboxes;
  final ValueChanged<int> onToggle;
  final ValueChanged<int> onLongPress;
  final ValueChanged<RoutingRule> onDelete;
  final ValueChanged<RoutingRule> onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;

    if (group.rules.isEmpty) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.metrics.spacingXs),
        child: Text(
          context.t.settings.routing.noRules,
          style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing:
          context.shellMode.isDesktop
              ? tokens.metrics.spacing2xs
              : tokens.metrics.listGap,
      children: [
        for (final view in rules)
          GlitchFocusGroup(
            key: ValueKey(view.rule.id),
            child: RuleRow(
              view: view,
              displayValue:
                  view.rule.kind == RuleKind.app
                      ? (ref
                              .watch(installedAppLabelProvider(view.rule.value))
                              .value ??
                          view.rule.value)
                      : view.rule.value,
              support: support[view.rule.id] ?? RuleSupportState.supported,
              engine: engines[view.rule.id],
              checked: selected.contains(view.rule.id),
              showCheckbox: showCheckboxes,
              onToggle: () => onToggle(view.rule.id),
              onLongPress: () => onLongPress(view.rule.id),
              onTap:
                  showCheckboxes
                      ? () => onToggle(view.rule.id)
                      : () => _open(context, ref, view.rule),
              onDelete: () => onDelete(view.rule),
              onEdit: () => onEdit(view.rule),
            ),
          ),
      ],
    );
  }

  void _open(BuildContext context, WidgetRef ref, RoutingRule rule) {
    if (context.shellMode.isDesktop) return;
    showRuleForm(
      context,
      ref,
      groupId: group.id,
      rule: rule,
      target:
          rules.where((view) => view.rule.id == rule.id).firstOrNull?.target,
    );
  }
}

/// A rule of the table. Desktop: a 32 line on no fill, the checkbox, the type,
/// the value and the outcome in its accent. Phone: a `surface2` row from 40 with
/// the type in a 72 column. A rule the engine does not carry is dimmed and says
/// why under the row; an invalid one has a `danger` ring and its reason.
class RuleRow extends ConsumerWidget {
  const RuleRow({
    required this.view,
    required this.displayValue,
    required this.support,
    required this.engine,
    required this.checked,
    required this.showCheckbox,
    required this.onToggle,
    required this.onLongPress,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
    super.key,
  });

  static const kindColumn = 72.0;

  final RoutingRuleView view;
  final String displayValue;
  final RuleSupportState support;

  /// The engine that judged the rule; names who ignores it.
  final VpnEngine? engine;
  final bool checked;
  final bool showCheckbox;
  final VoidCallback onToggle;
  final VoidCallback onLongPress;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final t = context.t;
    final desktop = context.shellMode.isDesktop;
    final rule = view.rule;
    final scale = tokens.metrics.scale;
    final targetGone =
        rule.outcome == RuleOutcome.route &&
        (support == RuleSupportState.targetMissing ||
            (view.target?.isMissing ?? false));
    final dimmed =
        support != RuleSupportState.supported &&
        support != RuleSupportState.targetMissing;
    final reason = switch ((view.isInvalid, support)) {
      (true, _) =>
        rule.kind == RuleKind.geoip
            ? t.settings.routing.invalid.geoip
            : t.settings.routing.invalid.geosite,
      _ when targetGone => missingTargetReason(
        t,
        view.target ?? const RouteTarget.server(serverId: null, name: ''),
      ),
      (_, RuleSupportState.geoFileMissing) =>
        t.settings.routing.entryLeftOut.geoMissing,
      (_, RuleSupportState.notCarried)
          when rule.outcome != RuleOutcome.route &&
              defaultRoutingPlatform() == RoutingPlatform.android =>
        t.settings.routing.entryLeftOut.android,
      (_, RuleSupportState.notCarried) when engine != null => t
          .settings
          .routing
          .entryLeftOut
          .engine(engine: engineName(engine!)),
      _ => null,
    };

    final tag = SizedBox(
      width: kindColumn * scale,
      child:
          desktop
              ? _KindChip(label: ruleKindLabel(t, rule.kind), selected: checked)
              : Text(
                ruleKindLabel(t, rule.kind),
                style: tokens.typography.codeS.copyWith(color: colors.mutedFg),
              ),
    );
    // The desktop's 24 chip and 16 text share a centre line on the first line.
    final lineOffset = desktop ? 4 * scale : 0.0;
    final valueText = Text(
      displayValue,
      style: tokens.typography.codeS.copyWith(color: colors.fg),
    );
    final value = Expanded(
      child: Padding(
        padding: EdgeInsets.only(top: lineOffset),
        child:
            rule.kind == RuleKind.app
                ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: tokens.metrics.spacingXs,
                  children: [
                    AppIcon(
                      size: 16,
                      artwork:
                          ref.watch(installedAppIconProvider(rule.value)).value,
                    ),
                    Expanded(child: valueText),
                  ],
                )
                : valueText,
      ),
    );
    // A named outcome is written as its target, in `fg` with its glyph: the
    // colour of an outbound says where traffic went at all, the name where
    // exactly.
    final routed = rule.outcome == RuleOutcome.route ? view.target : null;
    final outcome = Padding(
      padding: EdgeInsets.only(top: lineOffset),
      child:
          routed != null
              ? ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: (desktop ? 200 : 128) * scale,
                ),
                child: RouteTargetLine(target: routed),
              )
              : Text(
                ruleOutcomeLabel(t, rule.outcome),
                style: tokens.typography.codeS.copyWith(
                  color: outboundToneOf(rule.outcome).accent(colors),
                ),
              ),
    );

    final line = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.metrics.spacingXs,
      children: [
        if (showCheckbox)
          Padding(
            padding: EdgeInsets.only(top: lineOffset),
            child: GlitchCheckbox(value: checked),
          ),
        tag,
        value,
        outcome,
        if (desktop)
          GlitchButton.icon(
            icon: tokens.icons.rename,
            semanticLabel: t.common.edit,
            dense: true,
            glyphSize: 12,
            onPressed: onEdit,
          ),
        if (desktop)
          GlitchButton.icon(
            icon: tokens.icons.close,
            semanticLabel: t.common.delete,
            dense: true,
            glyphSize: 12,
            onPressed: onDelete,
          ),
      ],
    );

    final body = Padding(
      padding:
          desktop
              ? EdgeInsets.symmetric(
                horizontal: tokens.metrics.spacingXs,
                vertical: tokens.metrics.spacing2xs,
              )
              : EdgeInsets.symmetric(
                horizontal: tokens.metrics.spacingSm,
                vertical: tokens.metrics.spacing2xs,
              ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: (desktop ? 24 : 32) * scale),
            child: Align(alignment: Alignment.centerLeft, child: line),
          ),
          if (reason case final text?)
            Padding(
              padding: EdgeInsets.only(
                left: (kindColumn + (showCheckbox ? 24 : 0)) * scale,
                bottom: tokens.metrics.spacing2xs,
              ),
              child: Text(
                text,
                style: tokens.typography.bodyS.copyWith(
                  color:
                      view.isInvalid || targetGone
                          ? colors.danger
                          : colors.mutedFg,
                ),
              ),
            ),
        ],
      ),
    );

    final surface = GlitchSurface(
      calm: desktop ? colors.bg : colors.surface2,
      hovered: desktop ? colors.surface2 : colors.surface3,
      pressed: desktop ? colors.surface3 : colors.border,
      selected: checked,
      ring: view.isInvalid || targetGone ? colors.danger : null,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(
              desktop ? tokens.metrics.roundControl : tokens.metrics.roundCard,
            ),
          ),
      child: body,
    );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: desktop ? null : onLongPress,
      child: Opacity(opacity: dimmed ? 0.4 : 1, child: surface),
    );
  }
}

class _KindChip extends StatelessWidget {
  const _KindChip({required this.label, required this.selected});

  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Align(
      alignment: Alignment.centerLeft,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: selected ? colors.border : colors.surface3,
          borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
        ),
        child: SizedBox(
          height: tokens.metrics.controlCompact,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingXs),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: tokens.typography.codeS.copyWith(color: colors.fg),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The desktop's input row, always open: one code field that reads the core's
/// prefixes, with the parse error on its own message line, wrapping type choices
/// above it and the outcome below. Enter adds.
class _RuleInputRow extends ConsumerStatefulWidget {
  const _RuleInputRow({
    required this.group,
    required this.editing,
    required this.onDone,
    super.key,
  });

  final RoutingGroupView group;

  /// The rule the row stands in for, or null when it adds one.
  final RoutingRule? editing;
  final VoidCallback onDone;

  @override
  ConsumerState<_RuleInputRow> createState() => _RuleInputRowState();
}

class _RuleInputRowState extends ConsumerState<_RuleInputRow> {
  late final _controller = TextEditingController(text: _seed);
  late RuleOutcome _outcome = widget.editing?.outcome ?? RuleOutcome.proxy;
  late RuleKind _kind = widget.editing?.kind ?? RuleKind.domain;
  late RouteTarget? _target =
      widget.group.rules
          .where((view) => view.rule.id == widget.editing?.id)
          .firstOrNull
          ?.target;

  String get _seed => switch (widget.editing) {
    null => '',
    RoutingRule(kind: RuleKind.domain, :final value) => value,
    RoutingRule(:final kind, :final value) => '${kind.name}:$value',
  };

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectKind(RuleKind kind) {
    final typed = readTypedRule(_controller.text);
    if (kind == (typed?.kind ?? _kind)) return;
    final value = typed?.value ?? '';
    _controller.text = '${kind.name}:$value';
    _controller.selection = TextSelection.collapsed(
      offset: _controller.text.length,
    );
    setState(() {
      _kind = kind;
      _normalizeOutcome(kind);
    });
  }

  void _normalizeOutcome(RuleKind kind) {
    if ((kind == RuleKind.app && _outcome == RuleOutcome.reject) ||
        ((kind == RuleKind.app || kind == RuleKind.process) &&
            _outcome == RuleOutcome.route)) {
      _outcome = RuleOutcome.proxy;
    }
  }

  Future<void> _add() async {
    final typed = readTypedRule(_controller.text);
    if (typed == null || !typed.isValid) return;
    // Enter does not add a route that has nowhere to go.
    final target = _outcome == RuleOutcome.route ? _target : null;
    if (_outcome == RuleOutcome.route && !(target?.isWellFormed ?? false)) {
      return;
    }
    final report = repositoryFailureReporter(context);
    final controller = ref.read(routingControllerProvider.notifier);
    final editing = widget.editing;
    final result =
        editing == null
            ? await controller.addRule(
              groupId: widget.group.id,
              kind: typed.kind,
              value: typed.value,
              outcome: _outcome,
              target: target,
            )
            : await controller.updateRule(
              editing.id,
              kind: typed.kind,
              value: typed.value,
              outcome: _outcome,
              target: target,
            );
    report(result);
    if (result is! Ok || !mounted) return;
    _controller.clear();
    setState(() {});
    widget.onDone();
    announceRoutingChange(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t;
    final typed = readTypedRule(_controller.text);
    final kinds = ref.watch(offerableKindsProvider);
    final fault = typed?.fault;
    final reason = switch (fault) {
      MatcherFault.comma => t.settings.routing.invalid.comma,
      MatcherFault.regexpSpace => t.settings.routing.invalid.regexpSpace,
      MatcherFault.other => t.settings.routing.invalid.other,
      null => null,
    };
    final labels = t.settings.routing.outcome;
    final allowsReject = typed?.kind != RuleKind.app;
    final allowsRoute =
        typed?.kind != RuleKind.app && typed?.kind != RuleKind.process;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacing2xs,
      children: [
        Text(
          t.settings.routing.form.type,
          style: tokens.typography.label.copyWith(color: tokens.colors.fg),
        ),
        RuleTypeChoices(
          kinds: kinds,
          selected: typed?.kind ?? _kind,
          onSelected: _selectKind,
        ),
        GlitchField(
          type: GlitchFieldType.config,
          controller: _controller,
          placeholder: t.settings.routing.entityHint,
          tone: reason == null ? GlitchFieldTone.none : GlitchFieldTone.error,
          message: reason,
          onChanged:
              (_) => setState(() {
                final kind = readTypedRule(_controller.text)?.kind ?? _kind;
                _kind = kind;
                _normalizeOutcome(kind);
              }),
          onSubmitted: (_) => _add(),
        ),
        Row(
          spacing: tokens.metrics.spacingXs,
          children: [
            if (widget.editing != null) const Spacer(),
            GlitchOutboundSegmented<RuleOutcome>(
              height: 32,
              selected: _outcome,
              onSelected: (outcome) => setState(() => _outcome = outcome),
              options: [
                if (allowsReject)
                  GlitchOutboundOption(
                    value: RuleOutcome.reject,
                    label: labels.block,
                    tone: GlitchOutboundTone.reject,
                  ),
                GlitchOutboundOption(
                  value: RuleOutcome.direct,
                  label: labels.direct,
                  tone: GlitchOutboundTone.direct,
                ),
                GlitchOutboundOption(
                  value: RuleOutcome.proxy,
                  label: labels.proxy,
                  tone: GlitchOutboundTone.proxy,
                ),
                if (allowsRoute)
                  GlitchOutboundOption(
                    value: RuleOutcome.route,
                    label: t.settings.routing.ruleOutcome.route,
                    tone: GlitchOutboundTone.proxy,
                  ),
              ],
            ),
            if (_outcome == RuleOutcome.route && allowsRoute)
              Expanded(
                child: RouteTargetField(
                  target: _target,
                  height: 32,
                  onTap:
                      () => showRouteTo(
                        context,
                        initial: _target,
                        onChosen: (target) => setState(() => _target = target),
                      ),
                ),
              ),
            if (widget.editing != null) ...[
              GlitchButton.icon(
                icon: tokens.icons.close,
                semanticLabel: t.common.cancel,
                dense: true,
                onPressed: widget.onDone,
              ),
              GlitchButton.icon(
                icon: tokens.icons.check,
                semanticLabel: t.common.save,
                dense: true,
                onPressed: typed?.isValid ?? false ? _add : null,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// The rules as text (K16): one editor for the group, a line per rule in list
/// order, saved with Save and put back by Cancel.
class _RulesText extends ConsumerStatefulWidget {
  const _RulesText({required this.group});

  final RoutingGroupView group;

  @override
  ConsumerState<_RulesText> createState() => _RulesTextState();
}

class _RulesTextState extends ConsumerState<_RulesText>
    with WidgetsBindingObserver {
  late final TextEditingController _controller;
  final _focus = FocusNode();
  final _actionsKey = GlobalKey();
  late String _seed;

  List<RoutingRule> get _rules => [
    for (final view in widget.group.rules) view.rule,
  ];

  @override
  void initState() {
    super.initState();
    _seed = rulesToText(_rules);
    _controller = TextEditingController(text: _seed)..addListener(_onEdited);
    WidgetsBinding.instance.addObserver(this);
  }

  /// The keyboard shrinks the page's viewport and the field scrolls only its
  /// caret into view, which leaves Cancel and Save under the keyboard; each
  /// step of its climb brings the actions up too.
  @override
  void didChangeMetrics() {
    if (!_focus.hasFocus) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final actions = _actionsKey.currentContext;
      if (!mounted || actions == null) return;
      Scrollable.ensureVisible(actions);
    });
  }

  @override
  void didUpdateWidget(_RulesText oldWidget) {
    super.didUpdateWidget(oldWidget);
    final text = rulesToText(_rules);
    if (oldWidget.group.id != widget.group.id || text != _seed) {
      _seed = text;
      _controller.text = text;
    }
  }

  void _onEdited() => setState(() {});

  void _cancel() => _controller.text = _seed;

  Future<void> _save() async {
    final parsed = parseRulesText(_controller.text);
    if (parsed.invalid.isNotEmpty) return;
    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(routingControllerProvider.notifier)
        .replaceGroupRules(widget.group.id, [
          for (final line in parsed.rules)
            RuleSpec(kind: line.kind, value: line.value, outcome: line.outcome),
        ]);
    report(result);
    if (mounted) announceRoutingChange(context, ref);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focus.dispose();
    _controller
      ..removeListener(_onEdited)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t;
    final invalid = parseRulesText(_controller.text).invalid;
    final named =
        _rules.where((rule) => rule.outcome == RuleOutcome.route).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchField.configEditor(
          controller: _controller,
          focusNode: _focus,
          tone: invalid.isEmpty ? GlitchFieldTone.none : GlitchFieldTone.error,
          message: invalid.isEmpty ? null : invalid.first.localized(t),
        ),
        if (named > 0)
          Text(
            t.settings.routing.namedInTable(n: named),
            style: tokens.typography.bodyS.copyWith(
              color: tokens.colors.mutedFg,
            ),
          ),
        Row(
          key: _actionsKey,
          mainAxisAlignment: MainAxisAlignment.end,
          spacing: tokens.metrics.spacingSm,
          children: [
            GlitchButton.secondary(label: t.common.cancel, onPressed: _cancel),
            GlitchButton.primary(
              label: t.common.save,
              onPressed: invalid.isEmpty ? _save : null,
            ),
          ],
        ),
      ],
    );
  }
}
