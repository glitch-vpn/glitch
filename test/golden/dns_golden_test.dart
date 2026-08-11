// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/layout_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_expandable_card.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/features/settings/presentation/dns_card_body.dart';
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/fixtures.dart';
import '../support/pump_screen.dart';

/// The DNS card as it sits in the settings screen — seeded open, in the same
/// padding and rail-width column [SettingsScreen] frames it in — so the golden
/// captures the expanded card and its body rather than a bare widget. The user
/// group defaults open, so the FakeIp switch and the domain-strategy selector
/// render beneath the provider gate.
Widget _dnsCard() => Builder(
  builder: (context) {
    final tokens = context.tokens;
    final compact = context.layoutMode == LayoutMode.compact;
    final scroller = SingleChildScrollView(
      padding: EdgeInsets.all(tokens.metrics.spacingMd),
      child: GlitchExpandableCard(
        icon: tokens.icons.dns,
        title: context.t.settings.dns.title,
        initiallyExpanded: true,
        child: const DnsCardBody(),
      ),
    );
    if (compact) return scroller;
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth:
              (SettingsScreen.maxContentWidth + tokens.metrics.spacingMd * 2) *
              tokens.metrics.scale,
        ),
        child: scroller,
      ),
    );
  },
);

List<Override> _overrides(ThemeVariant variant) => [
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        themeMode: variant.isDark ? AppThemeMode.dark : AppThemeMode.light,
        lightPalette: LightPalette.neutral,
        domainStrategy: 'ipifnonmatch',
        dnsServers: '["1.1.1.1", "https://dns.google/dns-query"]',
        dnsDirectServers: '["223.5.5.5"]',
        dnsHosts:
            '{\n  "example.com": ["168.0.1.23"],\n  "internal.work": "168.0.1.11"\n}',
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
    testWidgets('settings dns expanded compact ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        framed(_dnsCard()),
        size: compactSize,
        variant: variant.value,
        overrides: _overrides(variant.value),
        settle: false,
        tickersEnabled: true,
      );
      await pumpFrames(tester);

      await expectLater(
        find.byKey(frameKey),
        matchesGoldenFile(
          'goldens/settings_dns_expanded_compact_${variant.key}.png',
        ),
      );
    });
  }
}
