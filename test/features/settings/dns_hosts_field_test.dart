// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_expandable_card.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/presentation/dns_card_body.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/routing_fixtures.dart';

Widget _dnsCard() => Builder(
  builder: (context) {
    final tokens = context.tokens;
    return SingleChildScrollView(
      padding: EdgeInsets.all(tokens.metrics.spacingMd),
      child: GlitchExpandableCard(
        icon: tokens.icons.dns,
        title: context.t.settings.dns.title,
        initiallyExpanded: true,
        child: const DnsCardBody(),
      ),
    );
  },
);

void main() {
  setUpAll(loadAppFonts);

  // A golden cannot see a state transition. With no hosts stored the seed is
  // empty, so emptying an invalid field leaves text == seed; the field has to
  // clear the error before that no-change short-circuit, not after it.
  testWidgets('custom-hosts error clears when the field is emptied', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      framed(_dnsCard()),
      overrides: [
        routingControllerProvider.overrideWith(
          () => StaticRoutingController(
            RoutingState(
              groups: [
                RoutingGroupView(
                  group: RuleGroup(
                    droppedEntryCount: 0,
                    appliesToAllServers: false,
                    position: 0,
                    id: 1,
                    isDefault: true,
                    enabled: true,
                  ),
                  rules: const [],
                ),
              ],
            ),
          ),
        ),
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
      ],
      // Riverpod reschedules the async preferences rebuild on a ticker; muted,
      // the stream never resolves and the field never mounts.
      tickersEnabled: true,
      // The loader shown until it resolves is indefinite — pumpAndSettle would
      // wait on it forever.
      settle: false,
    );
    await pumpFrames(tester);

    final hostsField = find.descendant(
      of: find.byKey(const ValueKey('dns-hosts:null')),
      matching: find.byType(TextField),
    );
    expect(hostsField, findsOneWidget);
    final invalidMessage = t.settings.dns.hosts.invalid;

    await tester.enterText(hostsField, 'not json');
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFrames(tester);
    expect(find.text(invalidMessage), findsOneWidget);

    await tester.enterText(hostsField, '');
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFrames(tester);
    expect(find.text(invalidMessage), findsNothing);
  });
}
