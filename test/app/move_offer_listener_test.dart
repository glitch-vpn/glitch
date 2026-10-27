// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/move_offer_listener.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/net/subscription_move.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/move_host.dart';
import '../support/pump_screen.dart';

// A move offered while the home is bare opens at once; one that arrives under
// an open container waits for it to close. The addresses are made up.
final _title = AppLocale.en.translations.subscriptionMove.title;
const _target = 'https://sub.securenet.net/api/v1/token/c41d0e77b9';

void main() {
  setUpAll(loadAppFonts);

  late WidgetRef ref;

  Future<BuildContext> pumpListener(WidgetTester tester) async {
    final stored = await moveOverrides();
    await pumpScreen(
      tester,
      MoveOfferListener(
        child: Consumer(
          builder: (context, widgetRef, _) {
            ref = widgetRef;
            return const SizedBox.expand(key: Key('home'));
          },
        ),
      ),
      overrides: stored.overrides,
    );
    return tester.element(find.byKey(const Key('home')));
  }

  void offer() => ref
      .read(moveOffersProvider)
      .consider(
        moveProviderId,
        moveStoredAddress,
        const PendingMove(newUrl: _target),
      );

  testWidgets('puts an offer to the user when nothing else is open', (
    tester,
  ) async {
    await pumpListener(tester);

    offer();
    await tester.pumpAndSettle();

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('an offer under an open container waits for it to close', (
    tester,
  ) async {
    final home = await pumpListener(tester);
    unawaited(
      showGlitchPanel<void>(
        home,
        mode: ShellMode.mobile,
        builder:
            (_) => const GlitchPanelContent(
              title: 'Other',
              body: SizedBox(height: 40),
            ),
      ),
    );
    await tester.pumpAndSettle();

    offer();
    await tester.pumpAndSettle();
    expect(find.text(_title), findsNothing);

    await Navigator.of(home).maybePop();
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text(_title), findsOneWidget);
  });

  testWidgets('a kept offer is not put again', (tester) async {
    await pumpListener(tester);
    offer();
    await tester.pumpAndSettle();

    await Navigator.of(
      tester.element(find.byKey(const Key('home'))),
    ).maybePop();
    await tester.pumpAndSettle();

    offer();
    await tester.pumpAndSettle();

    expect(find.text(_title), findsNothing);
  });
}
