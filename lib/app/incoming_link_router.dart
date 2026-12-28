// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/failure_text.dart';
import '../core/layout/shell_mode.dart';
import '../core/result.dart';
import '../core/ui/failure_reporter.dart';
import '../core/ui/glitch_container_route.dart' show topRoute, workBegun;
import '../core/ui/glitch_toast.dart';
import '../data/net/device_link/link_direction.dart';
import '../data/net/device_link/link_invitation.dart';
import '../data/sources/incoming_link.dart';
import '../data/vpn/received_document.dart' show ReceivedReport;
import '../features/diagnostics/application/diagnostics_controller.dart';
import '../features/home/application/add_config_flow.dart';
import '../features/home/application/device_link_steps.dart'
    show DeviceLinkStep;
import '../features/home/application/qr_scan_flow.dart' show qrScanHostProvider;
import '../features/home/presentation/add_config_panel.dart';
import '../features/home/presentation/tv/tv_add_config.dart';
import '../features/settings/presentation/routing_import_panel.dart';
import '../i18n/translations.g.dart';
import 'first_run/first_run_import_launch.dart';
import 'receive_from_tv/receive_from_tv_panel.dart';

/// Opens what a link carries, whether it came from outside the app or from the
/// «Scan QR code» sheet: a subscription or a server goes to Add configuration's
/// confirmation, several servers to its field, a routing profile to its import.
///
/// On the television a subscription, a server or several servers open the TV's
/// own confirmation (`pushTvIncomingConfig`), and a device link does nothing.
///
/// A device link's invitation differs between the two. From outside it only
/// fills Send to TV or Receive from TV and waits for Connect, since any app or
/// web page can fire such a link. A scan is the person's own action, so the
/// sheet passes [connectNow] and the link opens at once. A [connectNow] also
/// marks the link as the person's own scan, so servers and a confirmation
/// replace what the open stepper's field holds.
///
/// A link from outside never closes, replaces or stops what the person has
/// begun, wherever it stands ([isTransferInUse], [workBegun]): it is left
/// out, and the answer is false. Over anything else it opens, and a finished add
/// stepper closes for it ([OpenAddConfig.closeSummary]).
Future<bool> openIncomingLink(
  BuildContext context,
  WidgetRef ref,
  IncomingLink incoming, {
  Future<void> Function(LinkInvitation invitation)? connectNow,
}) async {
  final fromScanner = connectNow != null;
  final openAddConfig = ref.read(openAddConfigProvider);
  bool mayOpen() {
    if (!fromScanner) {
      openAddConfig.closeSummary();
      if (_isWorkBegun(context, ref)) return false;
    }
    GlitchToastMessenger.maybeOf(context)?.dismissTopic(leftOutLinkTopic);
    return true;
  }

  switch (incoming) {
    case final IncomingConfig config:
      if (!fromScanner && _isShown(config, openAddConfig.flow?.confirming)) {
        return true;
      }
      if (!mayOpen()) return false;
      // The first run leaves its add step out once an import is under way.
      if (!fromScanner) ref.read(firstRunImportLaunchProvider.notifier).mark();
      if (context.shellMode.isTelevision) {
        return pushTvIncomingConfig(context, ref, incoming: config);
      }
      return showAddConfig(
        context,
        ref,
        incoming: config is IncomingImport ? config : null,
        incomingServers: config is IncomingConfigs ? config : null,
        replacing: fromScanner,
      );
    case IncomingRoutingProfile(:final json):
      return openRoutingLink(context, ref, json, mayOpen: mayOpen);
    case IncomingDeviceLink(:final invitation):
      // The television is always the listener and has no Send to TV, so it
      // answers neither direction.
      if (context.shellMode.isTelevision) return true;
      if (connectNow != null) {
        await connectNow(invitation);
        return true;
      }
      if (!mayOpen()) return false;
      await _openDeviceLink(context, ref, invitation);
      return true;
    case final IncomingRefused refused:
      GlitchToastMessenger.maybeOf(context)?.show(
        type: GlitchToastType.warning,
        message: refused.localized(context.t),
      );
      return true;
  }
}

/// The toast about a link that was left out. It goes once another link opens.
const leftOutLinkTopic = 'link-left-out';

bool _isWorkBegun(BuildContext context, WidgetRef ref) =>
    isTransferInUse(ref) || workBegun(context).stands;

/// The question about a link that was left out: whether to open it, and what is
/// lost with what stands. The words alone where nothing below is true.
String openLinkQuestion(BuildContext context, WidgetRef ref) {
  final words = context.t.configImport;
  final diagnostics =
      ref.exists(diagnosticsControllerProvider)
          ? ref.read(diagnosticsControllerProvider)
          : null;
  if (diagnostics is DiagnosticsRunning) return words.openStopsDiagnostics;

  final receiving = ref.read(openReceiveFromTvProvider).flow;
  if (diagnostics is DiagnosticsFinished && !diagnostics.handedOver ||
      receiving?.received is ReceivedReport && !receiving!.handedOver) {
    return words.openLosesReport;
  }

  final openAddConfig = ref.read(openAddConfigProvider);
  final addFlow = _openAddFlow(ref);
  if (addFlow?.confirmsDeviceTransfer == true ||
      openAddConfig.editHoldsReceived?.call() == true) {
    return words.openLosesReceived;
  }
  if (addFlow != null && _isFirstFetch(addFlow)) return words.openDropsPrevious;

  final begun = workBegun(context);
  final importsRouting = ref.read(openRoutingImportProvider).open;
  final steps = _openSteps(ref);
  // These panels hold what arrived or is on its way too, which nobody entered.
  final holdsArrived = isTransferInUse(ref) || importsRouting;
  final losesInput =
      begun.text ||
      (holdsArrived
          ? addFlow?.holdsText == true || steps.any((step) => step.holdsFields)
          : begun.choice);
  if (losesInput) return words.openLosesInput;

  // The link of a Receive from TV has ended once its document is here.
  final linksToTv =
      _topBarScanConnects(ref) ||
      addFlow?.scanConnecting == true ||
      receiving?.received == null && steps.any((step) => step.holdsInput);
  if (linksToTv) return words.openEndsTvLink;

  final dropsPrevious =
      importsRouting ||
      addFlow != null &&
          (addFlow.confirming != null || addFlow.asksBeforeClosing);
  return dropsPrevious ? words.openDropsPrevious : context.t.linkWarning.title;
}

/// The first fetch of a subscription, which a close would leave out.
bool _isFirstFetch(AddConfigFlow flow) =>
    flow.step == AddConfigStep.fetching && flow.asksBeforeClosing;

/// Closes what the person has begun, with no further question. False where it
/// stays: a subscription that could not be deleted, which is told.
Future<bool> giveUpWorkBegun(BuildContext context, WidgetRef ref) async {
  final navigator = Navigator.of(context);
  final flow = _openAddFlow(ref);
  if (flow != null && _isFirstFetch(flow)) {
    final report = repositoryFailureReporter(context);
    final stopped = await flow.stopFetching();
    if (stopped is Err) {
      report(stopped);
      return false;
    }
  }
  while (context.mounted && _isWorkBegun(context, ref)) {
    if (topRoute(navigator)?.isFirst ?? true) return false;
    navigator.pop();
    // What a route held is let go in the turn after its pop.
    await Future<void>.delayed(Duration.zero);
  }
  return context.mounted;
}

/// A second press of the link whose confirmation is on screen.
bool _isShown(IncomingConfig link, IncomingConfig? confirming) => switch ((
  link,
  confirming,
)) {
  (IncomingSubscription(:final url), IncomingSubscription(url: final shown)) =>
    url == shown,
  (IncomingServer(:final blob), IncomingServer(blob: final shown)) =>
    blob == shown,
  (IncomingConfigs(:final blob), IncomingConfigs(blob: final shown)) =>
    blob == shown,
  _ => false,
};

/// Fills an open, untouched step of the direction [invitation] names, or opens
/// one, which may replace an untouched step of the other direction. Nothing
/// connects until the person taps.
Future<void> _openDeviceLink(
  BuildContext context,
  WidgetRef ref,
  LinkInvitation invitation,
) async {
  for (final step in _openSteps(ref)) {
    if (step.direction == invitation.direction && step.isUntouched) {
      return step.fillFromLink(invitation);
    }
  }
  switch (invitation.direction) {
    case LinkDirection.toListener:
      await showAddConfig(context, ref, sendToTvInvitation: invitation);
    case LinkDirection.fromListener:
      await showReceiveFromTv(context, invitation: invitation);
  }
}

/// Whether a notice or a link opened now would take the place of a stepper or a
/// link to a TV that the person is working in.
bool isTransferInUse(WidgetRef ref) {
  final addFlow = _openAddFlow(ref);
  return _openSteps(ref).any((step) => step.holdsInput) ||
      _topBarScanConnects(ref) ||
      addFlow != null &&
          (addFlow.holdsInput ||
              // The television's typing, receiving or file picking.
              ref.read(openAddConfigProvider).takesLinkFromOutside?.call() ==
                  false);
}

AddConfigFlow? _openAddFlow(WidgetRef ref) {
  final flow = ref.read(openAddConfigProvider).flow;
  return flow == null || flow.isDisposed ? null : flow;
}

bool _topBarScanConnects(WidgetRef ref) =>
    ref.read(qrScanHostProvider).topBarScan?.isConnecting ?? false;

/// The device-link steps on screen.
List<DeviceLinkStep> _openSteps(WidgetRef ref) {
  final openAddConfig = ref.read(openAddConfigProvider);
  final sendToTv = _openAddFlow(ref)?.sendToTv;
  final fromOptions = openAddConfig.sendToTvFromOptions;
  final receiveFlow = ref.read(openReceiveFromTvProvider).flow;
  return [
    if (sendToTv != null) sendToTv,
    if (fromOptions != null) fromOptions.flow,
    if (receiveFlow != null) receiveFlow,
  ];
}
