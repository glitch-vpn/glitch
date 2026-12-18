// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/features/home/presentation/address_rows.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the TLS fingerprint is named once and reads its choice', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: TlsFingerprintRow(
          value: 'firefox',
          names: const ['chrome', 'firefox'],
          onChanged: (_) {},
        ),
      ),
    );

    final select = find.bySemanticsLabel(
      AppLocale.en.translations.subscriptionDetails.row.tlsFingerprint,
    );
    expect(select, findsOneWidget);
    expect(tester.getSemantics(select).value, 'firefox');
    handle.dispose();
  });
}
