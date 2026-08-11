// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_expandable_card.dart';
import '../../../core/ui/glitch_icon_button.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/glitch_toggle.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/retry_card.dart';
import '../../../core/ui/surface_stroke.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/settings_repository.dart';
import '../../../data/repositories/store_failure.dart';
import '../../../data/sources/rule_text.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';
import '../application/routing_notifier.dart';
import '../application/rule_draft_controller.dart';
import '../application/rule_view_mode_controller.dart';
import 'app_picker_sheet.dart';
import 'geo_settings_section.dart';

/// The design labels the address matcher `ip/cidr` and shows every kind and
/// outcome as words, so the enum name never reaches the screen directly.
String _kindLabel(Translations t, RuleKind kind) {
  final labels = t.settings.routing.ruleKind;
  return switch (kind) {
    RuleKind.domain => labels.domain,
    RuleKind.full => labels.full,
    RuleKind.keyword => labels.keyword,
    RuleKind.regexp => labels.regexp,
    RuleKind.geosite => labels.geosite,
    RuleKind.geoip => labels.geoip,
    RuleKind.app => labels.app,
    RuleKind.process => labels.process,
    RuleKind.ip => labels.ip,
  };
}

String _outcomeLabel(Translations t, RuleOutcome outcome) {
  final labels = t.settings.routing.ruleOutcome;
  return switch (outcome) {
    RuleOutcome.proxy => labels.proxy,
    RuleOutcome.direct => labels.direct,
    RuleOutcome.reject => labels.reject,
  };
}

/// The text view heads its reject section `block` rather than `reject` — the
/// word the mock gives that box — while proxy and direct keep their names.
String _sectionLabel(Translations t, RuleOutcome outcome) {
  final labels = t.settings.routing;
  return switch (outcome) {
    RuleOutcome.proxy => labels.ruleOutcome.proxy,
    RuleOutcome.direct => labels.ruleOutcome.direct,
    RuleOutcome.reject => labels.textView.block,
  };
}

/// An `app` rule stores a package but the design shows the app's name, so it is
/// resolved through the installed-apps label map; a `process` rule already holds
/// the exe basename it displays, and every other kind shows its value verbatim.
/// An unresolved package falls back to the raw value.
String _entityDisplay(RoutingRule rule, Map<String, String> appLabels) =>
    rule.kind == RuleKind.app
        ? (appLabels[rule.value] ?? rule.value)
        : rule.value;

/// The body of the settings Routing card: the catch-all default, the override
/// switch and the rule groups. It sits inside [GlitchExpandableCard], which
/// paints the surface — so this is a plain column, not another bordered panel.
class RoutingCardBody extends ConsumerWidget {
  const RoutingCardBody({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final routing = ref.watch(routingControllerProvider);
    final preferences = ref.watch(preferencesProvider);

    Widget retry(Object error) => RetryCard(
      title: translations.storeFailure.title,
      message: storeFailureOf(error).localized(translations),
      actionLabel: translations.storeFailure.retry,
      onRetry: () => ref.invalidate(appDatabaseProvider),
    );

    return switch ((routing, preferences)) {
      (AsyncValue(:final error?), _) => retry(error),
      (_, AsyncValue(:final error?)) => retry(error),
      (AsyncValue(value: final state?), AsyncValue(value: final prefs?)) =>
        _Body(state: state, preferences: prefs),
      _ => Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingLg),
        child: const Center(child: GlitchLoader()),
      ),
    };
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.state, required this.preferences});

  final RoutingState state;
  final AppPreferences preferences;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;
    final gap = tokens.metrics.spacingLg;
    final providerGroups = state.providerGroups;

    final sections = <Widget>[
      _CatchAllRow(catchAll: preferences.catchAll),
      _OverrideRow(value: preferences.overrideProviderRules),
      if (state.userGroup case final userGroup?)
        _GroupCard(group: userGroup, title: labels.userRules, editable: true),
      if (providerGroups.isNotEmpty) ...[
        _MutedLabel(labels.providerRules),
        for (final group in providerGroups)
          _GroupCard(
            group: group,
            title: group.providerName ?? labels.userRules,
            editable: false,
          ),
      ],
      _ApplyNote(labels.applyOnConnect),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, section) in sections.indexed) ...[
          if (index > 0) SizedBox(height: gap),
          section,
        ],
      ],
    );
  }
}

/// The default outcome for traffic no rule matches: `proxy` (proxy-all) or
/// `direct` (direct-all), chosen with the two-segment selector on the right.
class _CatchAllRow extends ConsumerWidget {
  const _CatchAllRow({required this.catchAll});

  final CatchAll catchAll;

  Future<void> _select(
    BuildContext context,
    WidgetRef ref,
    CatchAll value,
  ) async {
    final report = repositoryFailureReporter(context);
    report(await ref.read(settingsRepositoryProvider).setCatchAll(value));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing.catchAll;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: _TitleBlock(
            title: labels.title,
            description: labels.description,
          ),
        ),
        SizedBox(width: tokens.metrics.spacingSm),
        _CatchAllSelector(
          catchAll: catchAll,
          onSelect: (value) => _select(context, ref, value),
        ),
      ],
    );
  }
}

class _CatchAllSelector extends StatelessWidget {
  const _CatchAllSelector({required this.catchAll, required this.onSelect});

  final CatchAll catchAll;
  final ValueChanged<CatchAll> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.routing.ruleOutcome;
    final round = Radius.circular(tokens.metrics.roundXs);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Segment(
          label: labels.direct,
          selected: catchAll == CatchAll.directAll,
          selectedFill: colors.accentBlue,
          calmFill: colors.accentBgBlue,
          radius: BorderRadius.horizontal(left: round),
          onTap: () => onSelect(CatchAll.directAll),
        ),
        _Segment(
          label: labels.proxy,
          selected: catchAll == CatchAll.proxyAll,
          selectedFill: colors.accentGreen,
          calmFill: colors.accentBgGreen,
          radius: BorderRadius.horizontal(right: round),
          onTap: () => onSelect(CatchAll.proxyAll),
        ),
      ],
    );
  }
}

/// One end of a segmented selector. Its fill sits off the surface ladder — a
/// solid accent when chosen, its tint otherwise — so it names all three rungs
/// itself and holds them, the mark being the fill rather than a hover step.
class _Segment extends StatelessWidget {
  const _Segment({
    required this.label,
    required this.selected,
    required this.selectedFill,
    required this.calmFill,
    required this.radius,
    required this.onTap,
    this.enabled = true,
  });

  static const _padV = 4.0;

  final String label;
  final bool selected;
  final Color selectedFill;
  final Color calmFill;
  final BorderRadius radius;
  final VoidCallback onTap;

  /// A segment the current kind forbids — `reject` under an `app` rule — holds
  /// its calm tint but stops answering and drops its label to muted.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final fill = selected ? selectedFill : calmFill;
    final textColor =
        !enabled
            ? colors.mutedFg
            : selected
            ? colors.surface
            : colors.fg;

    return GlitchSurface(
      calm: fill,
      hovered: fill,
      pressed: fill,
      enabled: enabled,
      onTap: onTap,
      decoration:
          (resolved, _) => BoxDecoration(color: resolved, borderRadius: radius),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.metrics.spacingXs,
          vertical: _padV * tokens.metrics.scale,
        ),
        child: Text(
          label,
          style: tokens.typography.header6.copyWith(color: textColor),
        ),
      ),
    );
  }
}

/// Whether the user's rules merge into the active provider's group. The whole
/// row is the tap target; the checkbox only draws the value.
class _OverrideRow extends ConsumerWidget {
  const _OverrideRow({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.routing.overrideGroup;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () async {
        final report = repositoryFailureReporter(context);
        report(
          await ref
              .read(settingsRepositoryProvider)
              .setOverrideProviderRules(!value),
        );
      },
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  labels.title,
                  style: tokens.typography.header6.copyWith(color: colors.fg),
                ),
                SizedBox(height: tokens.metrics.spacingXs),
                Text(
                  labels.description,
                  style: tokens.typography.plainXs.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
                Text(
                  labels.exception,
                  style: tokens.typography.plainXs.copyWith(
                    color: colors.accentYellow,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: tokens.metrics.spacingSm),
          GlitchCheckbox(value: value),
        ],
      ),
    );
  }
}

class _TitleBlock extends StatelessWidget {
  const _TitleBlock({required this.title, required this.description});

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: tokens.typography.header6.copyWith(color: colors.fg),
        ),
        SizedBox(height: tokens.metrics.spacingXs),
        Text(
          description,
          style: tokens.typography.plainXs.copyWith(color: colors.mutedFg),
        ),
      ],
    );
  }
}

/// A rule group as a collapsible, `bg`-filled card. The header carries the
/// expand gesture and the whole card lightens with it; the enable toggle inside
/// is its own target so tapping it flips the group without collapsing it.
class _GroupCard extends ConsumerStatefulWidget {
  const _GroupCard({
    required this.group,
    required this.title,
    required this.editable,
  });

  final RoutingGroupView group;
  final String title;

  /// The user's own group is editable — a rule can be deleted and one added.
  /// A delivered group is read-only; only its enable switch answers.
  final bool editable;

  static const headerControlBox = 40.0;
  static const chevronSize = 12.0;
  static const countBadgeSize = 24.0;
  static const headerPadV = 4.0;

  /// The design dims the whole rule-list body to 80% against the full-opacity
  /// header. No token names it — it is a per-component treatment.
  static const bodyOpacity = 0.8;

  @override
  ConsumerState<_GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends ConsumerState<_GroupCard> {
  bool _expanded = true;

  Future<void> _toggleEnabled() async {
    final report = repositoryFailureReporter(context);
    report(
      await ref
          .read(routingControllerProvider.notifier)
          .setGroupEnabled(widget.group.id, enabled: !widget.group.enabled),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final group = widget.group;

    return GlitchSurface(
      calm: colors.bg,
      decoration:
          (fill, surfaceState) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
            border: Border.all(
              color: surfaceStroke(colors, surfaceState),
              width: scale,
            ),
          ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GlitchSurfaceTarget(
            onTap: () => setState(() => _expanded = !_expanded),
            child: _GroupHeader(
              title: widget.title,
              count: group.rules.length,
              expanded: _expanded,
              enabled: group.enabled,
              onToggleEnabled: _toggleEnabled,
            ),
          ),
          if (_expanded) ...[
            Divider(height: scale, thickness: scale, color: colors.border),
            Opacity(
              opacity: _GroupCard.bodyOpacity,
              child: _GroupBody(group: group, editable: widget.editable),
            ),
          ],
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.title,
    required this.count,
    required this.expanded,
    required this.enabled,
    required this.onToggleEnabled,
  });

  final String title;
  final int count;
  final bool expanded;
  final bool enabled;
  final VoidCallback onToggleEnabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        tokens.metrics.spacingXs,
        _GroupCard.headerPadV * tokens.metrics.scale,
        tokens.metrics.spacingSm,
        _GroupCard.headerPadV * tokens.metrics.scale,
      ),
      child: Row(
        children: [
          GlyphSlot(
            icon: expanded ? tokens.icons.chevronDown : tokens.icons.expand,
            size: _GroupCard.chevronSize,
            box: _GroupCard.headerControlBox,
            color: colors.fg,
          ),
          SizedBox(width: tokens.metrics.spacingSm),
          Expanded(
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.header6.copyWith(color: colors.fg),
                  ),
                ),
                SizedBox(width: tokens.metrics.spacingSm),
                _CountBadge(count),
              ],
            ),
          ),
          SizedBox(width: tokens.metrics.spacingSm),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggleEnabled,
            child: GlitchToggle(value: enabled),
          ),
        ],
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final size = _GroupCard.countBadgeSize * tokens.metrics.scale;

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surface3,
        borderRadius: BorderRadius.circular(tokens.metrics.roundXs),
      ),
      child: Text(
        '$count',
        style: tokens.typography.header6.copyWith(color: colors.fg),
      ),
    );
  }
}

/// A group's expanded body: the geo sources, the list↔text toggle, and the
/// rules themselves — the row list or the three outcome text boxes, chosen by
/// the per-group [ruleViewModeControllerProvider]. The geo section and the
/// toggle are shared across both views; only the portion under the `rules`
/// label swaps.
class _GroupBody extends ConsumerWidget {
  const _GroupBody({required this.group, required this.editable});

  final RoutingGroupView group;
  final bool editable;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;
    final mode = ref.watch(ruleViewModeControllerProvider(group.id));

    return Padding(
      padding: EdgeInsets.all(tokens.metrics.spacingXs),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GeoSettingsSection(
            groupId: group.id,
            geoipUrl: group.group.geoipUrl,
            geositeUrl: group.group.geositeUrl,
            editable: editable,
          ),
          SizedBox(height: tokens.metrics.spacingSm),
          Align(
            alignment: Alignment.centerLeft,
            child: _ViewModeToggle(mode: mode, groupId: group.id),
          ),
          SizedBox(height: tokens.metrics.spacingSm),
          _MutedLabel(labels.rulesLabel),
          switch (mode) {
            RuleViewMode.list => _RuleListView(
              group: group,
              editable: editable,
            ),
            RuleViewMode.text => _RuleTextView(
              group: group,
              editable: editable,
            ),
          },
        ],
      ),
    );
  }
}

/// The `plain-text ↔ table` toggler: a small bordered icon button that swaps a
/// group between its row list and its outcome text boxes. It shows the view it
/// offers — the edit-note glyph in list mode, the grid in text mode.
class _ViewModeToggle extends ConsumerWidget {
  const _ViewModeToggle({required this.mode, required this.groupId});

  static const box = 40.0;
  static const glyphSize = 16.0;

  final RuleViewMode mode;
  final int groupId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icons = context.tokens.icons;

    return GlitchIconButton(
      icon: mode == RuleViewMode.list ? icons.rulesAsText : icons.rulesAsList,
      size: box,
      iconSize: glyphSize,
      onPressed:
          () =>
              ref
                  .read(ruleViewModeControllerProvider(groupId).notifier)
                  .toggle(),
    );
  }
}

/// The rules as the calm row list. Only the user's own group is [editable]: it
/// reads the single open [RuleDraft] so the row being edited — or the add row,
/// for a new rule — renders inline in place of its calm form, while the list
/// itself keeps rebuilding from the database.
class _RuleListView extends ConsumerWidget {
  const _RuleListView({required this.group, required this.editable});

  final RoutingGroupView group;
  final bool editable;

  Future<void> _delete(BuildContext context, WidgetRef ref, int ruleId) async {
    final report = repositoryFailureReporter(context);
    report(
      await ref.read(routingControllerProvider.notifier).deleteRule(ruleId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;
    final gap = tokens.metrics.spacingSm;
    final draft = editable ? ref.watch(ruleDraftControllerProvider) : null;
    final draftNotifier = ref.read(ruleDraftControllerProvider.notifier);
    final appLabels =
        ref.watch(installedAppLabelsProvider).value ?? const <String, String>{};

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (group.rules.isEmpty && !(draft?.isNew ?? false))
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.metrics.spacingXs),
            child: Text(
              labels.noRules,
              style: tokens.typography.plainXs.copyWith(
                color: tokens.colors.mutedFg,
              ),
            ),
          ),
        for (final rule in group.rules) ...[
          SizedBox(height: gap),
          if (draft != null && draft.editingRuleId == rule.rule.id)
            _RuleEditRow(draft: draft, groupId: group.id)
          else
            _RuleRow(
              view: rule,
              displayValue: _entityDisplay(rule.rule, appLabels),
              onEdit:
                  editable ? () => draftNotifier.startEdit(rule.rule) : null,
              onDelete:
                  editable ? () => _delete(context, ref, rule.rule.id) : null,
            ),
        ],
        if (editable) ...[
          SizedBox(height: gap),
          if (draft?.isNew ?? false)
            _RuleEditRow(draft: draft!, groupId: group.id)
          else
            _AddRuleRow(label: labels.addRule, onTap: draftNotifier.startNew),
        ],
      ],
    );
  }
}

/// The rules as three outcome text boxes — direct, proxy, block. The user's own
/// group edits them; a delivered group shows them read-only. The direct box
/// opens by default, as the mock draws it.
class _RuleTextView extends StatelessWidget {
  const _RuleTextView({required this.group, required this.editable});

  static const _order = [
    RuleOutcome.direct,
    RuleOutcome.proxy,
    RuleOutcome.reject,
  ];

  final RoutingGroupView group;
  final bool editable;

  @override
  Widget build(BuildContext context) {
    final gap = context.tokens.metrics.spacingSm;
    final rules = [for (final view in group.rules) view.rule];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final outcome in _order) ...[
          SizedBox(height: gap),
          _RuleTextSection(
            outcome: outcome,
            seed: rulesToText(rules, outcome),
            editable: editable,
            initiallyExpanded: outcome == RuleOutcome.direct,
          ),
        ],
      ],
    );
  }
}

/// One outcome's text box: a collapsible `surface` card whose header carries the
/// outcome name and a chevron — a left arrow closed, a down arrow open, the same
/// quarter-turn idiom the group cards use — over the editable (or read-only)
/// lines.
class _RuleTextSection extends StatefulWidget {
  const _RuleTextSection({
    required this.outcome,
    required this.seed,
    required this.editable,
    required this.initiallyExpanded,
  });

  static const chevronSize = 12.0;
  static const chevronBox = 24.0;

  final RuleOutcome outcome;
  final String seed;
  final bool editable;
  final bool initiallyExpanded;

  @override
  State<_RuleTextSection> createState() => _RuleTextSectionState();
}

class _RuleTextSectionState extends State<_RuleTextSection> {
  late bool _expanded = widget.initiallyExpanded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return GlitchSurface(
      calm: colors.surface,
      decoration:
          (fill, state) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
            border: Border.all(
              color: surfaceStroke(colors, state),
              width: scale,
            ),
          ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.metrics.spacingSm,
          vertical: tokens.metrics.spacingXs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GlitchSurfaceTarget(
              onTap: () => setState(() => _expanded = !_expanded),
              child: _RuleTextHeader(
                outcome: widget.outcome,
                expanded: _expanded,
              ),
            ),
            AnimatedSize(
              duration: GlitchExpandableCard.expandDuration,
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child:
                  _expanded
                      ? Padding(
                        // The design leaves 10 between a section's header and
                        // its box — the same off-token gap the geo cards own.
                        padding: EdgeInsets.only(
                          top: GeoSettingsSection.gap * scale,
                        ),
                        child:
                            widget.editable
                                ? _RuleTextField(
                                  key: ValueKey(widget.seed),
                                  outcome: widget.outcome,
                                  seed: widget.seed,
                                )
                                : _RuleTextDisplay(text: widget.seed),
                      )
                      : const SizedBox(width: double.infinity),
            ),
          ],
        ),
      ),
    );
  }
}

class _RuleTextHeader extends StatelessWidget {
  const _RuleTextHeader({required this.outcome, required this.expanded});

  final RuleOutcome outcome;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Row(
      children: [
        Expanded(
          child: Text(
            _sectionLabel(context.t, outcome),
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.header5.copyWith(color: colors.fg),
          ),
        ),
        SizedBox(width: tokens.metrics.spacingSm),
        AnimatedRotation(
          turns: expanded ? 0 : 0.25,
          duration: GlitchExpandableCard.expandDuration,
          curve: Curves.easeOut,
          child: GlyphSlot(
            icon: tokens.icons.chevronDown,
            size: _RuleTextSection.chevronSize,
            box: _RuleTextSection.chevronBox,
            color: colors.fg,
          ),
        ),
      ],
    );
  }
}

/// The user group's editable text for one outcome. Like the geo url field it
/// owns its text and commits on losing focus — the box has no save control — so
/// a line the core would refuse comes back as a toast and the field keeps the
/// text for the user to fix rather than dropping it.
class _RuleTextField extends ConsumerStatefulWidget {
  const _RuleTextField({required this.outcome, required this.seed, super.key});

  final RuleOutcome outcome;
  final String seed;

  @override
  ConsumerState<_RuleTextField> createState() => _RuleTextFieldState();
}

class _RuleTextFieldState extends ConsumerState<_RuleTextField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.seed,
  );
  late final FocusNode _focus = FocusNode()..addListener(_onFocusChange);

  void _onFocusChange() {
    if (!_focus.hasFocus) _commit();
  }

  Future<void> _commit() async {
    final text = _controller.text;
    if (text == widget.seed) return;

    final translations = context.t;
    final toasts = GlitchToastMessenger.maybeOf(context);
    final report = repositoryFailureReporter(context);

    final parsed = parseRulesText(text, widget.outcome);
    if (parsed.invalid.isNotEmpty) {
      toasts?.show(
        type: GlitchToastType.danger,
        message: parsed.invalid.first.localized(translations),
      );
      return;
    }

    report(
      await ref
          .read(routingControllerProvider.notifier)
          .replaceUserRulesForOutcome(widget.outcome, [
            for (final line in parsed.rules) (line.kind, line.value),
          ]),
    );
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    OutlineInputBorder side(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(tokens.metrics.roundXs),
      borderSide: BorderSide(color: color, width: scale),
    );

    return TextField(
      controller: _controller,
      focusNode: _focus,
      style: tokens.typography.codeMedium.copyWith(color: colors.fg),
      cursorColor: colors.accentBlue,
      minLines: 1,
      maxLines: null,
      onTapOutside: (_) => _focus.unfocus(),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: colors.bg,
        contentPadding: EdgeInsets.symmetric(
          horizontal: tokens.metrics.spacingSm,
          vertical: tokens.metrics.spacingXs,
        ),
        border: side(colors.strongMuted),
        enabledBorder: side(colors.strongMuted),
        focusedBorder: side(colors.accentBlue),
      ),
    );
  }
}

/// A delivered group's outcome text: the same box, read-only, its lines in the
/// muted tone the read-only geo address uses.
class _RuleTextDisplay extends StatelessWidget {
  const _RuleTextDisplay({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(tokens.metrics.roundXs),
        border: Border.all(color: colors.strongMuted, width: scale),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.metrics.spacingSm,
          vertical: tokens.metrics.spacingXs,
        ),
        child: Text(
          text,
          style: tokens.typography.codeMedium.copyWith(color: colors.mutedFg),
        ),
      ),
    );
  }
}

/// A rule in its calm (or geo-invalid) form. In the user's group the content is
/// the tap target that opens the row for editing; the delete square sits beside
/// that target so a tap on it never also starts an edit.
class _RuleRow extends StatelessWidget {
  const _RuleRow({
    required this.view,
    required this.displayValue,
    this.onEdit,
    this.onDelete,
  });

  static const _typeWidth = 72.0;

  final RoutingRuleView view;

  /// The value as the design shows it: an `app` rule's package resolved to its
  /// name, everything else its stored value. Resolved by [_entityDisplay].
  final String displayValue;

  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  String? _reason(BuildContext context) {
    if (!view.isInvalid) return null;
    final labels = context.t.settings.routing.invalid;
    return switch (view.rule.kind) {
      RuleKind.geoip => labels.geoip,
      _ => labels.geosite,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final rule = view.rule;
    final reason = _reason(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
        border: Border.all(
          color: view.isInvalid ? colors.danger : colors.border,
          width: tokens.metrics.scale,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingSm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  // The rule component (2594:27224) draws only calm/edit/invalid
                  // — no hover or pressed variant — so the calm row stays a flat
                  // surface and opens the edit off a plain tap, unlike the add
                  // row and group card, which do climb the ladder.
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: onEdit,
                    child: Row(
                      children: [
                        SizedBox(
                          width: _typeWidth * tokens.metrics.scale,
                          child: Text(
                            _kindLabel(translations, rule.kind),
                            style: tokens.typography.labelSm.copyWith(
                              color: colors.fg,
                            ),
                          ),
                        ),
                        SizedBox(width: tokens.metrics.spacingSm),
                        Expanded(
                          child: Text(
                            displayValue,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.typography.labelXs.copyWith(
                              color: colors.fg,
                            ),
                          ),
                        ),
                        SizedBox(width: tokens.metrics.spacingSm),
                        _RuleOutBadge(rule.outcome),
                      ],
                    ),
                  ),
                ),
                if (onDelete case final onDelete?) ...[
                  SizedBox(width: tokens.metrics.spacingSm),
                  _CircleAction(
                    icon: tokens.icons.delete,
                    color: colors.accentPink,
                    fill: colors.accentBgPink,
                    onTap: onDelete,
                  ),
                ],
              ],
            ),
            if (reason case final reason?) ...[
              SizedBox(height: tokens.metrics.spacingXs),
              Text(
                reason,
                style: tokens.typography.plainXs.copyWith(color: colors.danger),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RuleOutBadge extends StatelessWidget {
  const _RuleOutBadge(this.outcome);

  static const _padV = 4.0;

  final RuleOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    final fill = switch (outcome) {
      RuleOutcome.proxy => colors.accentBgGreen,
      RuleOutcome.direct => colors.accentBgBlue,
      RuleOutcome.reject => colors.accentBgPink,
    };

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.metrics.spacingXs,
        vertical: _padV * tokens.metrics.scale,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(tokens.metrics.roundXs),
      ),
      child: Text(
        _outcomeLabel(context.t, outcome),
        style: tokens.typography.header6.copyWith(color: colors.fg),
      ),
    );
  }
}

/// The rounded action square the design gives a rule's delete: an accent-tinted
/// box painting its own fill, so it owns its states.
class _CircleAction extends StatelessWidget {
  const _CircleAction({
    required this.icon,
    required this.color,
    required this.fill,
    required this.onTap,
    this.enabled = true,
  });

  static const _box = 24.0;
  static const _glyph = 12.0;

  final IconData icon;
  final Color color;
  final Color fill;
  final VoidCallback onTap;

  /// The edit row's confirm holds this box but stays dark until the draft is
  /// valid; a disabled square keeps its fill and drops the glyph to muted.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return GlitchSurface(
      calm: fill,
      hovered: fill,
      pressed: fill,
      enabled: enabled,
      onTap: onTap,
      decoration:
          (resolved, surfaceState) => BoxDecoration(
            color: resolved,
            borderRadius: BorderRadius.circular(tokens.metrics.roundMd),
            border: Border.all(
              color: surfaceStroke(colors, surfaceState),
              width: tokens.metrics.scale,
            ),
          ),
      child: SizedBox(
        width: _box * tokens.metrics.scale,
        height: _box * tokens.metrics.scale,
        child: Center(
          child: GlyphSlot(
            icon: icon,
            size: _glyph,
            color: enabled ? color : colors.mutedFg,
          ),
        ),
      ),
    );
  }
}

class _AddRuleRow extends StatelessWidget {
  const _AddRuleRow({required this.label, required this.onTap});

  static const _glyph = 16.0;

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return GlitchSurface(
      calm: colors.surface,
      onTap: onTap,
      decoration:
          (fill, surfaceState) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
            border: Border.all(
              color: surfaceStroke(colors, surfaceState),
              width: tokens.metrics.scale,
            ),
          ),
      child: Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingSm),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GlyphSlot(icon: tokens.icons.add, size: _glyph, color: colors.fg),
            SizedBox(width: tokens.metrics.spacingXs),
            Text(
              label,
              style: tokens.typography.header6.copyWith(color: colors.fg),
            ),
          ],
        ),
      ),
    );
  }
}

/// The `rule` component's edit state: a kind dropdown and an entity field on
/// the first row, the outcome selector and cancel/confirm on the second. The
/// draft it draws lives in [RuleDraftController]; commit routes through the
/// [RoutingController] and closes the draft, and the list re-emits from the
/// database with the written rule in place.
class _RuleEditRow extends ConsumerWidget {
  const _RuleEditRow({required this.draft, required this.groupId});

  final RuleDraft draft;
  final int groupId;

  Future<void> _commit(BuildContext context, WidgetRef ref) async {
    final report = repositoryFailureReporter(context);
    final controller = ref.read(routingControllerProvider.notifier);
    final draftController = ref.read(ruleDraftControllerProvider.notifier);
    final value = draft.value.trim();

    final result =
        draft.isNew
            ? await controller.addRule(
              groupId: groupId,
              kind: draft.kind,
              value: value,
              outcome: draft.outcome,
            )
            : await controller.updateRule(
              draft.editingRuleId!,
              kind: draft.kind,
              value: value,
              outcome: draft.outcome,
            );

    report(result);
    if (result case Ok()) draftController.cancel();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final labels = context.t.settings.routing;
    final draftController = ref.read(ruleDraftControllerProvider.notifier);
    final offerable = ref.watch(offerableKindsProvider);
    final invalid = draft.isMalformed;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(tokens.metrics.roundSm),
        border: Border.all(
          color: invalid ? colors.danger : colors.border,
          width: scale,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: tokens.metrics.spacingSm,
          vertical: tokens.metrics.spacingXs,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // The dropdown sets the row's height; stretched under an
            // IntrinsicHeight, the entity field and the app/process seam fill it
            // so the two controls read as one row rather than the field sitting
            // short at its own minimum.
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _RuleTypeDropdown(
                    value: draft.kind,
                    options: offerable,
                    onSelected: draftController.setKind,
                  ),
                  SizedBox(width: tokens.metrics.spacingXs),
                  Expanded(
                    child:
                        draft.picksEntity
                            ? _RuleEntitySeam(
                              kind: draft.kind,
                              value: draft.value,
                            )
                            : _RuleEntityField(
                              key: ValueKey(draft.editingRuleId ?? -1),
                              initialValue: draft.value,
                              hint: labels.entityHint,
                              invalid: invalid,
                              onChanged: draftController.setValue,
                              onSubmitted: () {
                                if (draft.canCommit) _commit(context, ref);
                              },
                            ),
                  ),
                ],
              ),
            ),
            SizedBox(height: tokens.metrics.spacingSm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: _RuleOutSelector(
                    value: draft.outcome,
                    allowReject: draft.allowsReject,
                    onSelect: draftController.setOutcome,
                  ),
                ),
                SizedBox(width: tokens.metrics.spacingSm),
                _CancelConfirm(
                  onCancel: draftController.cancel,
                  onConfirm:
                      draft.canCommit ? () => _commit(context, ref) : null,
                ),
              ],
            ),
            if (invalid) ...[
              SizedBox(height: tokens.metrics.spacingXs),
              Text(
                labels.editInvalid,
                style: tokens.typography.plainXs.copyWith(color: colors.danger),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The `rule-type-dropdown`: a labelled trigger whose list of kinds hangs below
/// it as a [MenuAnchor] menu — Material's standard anchored popover. The
/// framework owns the anchoring, the tap-out barrier and the scroll, so the
/// menu fits itself to the screen instead of running off its bottom edge.
class _RuleTypeDropdown extends StatefulWidget {
  const _RuleTypeDropdown({
    required this.value,
    required this.options,
    required this.onSelected,
  });

  /// The trigger holds `min-w-107` in the design; the entity field beside it
  /// matches [fieldHeight] so the two controls read as one row.
  static const triggerMinWidth = 107.0;
  static const fieldHeight = 42.0;
  static const chevronSize = 8.0;

  /// The design draws the list at full height, which walks a long list off the
  /// screen bottom; the opened body caps at this many rows — measured against
  /// [_RuleTypeItem.rowHeight], the real laid-out row — and scrolls the rest.
  static const maxVisibleItems = 3.5;

  final RuleKind value;
  final List<RuleKind> options;
  final ValueChanged<RuleKind> onSelected;

  @override
  State<_RuleTypeDropdown> createState() => _RuleTypeDropdownState();
}

class _RuleTypeDropdownState extends State<_RuleTypeDropdown> {
  final _menuController = MenuController();
  final _triggerKey = GlobalKey();

  /// The opened menu is sized to the trigger so its body is never narrower than
  /// the control it drops from; measured off the laid-out trigger on open.
  double? _menuWidth;

  void _toggle() {
    if (_menuController.isOpen) {
      _menuController.close();
      return;
    }
    final box = _triggerKey.currentContext?.findRenderObject() as RenderBox?;
    setState(() => _menuWidth = box?.size.width);
    _menuController.open();
  }

  void _select(RuleKind kind) {
    _menuController.close();
    widget.onSelected(kind);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final radius = Radius.circular(tokens.metrics.roundXs);
    final width = _menuWidth ?? _RuleTypeDropdown.triggerMinWidth * scale;

    return MenuAnchor(
      controller: _menuController,
      // Pull the menu up onto the trigger's bottom edge so the two accent-blue
      // borders read as one continuous outline rather than a hairline seam.
      alignmentOffset: Offset(0, -scale),
      clipBehavior: Clip.antiAlias,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.bg),
        elevation: const WidgetStatePropertyAll(0),
        shadowColor: const WidgetStatePropertyAll(Colors.transparent),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        // The design sits every item flush to the accent-blue border, each
        // carrying its own divider, so the panel keeps no padding of its own.
        padding: const WidgetStatePropertyAll(EdgeInsets.zero),
        minimumSize: WidgetStatePropertyAll(Size(width, 0)),
        maximumSize: WidgetStatePropertyAll(
          Size(
            double.infinity,
            _RuleTypeItem.rowHeight * _RuleTypeDropdown.maxVisibleItems * scale,
          ),
        ),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              bottom: Radius.circular(tokens.metrics.roundSm),
            ),
            side: BorderSide(color: colors.accentBlue, width: scale),
          ),
        ),
      ),
      menuChildren: [
        for (final (index, kind) in widget.options.indexed)
          SizedBox(
            width: width,
            child: _RuleTypeItem(
              kind: kind,
              selected: kind == widget.value,
              showDivider: index < widget.options.length - 1,
              onTap: () => _select(kind),
            ),
          ),
      ],
      builder: (context, controller, _) {
        final open = controller.isOpen;
        return GlitchSurface(
          key: _triggerKey,
          calm: colors.bg,
          onTap: _toggle,
          decoration:
              (fill, state) => BoxDecoration(
                color: fill,
                borderRadius:
                    open
                        ? BorderRadius.vertical(top: radius)
                        : BorderRadius.all(radius),
                border: Border.all(
                  color:
                      open ? colors.accentBlue : surfaceStroke(colors, state),
                  width: scale,
                ),
              ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: _RuleTypeDropdown.triggerMinWidth * scale,
              minHeight: _RuleTypeDropdown.fieldHeight * scale,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: tokens.metrics.spacingXs,
                vertical: tokens.metrics.spacingSm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      _kindLabel(context.t, widget.value),
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.labelSm.copyWith(
                        color: colors.fg,
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.metrics.spacingLg),
                  GlyphSlot(
                    icon: tokens.icons.chevronDown,
                    size: _RuleTypeDropdown.chevronSize,
                    color: colors.fg,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RuleTypeItem extends StatelessWidget {
  const _RuleTypeItem({
    required this.kind,
    required this.selected,
    required this.showDivider,
    required this.onTap,
  });

  static const minHeight = 32.0;

  /// The height the item actually lays out to: its `spacing-sm` padding and the
  /// `labelSm` line box carry it past the [minHeight] floor, and the divider
  /// adds a pixel. This is what the dropdown's row cap measures against, so it
  /// tracks the real row rather than the design's minimum.
  static const rowHeight = 46.0;

  final RuleKind kind;
  final bool selected;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;

    return GlitchSurface(
      // Both fills sit off the surface ladder: the design's rule-type dropdown
      // item (2594:26555) tints hover `accent-bg-blue` and selection
      // `accent-bg-green`, so it names its own rungs rather than stepping.
      calm: selected ? colors.accentBgGreen : colors.bg,
      hovered: selected ? colors.accentBgGreen : colors.accentBgBlue,
      pressed: selected ? colors.accentBgGreen : colors.accentBgBlue,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            border: Border(
              bottom: BorderSide(
                color: showDivider ? colors.divider : Colors.transparent,
                width: scale,
              ),
            ),
          ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: _RuleTypeItem.minHeight * scale),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.metrics.spacingMd,
            vertical: tokens.metrics.spacingSm,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              _kindLabel(context.t, kind),
              style: tokens.typography.labelSm.copyWith(color: colors.fg),
            ),
          ),
        ),
      ),
    );
  }
}

/// The `rule-entity-input` for the typed kinds: a validated field whose border
/// turns danger the moment a non-empty value the core would refuse is entered.
/// It owns its text; the draft mirrors it for the confirm gate. Its height
/// matches the type dropdown so the two read as one row.
class _RuleEntityField extends StatefulWidget {
  const _RuleEntityField({
    required this.initialValue,
    required this.hint,
    required this.invalid,
    required this.onChanged,
    required this.onSubmitted,
    super.key,
  });

  final String initialValue;
  final String hint;
  final bool invalid;
  final ValueChanged<String> onChanged;
  final VoidCallback onSubmitted;

  @override
  State<_RuleEntityField> createState() => _RuleEntityFieldState();
}

class _RuleEntityFieldState extends State<_RuleEntityField> {
  late final _controller = TextEditingController(text: widget.initialValue);
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // The border colour tracks focus, so the box has to repaint on a focus
    // change now that it draws the border itself rather than leaning on
    // `InputDecoration`'s automatic focused/enabled swap.
    _focusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() => setState(() {});

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final border =
        widget.invalid
            ? colors.danger
            : _focusNode.hasFocus
            ? colors.accentBlue
            : colors.border;

    // The border draws on this box, not on the field's `InputDecoration`, so it
    // fills the row height the type dropdown sets: under the edit row's
    // `IntrinsicHeight` + stretch the box receives a tight height, and the
    // single-line field is centred inside it. An `InputDecoration` border sizes
    // to the field's own shorter content and sits centred in the taller box,
    // leaving the input visibly under the dropdown beside it.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: BorderRadius.circular(tokens.metrics.roundXs),
        border: Border.all(color: border, width: scale),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingXs),
        child: Center(
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            style: tokens.typography.labelSm.copyWith(color: colors.fg),
            cursorColor: colors.accentBlue,
            onChanged: widget.onChanged,
            onSubmitted: (_) => widget.onSubmitted(),
            decoration: InputDecoration.collapsed(
              hintText: widget.hint,
              hintStyle: tokens.typography.labelSm.copyWith(
                color: colors.mutedFg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The `rule-entity-input` for `app`/`process`: the value is not typed but
/// picked from the installed-apps sheet, so this is a select affordance that
/// opens it and writes the chosen entry onto the draft. It shows an `app` rule's
/// resolved name and holds the type dropdown's height so the edit row's first
/// line stays even.
class _RuleEntitySeam extends ConsumerWidget {
  const _RuleEntitySeam({required this.kind, required this.value});

  final RuleKind kind;
  final String value;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final labels = context.t.settings.routing;
    final prompt =
        kind == RuleKind.app ? labels.selectApp : labels.selectProcess;
    final appLabels =
        ref.watch(installedAppLabelsProvider).value ?? const <String, String>{};
    final empty = value.trim().isEmpty;
    final display = kind == RuleKind.app ? (appLabels[value] ?? value) : value;

    return GlitchSurface(
      calm: colors.bg,
      onTap:
          () => showAppPickerSheet(
            context,
            kind: kind,
            onSelected:
                (app) => ref
                    .read(ruleDraftControllerProvider.notifier)
                    .setValue(app.value),
          ),
      decoration:
          (fill, state) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundXs),
            border: Border.all(
              color: surfaceStroke(colors, state),
              width: scale,
            ),
          ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: _RuleTypeDropdown.fieldHeight * scale,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: tokens.metrics.spacingXs,
            vertical: tokens.metrics.spacingSm,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              empty ? prompt : display,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.labelSm.copyWith(
                color: empty ? colors.mutedFg : colors.fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The three-outcome `rule-out-selector`. `reject` carries the pink accent and
/// is withheld under an `app` rule, which VpnService cannot express.
class _RuleOutSelector extends StatelessWidget {
  const _RuleOutSelector({
    required this.value,
    required this.allowReject,
    required this.onSelect,
  });

  final RuleOutcome value;
  final bool allowReject;
  final ValueChanged<RuleOutcome> onSelect;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.routing.ruleOutcome;
    final round = Radius.circular(tokens.metrics.roundXs);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _Segment(
          label: labels.reject,
          selected: value == RuleOutcome.reject,
          selectedFill: colors.accentPink,
          calmFill: colors.accentBgPink,
          radius: BorderRadius.horizontal(left: round),
          onTap: () => onSelect(RuleOutcome.reject),
          enabled: allowReject,
        ),
        _Segment(
          label: labels.direct,
          selected: value == RuleOutcome.direct,
          selectedFill: colors.accentBlue,
          calmFill: colors.accentBgBlue,
          radius: BorderRadius.zero,
          onTap: () => onSelect(RuleOutcome.direct),
        ),
        _Segment(
          label: labels.proxy,
          selected: value == RuleOutcome.proxy,
          selectedFill: colors.accentGreen,
          calmFill: colors.accentBgGreen,
          radius: BorderRadius.horizontal(right: round),
          onTap: () => onSelect(RuleOutcome.proxy),
        ),
      ],
    );
  }
}

/// The `cancel-confirm` pair. Confirm holds its green square but stays dark
/// until [onConfirm] is non-null — the draft valid.
class _CancelConfirm extends StatelessWidget {
  const _CancelConfirm({required this.onCancel, required this.onConfirm});

  final VoidCallback onCancel;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _CircleAction(
          icon: tokens.icons.close,
          color: colors.accentPink,
          fill: colors.accentBgPink,
          onTap: onCancel,
        ),
        SizedBox(width: tokens.metrics.spacingMd),
        _CircleAction(
          icon: tokens.icons.check,
          color: colors.accentGreen,
          fill: colors.accentBgGreen,
          onTap: onConfirm ?? () {},
          enabled: onConfirm != null,
        ),
      ],
    );
  }
}

class _MutedLabel extends StatelessWidget {
  const _MutedLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      label,
      style: tokens.typography.labelXs.copyWith(color: tokens.colors.divider),
    );
  }
}

class _ApplyNote extends StatelessWidget {
  const _ApplyNote(this.note);

  final String note;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingXs),
      child: Text(
        note,
        style: tokens.typography.plainXs.copyWith(color: tokens.colors.mutedFg),
      ),
    );
  }
}
