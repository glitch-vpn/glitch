// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/features/settings/presentation/settings_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/standard_routing_host.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpRouting(
    WidgetTester tester,
    ShellMode mode,
    AppLocale locale,
  ) async {
    await pumpScreen(
      tester,
      const SettingsScreen(),
      mode: mode,
      locale: locale,
      size: Size(mode.frame.width, 2000),
      overrides: [
        preferencesProvider.overrideWith(
          (ref) => Stream.value(preferences(desktopAdvanced: false)),
        ),
        availableEnginesProvider.overrideWith(
          (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
        ),
        ...standardRoutingOverrides(),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    final title = locale.buildSync().settings.routing.title;
    await tester.ensureVisible(find.text(title));
    await tester.tap(find.text(title));
    await pumpFrames(tester);
  }

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets(
      'every toggle of the column ends at one inset on ${mode.name}',
      (tester) async {
        await pumpRouting(tester, mode, AppLocale.en);

        final toggles = find.byType(GlitchRowToggle);
        expect(toggles, findsAtLeastNWidgets(3));
        final edges = {
          for (var index = 0; index < toggles.evaluate().length; index++)
            tester.getRect(toggles.at(index)).right,
        };

        expect(edges, hasLength(1));
      },
    );

    for (final locale in AppLocale.values) {
      testWidgets(
        'no label of the Priority row is cut on ${mode.name} in ${locale.name}',
        (tester) async {
          await pumpRouting(tester, mode, locale);

          final routing = locale.buildSync().settings.routing;
          for (final label in [
            routing.priority,
            routing.userRules,
            routing.providerRules,
          ]) {
            final paragraph = tester.renderObject<RenderParagraph>(
              find.text(label).last,
            );
            expect(
              paragraph.didExceedMaxLines,
              isFalse,
              reason: '«$label» is cut',
            );
          }
        },
      );
    }
  }
}
