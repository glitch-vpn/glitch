// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/own_route.dart';
import '../../../i18n/translations.g.dart';
import '../application/config_sender.dart';
import '../application/qr_scan_flow.dart';
import '../application/qr_scanner.dart';
import '../application/send_to_tv_flow.dart';
import '../application/send_to_tv_from_options.dart';
import 'add_config_panel.dart' show openAddConfigProvider;
import 'qr_scan_view.dart';
import 'send_to_tv_step.dart';

/// Send to TV for [choice], built the way the app wires it: the opener that
/// connects a socket, and the camera and scanner host where the shell has a
/// camera. It is the open Send to TV step until it leaves, so a link from
/// outside and the scanner's hand-over find it.
SendToTvFromOptions newSendToTvFromOptions(
  BuildContext context,
  SendChoice choice,
) {
  final container = ProviderScope.containerOf(context);
  final openAddConfig = container.read(openAddConfigProvider);
  final hasCamera = context.shellMode.hasCamera;
  late final SendToTvFromOptions options;
  options = SendToTvFromOptions(
    choice: choice,
    open: container.read(configSenderOpenerProvider),
    scanner: hasCamera ? container.read(qrScannerProvider) : null,
    scanHost: hasCamera ? container.read(qrScanHostProvider) : null,
    onLeft: () {
      if (identical(openAddConfig.sendToTvFromOptions, options)) {
        openAddConfig.sendToTvFromOptions = null;
      }
    },
  );
  openAddConfig.sendToTvFromOptions = options;
  return options;
}

/// Opens Send to TV for [choice] in a container of its own, without ←: the
/// advanced table's ⋮ has no list under it to return to (SP13).
Future<void> showSendToTv(BuildContext context, SendChoice choice) async {
  final options = newSendToTvFromOptions(context, choice);
  final mode = context.shellMode;

  await showGlitchPanel<void>(
    context,
    mode: mode,
    rebuildOn: options,
    builder:
        (panelContext) => sendToTvFromOptionsContent(
          panelContext,
          options,
          onClose: () => closeOwnRoute(panelContext),
        ),
    onClosed: () => unawaited(options.leave()),
    onGone: options.dispose,
  );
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
    return qrScanContent(
      context,
      scan,
      onBack: flow.leaveScanner,
      holdsChoice: flow.holdsInput,
    );
  }
  final title = context.t.deviceLink.sendToTv;
  final icon = onBack == null ? context.tokens.icons.sendToTv : null;
  final footer = SendToTvActions(flow: flow, onDone: onClose);

  // The drawer's body is the window's height, so the sent state stands in the
  // middle of it; a sheet is as tall as the state.
  if (flow.phase == SendToTvPhase.sent && context.shellMode.isWide) {
    return GlitchPanelContent.slivers(
      title: title,
      icon: icon,
      onBack: onBack,
      holdsChoice: flow.holdsInput,
      bodyKey: flow.phase,
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: SendToTvSent(flow: flow)),
        ),
      ],
      footer: footer,
    ).withInputHeld(flow.inputHeld, onTransitionEnded: flow.endInputTransition);
  }
  return GlitchPanelContent(
    title: title,
    icon: icon,
    onBack: onBack,
    holdsChoice: flow.holdsInput,
    bodyKey: flow.phase,
    body: SendToTvBody(flow: flow),
    footer: footer,
  ).withInputHeld(flow.inputHeld, onTransitionEnded: flow.endInputTransition);
}
