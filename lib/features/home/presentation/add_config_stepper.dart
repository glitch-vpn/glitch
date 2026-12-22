// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/units.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/config_editor/budgeted_column.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_panel_body_budget.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../core/ui/remote_controls.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/response_policy.dart';
import '../../../i18n/translations.g.dart';
import '../application/add_config_flow.dart';
import '../application/home_notifier.dart';
import '../application/send_to_tv_flow.dart';
import 'add_config_typing.dart';
import 'link_confirm.dart';
import 'qr_scan_view.dart';
import 'send_to_tv_step.dart';
import 'subscription_details_body.dart';
import 'supported_formats.dart';

/// K7: the add stepper's content for [flow], as the container holds it. The
/// actions are the footer, so a drawer pins them to its bottom and a sheet
/// keeps them under the body.
///
/// [onDeleteUnfetched] is step 3.1's Delete, which the caller owns because it
/// closes the container.
///
/// [fillSheet] holds a phone's sheet at K7's height from one step to the
/// next; a drawer fills its own height.
GlitchPanelContent addConfigStepperContent(
  BuildContext context,
  AddConfigFlow flow, {
  required VoidCallback onSubmit,
  required VoidCallback onDeleteUnfetched,
  bool fillSheet = false,
}) {
  final step = flow.step;
  final translations = context.t.addConfig;

  if (flow.sendToTv case final sendToTv?) {
    if (sendToTv.scan case final scan?) {
      return qrScanContent(context, scan, onBack: sendToTv.leaveScanner);
    }
    final footer = AddConfigStepperActions(
      flow: flow,
      onSubmit: onSubmit,
      onDeleteUnfetched: onDeleteUnfetched,
      onClose: () => closeGlitchPanel(context),
    );
    if (sendToTv.phase == SendToTvPhase.choose &&
        sendToTv.presetChoice == null) {
      final metrics = context.tokens.metrics;
      final minHeight =
          fillSheet
              ? AddConfigStepperBody.minimumSheetBodyHeight(
                    AddConfigStepperActions.heightOf(step, metrics.density),
                  ) *
                  metrics.scale
              : 0.0;
      final ringReach = GlitchFocusRing.reach(metrics);
      return GlitchPanelContent.slivers(
        title: context.t.deviceLink.sendToTv,
        onBack: flow.leaveSendToTv,
        bodyKey: sendToTv.phase,
        slivers: [
          SliverMainAxisGroup(
            slivers: [
              SendToTvChoiceSlivers(flow: sendToTv),
              if (minHeight > 0)
                SliverLayoutBuilder(
                  builder: (context, constraints) {
                    // `GlitchFocusRing.roomForSlivers` precedes this group with
                    // `ringReach` of top padding.
                    final remaining =
                        minHeight +
                        ringReach -
                        constraints.precedingScrollExtent;
                    return SliverToBoxAdapter(
                      child:
                          remaining > 0
                              ? SizedBox(height: remaining)
                              : const SizedBox.shrink(),
                    );
                  },
                ),
            ],
          ),
        ],
        footer: footer,
      );
    }
    // The drawer's body is the window's height, so the state stands in the
    // middle of it; a sheet is as tall as the state.
    if (sendToTv.phase == SendToTvPhase.sent && !fillSheet) {
      return GlitchPanelContent.slivers(
        title: context.t.deviceLink.sendToTv,
        onBack: flow.leaveSendToTv,
        bodyKey: sendToTv.phase,
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(child: SendToTvSent(flow: sendToTv)),
          ),
        ],
        footer: footer,
      );
    }
    return GlitchPanelContent(
      title: context.t.deviceLink.sendToTv,
      onBack: flow.leaveSendToTv,
      bodyKey: sendToTv.phase,
      body: AddConfigStepperBody(flow: flow, fillSheet: fillSheet),
      footer: footer,
    );
  }

  if (flow.scan case final scan? when step == AddConfigStep.scanner) {
    return qrScanContent(context, scan, onBack: flow.leaveScanner);
  }

  return GlitchPanelContent(
    title:
        step == AddConfigStep.added
            ? translations.addedTitle
            : translations.title,
    icon: context.tokens.icons.vpnLock,
    bodyKey: step == AddConfigStep.added || step == AddConfigStep.linkConfirm,
    body: AddConfigStepperBody(flow: flow, fillSheet: fillSheet),
    footer: AddConfigStepperActions(
      flow: flow,
      onSubmit: onSubmit,
      onDeleteUnfetched: onDeleteUnfetched,
      onClose: () => closeGlitchPanel(context),
    ),
  );
}

Widget _wrapForRemote(
  BuildContext context,
  RemoteControls? remote,
  String label,
  VoidCallback? onSelect,
  Widget button, {
  bool loading = false,
  bool autofocus = true,
}) {
  if (remote == null) return button;
  return remote.stop(
    label: label,
    radius: context.tokens.metrics.roundControl,
    onSelect: onSelect,
    enabled: onSelect != null || loading,
    autofocus: autofocus,
    builder: (focused) => button,
  );
}

class AddConfigStepperBody extends StatelessWidget {
  const AddConfigStepperBody({
    required this.flow,
    this.fillSheet = false,
    this.showPaste = true,
    this.remote,
    super.key,
  });

  /// K7's sheet height, from the field to the action.
  static const sheetHeight = 308.0;

  /// The sheet puts `spacing-sm` between its body and its footer.
  static const sheetActionsGap = 12.0;

  /// What a sheet's body keeps of [sheetHeight] once the actions of
  /// [actionsHeight] and [sheetActionsGap] are set aside.
  static double minimumSheetBodyHeight(double actionsHeight) =>
      sheetHeight - sheetActionsGap - actionsHeight;

  final AddConfigFlow flow;
  final bool fillSheet;

  /// False where there is no clipboard to take from (the television).
  final bool showPaste;

  /// What a remote stands on the stepper with. Where it is given, «Supported
  /// formats» is drawn but the D-pad goes from the config text to the action.
  final RemoteControls? remote;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final step = flow.step;

    final minHeight =
        fillSheet
            ? minimumSheetBodyHeight(
              AddConfigStepperActions.heightOf(step, metrics.density),
            )
            : 0.0;

    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: minHeight * metrics.scale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (flow.sendToTv case final sendToTv?)
            SendToTvBody(flow: sendToTv)
          else if (step == AddConfigStep.linkConfirm)
            LinkConfirmBody(flow: flow)
          else if (step == AddConfigStep.added) ...[
            AddedSummary(added: flow.added!),
            SizedBox(height: metrics.spacingLg),
            SubscriptionDetailsBody(
              providerId: flow.added!.providerId,
              showServers: false,
            ),
          ] else
            // The field takes what the container leaves; Paste and the formats
            // keep their place under it (K7).
            LayoutBuilder(
              builder:
                  (context, constraints) => BudgetedColumn(
                    budget: GlitchPanelBodyBudget.maybeOf(context),
                    minimumHeight: GlitchField.minimumCodeFieldHeightFor(
                      context,
                      fieldWidth: constraints.maxWidth,
                      placeholder:
                          flow.input.text.isEmpty
                              ? context.t.addConfig.fieldPlaceholder
                              : null,
                    ),
                    stretching: AddConfigField(flow: flow, remote: remote),
                    fixed: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(height: metrics.spacingMd),
                        if (showPaste) ...[
                          _PasteRow(flow: flow),
                          SizedBox(height: metrics.spacingMd),
                        ],
                        if (flow.fieldLocked)
                          const _FetchingKind()
                        else
                          ExcludeFocus(
                            excluding: remote != null,
                            child: SupportedFormats(
                              open: flow.formatsOpen,
                              onToggle: flow.toggleFormats,
                              trailing:
                                  flow.offersSendToTv
                                      ? _SendToTvLink(
                                        onPressed: flow.openSendToTv,
                                      )
                                      : null,
                            ),
                          ),
                      ],
                    ),
                  ),
            ),
        ],
      ),
    );
  }
}

/// Step 1's «Send to TV» link, drawn only while the phone has something to send.
class _SendToTvLink extends ConsumerWidget {
  const _SendToTvLink({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final groups = ref.watch(configGroupsProvider).value;
    if (groups == null || sendChoiceKeys(groups).isEmpty) {
      return const SizedBox.shrink();
    }
    return GlitchButton.link(
      label: context.t.deviceLink.sendToTv,
      icon: context.tokens.icons.sendToTv,
      onPressed: onPressed,
    );
  }
}

/// The stepper's field: K7's config editor. Given a [remote], the field is a
/// stop whose OK types the config, and the editor is read-only.
class AddConfigField extends StatelessWidget {
  const AddConfigField({required this.flow, this.remote, super.key});

  final AddConfigFlow flow;
  final RemoteControls? remote;

  @override
  Widget build(BuildContext context) {
    final translations = context.t.addConfig;
    final step = flow.step;

    final (tone, message) = switch ((step, flow.fieldError)) {
      (_, AddConfigFieldError.unreadable) => (
        GlitchFieldTone.error,
        translations.unsupportedFormat,
      ),
      (_, AddConfigFieldError.encrypted) => (
        GlitchFieldTone.error,
        translations.cryptUnsupported,
      ),
      (AddConfigStep.warnedLink, _) => (
        GlitchFieldTone.warning,
        flow.addressWarning?.localized(context.t),
      ),
      _ => (GlitchFieldTone.none, null),
    };

    final field = GlitchField.configEditor(
      controller: flow.input,
      semanticLabel: context.t.serverSelection.shareRows.config,
      placeholder: translations.fieldPlaceholder,
      tone: tone,
      message: message,
      messageLine: message != null,
      enabled: !flow.fieldLocked,
      readOnly: remote != null,
    );
    if (remote case final remote?) {
      return remote.stop(
        label: translations.tvFieldPlaceholder,
        radius: context.tokens.metrics.roundControl,
        enabled: !flow.fieldLocked,
        onSelect: () => unawaited(typeIntoAddConfig(context, flow, remote)),
        builder: (focused) => field,
      );
    }
    return field;
  }
}

/// What the link was read as, dimmed while the first fetch runs.
class _FetchingKind extends StatelessWidget {
  const _FetchingKind();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t.addConfig;

    return Opacity(
      opacity: GlitchMetrics.disabledOpacity,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: tokens.metrics.spacingXs),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          spacing: tokens.metrics.spacingXs,
          children: [
            Flexible(
              child: Text(
                translations.subscriptionKind,
                style: tokens.typography.title.copyWith(color: colors.fg),
              ),
            ),
            Text(
              translations.valid,
              style: tokens.typography.title.copyWith(
                color: colors.accentGreenFg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Step 4's name and facts of the subscription just added.
class AddedSummary extends StatelessWidget {
  const AddedSummary({required this.added, this.nameMaxLines, super.key});

  final AddedSubscription added;

  /// The name is cut with an ellipsis after this many lines; null lets it wrap.
  final int? nameMaxLines;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final facts = context.t.addConfig.facts;

    final entries = [
      (facts.servers, '${added.serverCount}'),
      if (added.trafficTotal case final total?)
        (facts.trafficLimit, formatBytes(total, context.t.notification.units)),
      if (added.refillAt case final refill?)
        (facts.trafficReset, formatDate(refill)),
      if (added.expiresAt case final expires?)
        (facts.expires, formatDate(expires)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingMd,
      children: [
        Text(
          added.name,
          maxLines: nameMaxLines,
          overflow: nameMaxLines == null ? null : TextOverflow.ellipsis,
          style: tokens.typography.title.copyWith(color: colors.fg),
        ),
        Padding(
          padding: EdgeInsets.symmetric(vertical: metrics.spacingXs),
          child: Column(
            spacing: metrics.spacingSm,
            children: [
              for (var row = 0; row < entries.length; row += 2)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: metrics.spacingSm,
                  children: [
                    Expanded(child: _Fact(entries[row].$1, entries[row].$2)),
                    Expanded(
                      child:
                          row + 1 < entries.length
                              ? _Fact(entries[row + 1].$1, entries[row + 1].$2)
                              : const SizedBox.shrink(),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.metrics.spacingXs,
      children: [
        Text(
          label,
          style: tokens.typography.label.copyWith(color: tokens.colors.mutedFg),
        ),
        Text(
          value,
          style: tokens.typography.title.copyWith(color: tokens.colors.fg),
        ),
      ],
    );
  }
}

/// The stepper's actions: Add while the text reads, the fetch's own line and
/// a loading button while it runs, Delete and Keep once it failed, Done once
/// the summary shows.
class AddConfigStepperActions extends StatelessWidget {
  const AddConfigStepperActions({
    required this.flow,
    required this.onSubmit,
    required this.onDeleteUnfetched,
    required this.onClose,
    this.remote,
    super.key,
  });

  /// The fetching line is a 24 line with `spacing-xs` above and below, then
  /// `spacing-xs` to the button.
  static const fetchingLineHeight = 24.0;

  /// `spacing-xs` and `spacing-2xs`, as the metrics hold them unscaled.
  static const actionsSpacing = 8.0;
  static const failureLineSpacing = 4.0;

  /// Step 3.1's title, reason and note take the `title`, `body-s` and `body`
  /// line heights, `spacing-2xs` apart, inside `spacing-xs` above and below;
  /// the buttons sit `spacing-xs` under it.
  static const failureTextHeight =
      24.0 + 16 + 20 + 2 * failureLineSpacing + 2 * actionsSpacing;

  /// The height the actions take for [step] with the buttons [density] draws,
  /// in the page's unscaled pixels.
  static double heightOf(AddConfigStep step, GlitchDensity density) {
    final buttonHeight = GlitchMetrics(density: density).control;
    return switch (step) {
      AddConfigStep.fetching =>
        fetchingLineHeight + 3 * actionsSpacing + buttonHeight,
      AddConfigStep.fetchFailed =>
        failureTextHeight + actionsSpacing + buttonHeight,
      _ => buttonHeight,
    };
  }

  final AddConfigFlow flow;
  final VoidCallback onSubmit;
  final VoidCallback onDeleteUnfetched;

  /// Step 3.1's Keep and the summary's Done: the container is closed.
  final VoidCallback onClose;

  /// Makes each button the D-pad can reach a stop; null leaves them as they are.
  final RemoteControls? remote;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t.addConfig;
    final step = flow.step;

    if (flow.sendToTv case final sendToTv?) {
      return SendToTvActions(flow: sendToTv, onDone: onClose);
    }

    return switch (step) {
      AddConfigStep.fetching => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.metrics.spacingXs,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: tokens.metrics.spacingXs),
            child: Text(
              translations.fetching,
              style: tokens.typography.title.copyWith(color: tokens.colors.fg),
            ),
          ),
          // The loading button stays a stop, so the D-pad has somewhere to
          // stand while the fetch runs.
          _wrapForRemote(
            context,
            remote,
            translations.submit,
            null,
            GlitchButton.secondary(
              label: translations.submit,
              onPressed: null,
              block: true,
              loading: true,
            ),
            loading: true,
          ),
        ],
      ),
      AddConfigStep.fetchFailed => _FetchFailedActions(
        failure: flow.fetchFailure!,
        onDelete: onDeleteUnfetched,
        onKeep: onClose,
        remote: remote,
      ),
      AddConfigStep.added => _wrapForRemote(
        context,
        remote,
        translations.done,
        onClose,
        GlitchButton.secondary(
          label: translations.done,
          icon: tokens.icons.check,
          block: true,
          onPressed: onClose,
        ),
      ),
      _ => _wrapForRemote(
        context,
        remote,
        translations.submit,
        flow.canSubmit ? onSubmit : null,
        GlitchButton.secondary(
          label: translations.submit,
          icon: tokens.icons.add,
          block: true,
          loading: flow.storing,
          onPressed: flow.canSubmit ? onSubmit : null,
        ),
        loading: flow.storing,
      ),
    };
  }
}

/// K7's input row: Paste, and on the phone QR beside it, which opens the one
/// scanner a step deeper (AM34) and takes Paste out to its width. Both stand
/// disabled while the field is locked.
class _PasteRow extends StatelessWidget {
  const _PasteRow({required this.flow});

  final AddConfigFlow flow;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final paste = GlitchButton.secondary(
      label: context.t.accessibility.paste,
      icon: tokens.icons.paste,
      block: flow.offersScan,
      onPressed: flow.fieldLocked ? null : flow.paste,
    );
    if (!flow.offersScan) {
      return Align(alignment: Alignment.centerLeft, child: paste);
    }
    return Row(
      spacing: tokens.metrics.spacingSm,
      children: [
        Expanded(child: paste),
        GlitchButton.secondaryIcon(
          icon: tokens.icons.scanQr,
          semanticLabel: context.t.accessibility.scanQr,
          onPressed: flow.fieldLocked ? null : flow.openScanner,
        ),
      ],
    );
  }
}

/// Step 3.1: what the first fetch came to, and the two ways out.
class _FetchFailedActions extends StatelessWidget {
  const _FetchFailedActions({
    required this.failure,
    required this.onDelete,
    required this.onKeep,
    required this.remote,
  });

  final FetchFailure failure;
  final VoidCallback onDelete;
  final VoidCallback onKeep;
  final RemoteControls? remote;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final translations = context.t.addConfig.failure;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingXs,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: metrics.spacingXs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: metrics.spacing2xs,
            children: [
              Text(
                translations.title,
                style: tokens.typography.title.copyWith(color: colors.fg),
              ),
              Text(
                failure.localized(context.t),
                style: tokens.typography.bodyS.copyWith(color: colors.dangerFg),
              ),
              Text(
                translations.retriedHourly,
                style: tokens.typography.body.copyWith(color: colors.mutedFg),
              ),
            ],
          ),
        ),
        Row(
          spacing: metrics.spacingSm,
          children: [
            Expanded(
              child: _wrapForRemote(
                context,
                remote,
                context.t.home.delete,
                onDelete,
                GlitchButton.secondary(
                  label: context.t.home.delete,
                  icon: tokens.icons.delete,
                  block: true,
                  onPressed: onDelete,
                ),
                autofocus: false,
              ),
            ),
            Expanded(
              child: _wrapForRemote(
                context,
                remote,
                translations.keep,
                onKeep,
                GlitchButton.secondary(
                  label: translations.keep,
                  icon: tokens.icons.check,
                  block: true,
                  onPressed: onKeep,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
