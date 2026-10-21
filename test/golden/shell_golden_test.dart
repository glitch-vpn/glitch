// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/connect_action_button.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/pump_screen.dart';

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Center(child: Text('Main frame', style: tokens.typography.headline));
  }
}

void main() {
  setUpAll(loadAppFonts);

  for (final shell in goldenShells.entries) {
    for (final variant in goldenVariants.entries) {
      testWidgets('shell ${shell.key} ${variant.key}', (tester) async {
        final desktop = shell.value.isDesktop;
        await pumpScreen(
          tester,
          GlitchShell(
            selected: ShellDestination.home,
            onSelected: (_) {},
            railExpanded: false,
            onToggleRail: () {},
            onToggleTheme: () {},
            onMinimize: desktop ? () {} : null,
            onClose: desktop ? () {} : null,
            connectAction: ConnectAction.connect,
            body: const _Placeholder(),
          ),
          mode: shell.value,
          variant: variant.value,
        );

        await expectLater(
          find.byType(GlitchShell),
          matchesGoldenFile('goldens/shell_${shell.key}_${variant.key}.png'),
        );
      });
    }
  }

  // German is the longest of the six locales and the only one the rail has to
  // shrink to fit, so it is the one worth holding a picture of.
  for (final variant in goldenVariants.entries) {
    testWidgets('open rail ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        GlitchShell(
          selected: ShellDestination.settings,
          onSelected: (_) {},
          railExpanded: true,
          onToggleRail: () {},
          onToggleTheme: () {},
          onMinimize: () {},
          onClose: () {},
          body: const _Placeholder(),
        ),
        mode: ShellMode.desktopSimple,
        variant: variant.value,
        locale: AppLocale.de,
      );

      await expectLater(
        find.byType(GlitchShell),
        matchesGoldenFile('goldens/shell_open_rail_${variant.key}.png'),
      );
    });
  }
}
