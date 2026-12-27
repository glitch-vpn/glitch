// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/ui/failure_reporter.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/app_icon.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_picked.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_lazy_sliver.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/search_fits_beside.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/geo/geo_file_waits.dart';
import '../../../data/repositories/config_repository.dart';
import '../../../data/repositories/route_target.dart';
import '../../../data/repositories/rule_repository.dart' show RemovedRule;
import '../../../data/sources/link_parser.dart';
import '../../../data/sources/rule_content.dart';
import '../../../data/sources/rule_text.dart';
import '../../../data/vpn/routing_rules_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';
import '../application/routing_notifier.dart';
import '../application/rule_support.dart';
import '../application/rule_view_mode_controller.dart';
import '../../../core/ui/route_target_line.dart';
import 'geo_file_wait_line.dart';
import 'routing_changes.dart';
import 'rule_form_sheet.dart';
import 'rule_labels.dart';

enum _Filter { all, errors, unsupported }

/// The search's width beside the title and the view switch, in design pixels.
const _searchWidth = 240.0;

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

  /// Unsaved text of Text mode, keyed by the group it belongs to. A field
  /// that still matches that group's saved rules is absent, so closing one
  /// group's editor cannot fill another's.
  final Map<int, String> _textDrafts = {};

  RoutingGroupView get _group => widget.group;

  /// A rule that names a target that is gone is an error: it blocks what it
  /// matches.
  bool _isError(RoutingRuleView view, Map<int, RuleSupportState> support) =>
      view.isInvalid ||
      _isTargetMissing(
        view,
        support[view.rule.id] ?? RuleSupportState.supported,
      );

  bool _isUnsupported(
    RoutingRuleView view,
    Map<int, RuleSupportState> support,
  ) => switch (support[view.rule.id] ?? RuleSupportState.supported) {
    RuleSupportState.supported || RuleSupportState.targetMissing => false,
    RuleSupportState.notCarried ||
    RuleSupportState.requiresTunnel ||
    RuleSupportState.geoFileMissing => true,
  };

  @override
  void didUpdateWidget(RoutingRulesSection old) {
    super.didUpdateWidget(old);
    if (old.group.id == widget.group.id &&
        !_sameRules(old.group.rules, widget.group.rules)) {
      _textDrafts.remove(widget.group.id);
    }
    if (old.group.id != widget.group.id) {
      _selected.clear();
      _selecting = false;
    } else {
      final ids = {for (final view in _group.rules) view.rule.id};
      _selected.removeWhere((id) => !ids.contains(id));
      if (_selected.isEmpty && context.shellMode.isDesktopScope == false) {
        _selecting = false;
      }
    }
  }

  void _keepTextDraft(int groupId, String? text) {
    if (text == null) {
      _textDrafts.remove(groupId);
    } else {
      _textDrafts[groupId] = text;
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
    final repository = ref.read(ruleRepositoryProvider);
    for (final view in _group.rules) {
      if (!_selected.contains(view.rule.id)) continue;
      report(await repository.updateRule(view.rule.id, outcome: outcome));
    }
  }

  Future<void> _deleteSelected() async {
    final report = repositoryFailureReporter(context);
    final removedToast = RemovedRuleToast(context);
    final repository = ref.read(ruleRepositoryProvider);
    final removed = <RemovedRule>[];
    for (final view in _group.rules) {
      if (!_selected.contains(view.rule.id)) continue;
      final result = await repository.deleteRule(view.rule.id);
      switch (result) {
        case Ok(:final value):
          removed.add(value);
        case Err():
          report(result);
      }
    }
    if (mounted) _cancelSelection();
    if (removed.isEmpty) return;
    removedToast.show(
      () => repository.restoreRules(removed),
      ruleCount: removed.length,
    );
  }

  Future<void> _deleteOne(RoutingRule rule) async {
    final report = repositoryFailureReporter(context);
    final removedToast = RemovedRuleToast(context);
    final repository = ref.read(ruleRepositoryProvider);
    final result = await repository.deleteRule(rule.id);
    switch (result) {
      case Ok(:final value):
        removedToast.show(() => repository.restoreRules([value]));
      case Err():
        report(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;
    final desktopScope = context.shellMode.isDesktopScope;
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

    final title = GlitchSectionTitle(labels.rulesLabel);
    final titleLine = Row(
      spacing: tokens.metrics.spacingSm,
      children: [Expanded(child: title), viewSwitch],
    );
    final header =
        desktopScope && mode == RuleViewMode.table
            ? LayoutBuilder(
              builder: (context, constraints) {
                final search = GlitchField(
                  type: GlitchFieldType.search,
                  controller: _searchController,
                  compact: true,
                  messageLine: false,
                  placeholder: context.t.common.search,
                  onChanged: (text) => setState(() => _search = text),
                );
                final beside = searchFitsBeside(
                  context,
                  maxWidth: constraints.maxWidth,
                  leadWidth: measureLineWidth(
                    context,
                    labels.rulesLabel.toUpperCase(),
                    tokens.typography.overline,
                  ),
                  minimumSearch: _searchWidth,
                  trailingWidth: viewSwitch.widthOnOpenLine(context),
                );
                if (beside) {
                  return Row(
                    spacing: tokens.metrics.spacingSm,
                    children: [
                      Expanded(child: title),
                      SizedBox(
                        width: _searchWidth * tokens.metrics.scale,
                        child: search,
                      ),
                      viewSwitch,
                    ],
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: tokens.metrics.spacingXs,
                  children: [titleLine, search],
                );
              },
            )
            : titleLine;

    final gap = tokens.metrics.spacingXs;
    if (mode == RuleViewMode.text) {
      return SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: gap,
          children: [
            header,
            _RulesText(
              // The field's controller and saved text belong to this group.
              key: ValueKey(_group.id),
              group: _group,
              draft: _textDrafts[_group.id],
              onDraft: _keepTextDraft,
            ),
          ],
        ),
      );
    }

    final selecting = desktopScope ? _selected.isNotEmpty : _selecting;
    final above = <Widget>[header];
    if (selecting) {
      above.add(
        _SelectionBar(
          count: _selected.length,
          onCancel: desktopScope ? null : _cancelSelection,
          onOutcome: _setOutcome,
          offersBlock:
              !_group.rules.any(
                (view) =>
                    view.rule.kind == RuleKind.app &&
                    _selected.contains(view.rule.id),
              ),
          onDelete: _deleteSelected,
        ),
      );
    } else {
      above.addAll([
        GlitchButton.secondary(
          label: labels.addRule,
          icon: tokens.icons.add,
          block: true,
          onPressed: () => showRuleForm(context, groupId: _group.id),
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

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: gap,
            children: above,
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.only(top: gap),
          sliver: _RuleRows(
            rules: shown,
            group: _group,
            support: support,
            engines: report.engines,
            selected: _selected,
            showCheckboxes: desktopScope || _selecting,
            onToggle: _toggleSelected,
            onLongPress: _startSelecting,
            onDelete: _deleteOne,
          ),
        ),
      ],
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
    required this.offersBlock,
    required this.onDelete,
    this.onCancel,
  });

  final int count;
  final ValueChanged<RuleOutcome> onOutcome;

  /// False while an app's rule is checked: an app cannot be blocked, and a press
  /// writes every checked rule.
  final bool offersBlock;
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
            if (offersBlock)
              action(
                labels.outcome.block,
                colors.accentBgPink,
                colors.fg,
                () => onOutcome(RuleOutcome.reject),
              ),
            action(
              context.t.common.delete,
              colors.surface2,
              colors.dangerFg,
              onDelete,
            ),
          ],
        ),
      ],
    );
  }
}

class _RuleRows extends ConsumerStatefulWidget {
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

  @override
  ConsumerState<_RuleRows> createState() => _RuleRowsState();
}

class _RuleRowsState extends ConsumerState<_RuleRows> {
  final _heightCache = RuleRowHeightCache();

  /// Kept while the rules, their labels, the width, the scales, whether the
  /// checkbox shows, the reasons and the route names are unchanged, so a
  /// rebuild that changes none of them measures nothing.
  _RuleExtentInputs? _extentInputs;
  List<double>? _extents;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    if (widget.group.rules.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: tokens.metrics.spacingXs),
          child: Text(
            context.t.settings.routing.noRules,
            style: tokens.typography.bodyS.copyWith(
              color: tokens.colors.mutedFg,
            ),
          ),
        ),
      );
    }

    final gap =
        context.shellMode.isDesktopScope
            ? tokens.metrics.spacing2xs
            : tokens.metrics.listGap;
    final appPackages = AppPackageSet([
      for (final view in widget.group.rules)
        if (view.rule.kind == RuleKind.app) view.rule.value,
    ]);
    final labels =
        appPackages.packages.isEmpty
            ? const <String, String>{}
            : ref.watch(installedAppLabelsProvider(appPackages)).value ??
                const <String, String>{};
    final hasRouted = widget.rules.any(
      (view) => view.rule.outcome == RuleOutcome.route && view.target != null,
    );
    final names =
        hasRouted
            ? ref.watch(
              configGroupsProvider.select(
                (state) => _RoutedTargetNames(state.value ?? const []),
              ),
            )
            : _RoutedTargetNames.empty;
    final files =
        widget.rules.any((view) => readsGeoFile(view.rule))
            ? ref.watch(
              geoFileWaitsProvider.select(
                (waits) => _RuleFiles(waits.value, widget.rules),
              ),
            )
            : _RuleFiles.there;
    final textScaler = MediaQuery.textScalerOf(context);
    final scale = tokens.metrics.scale;
    final locale = Localizations.localeOf(context);
    final textDirection = Directionality.of(context);

    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        final inputs = _RuleExtentInputs(
          rules: widget.rules,
          labels: labels,
          width: width,
          textScaler: textScaler,
          scale: scale,
          showCheckboxes: widget.showCheckboxes,
          support: widget.support,
          engines: widget.engines,
          files: files,
          names: names,
          locale: locale,
          textDirection: textDirection,
        );
        if (_extents == null || _extentInputs != inputs) {
          _heightCache.clear();
          _extents = [
            for (final view in widget.rules)
              RuleRow.measureHeight(
                context: context,
                view: view,
                support:
                    widget.support[view.rule.id] ?? RuleSupportState.supported,
                engine: widget.engines[view.rule.id],
                file: files[view.rule.id],
                showCheckbox: widget.showCheckboxes,
                availableWidth: width,
                appLabel:
                    view.rule.kind == RuleKind.app
                        ? labels[view.rule.value]
                        : null,
                providers: names.providers,
                parse: ref.read(storedLinkCacheProvider).parse,
                cache: _heightCache,
              ),
          ];
          _extentInputs = inputs;
        }
        final extents = _extents!;
        return GlitchLazySliver(
          itemCount: widget.rules.length,
          gap: gap,
          itemExtentAt: (index) => extents[index],
          itemKey: (index) => ValueKey(widget.rules[index].rule.id),
          itemBuilder: (context, index) {
            final view = widget.rules[index];
            return RuleRow(
              view: view,
              support:
                  widget.support[view.rule.id] ?? RuleSupportState.supported,
              engine: widget.engines[view.rule.id],
              file: files[view.rule.id],
              appLabel:
                  view.rule.kind == RuleKind.app
                      ? labels[view.rule.value]
                      : null,
              checked: widget.selected.contains(view.rule.id),
              showCheckbox: widget.showCheckboxes,
              onToggle: () => widget.onToggle(view.rule.id),
              onLongPress: () => widget.onLongPress(view.rule.id),
              onTap:
                  widget.showCheckboxes
                      ? () => widget.onToggle(view.rule.id)
                      : () => _open(context, view.rule),
              onDelete: () => widget.onDelete(view.rule),
              onEdit: () => _open(context, view.rule),
            );
          },
        );
      },
    );
  }

  void _open(BuildContext context, RoutingRule rule) {
    showRuleForm(
      context,
      groupId: widget.group.id,
      rule: rule,
      target:
          widget.rules
              .where((view) => view.rule.id == rule.id)
              .firstOrNull
              ?.target,
    );
  }
}

/// What the rows say of the geo files they wait for, by rule id. How far a
/// download has come is not said here, so its progress rebuilds and measures
/// nothing.
final class _RuleFiles {
  _RuleFiles(GeoFileWaits? waits, List<RoutingRuleView> rules)
    : _byRule = {
        if (waits != null)
          for (final view in rules)
            if (readsGeoFile(view.rule))
              if (waits.ofRules({view.rule.id}) case final wait?)
                view.rule.id:
                    wait is GeoFileComing
                        ? const GeoFileComing(received: 0)
                        : wait,
      };

  static final there = _RuleFiles(null, const []);

  final Map<int, GeoFileWait> _byRule;

  static const _equality = MapEquality<int, GeoFileWait>();

  GeoFileWait? operator [](int ruleId) => _byRule[ruleId];

  @override
  bool operator ==(Object other) =>
      other is _RuleFiles && _equality.equals(_byRule, other._byRule);

  @override
  int get hashCode => _equality.hash(_byRule);
}

/// What a row's height reads from the stored groups: the provider's name and
/// each server's name, address and flag. A ping writes none of these, so a
/// ping batch does not measure the list again.
final class _RoutedTargetNames {
  _RoutedTargetNames(this.providers) : _fingerprint = _of(providers);

  _RoutedTargetNames._empty() : providers = const [], _fingerprint = '';

  static final empty = _RoutedTargetNames._empty();

  final List<ProviderWithServers> providers;
  final String _fingerprint;

  static void _field(StringBuffer buffer, Object? value) {
    final text = value?.toString() ?? '';
    buffer
      ..write(text.length)
      ..write(':')
      ..write(text)
      ..write(';');
  }

  static String _of(List<ProviderWithServers> providers) {
    final buffer = StringBuffer();
    for (final group in providers) {
      final provider = group.provider;
      _field(buffer, provider.id);
      _field(buffer, provider.kind.index);
      _field(buffer, provider.name);
      for (final server in group.servers) {
        _field(buffer, server.id);
        _field(buffer, server.countryCode);
        _field(buffer, server.name);
        _field(buffer, server.host);
        _field(buffer, server.port);
      }
      buffer.write('|');
    }
    return buffer.toString();
  }

  @override
  bool operator ==(Object other) =>
      other is _RoutedTargetNames && other._fingerprint == _fingerprint;

  @override
  int get hashCode => _fingerprint.hashCode;
}

/// The inputs of [RuleRow.measureHeight] for one group. Compared by value so a
/// rebuild that changes none of them keeps the extents it already has.
final class _RuleExtentInputs {
  _RuleExtentInputs({
    required this.rules,
    required this.labels,
    required this.width,
    required this.textScaler,
    required this.scale,
    required this.showCheckboxes,
    required this.support,
    required this.engines,
    required this.files,
    required this.names,
    required this.locale,
    required this.textDirection,
  });

  final List<RoutingRuleView> rules;
  final Map<String, String> labels;
  final double width;
  final TextScaler textScaler;
  final double scale;
  final bool showCheckboxes;
  final Map<int, RuleSupportState> support;
  final Map<int, VpnEngine> engines;
  final _RuleFiles files;
  final _RoutedTargetNames names;
  final Locale locale;
  final TextDirection textDirection;

  static const _rules = ListEquality<RoutingRuleView>();
  static const _labels = MapEquality<String, String>();
  static const _support = MapEquality<int, RuleSupportState>();
  static const _engines = MapEquality<int, VpnEngine>();

  @override
  bool operator ==(Object other) =>
      other is _RuleExtentInputs &&
      width == other.width &&
      scale == other.scale &&
      showCheckboxes == other.showCheckboxes &&
      locale == other.locale &&
      textDirection == other.textDirection &&
      textScaler == other.textScaler &&
      names == other.names &&
      files == other.files &&
      _rules.equals(rules, other.rules) &&
      _labels.equals(labels, other.labels) &&
      _support.equals(support, other.support) &&
      _engines.equals(engines, other.engines);

  @override
  int get hashCode => Object.hash(
    width,
    scale,
    showCheckboxes,
    locale,
    textDirection,
    textScaler,
    names,
    files,
    _rules.hash(rules),
    _labels.hash(labels),
    _support.hash(support),
    _engines.hash(engines),
  );
}

/// Sizes [RuleRow.measureHeight] has already laid out.
///
/// The rules list forces each row to the height [RuleRow.measureHeight]
/// returned, so a change to [RuleRow] that [RuleRow.measureHeight] does not
/// copy overflows the row. `rule_row_height_test` holds the two together.
class RuleRowHeightCache {
  final _sizes = <(String, double, TextScaler, TextStyle, int?), Size>{};

  Size measure(
    String text,
    TextStyle style, {
    required double maxWidth,
    required TextScaler textScaler,
    required TextDirection textDirection,
    int? maxLines,
  }) {
    final key = (text, maxWidth, textScaler, style, maxLines);
    final cached = _sizes[key];
    if (cached != null) return cached;
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: textDirection,
      textScaler: textScaler,
      maxLines: maxLines,
    )..layout(maxWidth: maxWidth);
    final size = painter.size;
    painter.dispose();
    _sizes[key] = size;
    return size;
  }

  void clear() => _sizes.clear();
}

/// A rule of the table. Desktop: a 32 line on no fill, the checkbox, the type,
/// the value and the outcome in its accent. Phone: a `surface2` row from 40 with
/// the type in a 72 column. A rule the engine does not carry is dimmed and says
/// why under the row; an invalid one has a `danger` ring and its reason.
class RuleRow extends ConsumerWidget {
  const RuleRow({
    required this.view,
    required this.support,
    required this.engine,
    this.file,
    required this.checked,
    required this.showCheckbox,
    required this.onToggle,
    required this.onLongPress,
    required this.onTap,
    required this.onDelete,
    required this.onEdit,
    this.appLabel,
    super.key,
  });

  /// The installed name of an app rule, from the list's one label read. Null
  /// shows the package: the lookup has not answered, or the app is not
  /// installed.
  final String? appLabel;

  static const kindColumn = 72.0;
  static const _desktopLineOffset = 4.0;
  static const _desktopMinLineHeight = 24.0;
  static const _touchMinLineHeight = 32.0;
  static const _appIconSize = 16.0;
  static const _desktopOutcomeMaxWidth = 200.0;
  static const _touchOutcomeMaxWidth = 128.0;
  static const _checkboxReasonIndent = 24.0;

  /// Measures the height [RuleRow] lays out to inside [availableWidth], using
  /// the same text styles, column widths, paddings and left-out reason line.
  static double measureHeight({
    required BuildContext context,
    required RoutingRuleView view,
    required RuleSupportState support,
    required VpnEngine? engine,
    GeoFileWait? file,
    required bool showCheckbox,
    required double availableWidth,
    String? appLabel,
    List<ProviderWithServers> providers = const [],
    LinkParseResult Function(String) parse = parseLink,
    RuleRowHeightCache? cache,
  }) {
    final tokens = context.tokens;
    final t = context.t;
    final desktopScope = context.shellMode.isDesktopScope;
    final scale = tokens.metrics.scale;
    final textScaler = MediaQuery.textScalerOf(context);
    final textDirection = Directionality.of(context);
    final defaultStyle = DefaultTextStyle.of(context).style;
    final codeStyle = defaultStyle.merge(tokens.typography.codeS);
    final bodyStyle = defaultStyle.merge(tokens.typography.bodyS);
    final rule = view.rule;

    Size measureText(
      String text,
      TextStyle style,
      double maxWidth, {
      int? maxLines,
    }) {
      if (cache != null) {
        return cache.measure(
          text,
          style,
          maxWidth: maxWidth,
          textScaler: textScaler,
          textDirection: textDirection,
          maxLines: maxLines,
        );
      }
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: textDirection,
        textScaler: textScaler,
        maxLines: maxLines,
      )..layout(maxWidth: maxWidth);
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final horizontalPadding =
        (desktopScope ? tokens.metrics.spacingXs : tokens.metrics.spacingSm) *
        2;
    final verticalPadding = tokens.metrics.spacing2xs * 2;
    final innerWidth = math.max(0.0, availableWidth - horizontalPadding);
    final rowGap = tokens.metrics.spacingXs;
    final lineOffset = desktopScope ? _desktopLineOffset * scale : 0.0;

    final checkboxWidth = showCheckbox ? GlitchCheckbox.boxSize * scale : 0.0;
    final checkboxHeight =
        showCheckbox ? lineOffset + GlitchCheckbox.boxSize * scale : 0.0;

    final tagWidth = kindColumn * scale;
    final tagHeight =
        desktopScope
            ? tokens.metrics.controlCompact
            : measureText(
              ruleKindLabel(t, rule.kind),
              codeStyle,
              tagWidth,
            ).height;

    final actionsWidth =
        desktopScope ? 2 * tokens.metrics.iconButtonDense : 0.0;
    final actionsHeight = desktopScope ? tokens.metrics.iconButtonDense : 0.0;

    final routed = rule.outcome == RuleOutcome.route ? view.target : null;
    final double outcomeWidth;
    final double outcomeHeight;
    if (routed != null) {
      final maxOutcomeWidth =
          (desktopScope ? _desktopOutcomeMaxWidth : _touchOutcomeMaxWidth) *
          scale;
      final parts = targetParts(t, providers, routed, parse: parse);
      final partRowHeight = math.max(
        CountryFlag.rowHeight * scale,
        measureText(' ', codeStyle, double.infinity, maxLines: 1).height,
      );
      if (routed.kind != RuleTargetKind.chain) {
        final part = parts.single;
        final iconWidth =
            (part.isMissing || part.isGroup
                ? CountryFlag.rowGlyphSize
                : CountryFlag.rowWidth) *
            scale;
        final labelWidth =
            measureText(
              part.text,
              codeStyle,
              double.infinity,
              maxLines: 1,
            ).width;
        outcomeWidth = math.min(
          maxOutcomeWidth,
          iconWidth + tokens.metrics.spacing2xs + labelWidth,
        );
        outcomeHeight = lineOffset + partRowHeight;
      } else {
        var widest = 0.0;
        for (final (index, part) in parts.indexed) {
          final numberWidth =
              measureText(
                '${index + 1}',
                codeStyle,
                double.infinity,
                maxLines: 1,
              ).width;
          final iconWidth =
              (part.isMissing || part.isGroup
                  ? CountryFlag.rowGlyphSize
                  : CountryFlag.rowWidth) *
              scale;
          final labelWidth =
              measureText(
                part.text,
                codeStyle,
                double.infinity,
                maxLines: 1,
              ).width;
          final rowWidth = math.min(
            maxOutcomeWidth,
            numberWidth +
                tokens.metrics.spacing2xs +
                iconWidth +
                tokens.metrics.spacing2xs +
                labelWidth,
          );
          if (rowWidth > widest) widest = rowWidth;
        }
        outcomeWidth = widest;
        outcomeHeight = lineOffset + parts.length * partRowHeight;
      }
    } else {
      final outcomeSize = measureText(
        ruleOutcomeLabel(t, rule.outcome),
        codeStyle,
        double.infinity,
      );
      outcomeWidth = outcomeSize.width;
      outcomeHeight = lineOffset + outcomeSize.height;
    }

    final childCount = 3 + (showCheckbox ? 1 : 0) + (desktopScope ? 2 : 0);
    final valueColumnWidth = math.max(
      0.0,
      innerWidth -
          checkboxWidth -
          tagWidth -
          outcomeWidth -
          actionsWidth -
          rowGap * (childCount - 1),
    );
    final shownValue =
        rule.kind == RuleKind.app ? (appLabel ?? rule.value) : rule.value;
    final valueTextWidth =
        rule.kind == RuleKind.app
            ? math.max(
              0.0,
              valueColumnWidth -
                  _appIconSize * scale -
                  tokens.metrics.spacingXs,
            )
            : valueColumnWidth;
    final valueTextHeight =
        measureText(shownValue, codeStyle, valueTextWidth).height;
    final valueHeight =
        lineOffset +
        (rule.kind == RuleKind.app
            ? math.max(_appIconSize * scale, valueTextHeight)
            : valueTextHeight);

    final lineHeight = math.max(
      math.max(checkboxHeight, tagHeight),
      math.max(valueHeight, math.max(outcomeHeight, actionsHeight)),
    );
    final minLineHeight =
        (desktopScope ? _desktopMinLineHeight : _touchMinLineHeight) * scale;
    final topHeight = math.max(minLineHeight, lineHeight);

    final reason = _ruleRowReason(
      file: file,
      t: t,
      view: view,
      support: support,
      engine: engine,
    );
    final note = reason ?? (file == null ? null : geoFileWaitText(t, file));
    final reasonHeight =
        note == null
            ? 0.0
            : measureText(
                  note,
                  bodyStyle,
                  math.max(
                    0.0,
                    innerWidth -
                        (kindColumn +
                                (showCheckbox ? _checkboxReasonIndent : 0)) *
                            scale,
                  ),
                ).height +
                tokens.metrics.spacing2xs;

    return verticalPadding + topHeight + reasonHeight;
  }

  final RoutingRuleView view;
  final RuleSupportState support;

  /// The engine that judged the rule; names who ignores it.
  final VpnEngine? engine;

  /// The geo file the rule waits for, said under the row where a reason for
  /// leaving it out would stand, the row neither dimmed nor ringed.
  final GeoFileWait? file;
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
    final desktopScope = context.shellMode.isDesktopScope;
    final rule = view.rule;
    final scale = tokens.metrics.scale;
    final shownValue =
        rule.kind == RuleKind.app ? (appLabel ?? rule.value) : rule.value;
    final targetGone = _isTargetMissing(view, support);
    final file = this.file;
    final dimmed =
        support != RuleSupportState.supported &&
        support != RuleSupportState.targetMissing;
    final reason = _ruleRowReason(
      file: file,
      t: t,
      view: view,
      support: support,
      engine: engine,
    );
    final note = reason ?? (file == null ? null : geoFileWaitText(t, file));

    final tag = SizedBox(
      width: kindColumn * scale,
      child:
          desktopScope
              ? _KindChip(label: ruleKindLabel(t, rule.kind), selected: checked)
              : Text(
                ruleKindLabel(t, rule.kind),
                style: tokens.typography.codeS.copyWith(color: colors.mutedFg),
              ),
    );
    // The desktop's 24 chip and 16 text share a centre line on the first line.
    final lineOffset = desktopScope ? _desktopLineOffset * scale : 0.0;
    final valueText = Text(
      shownValue,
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
                      size: _appIconSize,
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
                  maxWidth:
                      (desktopScope
                          ? _desktopOutcomeMaxWidth
                          : _touchOutcomeMaxWidth) *
                      scale,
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
        if (desktopScope)
          GlitchButton.icon(
            icon: tokens.icons.rename,
            semanticLabel: t.common.edit,
            dense: true,
            glyphSize: 12,
            onPressed: onEdit,
          ),
        if (desktopScope)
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
          desktopScope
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
            constraints: BoxConstraints(
              minHeight:
                  (desktopScope ? _desktopMinLineHeight : _touchMinLineHeight) *
                  scale,
            ),
            child: Align(alignment: Alignment.centerLeft, child: line),
          ),
          if (note case final text?)
            Padding(
              padding: EdgeInsets.only(
                left:
                    (kindColumn + (showCheckbox ? _checkboxReasonIndent : 0)) *
                    scale,
                bottom: tokens.metrics.spacing2xs,
              ),
              child: Text(
                text,
                style: tokens.typography.bodyS.copyWith(
                  color:
                      view.isInvalid || targetGone
                          ? colors.dangerFg
                          : reason == null && file != null
                          ? geoFileWaitColor(context, file)
                          : colors.mutedFg,
                ),
              ),
            ),
        ],
      ),
    );

    final surface = GlitchSurface(
      calm: desktopScope ? colors.bg : colors.surface2,
      hovered: desktopScope ? colors.surface2 : colors.surface3,
      pressed: desktopScope ? colors.surface3 : colors.border,
      selected: checked,
      ring: view.isInvalid || targetGone ? colors.danger : null,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(
              desktopScope
                  ? tokens.metrics.roundControl
                  : tokens.metrics.roundCard,
            ),
          ),
      child: body,
    );

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onLongPress: desktopScope ? null : onLongPress,
      child: Opacity(
        opacity: dimmed ? 0.4 : 1,
        // The row holds Edit and Delete, so its tick is said on a node of its
        // own round the surface and not by [ControlSemantics].
        child: Semantics(
          container: true,
          checked: showCheckbox ? checked : null,
          child: surface,
        ),
      ),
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

/// The rules as text (K16): one editor for the group, a line per rule in list
/// order, saved with Save and put back by Cancel.
class _RulesText extends ConsumerStatefulWidget {
  const _RulesText({
    required this.group,
    required this.onDraft,
    this.draft,
    super.key,
  });

  final RoutingGroupView group;

  /// Text held while Table is showing. Opening Text shows it again.
  final String? draft;

  /// [text] is null when the field matches the group's saved rules.
  final void Function(int groupId, String? text) onDraft;

  @override
  ConsumerState<_RulesText> createState() => _RulesTextState();
}

class _RulesTextState extends ConsumerState<_RulesText>
    with WidgetsBindingObserver {
  /// One parse of the whole text for a run of keystrokes.
  static const _parseDelay = Duration(milliseconds: 250);

  late final TextEditingController _controller;
  final _focus = FocusNode();
  final _actionsKey = GlobalKey();
  late String _savedText;
  late String _handledText;
  late String _parsedText;
  late RulesTextResult _parsed;
  Timer? _parseTimer;

  List<RoutingRule> get _rules => [
    for (final view in widget.group.rules) view.rule,
  ];

  @override
  void initState() {
    super.initState();
    _savedText = rulesToText(_rules);
    final initial = widget.draft ?? _savedText;
    _controller = TextEditingController(text: initial);
    _apply(initial);
    _handledText = initial;
    _controller.addListener(_onEdited);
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
    if (_sameRules(oldWidget.group.rules, widget.group.rules)) return;
    final text = rulesToText(_rules);
    if (text == _savedText) return;
    _savedText = text;
    _replace(text);
  }

  void _apply(String text) {
    _parsedText = text;
    _parsed = parseRulesText(text);
  }

  void _replace(String text) {
    _apply(text);
    _handledText = text;
    _parseTimer?.cancel();
    if (_controller.text != text) _controller.text = text;
  }

  void _publishDraft() {
    final text = _controller.text;
    widget.onDraft(widget.group.id, text == _savedText ? null : text);
  }

  void _onEdited() {
    final text = _controller.text;
    if (text == _handledText) return;
    _handledText = text;
    _publishDraft();
    _parseTimer?.cancel();
    if (text == _parsedText) return;
    _parseTimer = Timer(_parseDelay, () {
      if (!mounted || _controller.text != text) return;
      setState(() => _apply(text));
    });
  }

  void _cancel() => _controller.text = _savedText;

  Future<void> _save() async {
    final parsed = parseRulesText(_controller.text);
    _parseTimer?.cancel();
    if (parsed.invalid.isNotEmpty) {
      setState(() => _apply(_controller.text));
      return;
    }
    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(routingControllerProvider.notifier)
        .replaceGroupRules(widget.group.id, [
          for (final line in parsed.rules)
            RuleSpec(kind: line.kind, value: line.value, outcome: line.outcome),
        ]);
    report(result);
  }

  @override
  void dispose() {
    _parseTimer?.cancel();
    _publishDraft();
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
    final invalid = _parsed.invalid;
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

/// Whether the rule blocks what it matches for want of its target. One left out
/// for want of its file blocks nothing.
bool _isTargetMissing(RoutingRuleView view, RuleSupportState support) =>
    view.rule.outcome == RuleOutcome.route &&
    support != RuleSupportState.geoFileMissing &&
    (support == RuleSupportState.targetMissing ||
        (view.target?.isMissing ?? false));

String? _ruleRowReason({
  required GeoFileWait? file,
  required Translations t,
  required RoutingRuleView view,
  required RuleSupportState support,
  required VpnEngine? engine,
}) {
  final rule = view.rule;
  final targetGone = _isTargetMissing(view, support);
  final isChain =
      rule.outcome == RuleOutcome.route &&
      view.target?.kind == RuleTargetKind.chain;
  return switch ((view.isInvalid, support)) {
    _ when view.isMalformed => t.settings.routing.invalid.other,
    (true, _) =>
      rule.kind == RuleKind.geoip
          ? t.settings.routing.invalid.geoip
          : t.settings.routing.invalid.geosite,
    _ when targetGone => missingTargetReason(
      t,
      view.target ?? const RouteTarget.server(serverId: null, name: ''),
    ),
    (_, RuleSupportState.geoFileMissing) when file is GeoFileFailed => null,
    (_, RuleSupportState.geoFileMissing) =>
      t.settings.routing.entryLeftOut.geoMissing,
    (_, RuleSupportState.requiresTunnel) =>
      t.settings.routing.entryLeftOut.proxy,
    (_, RuleSupportState.notCarried)
        when rule.outcome != RuleOutcome.route &&
            defaultRoutingPlatform() == RoutingPlatform.android =>
      t.settings.routing.entryLeftOut.android,
    (_, RuleSupportState.notCarried) when engine != null && isChain => t
        .settings
        .routing
        .entryLeftOut
        .chainEngine(engine: engineName(engine)),
    (_, RuleSupportState.notCarried) when engine != null => t
        .settings
        .routing
        .entryLeftOut
        .engine(engine: engineName(engine)),
    _ => null,
  };
}

bool _sameRules(List<RoutingRuleView> before, List<RoutingRuleView> after) {
  if (identical(before, after)) return true;
  if (before.length != after.length) return false;
  for (var index = 0; index < before.length; index++) {
    final left = before[index].rule;
    final right = after[index].rule;
    if (left.id != right.id ||
        left.kind != right.kind ||
        left.value != right.value ||
        left.outcome != right.outcome) {
      return false;
    }
  }
  return true;
}
