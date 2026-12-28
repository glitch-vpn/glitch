// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/open_kill_switch_setting.dart';
import '../../../core/l10n/failure_text.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../core/ui/own_route.dart';
import '../../../data/data_providers.dart';
import '../../../data/net/device_link/link_invitation.dart';
import '../../../data/net/fetch_leave.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../i18n/translations.g.dart';
import '../application/add_config_flow.dart';
import '../application/config_sender.dart';
import '../application/home_notifier.dart';
import '../application/let_through_offer.dart';
import '../application/pasted_link_reader.dart';
import '../application/qr_scan_flow.dart';
import '../application/qr_scanner.dart';
import '../application/send_to_tv_flow.dart';
import '../application/send_to_tv_from_options.dart';
import '../application/subscription_details.dart';
import 'add_config_stepper.dart';
import 'bypass_question.dart';

/// Where the open add stepper's flow is kept, so that every way of opening one
/// finds the stepper already on screen; and the Send to TV step a config's own
/// options opened, which a link from outside and the scanner read the same way.
class OpenAddConfig {
  AddConfigFlow? flow;

  /// The link of a stepper that closed for the kill switch's row in Settings:
  /// the next one opened with nothing of its own holds it.
  IncomingConfig? keptLink;

  /// Set by the television's first screen while it is open: whether it is the
  /// screen shown with nothing in its hands, the only moment a link from
  /// outside is handed to a flow already open.
  bool Function()? takesLinkFromOutside;

  /// Set by the television's Edit config while it is open: whether a config has
  /// arrived there and waits for Save.
  bool Function()? editHoldsReceived;
  SendToTvFromOptions? sendToTvFromOptions;

  /// A new add opens in its own container so a press begun on Done ends
  /// with the summary.
  bool closeSummary() {
    final open = flow;
    if (open == null || !open.canCloseSummary) return false;
    flow = null;
    open.container!.close();
    return true;
  }
}

final openAddConfigProvider = Provider<OpenAddConfig>((ref) => OpenAddConfig());

/// Where a routing link that reaches the stepper goes: the routing import,
/// which the settings feature owns and a feature never imports, so the app
/// shell fills this in.
class RoutingLinkHandler {
  Future<void> Function(String profileJson)? open;
}

final routingLinkHandlerProvider = Provider<RoutingLinkHandler>(
  (ref) => RoutingLinkHandler(),
);

/// Opens the add stepper: a drawer on the desktop, a sheet on the phone; when
/// one is already open only a finished summary gives way to Add. With [incomingServers], several
/// servers a link from outside carried, the stepper's field holds their text as
/// a paste would, and an open stepper that shows an empty field takes it. With
/// [replacing], marking what the person's own scan carried, an open stepper
/// takes servers or a confirmation over what its field holds. With [incoming],
/// a subscription or server a link from outside names, the stepper opens on its
/// confirmation, and an open stepper that is still idle shows it instead; one
/// already fetching is left as it is. With [sendToTvInvitation], an invitation a link from outside
/// carried, the stepper opens on Send to TV with its address and code filled
/// and its scanner closed; an open stepper that is idle takes it the same way.
/// With [connectedSendToTv], a Send to TV step whose link the scanner opened,
/// the stepper opens on it, at the choice of what to send. With
/// [replacedProviderId] the link in [incomingServers] takes the place of that
/// subscription's own. Opened with none of these, the stepper holds the
/// [OpenAddConfig.keptLink]. False where an open stepper left what it was handed.
Future<bool> showAddConfig(
  BuildContext context,
  WidgetRef ref, {
  IncomingConfigs? incomingServers,
  bool replacing = false,
  IncomingImport? incoming,
  LinkInvitation? sendToTvInvitation,
  SendToTvFlow? connectedSendToTv,
  int? replacedProviderId,
}) async {
  final open = ref.read(openAddConfigProvider);
  final plainAdd =
      incoming == null &&
      incomingServers == null &&
      sendToTvInvitation == null &&
      connectedSendToTv == null;
  final replacingSummary = plainAdd && open.closeSummary();
  final existing = open.flow;
  if (existing != null && !existing.isDisposed) {
    var taken = true;
    if (incomingServers != null) {
      taken = existing.fillIncomingServers(
        incomingServers.blob,
        replacing: replacing,
      );
      if (taken) existing.holdInput();
    }
    if (incoming != null) {
      taken = existing.confirmIncoming(incoming, replacing: replacing);
      if (taken) existing.holdInput();
    }
    if (sendToTvInvitation != null) {
      existing.openSendToTvFor(sendToTvInvitation);
    }
    if (connectedSendToTv != null) existing.adoptSendToTv(connectedSendToTv);
    return taken;
  }

  final kept = open.keptLink;
  open.keptLink = null;
  if (plainAdd) {
    switch (kept) {
      case IncomingConfigs():
        incomingServers = kept;
      case IncomingImport():
        incoming = kept;
      case null:
    }
  }

  final flow = newAddConfigFlow(
    ref,
    incomingServers: incomingServers,
    replacedProviderId: replacedProviderId,
    incoming: incoming,
    scanner: context.shellMode.hasCamera ? ref.read(qrScannerProvider) : null,
    scanHost: ref.read(qrScanHostProvider),
    openSender: ref.read(configSenderOpenerProvider),
  );
  if (sendToTvInvitation != null) flow.openSendToTvFor(sendToTvInvitation);
  if (connectedSendToTv != null) flow.adoptSendToTv(connectedSendToTv);
  if (replacingSummary || incoming != null || incomingServers != null) {
    flow.holdInput();
  }
  await showAddConfigPanel(context, flow: flow);
  return true;
}

/// A flow wired to the app: the home controller stores what it adds, the
/// routing import takes a routing link, and the reader is the one the app
/// uses. Every container of the stepper builds its flow here.
AddConfigFlow newAddConfigFlow(
  WidgetRef ref, {
  IncomingConfigs? incomingServers,
  IncomingConfig? incoming,
  QrScanner? scanner,
  QrScanHost? scanHost,
  ConfigSenderOpener? openSender,
  bool masksAddress = false,
  int? replacedProviderId,
}) {
  final controller = ref.read(homeControllerProvider.notifier);
  final routingHandler = ref.read(routingLinkHandlerProvider).open;
  return AddConfigFlow(
    addSubscription: controller.addSubscription,
    replaceSubscriptionLink: controller.replaceSubscriptionLink,
    deleteSubscription: controller.deleteProvider,
    addConfigs: controller.addConfigs,
    readLink: ref.read(pastedLinkReaderProvider),
    incomingServersText: incomingServers?.blob,
    incoming: incoming,
    onRoutingProfile:
        routingHandler == null
            ? null
            : (json) => unawaited(routingHandler(json)),
    masksAddress: masksAddress,
    replacedProviderId: replacedProviderId,
    scanner: scanner,
    scanHost: scanHost,
    openSender: openSender,
  );
}

/// Shows [flow] in its container and answers what it adds: a failure or a
/// stored config closes the container with its message, a landed subscription
/// stays on its summary until Done, and one that brought no servers stays on
/// step 3.1 with the step that works from there.
Future<void> showAddConfigPanel(
  BuildContext context, {
  required AddConfigFlow flow,
}) {
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;
  final report = repositoryFailureReporter(context);
  final mode = context.shellMode;
  final container = ProviderScope.containerOf(context, listen: false);
  final navigator = Navigator.of(context);
  final open = container.read(openAddConfigProvider);
  flow.askToBypass = BypassKillSwitch(context).askToAdd;

  return showGlitchPanel<void>(
    context,
    mode: mode,
    rebuildOn: flow,
    onOpened: () => open.flow = flow,
    onClosed: () {
      if (identical(open.flow, flow)) open.flow = null;
    },
    onGone: () {
      // A refused panel never mounts the footer that owns the flow.
      if (flow.container == null) flow.dispose();
    },
    builder: (panelContext) {
      void close() => closeOwnRoute(panelContext);
      final actions = AddConfigActions(
        flow: flow,
        close: close,
        toasts: toasts,
        translations: translations,
        report: report,
      );

      final content = addConfigStepperContent(
        panelContext,
        flow,
        onSubmit: actions.submit,
        onTryAgain: actions.tryAgain,
        onHeldPress: (held) {
          if (!held.opensSetting) {
            unawaited(actions.tryAgain(letThrough: held.leave()));
            return;
          }
          container.read(openAddConfigProvider).keptLink = flow.linkToKeep;
          close();
          openKillSwitchSetting(container, navigator);
        },
        onPasteLink: actions.pasteLink,
        fillSheet: !mode.isWide,
      );
      // The footer keeps one guard through the body's crossfade between steps.
      final footer = AddConfigExitGuard(
        flow: flow,
        onTryAgain: actions.tryAgain,
        child: content.footer ?? const SizedBox.shrink(),
      );
      if (content.slivers case final slivers?) {
        return GlitchPanelContent.slivers(
          title: content.title,
          icon: content.icon,
          onBack: content.onBack,
          holdsChoice: content.holdsChoice,
          bodyKey: content.bodyKey,
          slivers: slivers,
          footer: footer,
        ).withInputHeld(
          flow.inputHeld,
          onTransitionEnded: flow.endInputTransition,
        );
      }
      return GlitchPanelContent(
        title: content.title,
        icon: content.icon,
        onBack: content.onBack,
        holdsChoice: content.holdsChoice,
        bodyKey: content.bodyKey,
        body: content.body!,
        footer: footer,
        footerWhenShort: content.footerWhenShort,
      ).withInputHeld(
        flow.inputHeld,
        onTransitionEnded: flow.endInputTransition,
      );
    },
  );
}

/// What the stepper's Add and step 3.1's buttons do once the flow has answered, for
/// whichever container holds it: [close] ends the container.
class AddConfigActions {
  const AddConfigActions({
    required this.flow,
    required this.close,
    required this.toasts,
    required this.translations,
    required this.report,
  });

  final AddConfigFlow flow;
  final VoidCallback close;
  final GlitchToastMessenger? toasts;
  final Translations translations;
  final FailureReport<RepositoryFailure> report;

  Future<void> submit() async => _settle(await flow.submit());

  Future<void> tryAgain({FetchLeave? letThrough}) async =>
      _settle(await flow.tryAgain(letThrough: letThrough));

  Future<void> pasteLink() async => _settle(await flow.pasteLink());

  void _settle(AddConfigSubmission submission) {
    switch (submission) {
      case NothingSubmitted() ||
          SubscriptionAdded() ||
          SubscriptionNotFetched():
        return;
      case SubscriptionRefused(:final failure):
        close();
        report(Err(failure));
      case ConfigsStored(:final outcome):
        close();
        final message = _outcomeMessage(translations, outcome);
        if (message == null) return;
        toasts?.show(
          type:
              outcome.added > 0
                  ? GlitchToastType.success
                  : GlitchToastType.warning,
          message: message,
        );
    }
  }
}

String? _outcomeMessage(Translations translations, AddConfigOutcome outcome) {
  final parts = <String>[
    if (outcome.added > 0) translations.addConfig.added(count: outcome.added),
    if (outcome.duplicates > 0)
      translations.addConfig.duplicates(count: outcome.duplicates),
    ...configRejectionLines(outcome.rejected, translations),
    if (outcome.unstored.isNotEmpty)
      translations.addConfig.unstored(count: outcome.unstored.length),
  ];
  return parts.isEmpty ? null : parts.join('\n');
}

/// Asks before a close throws away a recognised subscription link (F13, AS7
/// and AM7) or stops a running first fetch. Every
/// close — ×, Esc, the scrim, a swipe, the system back — reaches it through
/// `maybePop`.
///
/// Over step 3.1 the person's return from the provider's page calls
/// [onTryAgain], and [AddConfigTriesFollower] follows the app's own tries.
class AddConfigExitGuard extends ConsumerStatefulWidget {
  const AddConfigExitGuard({
    required this.flow,
    required this.onTryAgain,
    required this.child,
    super.key,
  });

  final AddConfigFlow flow;
  final VoidCallback onTryAgain;
  final Widget child;

  @override
  ConsumerState<AddConfigExitGuard> createState() => _AddConfigExitGuardState();
}

class _AddConfigExitGuardState extends ConsumerState<AddConfigExitGuard> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    widget.flow.container = (
      isOnTop: () => mounted && isOwnRouteOnTop(context),
      close: () => closeOwnRoute(context),
    );
    _lifecycle = AppLifecycleListener(
      onResume: () {
        // Nobody pressed for it, so it asks nothing.
        if (widget.flow.takeReturnFromPage() &&
            !ref.read(letThroughOfferedProvider)) {
          widget.onTryAgain();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    widget.flow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlitchPanelExitGuard(
      canPop: !widget.flow.asksBeforeClosing,
      confirm: (context) => confirmAddConfigExit(context, widget.flow),
      child: AddConfigTriesFollower(flow: widget.flow, child: widget.child),
    );
  }
}

/// Shows on step 3.1 of [flow] what the app's own tries of its subscription come
/// to: the reason the last one met, and the summary of the servers one brought.
/// It is rebuilt with [flow] by the container it stands in.
class AddConfigTriesFollower extends ConsumerWidget {
  const AddConfigTriesFollower({
    required this.flow,
    required this.child,
    super.key,
  });

  final AddConfigFlow flow;
  final Widget child;

  /// Hands the flow what stands once the frame is drawn, since the flow
  /// rebuilds its container.
  void _follow(BuildContext context, WidgetRef ref, int providerId) {
    final subscription = ref.watch(openSubscriptionProvider(providerId));
    final fetching = ref.watch(fetchingSubscriptionsProvider);
    if (subscription == null) return;
    final current = subscription.providerId;
    final running = fetching.contains(providerId) || fetching.contains(current);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!context.mounted || flow.storedProviderId != providerId) return;
      final noServers = subscription.noServers;
      flow.followTries(running: running, noServers: noServers);
      if (running || noServers != null) return;
      final arrived = await ref
          .read(homeControllerProvider.notifier)
          .arrivedSubscription(current);
      if (context.mounted && arrived != null) flow.showArrived(arrived);
    });
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (flow.step == AddConfigStep.noServers && flow.linkIsStored) {
      if (flow.storedProviderId case final providerId?) {
        _follow(context, ref, providerId);
      }
    }
    return child;
  }
}

/// Asks, in F13's dialog, whether to throw away what the stepper holds, and
/// when the answer is yes stops a running first fetch. True when the container
/// may close; a refused deletion is reported and leaves it open.
Future<bool> confirmAddConfigExit(
  BuildContext context,
  AddConfigFlow flow,
) async {
  final translations = context.t;
  final fetching = flow.step == AddConfigStep.fetching;
  final report = repositoryFailureReporter(context);
  final discard = await showGlitchDialog(
    context,
    title: translations.addConfig.exit.title,
    body: translations.addConfig.exit.body,
    cancel: translations.common.cancel,
    verb: translations.addConfig.exit.verb,
    icon: context.tokens.icons.discardPending,
    mode: context.shellMode,
  );
  if (!discard || !context.mounted) return false;

  if (fetching) {
    final deleted = await flow.stopFetching();
    if (deleted case Err()) {
      report(deleted);
      return false;
    }
  }
  return true;
}
