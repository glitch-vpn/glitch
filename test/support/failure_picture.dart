// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/glitch_app.dart';

/// Keeps the window as a scenario that failed left it, in the folder a debug
/// run names. Android's runs name none: Patrol takes the screen itself.
Future<void> keepPicture(WidgetTester tester) async {
  const folder = String.fromEnvironment('SCENARIO_PICTURES');
  if (folder.isEmpty) return;
  final image = await captureImage(tester.element(find.byType(GlitchApp)));
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  final file = File('$folder/${DateTime.now().millisecondsSinceEpoch}.png');
  await file.create(recursive: true);
  await file.writeAsBytes(png!.buffer.asUint8List());
}
