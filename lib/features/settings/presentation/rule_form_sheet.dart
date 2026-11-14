// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/route_target.dart';
import '../../../data/sources/rule_values.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';
import '../application/routing_notifier.dart';
import '../application/rule_draft_controller.dart';
import 'app_picker_panel.dart';
import '../../../core/ui/route_target_line.dart';
import 'route_target_panel.dart';
import 'routing_changes.dart';
import 'rule_labels.dart';
import 'rule_type_choices.dart';

/// K21's «Add rule» and «Edit rule»: the phone adds and edits a rule in a sheet
/// of its own, the rule's fields as a form — Type, Value, Action. [rule] null
/// opens an empty form; a rule opens it with its values, and Delete removes it
/// with an Undo toast rather than a dialog.
Future<void> showRuleForm(
  BuildContext context, {
  required int groupId,
  RoutingRule? rule,
  RouteTarget? target,
}) {
  final draft = ValueNotifier<RuleDraft>(
    rule == null
        ? const RuleDraft(
          kind: RuleKind.domain,
          value: '',
          outcome: RuleOutcome.proxy,
        )
        : RuleDraft.forRule(rule, target: target),
  );
  final labels = context.t.settings.routing;
  final routeFlow = RouteToFlow();
  final choosingTarget = ValueNotifier(false);
  final choosingEntity = ValueNotifier(false);

  return showGlitchPanel<void>(
    context,
    mode: context.shellMode,
    rebuildOn: Listenable.merge([
      draft,
      choosingTarget,
      choosingEntity,
      routeFlow.changes,
    ]),
    builder: (panelContext) {
      final saver = _RuleSaver(
        draft: draft,
        groupId: groupId,
        rule: rule,
        close: () => closeGlitchPanel(panelContext),
      );
      if (choosingTarget.value) {
        return routeFlow.content(
          panelContext,
          onBack: () => choosingTarget.value = false,
          onChosen: (target) {
            draft.value = draft.value.copyWith(target: target);
            choosingTarget.value = false;
          },
        );
      }
      if (choosingEntity.value) {
        return appPickerContent(
          panelContext,
          kind: draft.value.kind,
          onBack: () => choosingEntity.value = false,
          onSelected: (app) {
            draft.value = draft.value.copyWith(value: app.value);
            choosingEntity.value = false;
          },
        );
      }
      return GlitchPanelContent(
        title: rule == null ? labels.addRule : labels.form.editTitle,
        bodyKey: 'form',
        body: _RuleFormBody(
          draft: draft,
          saver: saver,
          onChooseEntity: () => choosingEntity.value = true,
          onChooseTarget: () {
            routeFlow.reset(draft.value.target);
            choosingTarget.value = true;
          },
        ),
        footer: _RuleFormFooter(draft: draft, saver: saver, rule: rule),
      );
    },
  ).whenComplete(() {
    draft.dispose();
    routeFlow.dispose();
    choosingTarget.dispose();
    choosingEntity.dispose();
  });
}

class _RuleFormBody extends ConsumerStatefulWidget {
  const _RuleFormBody({
    required this.draft,
    required this.saver,
    required this.onChooseEntity,
    required this.onChooseTarget,
  });

  final ValueNotifier<RuleDraft> draft;
  final _RuleSaver saver;
  final VoidCallback onChooseEntity;
  final VoidCallback onChooseTarget;

  @override
  ConsumerState<_RuleFormBody> createState() => _RuleFormBodyState();
}

class _RuleFormBodyState extends ConsumerState<_RuleFormBody> {
  late final _value = TextEditingController(text: widget.draft.value.value);

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _update(RuleDraft Function(RuleDraft) change) =>
      widget.draft.value = change(widget.draft.value);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labels = context.t.settings.routing;
    final draft = widget.draft.value;
    final kinds = ref.watch(offerableKindsProvider);
    final fault = draft.fault;
    final reason = switch (fault) {
      MatcherFault.comma => labels.invalid.comma,
      MatcherFault.regexpSpace => labels.invalid.regexpSpace,
      MatcherFault.other => labels.invalid.other,
      null => null,
    };

    Widget section(String title, Widget child) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        Text(
          title,
          style: tokens.typography.label.copyWith(color: tokens.colors.fg),
        ),
        child,
      ],
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingLg,
      children: [
        section(
          labels.form.type,
          RuleTypeChoices(
            selected: draft.kind,
            kinds: kinds,
            onSelected: (kind) {
              if (kind == draft.kind) return;
              _update((current) {
                var next = current.copyWith(kind: kind);
                if (next.picksEntity) next = next.copyWith(value: '');
                if (!next.allowsReject && next.outcome == RuleOutcome.reject) {
                  next = next.copyWith(outcome: RuleOutcome.proxy);
                }
                if (!next.allowsRoute && next.outcome == RuleOutcome.route) {
                  next = next.copyWith(outcome: RuleOutcome.proxy);
                }
                return next;
              });
              _value.text = widget.draft.value.value;
            },
          ),
        ),
        section(
          labels.form.value,
          draft.picksEntity
              ? _EntityPicker(draft: draft, onTap: widget.onChooseEntity)
              : GlitchField(
                type: GlitchFieldType.config,
                singleValue: true,
                controller: _value,
                placeholder: labels.entityHint,
                tone:
                    reason == null
                        ? GlitchFieldTone.none
                        : GlitchFieldTone.error,
                message: reason,
                onChanged: (text) => _update((c) => c.copyWith(value: text)),
                onSubmitted:
                    context.shellMode.isDesktop
                        ? (_) {
                          if (widget.draft.value.canCommit) {
                            widget.saver.save(context, ref);
                          }
                        }
                        : null,
              ),
        ),
        section(
          labels.form.action,
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: tokens.metrics.spacingXs,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: GlitchOutboundSegmented<RuleOutcome>(
                  height: 32,
                  selected: draft.outcome,
                  onSelected:
                      (outcome) => _update((c) => c.copyWith(outcome: outcome)),
                  options: [
                    for (final outcome in [
                      if (draft.allowsReject) RuleOutcome.reject,
                      RuleOutcome.direct,
                      RuleOutcome.proxy,
                      if (draft.allowsRoute) RuleOutcome.route,
                    ])
                      GlitchOutboundOption(
                        value: outcome,
                        label: _actionLabel(context.t, outcome),
                        tone: outboundToneOf(outcome),
                      ),
                  ],
                ),
              ),
              if (draft.outcome == RuleOutcome.route)
                RouteTargetField(
                  target: draft.target,
                  height: 40,
                  onTap: widget.onChooseTarget,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

String _actionLabel(Translations t, RuleOutcome outcome) {
  final labels = t.settings.routing.outcome;
  return switch (outcome) {
    RuleOutcome.proxy => labels.proxy,
    RuleOutcome.direct => labels.direct,
    RuleOutcome.reject => labels.block,
    RuleOutcome.route => t.settings.routing.ruleOutcome.route,
  };
}

/// An `app` or `process` value is picked, not typed: a select box that opens the
/// picker.
class _EntityPicker extends ConsumerWidget {
  const _EntityPicker({required this.draft, required this.onTap});

  final RuleDraft draft;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final labels = context.t.settings.routing;
    final empty = draft.value.trim().isEmpty;
    final prompt =
        draft.kind == RuleKind.app ? labels.chooseApps : labels.chooseProcesses;
    final shown =
        draft.kind == RuleKind.app
            ? (ref.watch(installedAppLabelProvider(draft.value)).value ??
                draft.value)
            : draft.value;

    return GlitchSurface(
      calm: colors.bg,
      hovered: colors.bg,
      pressed: colors.bg,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(tokens.metrics.roundControl),
            border: Border.all(
              color: colors.strongMuted,
              width: tokens.metrics.scale,
            ),
          ),
      child: SizedBox(
        height: tokens.metrics.control,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: tokens.metrics.spacingSm),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              empty ? prompt : shown,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.body.copyWith(
                color: empty ? colors.mutedFg : colors.fg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Writes the form's draft as a new rule or over [rule], and closes the panel
/// once the write is accepted.
class _RuleSaver {
  const _RuleSaver({
    required this.draft,
    required this.groupId,
    required this.rule,
    required this.close,
  });

  final ValueNotifier<RuleDraft> draft;
  final int groupId;
  final RoutingRule? rule;
  final VoidCallback close;

  Future<void> save(BuildContext context, WidgetRef ref) async {
    final report = repositoryFailureReporter(context);
    final controller = ref.read(routingControllerProvider.notifier);
    final current = draft.value;
    final value = current.value.trim();
    final result =
        rule == null
            ? await controller.addRule(
              groupId: groupId,
              kind: current.kind,
              value: value,
              outcome: current.outcome,
              target: current.target,
            )
            : await controller.updateRule(
              rule!.id,
              kind: current.kind,
              value: value,
              outcome: current.outcome,
              target: current.target,
            );
    report(result);
    if (result is! Ok) return;
    close();
    if (context.mounted) announceRoutingChange(context, ref);
  }
}

class _RuleFormFooter extends ConsumerWidget {
  const _RuleFormFooter({
    required this.draft,
    required this.saver,
    required this.rule,
  });

  final ValueNotifier<RuleDraft> draft;
  final _RuleSaver saver;
  final RoutingRule? rule;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final removed = rule!;
    final report = repositoryFailureReporter(context);
    final result = await ref
        .read(routingControllerProvider.notifier)
        .deleteRule(removed.id);
    report(result);
    if (result is! Ok) return;
    saver.close();
    if (context.mounted) announceRuleRemoved(context, ref, [removed]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final common = context.t.common;

    return rule == null
        ? GlitchButton.secondary(
          label: common.add,
          block: true,
          onPressed:
              draft.value.canCommit ? () => saver.save(context, ref) : null,
        )
        : Row(
          spacing: context.tokens.metrics.spacingSm,
          children: [
            Expanded(
              child: GlitchButton.danger(
                label: common.delete,
                block: true,
                onPressed: () => _delete(context, ref),
              ),
            ),
            Expanded(
              child: GlitchButton.secondary(
                label: common.save,
                block: true,
                onPressed:
                    draft.value.canCommit
                        ? () => saver.save(context, ref)
                        : null,
              ),
            ),
          ],
        );
  }
}
