// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';

/// Rasterising an SVG needs a real event loop, which the harness only provides
/// inside [WidgetTester.runAsync]; without it an assertion would measure the
/// vector fallback instead of the image.
Future<void> settleRaster(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  await tester.pump();
}
