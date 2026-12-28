// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/deadline.dart';
import '../../../core/format/notice_markup.dart';
import '../../../core/format/subscription_usage.dart';
import '../../../core/format/units.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_button_pair.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/config_editor/budgeted_column.dart';
import '../../../core/ui/glitch_field.dart';
import '../../../core/ui/glitch_panel_body_budget.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../core/ui/own_route.dart';
import '../../../core/ui/remote_controls.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/l10n/no_servers_text.dart';
import '../../../core/time/clock.dart';
import '../../../core/ui/link_warning.dart';
import '../../../core/ui/notice_text.dart';
import '../../../core/utils/open_url.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/fetch_leave.dart';
import '../../../data/net/no_servers.dart';
import '../../../data/vpn/windows_kill_switch.dart';
import '../../../i18n/translations.g.dart';
import '../application/add_config_flow.dart';
import '../application/home_notifier.dart';
import '../application/let_through_offer.dart';
import '../application/no_servers_step.dart';
import '../application/send_to_tv_flow.dart';
import '../application/subscription_details.dart';
import 'add_config_typing.dart';
import 'held_download.dart';
import 'link_confirm.dart';
import 'provider_words_card.dart';
import 'qr_scan_view.dart';
import 'send_to_tv_step.dart';
import 'subscription_details_body.dart';
import 'supported_formats.dart';

/// K7: the add stepper's content for [flow], as the container holds it. The
/// actions are the footer, so a drawer pins them to its bottom and a sheet
/// keeps them under the body.
///
/// [onTryAgain] is step 3.1's and [onPasteLink] that step's and Paste's; the
/// caller owns them because a refusal closes the container. [onHeldPress] is step
/// 3.1's button while the kill switch goes before the subscription's reason. In
/// a drawer that step's buttons stand with its words under the field: the
/// drawer's foot is a window away from them.
///
/// [fillSheet] holds a phone's sheet at K7's height from one step to the
/// next; a drawer fills its own height.
GlitchPanelContent addConfigStepperContent(
  BuildContext context,
  AddConfigFlow flow, {
  required VoidCallback onSubmit,
  required VoidCallback onTryAgain,
  required ValueChanged<HeldDownload> onHeldPress,
  required VoidCallback onPasteLink,
  bool fillSheet = false,
}) {
  final step = flow.step;
  final translations = context.t.addConfig;

  if (flow.sendToTv case final sendToTv?) {
    if (sendToTv.scan case final scan?) {
      return qrScanContent(
        context,
        scan,
        onBack: sendToTv.leaveScanner,
        holdsChoice: flow.holdsInput,
      );
    }
    final footer = AddConfigStepperActions(
      flow: flow,
      onSubmit: onSubmit,
      onTryAgain: onTryAgain,
      onHeldPress: onHeldPress,
      onPasteLink: onPasteLink,
      onClose: () => closeOwnRoute(context),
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
        holdsChoice: flow.holdsInput,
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
        holdsChoice: flow.holdsInput,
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
      holdsChoice: flow.holdsInput,
      bodyKey: sendToTv.phase,
      body: AddConfigStepperBody(
        flow: flow,
        onPasteLink: onPasteLink,
        fillSheet: fillSheet,
      ),
      footer: footer,
    );
  }

  if (flow.scan case final scan? when step == AddConfigStep.scanner) {
    return qrScanContent(
      context,
      scan,
      onBack: flow.leaveScanner,
      holdsChoice: flow.holdsInput,
    );
  }

  final actions = AddConfigStepperActions(
    flow: flow,
    onSubmit: onSubmit,
    onTryAgain: onTryAgain,
    onHeldPress: onHeldPress,
    onPasteLink: onPasteLink,
    onClose: () => closeOwnRoute(context),
  );
  final actionsUnderField = !fillSheet && step == AddConfigStep.noServers;
  return GlitchPanelContent(
    title:
        step != AddConfigStep.added
            ? translations.title
            : flow.addedIsNew
            ? translations.addedTitle
            : context.t.subscriptionDetails.title,
    icon: context.tokens.icons.vpnLock,
    holdsChoice: flow.holdsInput,
    bodyKey: step == AddConfigStep.added || step == AddConfigStep.linkConfirm,
    body: AddConfigStepperBody(
      flow: flow,
      onPasteLink: onPasteLink,
      fillSheet: fillSheet,
      actionsUnderField: actionsUnderField ? actions : null,
    ),
    footer: actionsUnderField ? null : actions,
    footerWhenShort: actionsUnderField ? null : actions,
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
    this.onPasteLink,
    this.fillSheet = false,
    this.showPaste = true,
    this.actionsUnderField,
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

  /// Paste's press; null where [showPaste] is false.
  final VoidCallback? onPasteLink;
  final bool fillSheet;

  /// False where there is no clipboard to take from (the television).
  final bool showPaste;

  /// Step 3.1's buttons where they stand under its words; null leaves them to
  /// the container's footer.
  final Widget? actionsUnderField;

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
        // A sheet keeps step 3.1's words at its foot, where the loader was.
        mainAxisAlignment:
            step == AddConfigStep.noServers
                ? MainAxisAlignment.spaceBetween
                : MainAxisAlignment.start,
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
          ] else ...[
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
                        // Paste link is that reason's step, and two would paste.
                        if (showPaste && !flow.needsAnotherLink) ...[
                          SizedBox(height: metrics.spacingMd),
                          _PasteRow(flow: flow, onPaste: onPasteLink),
                        ],
                        if (step != AddConfigStep.noServers)
                          SizedBox(height: metrics.spacingMd),
                        // Not over one that has brought nothing: «valid»
                        // would say the opposite of what it came to.
                        if (step == AddConfigStep.fetching) ...[
                          if (flow.storedProviderId == null)
                            const _FetchingKind(),
                        ] else if (step != AddConfigStep.noServers)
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
            if (step == AddConfigStep.noServers)
              Padding(
                padding: EdgeInsets.only(
                  top:
                      actionsUnderField == null
                          ? metrics.spacingSm
                          : metrics.spacingLg,
                ),
                child: _NoServersWords(flow: flow, remote: remote),
              ),
            if (actionsUnderField case final actions?)
              Padding(
                padding: EdgeInsets.only(top: metrics.spacingSm),
                child: actions,
              ),
          ],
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
      (_, final error?) => (
        GlitchFieldTone.error,
        switch (error) {
          AddConfigFieldError.unreadable => translations.noLinkOrConfig,
          AddConfigFieldError.several => translations.oneLinkOnly,
          AddConfigFieldError.encrypted => translations.appLinks(
            app: flow.encryptedFor!,
          ),
        },
      ),
      (AddConfigStep.warnedLink, _) => (
        GlitchFieldTone.warning,
        flow.addressWarning?.localized(context.t),
      ),
      _ => (GlitchFieldTone.none, null),
    };

    final enabled =
        !flow.fieldLocked &&
        (remote == null || step != AddConfigStep.noServers);
    final field = GlitchField.configEditor(
      controller: flow.input,
      semanticLabel: context.t.serverSelection.shareRows.config,
      placeholder: translations.fieldPlaceholder,
      tone: tone,
      message: message,
      messageLine: message != null,
      enabled: enabled,
      readOnly: remote != null,
    );
    if (remote case final remote?) {
      return remote.stop(
        label: translations.tvFieldPlaceholder,
        radius: context.tokens.metrics.roundControl,
        enabled: enabled,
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
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: tokens.metrics.spacingXs,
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

/// Step 4's name and facts of the subscription just added.
class AddedSummary extends ConsumerWidget {
  const AddedSummary({required this.added, this.nameMaxLines, super.key});

  final AddedSubscription added;

  /// In a fixed lead the warning takes the second line of the name.
  /// Null lets the name wrap freely.
  final int? nameMaxLines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final facts = context.t.addConfig.facts;
    final details = ref.watch(subscriptionDetailsProvider(added.providerId));
    final summary =
        details == null
            ? added
            : AddedSubscription.fromSubscription(
              details.subscription,
              serverCount: details.serverCount,
              refused: details.refused,
            );

    final translations = context.t;
    final warning = watchDated(
      ref,
      [summary.expiresAt, summary.refillAt],
      (now) => switch (providerFact(
        state: summary.state,
        expiresAt: summary.expiresAt,
        now: now,
        isRefilled: hasRefilled(summary.refillAt, now),
        usage: SubscriptionUsage(
          used: summary.trafficUsed,
          total: summary.trafficTotal,
        ),
      )) {
        ProviderPaymentRequired() =>
          translations.serverSelection.meta.paymentRequired,
        ProviderExpiry(deadline: DeadlineLapsed()) =>
          translations.subscription.expired,
        ProviderUpdateRejected() => translations.subscription.updateRejected,
        ProviderTrafficEnded() =>
          translations.subscription.noServers.trafficUsed,
        ProviderExpiry() || ProviderTraffic() || ProviderServerCount() => null,
      },
    );

    final entries = [
      (facts.servers, '${summary.serverCount}'),
      if (summary.trafficTotal case final total?)
        (facts.trafficLimit, formatBytes(total, context.t.notification.units)),
      if (summary.refillAt case final refill?)
        (facts.trafficReset, formatDate(refill)),
      if (summary.expiresAt case final expires?)
        (facts.expires, formatDate(expires)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingMd,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              summary.name,
              maxLines:
                  warning == null || nameMaxLines == null ? nameMaxLines : 1,
              overflow: nameMaxLines == null ? null : TextOverflow.ellipsis,
              style: tokens.typography.title.copyWith(color: colors.fg),
            ),
            if (warning != null)
              Text(
                warning,
                style: tokens.typography.bodyS.copyWith(color: colors.dangerFg),
              ),
          ],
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
        if (summary.refused.isNotEmpty)
          Text(
            configRejectionLines(summary.refused, context.t).join('\n'),
            style: tokens.typography.label.copyWith(color: colors.mutedFg),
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
/// a loading button while it runs, the way on from no servers, Done once the
/// summary shows.
class AddConfigStepperActions extends StatelessWidget {
  const AddConfigStepperActions({
    required this.flow,
    required this.onSubmit,
    required this.onTryAgain,
    required this.onPasteLink,
    required this.onClose,
    this.onHeldPress,
    this.remote,
    super.key,
  });

  /// The fetching line is a 24 line with `spacing-xs` above and below, then
  /// `spacing-xs` to the button.
  static const fetchingLineHeight = 24.0;

  /// `spacing-xs`, as the metrics hold it unscaled.
  static const actionsSpacing = 8.0;

  /// The height the actions take for [step] with the buttons [density] draws,
  /// in the page's unscaled pixels.
  static double heightOf(AddConfigStep step, GlitchDensity density) {
    final buttonHeight = GlitchMetrics(density: density).control;
    return switch (step) {
      AddConfigStep.fetching =>
        fetchingLineHeight + 3 * actionsSpacing + buttonHeight,
      _ => buttonHeight,
    };
  }

  final AddConfigFlow flow;
  final VoidCallback onSubmit;
  final VoidCallback onTryAgain;
  final VoidCallback onPasteLink;

  /// Null where no kill switch of the app's can hold a download.
  final ValueChanged<HeldDownload>? onHeldPress;

  /// Step 3.1's Later and the summary's Done: the container is closed.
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
      AddConfigStep.noServers => _NoServersActions(
        flow: flow,
        onTryAgain: onTryAgain,
        onHeldPress: onHeldPress,
        onPasteLink: onPasteLink,
        onLater: onClose,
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
/// disabled while the fetch runs.
class _PasteRow extends StatelessWidget {
  const _PasteRow({required this.flow, required this.onPaste});

  final AddConfigFlow flow;
  final VoidCallback? onPaste;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final paste = GlitchButton.secondary(
      label: context.t.accessibility.paste,
      icon: tokens.icons.paste,
      block: flow.offersScan,
      onPressed: flow.inputLocked ? null : onPaste,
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
          onPressed: flow.inputLocked ? null : flow.openScanner,
        ),
      ],
    );
  }
}

/// Step 3.1's buttons: Later, which closes over a subscription that is stored,
/// and the one step that works from the reason. A link that is not stored has
/// no Later, since closing would drop it.
class _NoServersActions extends ConsumerWidget {
  const _NoServersActions({
    required this.flow,
    required this.onTryAgain,
    required this.onHeldPress,
    required this.onPasteLink,
    required this.onLater,
    required this.remote,
  });

  final AddConfigFlow flow;
  final VoidCallback onTryAgain;
  final ValueChanged<HeldDownload>? onHeldPress;
  final VoidCallback onPasteLink;
  final VoidCallback onLater;
  final RemoteControls? remote;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final icons = context.tokens.icons;
    final t = context.t;
    final reason = flow.noServers?.reason;
    // A television has neither a browser nor a clipboard.
    final step =
        reason == null || remote != null
            ? const FetchAgain()
            : noServersStepFor(
              reason,
              ref.watch(subscriptionsProvider).value?[flow.storedProviderId],
              unopened: flow.unopenedPages,
            );
    final held = onHeldPress == null ? null : _watchHeldDownload(ref, flow, t);
    final (icon, label, onPressed) = switch (step) {
      _ when held != null => (
        held.opensSetting ? null : icons.refresh,
        held.button,
        () => onHeldPress!(held),
      ),
      FetchAgain() => (icons.refresh, t.appUpdate.tryAgain, onTryAgain),
      PasteAnotherLink() => (
        icons.paste,
        t.subscription.pasteLink,
        onPasteLink,
      ),
      OpenProviderPage(:final page, :final address) => (
        switch (page) {
          ProviderPage.account || ProviderPage.renew => icons.account,
          ProviderPage.support => icons.support,
        },
        switch (page) {
          ProviderPage.account => t.serverSelection.account,
          ProviderPage.renew => t.serverSelection.renew,
          ProviderPage.support => t.serverSelection.support,
        },
        () => unawaited(_openPage(flow, address)),
      ),
    };

    final loading = flow.appIsTrying;
    final action = _wrapForRemote(
      context,
      remote,
      label,
      loading ? null : onPressed,
      GlitchButton.secondary(
        label: label,
        icon: icon,
        block: true,
        loading: loading,
        onPressed: loading ? null : onPressed,
      ),
      loading: loading,
    );
    if (!flow.linkIsStored) return action;

    final buttons = GlitchButtonPair.hugging(
      leading: _wrapForRemote(
        context,
        remote,
        t.appUpdate.later,
        onLater,
        GlitchButton.secondary(
          label: t.appUpdate.later,
          block: true,
          onPressed: onLater,
        ),
        autofocus: false,
      ),
      trailing: action,
    );
    return remote?.sideways(buttons) ?? buttons;
  }
}

/// Null where step 3.1 has the subscription's own reason, or the app tries by
/// itself.
HeldDownload? _watchHeldDownload(
  WidgetRef ref,
  AddConfigFlow flow,
  Translations t,
) {
  final offered = ref.watch(letThroughOfferedProvider);
  if (flow.appIsTrying) return null;
  return heldDownload(
    t,
    origin: letThroughOriginOf(flow.askedUrl ?? ''),
    held:
        flow.killSwitchHolds ||
        offered && flow.noServers?.reason == NoServersReason.unreachable,
    offered: offered,
    holds: ref.watch(windowsKillSwitchHoldsProvider),
    last: flow.leave,
  );
}

/// Hands [address] to the browser. The stepper tries again when the person is
/// back, since what the page settled is why they went.
Future<void> _openPage(AddConfigFlow flow, String address) async {
  // The app can be back before the launch answers.
  flow.leaveForPage();
  if (!await openExternalUrl(address)) flow.pageDidNotOpen(address);
}

/// Step 3.1's words: the fact, another beside it where there is one, and what
/// the provider said, on a television with its support address in text. They
/// come into view as they appear, so a short sheet opens on them, with the field
/// a scroll up (AM44).
class _NoServersWords extends ConsumerStatefulWidget {
  const _NoServersWords({required this.flow, required this.remote});

  final AddConfigFlow flow;
  final RemoteControls? remote;

  @override
  ConsumerState<_NoServersWords> createState() => _NoServersWordsState();
}

class _NoServersWordsState extends ConsumerState<_NoServersWords> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || MediaQuery.viewInsetsOf(context).bottom > 0) return;
      unawaited(Scrollable.ensureVisible(context));
    });
  }

  @override
  Widget build(BuildContext context) {
    final flow = widget.flow;
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final t = context.t;

    final noServers = flow.noServers;
    final subscription =
        ref.watch(subscriptionsProvider).value?[flow.storedProviderId];
    final held = _watchHeldDownload(ref, flow, t);
    final words = switch (noServers) {
      _ when held != null => (title: held.title, detail: held.detail),
      null => (title: t.subscription.noServers.killSwitch, detail: null),
      final noServers => watchDated(
        ref,
        [noServers.expiresAt, noServers.refillAt],
        (now) =>
            noServersWords(t, noServers, subscription: subscription, now: now),
      ),
    };
    final providerText = noServers?.providerText;
    final supportAddress =
        widget.remote == null || noServers == null
            ? null
            : supportAddressFor(noServers.reason, subscription);

    // Where the stepper does not fit at this text size, the fact and the
    // buttons take the room the technical reason would (AM44).
    final budget = GlitchPanelBodyBudget.maybeOf(context);
    final short =
        budget != null &&
        budget <
            MediaQuery.textScalerOf(
              context,
            ).scale(AddConfigStepperBody.sheetHeight * metrics.scale);
    final detail =
        short &&
                held == null &&
                noServers?.reason == NoServersReason.unreachable
            ? null
            : words.detail;

    // The room of what stands under the title is kept while the app tries, so
    // nothing moves.
    Widget heldWhileTrying(Widget child) => Visibility(
      visible: !flow.appIsTrying,
      maintainSize: true,
      maintainAnimation: true,
      maintainState: true,
      child: child,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: metrics.spacingSm,
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: metrics.spacing2xs,
            children: [
              Text(
                flow.appIsTrying ? t.addConfig.fetching : words.title,
                style: tokens.typography.title.copyWith(color: colors.fg),
              ),
              if (detail != null)
                heldWhileTrying(
                  Text(
                    detail,
                    style: tokens.typography.bodyS.copyWith(
                      color: colors.mutedFg,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (providerText != null || supportAddress != null)
          heldWhileTrying(
            ProviderWordsCard(
              words:
                  providerText == null
                      ? null
                      : NoticeText(
                        widget.remote == null
                            ? providerText
                            : noticeWithoutBreaks(providerText),
                        color: colors.fg,
                        onOpenLink:
                            (address) => showLinkWarning(
                              context,
                              address,
                              open: (address) => _openPage(flow, address),
                              televisionBackLabel: t.addConfig.titleShort,
                            ),
                      ),
              fill: colors.surface2,
              supportAddress: supportAddress,
            ),
          ),
      ],
    );
  }
}
