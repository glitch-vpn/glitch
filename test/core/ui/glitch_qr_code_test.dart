// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_qr_code.dart';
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

  testWidgets('reuses the encoded QR across rebuilds for a long link', (
    tester,
  ) async {
    final longLink =
        'vless://00000000-0000-4000-8000-000000000000@node.example.invalid:443'
        '?security=tls&sni=node.example.invalid&path=/${'a' * 2780}#Node';
    expect(longLink.length, lessThanOrEqualTo(_capacity));
    expect(GlitchQrCode.fits(longLink), isTrue);

    final tick = ValueNotifier<int>(0);
    addTearDown(tick.dispose);

    await pumpScreen(
      tester,
      ValueListenableBuilder<int>(
        valueListenable: tick,
        builder: (context, _, _) => GlitchQrCode(data: longLink),
      ),
    );

    final firstView = tester.widget<QrImageView>(find.byType(QrImageView));

    for (var i = 1; i <= 10; i++) {
      tick.value = i;
      await tester.pump();
    }

    final afterView = tester.widget<QrImageView>(find.byType(QrImageView));
    expect(identical(afterView, firstView), isTrue);
  });

  testWidgets('re-encodes when data changes and checks UTF-8 byte length', (
    tester,
  ) async {
    final payload = ValueNotifier<String>('vless://first.example.invalid');
    addTearDown(payload.dispose);

    await pumpScreen(
      tester,
      ValueListenableBuilder<String>(
        valueListenable: payload,
        builder: (context, value, _) => GlitchQrCode(data: value),
      ),
    );
    final firstView = tester.widget<QrImageView>(find.byType(QrImageView));

    payload.value = 'vless://second.example.invalid';
    await tester.pump();
    final secondView = tester.widget<QrImageView>(find.byType(QrImageView));
    expect(identical(secondView, firstView), isFalse);

    // Three-byte UTF-8 character: 984 * 3 = 2952 + 1 = 2953 fits; 985 * 3 = 2955 does not.
    expect(GlitchQrCode.fits('${'\u20ac' * 984}a'), isTrue);
    expect(GlitchQrCode.fits('\u20ac' * 985), isFalse);
  });
}
