// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/repositories/config_repository.dart';

import 'fixtures.dart';
import 'pump_screen.dart';

/// Home with one provider of [perCountry] servers in each of four countries,
/// a list of many screens.
List<ProviderWithServers> longListGroups({int perCountry = 25}) => [
  ProviderWithServers(
    provider: subscriptionProvider(
      2,
      'Example VPN',
      lastUsedAt: DateTime(2026, 7, 19),
    ),
    servers: [
      for (final (at, (code, city))
          in const [
            ('nl', 'Amsterdam'),
            ('de', 'Frankfurt'),
            ('fi', 'Helsinki'),
            ('gb', 'London'),
          ].indexed)
        for (var index = 0; index < perCountry; index++)
          savedServer(
            // The harness chooses server 11.
            11 + at * perCountry + index,
            '$city ${index + 1}',
            providerId: 2,
            countryCode: code,
          ).copyWith(lastPingMs: Value(40 + at * 100 + index)),
    ],
  ),
];

/// The page's list of servers.
ScrollPosition longListPosition(WidgetTester tester) =>
    tester
        .state<ScrollableState>(
          find.descendant(
            of: find.byType(CustomScrollView),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Scrollable &&
                  widget.axisDirection == AxisDirection.down,
            ),
          ),
        )
        .position;

Future<void> scrollLongList(
  WidgetTester tester,
  ScrollPosition position,
  double offset,
) async {
  position.jumpTo(offset);
  await pumpFrames(tester);
  await tester.pump(const Duration(milliseconds: 300));
}
