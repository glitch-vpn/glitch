// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_effects.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_camera_view.dart';
import '../../../i18n/translations.g.dart';
import '../application/qr_camera.dart';

/// F20's camera view in front of a field (AM8, AM9, AM19, AM24, DM6): the feed
/// while it reads, the way to allow access while it is denied. [note] stands
/// under the view.
class QrCameraView extends StatefulWidget {
  const QrCameraView({required this.camera, this.note, super.key});

  final QrCamera camera;
  final Widget? note;

  @override
  State<QrCameraView> createState() => _QrCameraViewState();
}

class _QrCameraViewState extends State<QrCameraView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Coming back from the system's settings, where access may have been given.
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
        ),
        if (widget.note case final note?) note,
        // The footer sits `spacing-sm` below; the design leaves `spacing-md`.
        SizedBox(height: context.tokens.metrics.spacing2xs),
      ],
    );
  }
}

/// The camera's live feed, scaled to cover the square it is given.
///
/// `CameraPreview` sizes itself by its own aspect ratio and so needs a finite
/// box: `FittedBox` hands its child unbounded constraints, and the preview
/// collapses to nothing unless the box is given the sensor's size.
class ScannerPreview extends StatelessWidget {
  const ScannerPreview({required this.controller, super.key});

  final CameraController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<CameraValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final sensor = value.previewSize;
        if (sensor == null) return const SizedBox.shrink();
        final landscape = switch (value.deviceOrientation) {
          DeviceOrientation.landscapeLeft ||
          DeviceOrientation.landscapeRight => true,
          _ => false,
        };
        return FittedBox(
          fit: BoxFit.cover,
          clipBehavior: Clip.hardEdge,
          child: SizedBox(
            width: landscape ? sensor.width : sensor.height,
            height: landscape ? sensor.height : sensor.width,
            child: CameraPreview(controller),
          ),
        );
      },
    );
  }
}

/// The row under F20's camera, inset so the primary's aberration stays in the
/// column, as AM8's.
class QrCameraActions extends StatelessWidget {
  const QrCameraActions({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(
      left: GlitchEffects.buttonPrimaryReach * context.tokens.metrics.scale,
    ),
    child: child,
  );
}
