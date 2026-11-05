// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_step_bars.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../data/db/tables.dart';
import '../../../data/vpn/installed_apps_source.dart';
import '../../../i18n/translations.g.dart';
import '../application/add_rule_flow.dart';
import '../application/app_picker_controller.dart';
import '../application/standard_routing.dart';
import 'routing_changes.dart';
import 'standard_routing_rows.dart';

/// Opens the Add rule wizard (K16, NS3–NS5, NM4, NM5): a drawer on the desktop,
/// a sheet on the phone. [deviceRegion] is the region the countries list starts
/// with; the device's own when null.
Future<void> showAddRuleWizard(
  BuildContext context,
  WidgetRef ref, {
  required StandardProjection projection,
  String? deviceRegion,
}) {
  final flow = AddRuleFlow(projection: projection);
  final report = repositoryFailureReporter(context);
  final editor = ref.read(standardRoutingEditorProvider);
  final region = deviceRegion ?? PlatformDispatcher.instance.locale.countryCode;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: flow,
    builder: (panelContext) {
      final t = panelContext.t;
      final second = flow.step == AddRuleStep.value;

      Future<void> add() async {
        final written = await flow.add(editor);
        if (written case Err()) {
          report(written);
          return;
        }
        if (panelContext.mounted) closeGlitchPanel(panelContext);
        if (context.mounted) announceRoutingChange(context, ref);
      }

      final footer = second ? _WizardFooter(flow: flow, onAdd: add) : null;

      if (!second) {
        return GlitchPanelContent(
          title: t.settings.routing.addRule,
          onBack: null,
          bodyKey: 'type',
          body: _Steps(step: 1, child: _TypeStep(flow: flow)),
        );
      }

      return switch (flow.kind) {
        StandardEntryKind.site ||
        StandardEntryKind.address => GlitchPanelContent(
          title: t.settings.routing.addRule,
          onBack: flow.back,
          footer: footer,
          bodyKey: flow.kind,
          body: _Steps(step: 2, child: _TextStep(flow: flow)),
        ),
        StandardEntryKind.country => GlitchPanelContent.slivers(
          title: t.settings.routing.addRule,
          onBack: flow.back,
          footer: footer,
          bodyKey: flow.kind,
          focusesField: false,
          slivers: _countrySlivers(panelContext, flow, region),
        ),
        StandardEntryKind.app => GlitchPanelContent.slivers(
          title: t.settings.routing.addRule,
          onBack: flow.back,
          footer: footer,
          bodyKey: flow.kind,
          focusesField: false,
          slivers: [
            SliverToBoxAdapter(child: _Steps(step: 2, child: null)),
            SliverToBoxAdapter(
              child: SizedBox(height: panelContext.tokens.metrics.spacingSm),
            ),
            _AppSlivers(flow: flow),
          ],
        ),
      };
    },
  );
}

/// The step bars over the step's content, 12 apart.
class _Steps extends StatelessWidget {
  const _Steps({required this.step, required this.child});

  final int step;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t.settings.routing.wizard;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        GlitchStepBars(
          step: step,
          steps: 2,
          semanticLabel: t.step(step: step, steps: 2),
        ),
        if (child != null) child!,
      ],
    );
  }
}

class _TypeStep extends StatelessWidget {
  const _TypeStep({required this.flow});

  final AddRuleFlow flow;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t;

    Widget icon(StandardEntryKind kind) => switch (kind) {
      StandardEntryKind.site => const EntryMark(kind: StandardEntryKind.site),
      StandardEntryKind.app => GlyphSlot(
        icon: tokens.icons.layoutGrid,
        size: 16,
        color: tokens.colors.fg,
      ),
      StandardEntryKind.country => GlyphSlot(
        icon: tokens.icons.language,
        size: 16,
        color: tokens.colors.fg,
      ),
      StandardEntryKind.address => const EntryMark(
        kind: StandardEntryKind.address,
      ),
    };

    return Column(
      spacing: tokens.metrics.listGap,
      children: [
        for (final kind in StandardEntryKind.values)
          StandardChoiceRow(
            label: entryKindLabel(t, kind),
            selected: false,
            lead: icon(kind),
            onTap: () => flow.pickKind(kind),
          ),
      ],
    );
  }
}

/// Site and IP address: the label over the field, validation in its message
/// line.
class _TextStep extends StatefulWidget {
  const _TextStep({required this.flow});

  final AddRuleFlow flow;

  @override
  State<_TextStep> createState() => _TextStepState();
}

class _TextStepState extends State<_TextStep> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.flow.text,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t.settings.routing;
    final flow = widget.flow;
    final site = flow.kind == StandardEntryKind.site;

    final String? warning = switch (flow.readValue) {
      final value? => switch (flow.movesFrom(value)) {
        RuleOutcome.direct => t.wizard.movesHere.bypass,
        RuleOutcome.proxy => t.wizard.movesHere.through,
        RuleOutcome.reject => t.wizard.movesHere.block,
        null => null,
      },
      null => null,
    };
    final invalid = flow.textIsInvalid;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        Text(
          site ? t.wizard.domain : t.wizard.ipRange,
          style: tokens.typography.rowTitle.copyWith(color: tokens.colors.fg),
        ),
        GlitchField(
          type: GlitchFieldType.appInput,
          controller: _controller,
          autofocus: true,
          placeholder: site ? 'example.com' : '192.168.0.0/16',
          tone:
              invalid
                  ? GlitchFieldTone.error
                  : warning != null
                  ? GlitchFieldTone.warning
                  : GlitchFieldTone.none,
          message:
              invalid
                  ? (site ? t.invalid.domain : t.invalid.ipAddress)
                  : warning,
          onChanged: flow.setText,
        ),
      ],
    );
  }
}

List<Widget> _countrySlivers(
  BuildContext context,
  AddRuleFlow flow,
  String? region,
) {
  final tokens = context.tokens;
  final t = context.t;
  final codes = countryChoices(region);

  return [
    SliverToBoxAdapter(child: _Steps(step: 2, child: null)),
    SliverToBoxAdapter(child: SizedBox(height: tokens.metrics.spacingSm)),
    SliverToBoxAdapter(
      child: _CountrySearch(
        placeholder: t.common.search,
        onChanged: flow.setText,
      ),
    ),
    SliverToBoxAdapter(child: SizedBox(height: tokens.metrics.spacingSm)),
    SliverList.separated(
      itemCount: _filtered(t, codes, flow.text).length,
      separatorBuilder: (_, _) => SizedBox(height: tokens.metrics.listGap),
      itemBuilder: (context, index) {
        final code = _filtered(t, codes, flow.text)[index];
        return StandardChoiceRow(
          label: countryName(t, code),
          selected: flow.country == code,
          lead: CountryMark(code: code),
          onTap: () => flow.pickCountry(code),
        );
      },
    ),
  ];
}

List<String> _filtered(Translations t, List<String> codes, String query) {
  final needle = query.trim().toLowerCase();
  if (needle.isEmpty) return codes;
  return [
    for (final code in codes)
      if (countryName(t, code).toLowerCase().contains(needle) ||
          code.contains(needle))
        code,
  ];
}

class _CountrySearch extends StatelessWidget {
  const _CountrySearch({required this.placeholder, required this.onChanged});

  final String placeholder;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) =>
      GlitchSearchField(placeholder: placeholder, onChanged: onChanged);
}

/// The app step's search and rows: each app a 48-tall row with a 32 disc, the
/// name over its package or executable, and the checkbox.
class _AppSlivers extends ConsumerWidget {
  const _AppSlivers({required this.flow});

  final AddRuleFlow flow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final t = context.t;
    final state = ref.watch(appPickerControllerProvider);

    final search = SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(bottom: tokens.metrics.spacingSm),
        child: GlitchSearchField(
          placeholder: t.common.search,
          onChanged:
              (query) =>
                  ref.read(appPickerControllerProvider.notifier).search(query),
        ),
      ),
    );

    return SliverMainAxisGroup(
      slivers: [
        search,
        switch (state) {
          AppPickerLoading() => const SliverToBoxAdapter(
            child: Center(child: GlitchLoader()),
          ),
          AppPickerUnavailable() => SliverToBoxAdapter(
            child: _Note(t.settings.routing.appPicker.unsupported),
          ),
          AppPickerReady(:final apps) when apps.isEmpty => SliverToBoxAdapter(
            child: _Note(t.settings.routing.appPicker.empty),
          ),
          AppPickerReady(:final apps) => SliverList.separated(
            itemCount: apps.length,
            separatorBuilder:
                (_, _) => SizedBox(height: tokens.metrics.listGap),
            itemBuilder: (context, index) {
              final app = apps[index];
              return _AppRow(
                app: app,
                checked: flow.apps.contains(app.value),
                movesFrom: flow.movesFrom(app.value),
                onTap: () => flow.toggleApp(app.value),
              );
            },
          ),
        },
      ],
    );
  }
}

class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.metrics.spacingMd),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: tokens.typography.bodyS.copyWith(color: tokens.colors.mutedFg),
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.app,
    required this.checked,
    required this.movesFrom,
    required this.onTap,
  });

  final PickableApp app;
  final bool checked;
  final RuleOutcome? movesFrom;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final t = context.t.settings.routing;

    final conflict = switch (movesFrom) {
      RuleOutcome.direct => t.wizard.movesHere.bypass,
      RuleOutcome.proxy => t.wizard.movesHere.through,
      RuleOutcome.reject => t.wizard.movesHere.block,
      null => null,
    };

    return Semantics(
      checked: checked,
      label: app.label,
      child: ExcludeSemantics(
        child: GlitchSurface(
          calm: Colors.transparent,
          hovered: colors.surface2,
          pressed: colors.surface3,
          onTap: onTap,
          decoration:
              (fill, _) => BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(metrics.roundControl),
              ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              metrics.spacingSm,
              0,
              metrics.spacingSm,
              conflict == null ? 0 : metrics.spacingXs,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: metrics.listRowTall,
                  child: Row(
                    spacing: metrics.spacingSm,
                    children: [
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.surface3,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: colors.border,
                            width: metrics.scale,
                          ),
                        ),
                        child: SizedBox.square(dimension: 32 * metrics.scale),
                      ),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: metrics.spacing2xs,
                          children: [
                            Text(
                              app.label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.typography.rowTitle.copyWith(
                                color: colors.fg,
                              ),
                            ),
                            Text(
                              app.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: tokens.typography.codeS.copyWith(
                                color: colors.mutedFg,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox.square(
                        dimension: 32 * metrics.scale,
                        child: Center(child: GlitchCheckbox(value: checked)),
                      ),
                    ],
                  ),
                ),
                if (conflict != null)
                  Text(
                    conflict,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.typography.bodyS.copyWith(
                      color: colors.accentYellow,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The action and the button, pinned under step 2: the segmented row offers the
/// mode's list (the default) and Block, and Add stays off until there is a
/// value to add.
class _WizardFooter extends StatelessWidget {
  const _WizardFooter({required this.flow, required this.onAdd});

  final AddRuleFlow flow;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final t = context.t;
    final labels = t.settings.routing;
    final app = flow.kind == StandardEntryKind.app;
    final listLabel = switch (flow.projection.mode) {
      CatchAll.proxyAll => labels.list.bypass,
      CatchAll.directAll => labels.list.through,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: tokens.metrics.spacing2xs,
          children: [
            GlitchSegmented<AddRuleAction>(
              options: [
                GlitchSegment(value: AddRuleAction.list, label: listLabel),
                GlitchSegment(
                  value: AddRuleAction.block,
                  label: labels.list.block,
                  disabled: app,
                ),
              ],
              selected: flow.action,
              onSelected: flow.setAction,
              fill: true,
              itemWidth: 0,
            ),
            if (app)
              Text(
                labels.wizard.appsNotBlocked,
                style: tokens.typography.bodyS.copyWith(
                  color: tokens.colors.mutedFg,
                ),
              ),
          ],
        ),
        GlitchButton.secondary(
          label:
              app && flow.apps.isNotEmpty
                  ? labels.wizard.addCount(count: flow.apps.length)
                  : t.common.add,
          icon: tokens.icons.add,
          block: true,
          onPressed: flow.canAdd ? onAdd : null,
        ),
      ],
    );
  }
}
