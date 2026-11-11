// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/glitch_qr_code.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../support/pump_screen.dart';

/// Version 40 at error correction level L holds this many bytes.
const _capacity = 2953;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('draws a payload of exactly the largest code', (tester) async {
    await pumpScreen(tester, GlitchQrCode(data: 'a' * _capacity));

    expect(find.byType(QrImageView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('draws nothing for a payload one byte over, and does not throw', (
    tester,
  ) async {
    await pumpScreen(tester, GlitchQrCode(data: 'a' * (_capacity + 1)));

    expect(find.byType(QrImageView), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
