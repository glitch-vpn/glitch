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
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../data/db/app_database.dart' show RoutingRule;
import '../../../data/db/tables.dart';
import '../../../data/vpn/routing_rules_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';
import '../application/routing_notifier.dart';
import '../application/split_tunneling_controller.dart';
import 'app_choice_row.dart';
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
  final android = defaultRoutingPlatform() == RoutingPlatform.android;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: outcome,
    builder:
        (panelContext) => GlitchPanelContent.slivers(
          title: panelContext.t.settings.routing.splitTunneling,
          bodyKey: 'split',
          focusesField: false,
          slivers: [
            _SplitTunnelingSlivers(
              groupId: group.id,
              kind: android ? RuleKind.app : RuleKind.process,
              outcome: outcome.value,
              onOutcome: (value) => outcome.value = value,
            ),
          ],
        ),
  ).whenComplete(outcome.dispose);
}

/// The rule type, the list's caption, the search and the lazy rows.
class _SplitTunnelingSlivers extends ConsumerStatefulWidget {
  const _SplitTunnelingSlivers({
    required this.groupId,
    required this.kind,
    required this.outcome,
    required this.onOutcome,
  });

  final int groupId;
  final RuleKind kind;
  final RuleOutcome outcome;
  final ValueChanged<RuleOutcome> onOutcome;

  @override
  ConsumerState<_SplitTunnelingSlivers> createState() =>
      _SplitTunnelingSliversState();
}

class _SplitTunnelingSliversState
    extends ConsumerState<_SplitTunnelingSlivers> {
  String _query = '';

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
    final picker = ref.watch(appPickerControllerProvider);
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
            GlitchSearchField(
              placeholder: t.common.search,
              onChanged: (query) {
                setState(() => _query = query);
                ref.read(appPickerControllerProvider.notifier).search(query);
              },
            ),
          ],
        ),
      ),
    );

    final rows = switch (picker) {
      AppPickerLoading() => const SliverToBoxAdapter(
        child: Center(child: GlitchLoader()),
      ),
      AppPickerUnavailable(:final failure) => SliverToBoxAdapter(
        child: _Note(failure.localized(t)),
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
      ),
    };

    return SliverMainAxisGroup(slivers: [header, rows]);
  }

  Widget _rows(
    List<SplitTunnelingRow> rows, {
    required Map<String, Uint8List> icons,
    required List<RoutingRule> groupRules,
    required String emptyNote,
  }) {
    if (rows.isEmpty) return SliverToBoxAdapter(child: _Note(emptyNote));
    final gap = context.tokens.metrics.listGap;

    return SliverList.separated(
      itemCount: rows.length,
      separatorBuilder: (_, _) => SizedBox(height: gap),
      itemBuilder: (context, index) {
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
