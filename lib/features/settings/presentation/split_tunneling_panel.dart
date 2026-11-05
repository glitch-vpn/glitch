// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../data/db/tables.dart';
import '../../../data/vpn/routing_rules_service.dart';
import '../../../i18n/translations.g.dart';
import '../application/routing_notifier.dart';
import 'app_picker_panel.dart';
import 'routing_changes.dart';

/// K18: the apps (processes on Windows) a group sends direct or through the VPN.
/// The ticked set is the group's own rules of that kind with that outcome; a
/// ticked app that another list holds moves here rather than doubling.
Future<void> showSplitTunneling(
  BuildContext context,
  WidgetRef ref,
  RoutingGroupView group,
) {
  final outcome = ValueNotifier<RuleOutcome>(RuleOutcome.direct);
  final android = defaultRoutingPlatform() == RoutingPlatform.android;
  final labels = context.t.settings.routing;

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: outcome,
    builder:
        (panelContext) => GlitchPanelContent(
          title: labels.splitTunneling,
          bodyKey: 'split',
          focusesField: false,
          body: _SplitTunnelingBody(
            groupId: group.id,
            kind: android ? RuleKind.app : RuleKind.process,
            outcome: outcome,
          ),
        ),
  ).whenComplete(outcome.dispose);
}

class _SplitTunnelingBody extends ConsumerWidget {
  const _SplitTunnelingBody({
    required this.groupId,
    required this.kind,
    required this.outcome,
  });

  final int groupId;
  final RuleKind kind;
  final ValueNotifier<RuleOutcome> outcome;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;
    final group =
        ref
            .watch(routingControllerProvider)
            .value
            ?.groups
            .where((group) => group.id == groupId)
            .firstOrNull;
    final taken = [
      for (final view in group?.rules ?? const <RoutingRuleView>[])
        if (view.rule.kind == kind) view.rule,
    ];
    final current = outcome.value;

    Future<void> toggle(String value) async {
      final report = repositoryFailureReporter(context);
      final controller = ref.read(routingControllerProvider.notifier);
      final existing = taken.where((rule) => rule.value == value).firstOrNull;
      if (existing == null) {
        report(
          await controller.addRule(
            groupId: groupId,
            kind: kind,
            value: value,
            outcome: current,
          ),
        );
      } else if (existing.outcome == current) {
        report(await controller.deleteRule(existing.id));
      } else {
        report(await controller.updateRule(existing.id, outcome: current));
      }
      if (context.mounted) announceRoutingChange(context, ref);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingSm,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: GlitchOutboundSegmented<RuleOutcome>(
            height: tokens.metrics.segment / tokens.metrics.scale,
            selected: current,
            onSelected: (value) => outcome.value = value,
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
        ),
        AppPickerBody(
          onSelected: (app) => toggle(app.value),
          checked: {
            for (final rule in taken)
              if (rule.outcome == current) rule.value,
          },
        ),
      ],
    );
  }
}
