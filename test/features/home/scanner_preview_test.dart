// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:camera/camera.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/features/home/presentation/scanner_preview.dart';

const _description = CameraDescription(
  name: '0',
  lensDirection: CameraLensDirection.back,
  sensorOrientation: 90,
);

class _FakeCameraPlatform extends CameraPlatform {
  @override
  Widget buildPreview(int cameraId) =>
      const ColoredBox(key: Key('feed'), color: Color(0xFF00FF00));
}

CameraController _controller({Size? sensor}) {
  return CameraController(_description, ResolutionPreset.medium)
    ..value = CameraValue.uninitialized(
      _description,
    ).copyWith(isInitialized: true, previewSize: sensor);
}

Widget _host(CameraController controller) {
  return Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: SizedBox(
        width: 300,
        height: 300,
        child: ScannerPreview(controller: controller),
      ),
    ),
  );
}

// The goldens' fake scanner has no camera, so a feed that collapses to nothing
// shows up only here.
void main() {
  setUp(() => CameraPlatform.instance = _FakeCameraPlatform());

  testWidgets('the feed covers a square it is given instead of collapsing', (
    tester,
  ) async {
    await tester.pumpWidget(_host(_controller(sensor: const Size(720, 480))));

    final feed = tester.getRect(find.byKey(const Key('feed')));
    expect(feed.width, greaterThanOrEqualTo(300));
    expect(feed.height, greaterThanOrEqualTo(300));
    expect(feed.width / feed.height, closeTo(480 / 720, 0.001));
  });

  testWidgets('draws nothing before the sensor size is known', (tester) async {
    await tester.pumpWidget(_host(_controller()));

    expect(find.byKey(const Key('feed')), findsNothing);
  });
}
