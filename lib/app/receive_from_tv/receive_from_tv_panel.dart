// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/shell_mode.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_button.dart';
import '../../core/ui/glitch_container_route.dart';
import '../../core/ui/glitch_loader.dart';
import '../../core/ui/link_form.dart';
import '../../core/utils/isolated_name.dart';
import '../../data/vpn/received_payload.dart';
import '../../features/connection_info/presentation/record_share.dart';
import '../../features/diagnostics/presentation/diagnostics_panel.dart';
import '../../features/diagnostics/presentation/diagnostics_result.dart';
import '../../i18n/translations.g.dart';
import 'receive_from_tv_flow.dart';
import 'tv_payload_opener.dart';

/// Opens K38's Receive from TV from Settings › About (DS6, DM6, DM7): the F12
/// drawer on the desktop, the F6 sheet without × on the phone. It asks for the
/// TV's address and code, then shows what the TV sends in the same container: a
/// report as K28's step 3, logs or connections as K31's preview. Closing it
/// closes the link and drops what arrived.
Future<void> showReceiveFromTv(BuildContext context) async {
  final container = ProviderScope.containerOf(context);
  final flow = ReceiveFromTvFlow(open: container.read(tvPayloadOpenerProvider));
  final mode = context.shellMode;

  // The form's fields stay on screen while the container animates out, so the
  // flow goes when the route has finished leaving.
  Future<void>? gone;
  try {
    await showGlitchPanel<void>(
      context,
      mode: mode,
      rebuildOn: flow,
      builder: (panelContext) {
        gone ??= ModalRoute.of(panelContext)?.completed;
        return receiveFromTvContent(panelContext, flow, mode);
      },
    );
  } finally {
    unawaited(flow.leave());
    unawaited((gone ?? Future<void>.value()).whenComplete(flow.dispose));
  }
}

@visibleForTesting
GlitchPanelContent receiveFromTvContent(
  BuildContext context,
  ReceiveFromTvFlow flow,
  ShellMode mode,
) {
  final t = context.t;
  final tokens = context.tokens;

  return switch (flow.phase) {
    ReceiveFromTvPhase.form => GlitchPanelContent(
      title: t.deviceLink.receiveFromTv,
      icon: tokens.icons.device,
      bodyKey: ReceiveFromTvPhase.form,
      body: LinkForm(
        controller: flow.form,
        onConnect: () => unawaited(flow.connect()),
      ),
      footer: GlitchButton.secondary(
        label: t.deviceLink.connect,
        block: true,
        loading: flow.form.connecting,
        onPressed: flow.form.canConnect ? flow.connect : null,
      ),
    ),
    ReceiveFromTvPhase.receiving => GlitchPanelContent(
      title: t.deviceLink.receiveFromTv,
      icon: tokens.icons.device,
      bodyKey: ReceiveFromTvPhase.receiving,
      focusesField: false,
      body: _Receiving(peerName: flow.peerName),
    ),
    ReceiveFromTvPhase.arrived => switch (flow.payload!) {
      ReceivedReport(:final report, :final run) => diagnosticsResultContent(
        context,
        mode: mode,
        progress: run,
        receivedFrom: flow.peerName,
        footer: _DiscardGuard(
          flow: flow,
          child: DiagnosticsResultActions(
            report: report,
            onHandedOver: flow.markHandedOver,
          ),
        ),
      ),
      ReceivedLogs(:final text) => receivedRecordsContent(
        context,
        title: t.logs.title,
        icon: tokens.icons.logs,
        peerName: flow.peerName,
        text: text,
      ),
      ReceivedConnections(:final text) => receivedRecordsContent(
        context,
        title: t.inspector.connections,
        icon: tokens.icons.inspector,
        peerName: flow.peerName,
        text: text,
      ),
    },
  };
}

/// K38's receiving state, centred in what is left of the body as K3's empty
/// state is: the loader and who is sending.
class _Receiving extends StatelessWidget {
  const _Receiving({required this.peerName});

  final String peerName;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: metrics.spacing2xl,
        horizontal: metrics.spacingMd,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacingSm,
        children: [
          const GlitchLoader(),
          Text(
            context.t.deviceLink.receivingFrom(name: isolatedName(peerName)),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: tokens.typography.body.copyWith(
              color: tokens.colors.strongMuted,
            ),
          ),
        ],
      ),
    );
  }
}

/// Takes every way out of a received report — ×, Esc, the scrim, a swipe, back —
/// which all reach it through `maybePop`: a report neither saved nor shared asks
/// whether to discard it first, since the TV's copy is the only other one and
/// its code is spent.
class _DiscardGuard extends StatelessWidget {
  const _DiscardGuard({required this.flow, required this.child});

  final ReceiveFromTvFlow flow;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: flow.handedOver,
    onPopInvokedWithResult: (didPop, _) async {
      if (didPop) return;
      if (await confirmDiscardReport(context) && context.mounted) {
        closeGlitchPanel(context);
      }
    },
    child: child,
  );
}
