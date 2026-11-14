// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../data/db/app_database.dart' show RoutingRule;
import '../../../data/db/tables.dart';
import '../../../data/vpn/routing_rules_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';
import '../application/process_picker_controller.dart';
import '../application/routing_notifier.dart';
import '../application/split_tunneling_controller.dart';
import 'app_choice_row.dart';
import 'process_picker_parts.dart';
import 'routing_changes.dart';

/// K18: the apps (processes on Windows) a group sends direct or through the VPN.
/// A row is ticked when the group holds a rule for it with the chosen outcome;
/// ticking an app the other list holds moves it here rather than doubling.
Future<void> showSplitTunneling(
  BuildContext context,
  WidgetRef ref,
  RoutingGroupView group,
) {
  final outcome = ValueNotifier<RuleOutcome>(RuleOutcome.direct);
  final searchReset = ValueNotifier<int>(0);
  final kind =
      defaultRoutingPlatform() == RoutingPlatform.android
          ? RuleKind.app
          : RuleKind.process;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: outcome,
    builder:
        (panelContext) => GlitchPanelContent.slivers(
          title: panelContext.t.settings.routing.splitTunneling,
          bodyKey: 'split',
          focusesField: false,
          footer:
              kind == RuleKind.process
                  ? _BrowseFooter(
                    groupId: group.id,
                    outcome: outcome.value,
                    searchReset: searchReset,
                  )
                  : null,
          slivers: [
            _SplitTunnelingSlivers(
              groupId: group.id,
              kind: kind,
              outcome: outcome.value,
              onOutcome: (value) => outcome.value = value,
              searchReset: searchReset,
            ),
          ],
        ),
  ).whenComplete(() {
    outcome.dispose();
    searchReset.dispose();
  });
}

/// The group's rules as the routing state holds them now.
List<RoutingRule> _rulesOf(WidgetRef ref, int groupId) => [
  for (final view
      in ref
              .read(routingControllerProvider)
              .value
              ?.groups
              .where((group) => group.id == groupId)
              .firstOrNull
              ?.rules ??
          const <RoutingRuleView>[])
    view.rule,
];

/// Puts a process name the list has no row for, typed or picked from a file,
/// in the group with [outcome]: a name already there with it stays, one with
/// the other outcome moves.
Future<void> _addProcessName(
  BuildContext context,
  WidgetRef ref, {
  required int groupId,
  required RuleOutcome outcome,
  required String name,
  required ValueNotifier<int> searchReset,
}) async {
  final report = repositoryFailureReporter(context);
  final rules = _rulesOf(ref, groupId);
  searchReset.value++;
  ref.read(appPickerControllerProvider.notifier).search('');
  final held =
      rules
          .where((rule) => rule.kind == RuleKind.process && rule.value == name)
          .firstOrNull;
  if (held?.outcome != outcome) {
    report(
      await ref
          .read(splitTunnelingControllerProvider)
          .toggle(
            groupId: groupId,
            kind: RuleKind.process,
            value: name,
            outcome: outcome,
            groupRules: rules,
          ),
    );
  }
  if (context.mounted) announceRoutingChange(context, ref);
}

/// The drawer's footer on Windows: «Browse…» opens the system's open-file
/// dialog for programs, and the file's exe name joins the group as a typed one
/// does.
class _BrowseFooter extends ConsumerWidget {
  const _BrowseFooter({
    required this.groupId,
    required this.outcome,
    required this.searchReset,
  });

  final int groupId;
  final RuleOutcome outcome;
  final ValueNotifier<int> searchReset;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Center(
    child: GlitchButton.link(
      label: context.t.settings.routing.wizard.browse,
      onPressed: () async {
        final name =
            await ref.read(processPickerControllerProvider.notifier).browse();
        if (name == null || !context.mounted) return;
        await _addProcessName(
          context,
          ref,
          groupId: groupId,
          outcome: outcome,
          name: name,
          searchReset: searchReset,
        );
      },
    ),
  );
}

/// The rule type, the list's caption, the search and the lazy rows.
class _SplitTunnelingSlivers extends ConsumerStatefulWidget {
  const _SplitTunnelingSlivers({
    required this.groupId,
    required this.kind,
    required this.outcome,
    required this.onOutcome,
    required this.searchReset,
  });

  final int groupId;
  final RuleKind kind;
  final RuleOutcome outcome;
  final ValueChanged<RuleOutcome> onOutcome;

  /// Counts up when something other than the user empties the search.
  final ValueNotifier<int> searchReset;

  @override
  ConsumerState<_SplitTunnelingSlivers> createState() =>
      _SplitTunnelingSliversState();
}

class _SplitTunnelingSliversState
    extends ConsumerState<_SplitTunnelingSlivers> {
  String _query = '';

  bool get _windows => widget.kind == RuleKind.process;

  @override
  void initState() {
    super.initState();
    widget.searchReset.addListener(_clearQuery);
  }

  @override
  void dispose() {
    widget.searchReset.removeListener(_clearQuery);
    super.dispose();
  }

  void _clearQuery() => setState(() => _query = '');

  void _search(String query) {
    setState(() => _query = query);
    ref.read(appPickerControllerProvider.notifier).search(query);
  }

  Future<void> _toggle(String value, List<RoutingRule> groupRules) async {
    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(splitTunnelingControllerProvider)
        .toggle(
          groupId: widget.groupId,
          kind: widget.kind,
          value: value,
          outcome: widget.outcome,
          groupRules: groupRules,
        );
    report(result);
    if (mounted) announceRoutingChange(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final t = context.t;
    final labels = t.settings.routing;
    final processPicker =
        _windows ? ref.watch(processPickerControllerProvider) : null;
    final installed = ref.watch(appPickerControllerProvider);
    final picker =
        processPicker == null
            ? installed
            : openProcessList(installed, processPicker, _query);
    final groupRules = [
      for (final view
          in ref
                  .watch(routingControllerProvider)
                  .value
                  ?.groups
                  .where((group) => group.id == widget.groupId)
                  .firstOrNull
                  ?.rules ??
              const <RoutingRuleView>[])
        view.rule,
    ];

    final header = SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(bottom: metrics.spacingSm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.spacingSm,
          children: [
            Row(
              spacing: metrics.spacingSm,
              children: [
                Expanded(
                  child: Text(
                    labels.wizard.ruleType,
                    style: tokens.typography.rowTitle.copyWith(
                      color: tokens.colors.fg,
                    ),
                  ),
                ),
                GlitchOutboundSegmented<RuleOutcome>(
                  height: metrics.segment / metrics.scale,
                  selected: widget.outcome,
                  onSelected: widget.onOutcome,
                  options: [
                    GlitchOutboundOption(
                      value: RuleOutcome.direct,
                      label: labels.ruleOutcome.direct,
                      tone: GlitchOutboundTone.direct,
                    ),
                    GlitchOutboundOption(
                      value: RuleOutcome.proxy,
                      label: labels.ruleOutcome.proxy,
                      tone: GlitchOutboundTone.proxy,
                    ),
                  ],
                ),
              ],
            ),
            Text(
              widget.kind == RuleKind.app
                  ? labels.chooseApps
                  : labels.chooseProcesses,
              style: tokens.typography.rowTitle.copyWith(
                color: tokens.colors.fg,
              ),
            ),
            if (processPicker == null)
              GlitchSearchField(
                placeholder: t.common.search,
                onChanged: _search,
              )
            else
              ProcessSearchLine(
                key: ValueKey(widget.searchReset.value),
                source: processPicker.source,
                onQuery: _search,
                onSource:
                    (source) => ref
                        .read(processPickerControllerProvider.notifier)
                        .select(source),
              ),
          ],
        ),
      ),
    );

    final rows = switch (picker) {
      AppPickerLoading() => const SliverToBoxAdapter(
        child: Center(child: GlitchLoader()),
      ),
      AppPickerUnavailable(:final failure) when !_windows => SliverToBoxAdapter(
        child: _Note(failure.localized(t)),
      ),
      AppPickerUnavailable(:final failure) => _rows(
        // A name can still be typed where the installed apps cannot be read.
        const [],
        icons: const {},
        groupRules: groupRules,
        emptyNote: failure.localized(t),
        source: processPicker?.source,
      ),
      AppPickerReady(:final apps, :final icons) => _rows(
        splitTunnelingRows(
          apps: apps,
          rules: groupRules,
          kind: widget.kind,
          outcome: widget.outcome,
          query: _query,
        ),
        icons: icons,
        groupRules: groupRules,
        emptyNote: labels.appPicker.empty,
        source: processPicker?.source,
      ),
    };

    return SliverMainAxisGroup(slivers: [header, rows]);
  }

  Widget _rows(
    List<SplitTunnelingRow> rows, {
    required Map<String, Uint8List> icons,
    required List<RoutingRule> groupRules,
    required String emptyNote,
    required ProcessSource? source,
  }) {
    final offer =
        _windows
            ? typedProcessOffer(_query, [for (final row in rows) row.app.value])
            : null;
    if (rows.isEmpty && offer == null) {
      return SliverToBoxAdapter(child: _Note(emptyNote));
    }
    final gap = context.tokens.metrics.listGap;

    return SliverList.separated(
      itemCount: rows.length + (offer == null ? 0 : 1),
      separatorBuilder: (_, _) => SizedBox(height: gap),
      itemBuilder: (context, index) {
        if (index == rows.length && offer != null) {
          return UseNameRow(
            name: offer,
            onTap:
                () => _addProcessName(
                  context,
                  ref,
                  groupId: widget.groupId,
                  outcome: widget.outcome,
                  name: offer,
                  searchReset: widget.searchReset,
                ),
          );
        }
        final row = rows[index];
        return AppChoiceRow(
          key: ValueKey(row.app.value),
          app: row.app,
          icon: icons[row.app.iconKey],
          checked: row.placement is AppPlacedHere,
          movesFrom: switch (row.placement) {
            AppPlacedElsewhere(:final outcome) => outcome,
            _ => null,
          },
          detail: switch ((source, row.app.subtitle)) {
            (null, _) => AppRowDetail.value,
            (_, null) => AppRowDetail.none,
            (ProcessSource.running, _) => AppRowDetail.path,
            (ProcessSource.installed, _) => AppRowDetail.value,
          },
          onTap: () => _toggle(row.app.value, groupRules),
        );
      },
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
