// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/result.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/glitch_toast.dart';
import '../../../data/sources/incoming_link.dart';
import '../../../i18n/translations.g.dart';
import '../application/add_config_flow.dart';
import '../application/home_notifier.dart';
import '../application/qr_scanner.dart';
import 'add_config_stepper.dart';

/// Where the open add stepper's flow is kept, so that every way of opening one
/// finds the stepper already on screen.
class OpenAddConfig {
  AddConfigFlow? flow;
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
/// one is already open no second one opens. With [incomingServers], several
/// servers a link from outside carried, the stepper holds them and its field
/// shows how many, and an open stepper that shows an empty field takes them. With
/// [incoming], a subscription or
/// server a link from outside names, the stepper opens on its confirmation, and
/// an open stepper that is still idle shows it instead; one already fetching is
/// left as it is. With [scan] the camera replaces the field, on the phone, which
/// alone has one.
Future<void> showAddConfig(
  BuildContext context,
  WidgetRef ref, {
  IncomingConfigs? incomingServers,
  IncomingImport? incoming,
  bool scan = false,
}) async {
  final open = ref.read(openAddConfigProvider);
  final existing = open.flow;
  if (existing != null && !existing.isDisposed) {
    if (incomingServers != null) {
      existing.holdIncomingServers(
        incomingServers,
        summary: context.t.addConfig.fromLink(
          n: incomingServers.servers.length,
        ),
      );
    }
    if (incoming != null) existing.confirmIncoming(incoming);
    if (scan) unawaited(existing.startScanning());
    return;
  }

  final hasCamera = !context.shellMode.isDesktop;

  final controller = ref.read(homeControllerProvider.notifier);
  final routingHandler = ref.read(routingLinkHandlerProvider).open;
  final flow = AddConfigFlow(
    addSubscription: controller.addSubscription,
    deleteSubscription: controller.deleteProvider,
    addConfigs: controller.addConfigs,
    incomingServers: incomingServers,
    incomingServersSummary:
        incomingServers == null
            ? ''
            : context.t.addConfig.fromLink(n: incomingServers.servers.length),
    incoming: incoming,
    onRoutingProfile:
        routingHandler == null
            ? null
            : (json) => unawaited(routingHandler(json)),
    scanner: hasCamera ? ref.read(qrScannerProvider) : null,
  );
  open.flow = flow;
  if (scan) unawaited(flow.startScanning());
  try {
    await showAddConfigPanel(context, flow: flow);
  } finally {
    if (identical(open.flow, flow)) open.flow = null;
  }
}

/// Shows [flow] in its container and answers what it adds: a failure or a
/// stored config closes the container with its message, a landed subscription
/// stays on its summary until Done, and one whose first fetch failed stays on
/// step 3.1 until Keep or Delete.
Future<void> showAddConfigPanel(
  BuildContext context, {
  required AddConfigFlow flow,
}) {
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;
  final report = repositoryFailureReporter(context);
  final mode = context.shellMode;

  return showGlitchPanel<void>(
    context,
    mode: mode,
    rebuildOn: flow,
    builder: (panelContext) {
      void close() => closeGlitchPanel(panelContext);

      Future<void> submit() async {
        final submission = await flow.submit();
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

      Future<void> deleteUnfetched() async {
        final deleted = await flow.deleteUnfetched();
        if (deleted case Err()) {
          report(deleted);
          return;
        }
        close();
      }

      final content = addConfigStepperContent(
        panelContext,
        flow,
        onSubmit: submit,
        onDeleteUnfetched: deleteUnfetched,
        fillSheet: !mode.isDesktop,
      );
      return GlitchPanelContent(
        title: content.title,
        icon: content.icon,
        bodyKey: content.bodyKey,
        body: content.body,
        // The footer outlives the body's crossfade between steps, so the flow
        // is held there.
        footer: AddConfigExitGuard(flow: flow, child: content.footer!),
      );
    },
  );
}

String? _outcomeMessage(Translations translations, AddConfigOutcome outcome) {
  final parts = <String>[
    if (outcome.added > 0) translations.addConfig.added(count: outcome.added),
    if (outcome.duplicates > 0)
      translations.addConfig.duplicates(count: outcome.duplicates),
    if (outcome.rejected.isNotEmpty)
      translations.addConfig.rejected(count: outcome.rejected.length),
    if (outcome.unstored.isNotEmpty)
      translations.addConfig.unstored(count: outcome.unstored.length),
  ];
  return parts.isEmpty ? null : parts.join(' · ');
}

/// Holds the stepper's [flow] for the life of its container, which is the life
/// of the footer it wraps, and asks before a close throws away a recognised
/// subscription link (F13, AS7 and AM7), stops a running first fetch, or
/// deletes a subscription whose first fetch failed (AS16 and AM18). Every close — ×, Esc, the scrim, a swipe, the
/// system back — reaches it through `maybePop`.
class AddConfigExitGuard extends StatefulWidget {
  const AddConfigExitGuard({
    required this.flow,
    required this.child,
    super.key,
  });

  final AddConfigFlow flow;
  final Widget child;

  @override
  State<AddConfigExitGuard> createState() => _AddConfigExitGuardState();
}

class _AddConfigExitGuardState extends State<AddConfigExitGuard> {
  @override
  void dispose() {
    widget.flow.dispose();
    super.dispose();
  }

  Future<void> _askBeforeClosing(bool didPop, Object? result) async {
    if (didPop) return;

    final translations = context.t;
    final flow = widget.flow;
    final failed = flow.step == AddConfigStep.fetchFailed;
    final fetching = flow.step == AddConfigStep.fetching;
    final report = repositoryFailureReporter(context);
    final (title, body, verb) =
        failed
            ? (
              translations.addConfig.exitFailed.title,
              translations.addConfig.exitFailed.body,
              translations.home.delete,
            )
            : (
              translations.addConfig.exit.title,
              translations.addConfig.exit.body,
              translations.addConfig.exit.verb,
            );
    final discard = await showGlitchDialog(
      context,
      title: title,
      body: body,
      cancel: translations.common.cancel,
      verb: verb,
      icon: context.tokens.icons.discardPending,
      mode: context.shellMode,
    );
    if (!discard || !mounted) return;

    if (failed || fetching) {
      final deleted =
          await (failed ? flow.deleteUnfetched() : flow.stopFetching());
      if (deleted case Err()) {
        report(deleted);
        return;
      }
    }
    if (mounted) closeGlitchPanel(context);
  }

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: !widget.flow.asksBeforeClosing,
    onPopInvokedWithResult: _askBeforeClosing,
    child: widget.child,
  );
}
