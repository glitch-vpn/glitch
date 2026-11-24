// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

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
