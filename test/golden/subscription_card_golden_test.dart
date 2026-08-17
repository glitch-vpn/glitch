// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/provider_card.dart';
import 'package:glitch_vpn/core/ui/server_row.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';

import '../support/fixtures.dart';
import '../support/pump_screen.dart';

const _servers = <ProviderCardServer>[
  ProviderCardServer(
    id: 1,
    selected: true,
    data: ServerRowData(
      name: 'Amsterdam',
      protocol: ServerProtocol.vless,
      transport: 'tcp',
      countryCode: 'nl',
      pingMs: 87,
    ),
  ),
  ProviderCardServer(
    id: 2,
    data: ServerRowData(
      name: 'Frankfurt',
      protocol: ServerProtocol.vless,
      transport: 'xhttp',
      countryCode: 'de',
      pingMs: 143,
    ),
  ),
];

// Local dates so `toLocal()` is a no-op and the rendered `dd.MM.yyyy` does not
// depend on the machine's zone.
final _expires = DateTime(2026, 8, 1);
final _updated = DateTime(2026, 7, 6);

/// A healthy metered plan, roughly half used, with both openable links.
final _ok = subscriptionWithProvider(
  lastSuccessAt: _updated,
  updateIntervalHours: 12,
  supportUrl: 'https://support.example',
  webPageUrl: 'https://site.example',
  trafficUp: 5 * gb,
  trafficDown: (gb * 15) ~/ 2,
  trafficTotal: 20 * gb,
  expiresAt: _expires,
);

/// The same plan with its allowance spent — the exhausted, danger-tinted bar.
final _limits = subscriptionWithProvider(
  lastSuccessAt: _updated,
  trafficUp: 20 * gb,
  trafficDown: 0,
  trafficTotal: 20 * gb,
  expiresAt: _expires,
);

/// The spent plan again, dated with the moment its allowance comes back.
final _refilling = subscriptionWithProvider(
  lastSuccessAt: _updated,
  trafficUp: 20 * gb,
  trafficDown: 0,
  trafficTotal: 20 * gb,
  expiresAt: _expires,
  refillAt: refillDate,
);

/// A plan whose own date has passed, which the header names rather than dates.
final _lapsed = subscriptionWithProvider(
  lastSuccessAt: _updated,
  trafficUp: 5 * gb,
  trafficDown: 0,
  trafficTotal: 20 * gb,
  expiresAt: _expires,
);

/// A plan that hides its figures and dates only its refill: no bar, one line.
final _hidden = subscriptionWithProvider(
  lastSuccessAt: _updated,
  hideTraffic: true,
  expiresAt: _expires,
  refillAt: refillDate,
);

/// A plan that hides its figures and carries only its own date.
final _dateOnly = subscriptionWithProvider(
  lastSuccessAt: _updated,
  hideTraffic: true,
  expiresAt: _expires,
);

/// A plan the provider has gated behind a payment.
final _payment = subscriptionWithProvider(
  state: SubscriptionState.paymentRequired,
);

/// A refused refresh over a plain-http subscription: warning above, error below.
final _httpError = subscriptionWithProvider(
  state: SubscriptionState.rejected,
  insecure: true,
);

Widget _card({
  required SubscriptionWithProvider subscription,
  required bool expanded,
  bool expired = false,
}) => ProviderCard(
  title: subscription.providerName,
  kind: ProviderCardKind.subscription,
  subscription: subscription,
  expired: expired,
  servers: expanded ? _servers : const [],
  expanded: expanded,
  layout: ServerListLayout.rows,
  updatedLabel: expanded ? 'Updated: 06.07.2026' : null,
  onToggleExpanded: () {},
  onToggleLayout: () {},
  onRefresh: () {},
  onMeasurePings: () {},
  onServerTap: (_) {},
  onOpenLink: (_) {},
);

Future<void> _pump(
  WidgetTester tester,
  Widget card, {
  required Size size,
  required ThemeVariant variant,
}) => pumpScreen(
  tester,
  framed(
    SingleChildScrollView(
      child: Padding(padding: const EdgeInsets.all(16), child: card),
    ),
  ),
  size: size,
  variant: variant,
);

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('subscription card ok ${variant.key}', (tester) async {
      await _pump(
        tester,
        _card(subscription: _ok, expanded: true),
        size: const Size(393, 560),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/subscription_card_ok_${variant.key}.png'),
      );
    });

    testWidgets('subscription card limits ${variant.key}', (tester) async {
      await _pump(
        tester,
        _card(subscription: _limits, expanded: false),
        size: const Size(393, 160),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/subscription_card_limits_${variant.key}.png',
        ),
      );
    });

    testWidgets('subscription card refill ${variant.key}', (tester) async {
      await _pump(
        tester,
        _card(subscription: _refilling, expanded: false),
        size: const Size(393, 180),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/subscription_card_refill_${variant.key}.png',
        ),
      );
    });

    testWidgets('subscription card lapsed ${variant.key}', (tester) async {
      await _pump(
        tester,
        _card(subscription: _lapsed, expanded: false, expired: true),
        size: const Size(393, 160),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/subscription_card_lapsed_${variant.key}.png',
        ),
      );
    });

    testWidgets('subscription card hidden ${variant.key}', (tester) async {
      await _pump(
        tester,
        _card(subscription: _hidden, expanded: false),
        size: const Size(393, 140),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/subscription_card_hidden_${variant.key}.png',
        ),
      );
    });

    testWidgets('subscription card dated ${variant.key}', (tester) async {
      await _pump(
        tester,
        _card(subscription: _dateOnly, expanded: false),
        size: const Size(393, 140),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/subscription_card_dated_${variant.key}.png'),
      );
    });

    testWidgets('subscription card payment ${variant.key}', (tester) async {
      await _pump(
        tester,
        _card(subscription: _payment, expanded: false),
        size: const Size(393, 140),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/subscription_card_payment_${variant.key}.png',
        ),
      );
    });

    testWidgets('subscription card http ${variant.key}', (tester) async {
      await _pump(
        tester,
        _card(subscription: _httpError, expanded: false),
        size: const Size(393, 170),
        variant: variant.value,
      );

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile('goldens/subscription_card_http_${variant.key}.png'),
      );
    });
  }
}
