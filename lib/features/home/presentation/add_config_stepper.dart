// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/format/units.dart';
import '../../../core/theme/glitch_effects.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_camera_view.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/config_editor/budgeted_column.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_panel_body_budget.dart';
import '../../../core/ui/remote_controls.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/net/response_policy.dart';
import '../../../i18n/translations.g.dart';
import '../application/add_config_flow.dart';
import '../application/home_notifier.dart';
import '../application/send_to_tv_flow.dart';
import 'add_config_typing.dart';
import 'link_confirm.dart';
import 'link_entry.dart';
import 'scanner_preview.dart';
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
  RemoteControls? remote,
}) {
  final step = flow.step;
  final translations = context.t.addConfig;

  if (flow.sendToTv case final sendToTv?) {
    final footer = AddConfigStepperActions(
      flow: flow,
      onSubmit: onSubmit,
      onDeleteUnfetched: onDeleteUnfetched,
      onClose: () => closeGlitchPanel(context),
    );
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
      bodyKey: (sendToTv.phase, linkEntryBodyKey(sendToTv.scan)),
      body: AddConfigStepperBody(flow: flow, fillSheet: fillSheet),
      footer: footer,
    );
  }

  return GlitchPanelContent(
    title:
        step == AddConfigStep.added
            ? translations.addedTitle
            : translations.title,
    icon: context.tokens.icons.vpnLock,
    bodyKey: step == AddConfigStep.added || step == AddConfigStep.linkConfirm,
    body: AddConfigStepperBody(
      flow: flow,
      fillSheet: fillSheet,
      remote: remote,
    ),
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
            ? sheetHeight -
                sheetActionsGap -
                AddConfigStepperActions.heightOf(step, metrics.density)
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
            _Summary(added: flow.added!),
            SizedBox(height: metrics.spacingLg),
            SubscriptionDetailsBody(
              providerId: flow.added!.providerId,
              showServers: false,
            ),
          ] else if (flow.scan case final scan?) ...[
            _ScannerView(flow: flow, scan: scan),
            // The footer sits `spacing-sm` below; the design leaves `spacing-md`.
            SizedBox(height: metrics.spacing2xs),
          ] else
            // The field takes what the container leaves; Paste and the formats
            // keep their place under it (K7).
            BudgetedColumn(
              budget: GlitchPanelBodyBudget.maybeOf(context),
              minimumHeight:
                  (2 * GlitchField.textVerticalPadding +
                      GlitchField.minimumCodeLines *
                          GlitchField.codeLineHeight) *
                  metrics.scale,
              stretching: AddConfigField(flow: flow, remote: remote),
              fixed: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: metrics.spacingMd),
                  if (showPaste) ...[
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GlitchButton.secondary(
                        label: context.t.accessibility.paste,
                        icon: tokens.icons.paste,
                        onPressed: flow.fieldLocked ? null : flow.paste,
                      ),
                    ),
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
                                ? GlitchButton.link(
                                  label: context.t.deviceLink.sendToTv,
                                  icon: tokens.icons.sendToTv,
                                  onPressed: flow.openSendToTv,
                                )
                                : null,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// AM8, AM9 and AM19: F20's camera view where the field was.
class _ScannerView extends StatefulWidget {
  const _ScannerView({required this.flow, required this.scan});

  final AddConfigFlow flow;
  final AddConfigScan scan;

  @override
  State<_ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<_ScannerView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Coming back from the system's settings, where access may have been given.
    _lifecycle = AppLifecycleListener(
      onResume: () {
        if (widget.scan == AddConfigScan.denied) {
          unawaited(widget.flow.startScanning());
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = context.t.addConfig.camera;
    final flow = widget.flow;

    return GlitchCameraView(
      state: switch (widget.scan) {
        AddConfigScan.starting ||
        AddConfigScan.reading => GlitchCameraState.scanning,
        AddConfigScan.denied => GlitchCameraState.denied,
        AddConfigScan.unavailable => GlitchCameraState.unavailable,
      },
      deniedLabel: camera.off,
      unavailableLabel: camera.unavailable,
      allowLabel: camera.allow,
      feed: switch ((widget.scan, flow.scanCamera)) {
        (AddConfigScan.reading, final camera?) => ScannerPreview(
          controller: camera,
        ),
        _ => null,
      },
      onAllow: flow.allowCamera,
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
          children: [
            Text(
              translations.subscriptionKind,
              style: tokens.typography.title.copyWith(color: colors.fg),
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

class _Summary extends StatelessWidget {
  const _Summary({required this.added});

  final AddedSubscription added;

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
    if (flow.scan != null) return _ScannerActions(flow: flow);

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

class _ScannerActions extends StatelessWidget {
  const _ScannerActions({required this.flow});

  final AddConfigFlow flow;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Padding(
      padding: EdgeInsets.only(
        left: GlitchEffects.buttonPrimaryReach * metrics.scale,
      ),
      child: Row(
        spacing: metrics.spacingSm,
        children: [
          Expanded(
            child: GlitchButton.primary(
              label: context.t.addConfig.enterManually,
              block: true,
              onPressed: flow.enterManually,
            ),
          ),
          GlitchButton.secondaryIcon(
            icon: tokens.icons.paste,
            semanticLabel: context.t.accessibility.paste,
            onPressed: flow.paste,
          ),
        ],
      ),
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
