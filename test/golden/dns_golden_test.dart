// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_expandable_card.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/presentation/dns_card_body.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fixtures.dart';
import '../support/pump_screen.dart';
import '../support/routing_fixtures.dart';

/// The tall frame the provider golden pumps: the user group fills the phone's
/// viewport on its own, so the delivered group below it only lands on screen
/// when the frame is given room for the whole scrolled card.
final _providerSize = Size(ShellMode.mobile.frame.width, 1700);

/// The expanded user group, from the card's title to the custom records box,
/// with its fields wrapped as F2's `config` does.
final _expandedSize = Size(ShellMode.mobile.frame.width, 1000);

/// A delivered group carrying a full DNS block — a domain strategy and both
/// resolver lists — so the golden captures the read-only provider group. Its
/// rules are irrelevant to the DNS card, which reads only the DNS columns.
RoutingState _routingState({required bool userDns}) => RoutingState(
  groups: [
    RoutingGroupView(
      group: RuleGroup(
        droppedEntryCount: 0,
        appliesToAllServers: false,
        position: 0,
        id: 1,
        isDefault: true,
        enabled: true,
        domainStrategy: userDns ? 'ipifnonmatch' : null,
        dnsServers:
            userDns ? '["1.1.1.1", "https://dns.google/dns-query"]' : null,
        dnsDirectServers: userDns ? '["223.5.5.5"]' : null,
        dnsHosts:
            userDns
                ? '{\n  "example.com": ["168.0.1.23"],\n  "internal.work": "168.0.1.11"\n}'
                : null,
      ),
      rules: const [],
    ),
    RoutingGroupView(
      group: RuleGroup(
        droppedEntryCount: 0,
        appliesToAllServers: false,
        position: 0,
        id: 2,
        providerId: 42,
        isDefault: false,
        enabled: true,
        domainStrategy: 'ipondemand',
        dnsServers: '["8.8.8.8", "https://provider.example/dns-query"]',
        dnsDirectServers: '["223.5.5.5"]',
      ),
      label: 'glitch-vpn-rules',
      rules: const [],
    ),
  ],
);

/// The DNS card as it sits in the settings screen — seeded open, in the same
/// padding and rail-width column [SettingsScreen] frames it in — so the golden
/// captures the expanded card and its body rather than a bare widget. The user
/// group defaults open, so the FakeIp switch and the domain-strategy selector
/// render beneath the provider gate.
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

List<Override> _overrides(ThemeVariant variant) => [
  routingControllerProvider.overrideWith(
    () => StaticRoutingController(_routingState(userDns: true)),
  ),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
        lightPalette: LightPalette.neutral,
      ),
    ),
  ),
];

List<Override> _emptyOverrides(ThemeVariant variant) => [
  routingControllerProvider.overrideWith(
    () => StaticRoutingController(_routingState(userDns: false)),
  ),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
        lightPalette: LightPalette.neutral,
      ),
    ),
  ),
];

// The card reads the async preferences stream Riverpod reschedules on a ticker,
// so this golden runs its tickers live and pumps a fixed number of frames rather
// than settling; the loaded card holds no indefinite animation, so the captured
// frame is stable.
void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    testWidgets('settings dns expanded mobile ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(_dnsCard()),
        size: _expandedSize,
        variant: variant.value,
        overrides: _overrides(variant.value),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/settings_dns_expanded_mobile_${variant.key}.png',
        ),
      );
    });
  }

  // The delivered provider group sits well below the user group, so this golden
  // pumps a tall frame to bring the whole card — the read-only domain strategy
  // and both resolver boxes — onto screen.
  for (final variant in goldenVariants.entries) {
    testWidgets('settings dns provider mobile ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(_dnsCard()),
        size: _providerSize,
        variant: variant.value,
        overrides: _overrides(variant.value),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/settings_dns_provider_mobile_${variant.key}.png',
        ),
      );
    });
  }

  for (final variant in goldenVariants.entries) {
    testWidgets('settings dns empty mobile ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(_dnsCard()),
        variant: variant.value,
        overrides: _emptyOverrides(variant.value),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/settings_dns_empty_mobile_${variant.key}.png',
        ),
      );
    });
  }
}
