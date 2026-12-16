// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a row keeps the focus when the section before it goes', (
    tester,
  ) async {
    final servers = [
      for (var index = 0; index < 6; index++)
        savedServer(index + 1, 'Row$index', countryCode: 'nl'),
    ];
    final layout = CountryListLayout(
      countries: [
        CountryServers(code: 'nl', name: 'Netherlands', servers: servers),
      ],
      scale: 1,
      rowHeight: 56,
      headHeight: 24,
    );

    Widget list({required bool withSection}) => Scaffold(
      body: CountryServerList(
        layout: layout,
        controller: ScrollController(),
        room: 0,
        keysReachEveryRow: true,
        rowBuilder:
            (context, server) =>
                Focus(child: SizedBox(height: 56, child: Text(server.name))),
        leading: [
          if (withSection)
            const SliverPadding(
              padding: EdgeInsets.only(bottom: 8),
              sliver: SliverToBoxAdapter(child: SizedBox(height: 32)),
            ),
        ],
      ),
    );

    await pumpScreen(tester, list(withSection: true));
    Focus.of(tester.element(find.text('Row2'))).requestFocus();
    await tester.pump();
    expect(Focus.of(tester.element(find.text('Row2'))).hasPrimaryFocus, isTrue);

    await pumpScreen(tester, list(withSection: false));
    await tester.pump();

    expect(find.text('Row2'), findsOneWidget);
    expect(Focus.of(tester.element(find.text('Row2'))).hasPrimaryFocus, isTrue);
  });
}
