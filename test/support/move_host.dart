// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart' show BuildContext;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/subscription_move.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/subscription_move.dart';

import 'fake_vpn_service.dart';
import 'fixtures.dart';
import 'home_harness.dart';

const moveProviderId = 42;
const moveStoredAddress = 'https://sub.securenet.io/api/v1/token/c41d0e77b9';
const moveStoredHost = 'sub.securenet.io';

/// SecureNet VPN, stored at [moveStoredAddress], and the plain streams the move
/// reads; the writes go to the in-memory store the caller gets back.
Future<({AppDatabase db, List<Override> overrides})> moveOverrides() async {
  final db = inMemoryStore();
  await db
      .into(db.providers)
      .insert(
        ProvidersCompanion.insert(
          id: const Value(moveProviderId),
          name: 'SecureNet VPN',
          kind: ProviderKind.subscription,
        ),
      );
  await db
      .into(db.subscriptions)
      .insert(
        SubscriptionsCompanion.insert(
          providerId: const Value(moveProviderId),
          url: moveStoredAddress,
        ),
      );
  CountingRefresh.refreshed.clear();
  return (
    db: db,
    overrides: [
      ...homeOverrides(
        vpn: FakeVpnService(),
        db: db,
        subscriptions: {
          moveProviderId: subscriptionWithProvider(
            providerId: moveProviderId,
            providerName: 'SecureNet VPN',
            subscriptionHost: moveStoredHost,
          ),
        },
      ),
      homeControllerProvider.overrideWith(CountingRefresh.new),
    ],
  );
}

/// Puts [target] to the user as the provider named it and waits for the
/// container to settle.
Future<void> openMove(
  WidgetTester tester, {
  required BuildContext context,
  required WidgetRef ref,
  required String target,
}) async {
  final offers = ref.read(moveOffersProvider)
    ..consider(moveProviderId, moveStoredAddress, PendingMove(newUrl: target));
  unawaited(showSubscriptionMove(context, ref, offers.next!));
  await tester.pumpAndSettle();
}
