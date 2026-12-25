// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/shell_mode.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_container_route.dart';
import '../../core/ui/glitch_button_loader.dart';
import '../../core/ui/link_form.dart';
import '../../core/ui/own_route.dart';
import '../../data/net/device_link/link_invitation.dart';
import '../../data/vpn/received_document.dart';
import '../../features/connection_info/application/record_share_file.dart';
import '../../features/connection_info/presentation/record_share.dart';
import '../../features/diagnostics/presentation/diagnostics_panel.dart';
import '../../features/diagnostics/presentation/diagnostics_result.dart';
import '../../features/home/application/qr_scan_flow.dart';
import '../../features/home/application/qr_scanner.dart';
import '../../features/home/presentation/link_state_layout.dart';
import '../../features/home/presentation/qr_scan_view.dart';
import '../../i18n/translations.g.dart';
import 'receive_from_tv_flow.dart';
import 'receiving_link_opener.dart';

/// Where the open Receive from TV's flow is kept, so that a link from outside
/// finds it already on screen.
class OpenReceiveFromTv {
  ReceiveFromTvFlow? flow;
}

final openReceiveFromTvProvider = Provider<OpenReceiveFromTv>(
  (ref) => OpenReceiveFromTv(),
);

/// Opens K38's Receive from TV from Settings › About (DS6, DM6, DM7): the F12
/// drawer on the desktop, the F6 sheet without × on the phone. It asks for the
/// TV's address and code, then shows what the TV sends in the same container: a
/// report as K28's step 3, logs or connections as K31's preview. Closing it
/// closes the link and drops what arrived. With [invitation], the one a link
/// from outside carried, the form opens filled;
/// `routeDeviceLink` has decided that no Receive from TV is open to take it
/// instead. With [flow], one the scanner opened and connected, the container
/// opens on it receiving.
Future<void> showReceiveFromTv(
  BuildContext context, {
  LinkInvitation? invitation,
  ReceiveFromTvFlow? flow,
}) async {
  final container = ProviderScope.containerOf(context);
  final open = container.read(openReceiveFromTvProvider);

  final mode = context.shellMode;
  final receiving =
      flow ??
      ReceiveFromTvFlow(
        open: container.read(receivingLinkOpenerProvider),
        scanner: mode.hasCamera ? container.read(qrScannerProvider) : null,
        scanHost: mode.hasCamera ? container.read(qrScanHostProvider) : null,
      );
  open.flow = receiving;
  if (flow == null && invitation != null) receiving.fillFromLink(invitation);

  await showGlitchPanel<void>(
    context,
    mode: mode,
    rebuildOn: receiving,
    builder:
        (panelContext) =>
            receiveFromTvContent(panelContext, receiving, mode).withInputHeld(
              receiving.inputHeld,
              onTransitionEnded: receiving.endInputTransition,
            ),
    onClosed: () {
      if (identical(open.flow, receiving)) open.flow = null;
      unawaited(receiving.leave());
    },
    onGone: receiving.dispose,
  );
}

@visibleForTesting
GlitchPanelContent receiveFromTvContent(
  BuildContext context,
  ReceiveFromTvFlow flow,
  ShellMode mode,
) {
  final t = context.t;
  final tokens = context.tokens;

  if (flow.phase == ReceiveFromTvPhase.form && flow.scan != null) {
    return qrScanContent(
      context,
      flow.scan!,
      onBack: flow.leaveScanner,
      holdsChoice: flow.holdsInput,
    );
  }

  return switch (flow.phase) {
    ReceiveFromTvPhase.form => GlitchPanelContent(
      title: t.deviceLink.receiveFromTv,
      icon: tokens.icons.device,
      bodyKey: ReceiveFromTvPhase.form,
      body: LinkForm(
        controller: flow.form,
        onConnect: () => unawaited(flow.connect()),
        onScan: flow.offersScan ? flow.openScanner : null,
      ),
      footer: LinkConnectButton(
        form: flow.form,
        onConnect: () => unawaited(flow.connect()),
      ),
    ),
    ReceiveFromTvPhase.receiving => GlitchPanelContent(
      title: t.deviceLink.receiveFromTv,
      icon: tokens.icons.device,
      bodyKey: ReceiveFromTvPhase.receiving,
      focusesField: false,
      body: _Receiving(peer: flow.peer),
    ),
    ReceiveFromTvPhase.arrived => switch (flow.received!) {
      ReceivedReport(:final report, :final run) => diagnosticsResultContent(
        context,
        mode: mode,
        progress: run,
        receivedFrom: flow.peer,
        footer: ReportDiscardGuard(
          handedOver: flow.handedOver,
          onClose: closeOwnRoute,
          child: DiagnosticsResultActions(
            report: report,
            onHandedOver: flow.markHandedOver,
          ),
        ),
      ),
      ReceivedLogs(:final text) => receivedRecordsContent(
        title: t.logs.title,
        icon: tokens.icons.logs,
        peer: flow.peer,
        text: text,
        filePrefix: logsShareFilePrefix,
      ),
      ReceivedConnections(:final text) => receivedRecordsContent(
        title: t.inspector.routes,
        icon: tokens.icons.inspector,
        peer: flow.peer,
        text: text,
        filePrefix: routesShareFilePrefix,
      ),
    },
  };
}

/// K38's receiving state: the loader and who is sending.
class _Receiving extends StatelessWidget {
  const _Receiving({required this.peer});

  final LinkPeer peer;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return LinkStateLayout(
      leading: const GlitchButtonLoader(),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: tokens.metrics.spacing2xs,
        children: [
          Text(
            context.t.deviceLink.receivingFrom(
              name: linkPeerName(context.t, peer),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: tokens.typography.body.copyWith(
              color: tokens.colors.strongMuted,
            ),
          ),
          LinkPeerHost(peer.host, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
