// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/layout/shell_mode.dart';
import '../core/ui/glitch_container_route.dart';
import '../features/home/application/qr_scan_flow.dart';
import '../features/home/application/qr_scanner.dart';
import '../features/home/presentation/qr_scan_view.dart';

/// Opens F20's «Scan QR code» sheet from the top bar (AM8): the phone's one
/// camera. What it reads goes where a link from outside would, and the sheet of
/// the place it leads to replaces it. Does nothing where there is no camera.
Future<void> showQrScanner(BuildContext context, WidgetRef ref) async {
  final mode = context.shellMode;
  if (!mode.hasCamera) return;

  final host = ref.read(qrScanHostProvider);
  final flow = QrScanFlow(scanner: ref.read(qrScannerProvider), host: host);
  host.topBarScan = flow;
  unawaited(flow.start());

  await showGlitchPanel<void>(
    context,
    mode: mode,
    rebuildOn: flow,
    builder:
        (panelContext) =>
            qrScanContent(panelContext, flow, holdsChoice: flow.isConnecting),
    // A TV link still opening ends now, not when the sheet is gone: a link
    // landing while the sheet animates out must not open a screen.
    onClosed: flow.cancel,
    onGone: () {
      if (identical(host.topBarScan, flow)) host.topBarScan = null;
      flow.dispose();
    },
  );
}
