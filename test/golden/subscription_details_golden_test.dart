// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/features/home/presentation/subscription_details_body.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/copy_button.dart';
import '../support/home_harness.dart';
import '../support/panel_host.dart';
import '../support/pump_screen.dart';
import '../support/subscription_details_fixture.dart';

// A subscription's details in the three containers B-0200 draws: AS12 (the
// simple drawer, with ←, the address shown and just copied), AP10 (the
// advanced drawer of its own, the address masked) and AM14 (the phone's sheet
// scrolled to its end, the fingerprint select open). The addresses are made up.
final _translations = AppLocale.en.translations;
const _providerId = 42;
const _subscriptionAddress =
    'https://sub.securenet.io/api/v1/client/subscribe?token=c41d0e77b9';

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    for (final shell in goldenShells.entries) {
      testWidgets('subscription details ${shell.key} ${variant.key}', (
        tester,
      ) async {
        captureClipboard((_) {});
        final mode = shell.value;
        final db = inMemoryStore();
        await db
            .into(db.providers)
            .insert(
              ProvidersCompanion.insert(
                id: const Value(_providerId),
                name: 'SecureNet VPN',
                kind: ProviderKind.subscription,
              ),
            );
        await db
            .into(db.subscriptions)
            .insert(
              SubscriptionsCompanion.insert(
                providerId: const Value(_providerId),
                url: _subscriptionAddress,
              ),
            );

        await pumpPanelHost(
          tester,
          mode: mode,
          variant: variant.value,
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            detailsOverride(securenetDetails(providerId: _providerId)),
          ],
        );
        await showPanelOverHost(
          tester,
          builder:
              (_) => GlitchPanelContent(
                title: _translations.subscriptionDetails.title,
                focusesField: false,
                onBack: mode == ShellMode.desktopAdvanced ? null : () {},
                body: const SubscriptionDetailsBody(providerId: _providerId),
              ),
        );
        await tester.pump(const Duration(milliseconds: 300));

        switch (mode) {
          // Design golden: AS12 goldens/subscription_details_simple
          case ShellMode.desktopSimple:
            final labels = _translations.accessibility;
            await tester.tap(findIconButton(labels.showAddress));
            await tester.pump(const Duration(milliseconds: 300));
            await tester.tap(findIconButton(labels.copy));
            await tester.pump(const Duration(milliseconds: 300));
          // Design golden: AM14 goldens/subscription_details_mobile
          case ShellMode.mobile:
            final select = find.text(
              _translations.subscriptionDetails.fromSettings,
            );
            await tester.ensureVisible(select);
            await tester.pump(const Duration(milliseconds: 300));
            await tester.tap(select);
            // The panel's reveal starts on the frame that builds it, so a second
            // frame carries it to full opacity.
            await tester.pump(const Duration(milliseconds: 400));
            await tester.pump(const Duration(milliseconds: 400));
          // Design golden: AP10 goldens/subscription_details_advanced
          case ShellMode.desktopAdvanced ||
              ShellMode.tablet ||
              ShellMode.television:
            break;
        }
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pump(const Duration(milliseconds: 100));

        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile(
            'goldens/subscription_details_${shell.key}_${variant.key}.png',
          ),
        );
        await tester.pump(GlitchButton.copiedDuration);
      });
    }
  }
}
