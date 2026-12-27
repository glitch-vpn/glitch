// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/failure_text.dart';
import '../core/layout/shell_mode.dart';
import '../core/ui/glitch_toast.dart';
import '../data/net/device_link/link_direction.dart';
import '../data/net/device_link/link_invitation.dart';
import '../data/sources/incoming_link.dart';
import '../features/home/application/device_link_steps.dart';
import '../features/home/application/qr_scan_flow.dart' show qrScanHostProvider;
import '../features/home/presentation/add_config_panel.dart';
import '../features/home/presentation/tv/tv_add_config.dart';
import '../features/settings/presentation/routing_import_panel.dart';
import '../i18n/translations.g.dart';
import 'receive_from_tv/receive_from_tv_panel.dart';

/// Opens what a link carries, whether it came from outside the app or from the
/// «Scan QR code» sheet: a subscription or a server goes to Add configuration's
/// confirmation, several servers to its field, a routing profile to its import.
///
/// On the television a subscription, a server or several servers open the TV's
/// own confirmation (`pushTvIncomingConfig`); an open flow that is
/// in use, or whose first screen is not the one shown, stays as it is.
///
/// A device link's invitation differs between the two. From outside it only
/// fills Send to TV or Receive from TV and waits for Connect, since any app or
/// web page can fire such a link. A scan is the person's own action, so the
/// sheet passes [connectNow] and the link opens at once. A [connectNow] also
/// marks the link as the person's own scan, so servers and a confirmation
/// replace what the open stepper's field holds.
///
/// Over the summary of what was added a subscription, a server or several
/// servers from outside close the stepper and open in a container of their own
/// ([OpenAddConfig.closeSummary]).
///
/// A link from outside of any kind is ignored while an open device-link step
/// is connecting, holds a link or has typed fields, and while the top bar's
/// scanner is opening a TV's link: opening its panel would close the container
/// the step is in, and with it the person's link to a TV.
Future<void> openIncomingLink(
  BuildContext context,
  WidgetRef ref,
  IncomingLink incoming, {
  Future<void> Function(LinkInvitation invitation)? connectNow,
}) async {
  final toasts = GlitchToastMessenger.maybeOf(context);
  final translations = context.t;
  final fromScanner = connectNow != null;
  if (!fromScanner && _linksHeldOff(ref)) return;
  final openAddConfig = ref.read(openAddConfigProvider);

  switch (incoming) {
    case final IncomingImport link:
      if (!fromScanner) openAddConfig.closeSummary();
      if (context.shellMode.isTelevision) {
        await pushTvIncomingConfig(context, ref, incoming: link);
        break;
      }
      await showAddConfig(context, ref, incoming: link, replacing: fromScanner);
    case final IncomingConfigs servers:
      if (!fromScanner) openAddConfig.closeSummary();
      if (context.shellMode.isTelevision) {
        await pushTvIncomingConfig(context, ref, incoming: servers);
        break;
      }
      await showAddConfig(
        context,
        ref,
        incomingServers: servers,
        replacing: fromScanner,
      );
    case IncomingRoutingProfile(:final json):
      // Its drawer takes the stepper's place, and closing a stepper in use asks
      // first.
      if (!fromScanner && _addStepperInUse(ref)) break;
      await openRoutingLink(context, ref, json);
    case IncomingDeviceLink(:final invitation):
      // The television is always the listener and has no Send to TV, so it
      // answers neither direction.
      if (context.shellMode.isTelevision) break;
      if (connectNow != null) {
        await connectNow(invitation);
      } else {
        await _openDeviceLink(context, ref, invitation);
      }
    case final IncomingRefused refused:
      toasts?.show(
        type: GlitchToastType.warning,
        message: refused.localized(translations),
      );
  }
}

/// Fills the open Send to TV or Receive from TV with [invitation], or opens the
/// one its direction names. Nothing connects until the person taps.
Future<void> _openDeviceLink(
  BuildContext context,
  WidgetRef ref,
  LinkInvitation invitation,
) async {
  final route = routeDeviceLink(
    invitation.direction,
    _openSteps(ref),
    addStepperInUse: _addStepperInUse(ref),
  );

  switch (route) {
    case DeviceLinkIgnored():
      return;
    case DeviceLinkFillsStep(:final step):
      step.fillFromLink(invitation);
    case DeviceLinkOpensStep():
      switch (invitation.direction) {
        case LinkDirection.toListener:
          await showAddConfig(context, ref, sendToTvInvitation: invitation);
        case LinkDirection.fromListener:
          await showReceiveFromTv(context, invitation: invitation);
      }
  }
}

/// Whether a notice opened now would take the place of a stepper or a link to a
/// TV that the person is working in.
bool isTransferInUse(WidgetRef ref) =>
    _openSteps(ref).any((step) => step.holdsInput) ||
    _topBarScanConnects(ref) ||
    _addStepperHoldsInput(ref);

bool _addStepperHoldsInput(WidgetRef ref) {
  final flow = ref.read(openAddConfigProvider).flow;
  return flow != null && !flow.isDisposed && flow.holdsInput;
}

bool _linksHeldOff(WidgetRef ref) =>
    holdsOffLinks(_openSteps(ref)) || _topBarScanConnects(ref);

bool _topBarScanConnects(WidgetRef ref) =>
    ref.read(qrScanHostProvider).topBarScan?.isConnecting ?? false;

bool _addStepperInUse(WidgetRef ref) {
  final flow = ref.read(openAddConfigProvider).flow;
  return flow != null && !flow.isDisposed && flow.isInUse;
}

/// The device-link steps on screen.
List<DeviceLinkStep> _openSteps(WidgetRef ref) {
  final openAddConfig = ref.read(openAddConfigProvider);
  final addFlow = openAddConfig.flow;
  final sendToTv =
      addFlow == null || addFlow.isDisposed ? null : addFlow.sendToTv;
  final fromOptions = openAddConfig.sendToTvFromOptions;
  final receiveFlow = ref.read(openReceiveFromTvProvider).flow;
  return [
    if (sendToTv != null) sendToTv,
    if (fromOptions != null) fromOptions.flow,
    if (receiveFlow != null) receiveFlow,
  ];
}
