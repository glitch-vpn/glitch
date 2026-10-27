// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/subscription_move.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/subscription_move.dart';

import 'fake_vpn_service.dart';
import 'fixtures.dart';
import 'home_harness.dart';
import 'pump_screen.dart';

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

const _hostKey = Key('move-host-body');

/// An empty shell, under whatever [openMove] puts over it, with the `ref` the
/// confirmation is opened through.
Future<({BuildContext context, WidgetRef ref})> pumpMoveHost(
  WidgetTester tester, {
  required List<Override> overrides,
  ShellMode mode = ShellMode.mobile,
  ThemeVariant variant = ThemeVariant.dark,
}) async {
  late WidgetRef captured;
  await pumpScreen(
    tester,
    Consumer(
      builder: (context, ref, _) {
        captured = ref;
        return GlitchShell(
          selected: ShellDestination.home,
          onSelected: (_) {},
          onToggleTheme: () {},
          onMinimize: mode.isDesktop ? () {} : null,
          onClose: mode.isDesktop ? () {} : null,
          body: const SizedBox.expand(key: _hostKey),
        );
      },
    ),
    mode: mode,
    variant: variant,
    overrides: overrides,
  );
  return (context: tester.element(find.byKey(_hostKey)), ref: captured);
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
