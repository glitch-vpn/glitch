// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../i18n/translations.g.dart';
import '../application/config_sender.dart';
import '../application/qr_scan_flow.dart';
import '../application/qr_scanner.dart';
import '../application/send_to_tv_flow.dart';
import '../application/send_to_tv_from_options.dart';
import 'qr_scan_view.dart';
import 'send_to_tv_step.dart';

/// Send to TV for [choice], built the way the app wires it: the opener that
/// connects a socket, and the camera and scanner host where the shell has a
/// camera.
SendToTvFromOptions newSendToTvFromOptions(
  BuildContext context,
  SendChoice choice,
) {
  final container = ProviderScope.containerOf(context);
  final hasCamera = context.shellMode.hasCamera;
  return SendToTvFromOptions(
    choice: choice,
    open: container.read(configSenderOpenerProvider),
    scanner: hasCamera ? container.read(qrScannerProvider) : null,
    scanHost: hasCamera ? container.read(qrScanHostProvider) : null,
  );
}

/// Opens Send to TV for [choice] in a container of its own, without ←: the
/// advanced table's ⋮ has no list under it to return to (SP13).
Future<void> showSendToTv(BuildContext context, SendChoice choice) async {
  final options = newSendToTvFromOptions(context, choice);
  final mode = context.shellMode;

  // The form's fields stay on screen while the container animates out, so the
  // step goes when the route has finished leaving.
  Future<void>? gone;
  try {
    await showGlitchPanel<void>(
      context,
      mode: mode,
      rebuildOn: options,
      builder: (panelContext) {
        gone ??= ModalRoute.of(panelContext)?.completed;
        return sendToTvFromOptionsContent(
          panelContext,
          options,
          onClose: () => closeGlitchPanel(panelContext),
        );
      },
    );
  } finally {
    unawaited(options.leave());
    unawaited((gone ?? Future<void>.value()).whenComplete(options.dispose));
  }
}

/// K38's Send to TV for the config in [options]: the form, the TV it will go to and what
/// went, or the scanner a step deeper. [onBack] is ← to the list the options
/// were opened from; without one the container stands alone and wears the
/// step's own glyph.
GlitchPanelContent sendToTvFromOptionsContent(
  BuildContext context,
  SendToTvFromOptions options, {
  required VoidCallback onClose,
  VoidCallback? onBack,
}) {
  final flow = options.flow;
  if (flow.scan case final scan?) {
    return qrScanContent(context, scan, onBack: flow.leaveScanner);
  }
  final title = context.t.deviceLink.sendToTv;
  final icon = onBack == null ? context.tokens.icons.sendToTv : null;
  final footer = SendToTvActions(flow: flow, onDone: onClose);

  // The drawer's body is the window's height, so the sent state stands in the
  // middle of it; a sheet is as tall as the state.
  if (flow.phase == SendToTvPhase.sent && context.shellMode.isDesktop) {
    return GlitchPanelContent.slivers(
      title: title,
      icon: icon,
      onBack: onBack,
      bodyKey: flow.phase,
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: SendToTvSent(flow: flow)),
        ),
      ],
      footer: footer,
    ).withInputHeld(flow.inputHeld);
  }
  return GlitchPanelContent(
    title: title,
    icon: icon,
    onBack: onBack,
    bodyKey: flow.phase,
    body: SendToTvBody(flow: flow),
    footer: footer,
  ).withInputHeld(flow.inputHeld);
}
