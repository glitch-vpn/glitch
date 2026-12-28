// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/failure_reporter.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_button_pair.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../core/ui/own_route.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/app_database.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/route_target.dart';
import '../../../data/sources/rule_values.dart';
import '../../../i18n/translations.g.dart';
import '../application/app_picker_controller.dart';
import '../application/routing_notifier.dart';
import '../application/rule_draft_controller.dart';
import 'app_picker_panel.dart';
import 'discard_changes.dart';
import '../../../core/ui/route_target_line.dart';
import 'route_target_panel.dart';
import 'routing_changes.dart';
import 'rule_labels.dart';
import 'rule_type_choices.dart';

/// K21's «Add rule» and «Edit rule»: the rule's fields as a form — Type, Value,
/// Action — in the F12 drawer on the desktop and the F6 sheet on the phone.
/// [rule] null opens an empty form; a rule opens it with its values, and Delete
/// removes it with an Undo toast rather than a dialog.
Future<void> showRuleForm(
  BuildContext context, {
  required int groupId,
  RoutingRule? rule,
  RouteTarget? target,
}) {
  final initial =
      rule == null
          ? const RuleDraft(
            kind: RuleKind.domain,
            value: '',
            outcome: RuleOutcome.proxy,
          )
          : RuleDraft.forRule(rule, target: target);
  final draft = ValueNotifier<RuleDraft>(initial);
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
    beforeReplaced:
        (panelContext) async =>
            identical(draft.value, initial) ||
            await confirmDiscardChanges(panelContext),
    builder: (panelContext) {
      final writer = _RuleWriter(
        draft: draft,
        groupId: groupId,
        rule: rule,
        close: () => closeOwnRoute(panelContext),
      );
      final holdsChoice = !identical(draft.value, initial);
      if (choosingTarget.value) {
        return routeFlow.content(
          panelContext,
          onBack: () => choosingTarget.value = false,
          holdsChoice: holdsChoice,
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
          holdsChoice: holdsChoice,
          onSelected: (app) {
            draft.value = draft.value.copyWith(value: app.value);
            choosingEntity.value = false;
          },
        );
      }
      return GlitchPanelContent(
        title: rule == null ? labels.addRule : labels.form.editTitle,
        bodyKey: 'form',
        holdsChoice: holdsChoice,
        body: _RuleFormBody(
          draft: draft,
          writer: writer,
          onChooseEntity: () => choosingEntity.value = true,
          onChooseTarget: () {
            routeFlow.reset(draft.value.target);
            choosingTarget.value = true;
          },
        ),
        footer: _RuleFormFooter(writer: writer),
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
    required this.writer,
    required this.onChooseEntity,
    required this.onChooseTarget,
  });

  final ValueNotifier<RuleDraft> draft;
  final _RuleWriter writer;
  final VoidCallback onChooseEntity;
  final VoidCallback onChooseTarget;

  @override
  ConsumerState<_RuleFormBody> createState() => _RuleFormBodyState();
}

class _RuleFormBodyState extends ConsumerState<_RuleFormBody> {
  late final _value = TextEditingController(text: widget.draft.value.value);
  final _targetKey = GlobalKey();

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _update(RuleDraft Function(RuleDraft) change) =>
      widget.draft.value = change(widget.draft.value);

  /// The field that choosing «Server» asks for next, brought into view once the
  /// form has laid it out; one already in view stays where it is.
  void _revealTarget() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _targetKey.currentContext;
      if (mounted && target != null) bringScrollTargetIntoView(target);
    });
  }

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
                    context.shellMode.isDesktopScope
                        ? (_) {
                          if (widget.draft.value.canCommit) {
                            widget.writer.save(context, ref);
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
                  onSelected: (outcome) {
                    _update((c) => c.copyWith(outcome: outcome));
                    if (outcome == RuleOutcome.route) _revealTarget();
                  },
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
                  key: _targetKey,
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

/// Writes the form's draft as a new rule or over [rule], or removes [rule], and
/// closes the panel once the write is accepted.
class _RuleWriter {
  const _RuleWriter({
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
    if (result is Ok) close();
    report(result);
  }

  Future<void> delete(BuildContext context, WidgetRef ref) async {
    final report = repositoryFailureReporter(context);
    final removedToast = RemovedRuleToast(context);
    final repository = ref.read(ruleRepositoryProvider);
    final result = await repository.deleteRule(rule!.id);
    switch (result) {
      case Ok(:final value):
        close();
        removedToast.show(() => repository.restoreRules([value]));
      case Err():
        report(result);
    }
  }
}

class _RuleFormFooter extends ConsumerWidget {
  const _RuleFormFooter({required this.writer});

  final _RuleWriter writer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final common = context.t.common;

    final draft = writer.draft;

    return writer.rule == null
        ? GlitchButton.secondary(
          label: common.add,
          block: true,
          onPressed:
              draft.value.canCommit ? () => writer.save(context, ref) : null,
        )
        : GlitchButtonPair(
          leading: GlitchButton.danger(
            label: common.delete,
            block: true,
            onPressed: () => writer.delete(context, ref),
          ),
          trailing: GlitchButton.secondary(
            label: common.save,
            block: true,
            onPressed:
                draft.value.canCommit ? () => writer.save(context, ref) : null,
          ),
        );
  }
}
