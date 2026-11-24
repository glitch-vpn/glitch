// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../../core/ui/glitch_camera_view.dart';
import '../../../i18n/translations.g.dart';
import '../application/qr_camera.dart';
import 'scanner_preview.dart';

/// F20's camera view of the «Scan QR code» sheet (AM8, AM9, AM19): the feed
/// while it reads, the way to allow access while it is denied. [note] stands
/// under the view.
class QrCameraView extends StatefulWidget {
  const QrCameraView({
    required this.camera,
    this.note,
    this.content,
    super.key,
  });

  final QrCamera camera;
  final Widget? note;

  /// What a read led to, in the camera's place (AM33, AM27, AM28).
  final Widget? content;

  @override
  State<QrCameraView> createState() => _QrCameraViewState();
}

class _QrCameraViewState extends State<QrCameraView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(widget.camera.retryDenied()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final camera = widget.camera;
    final labels = context.t.addConfig.camera;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlitchCameraView(
          state: switch (camera.state) {
            QrCameraState.denied => GlitchCameraState.denied,
            QrCameraState.unavailable => GlitchCameraState.unavailable,
            QrCameraState.starting ||
            QrCameraState.reading ||
            null => GlitchCameraState.scanning,
          },
          deniedLabel: labels.off,
          unavailableLabel: labels.unavailable,
          allowLabel: labels.allow,
          feed: switch ((camera.state, camera.cameraController)) {
            (QrCameraState.reading, final controller?) => ScannerPreview(
              controller: controller,
            ),
            _ => null,
          },
          onAllow: camera.allow,
          content: widget.content,
        ),
        if (widget.note case final note?) note,
      ],
    );
  }
}
