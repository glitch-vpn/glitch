// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_pushed_screen.dart';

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
            onToggleTheme: () {},
            onMinimize: desktop ? () {} : null,
            onClose: desktop ? () {} : null,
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

  // The phone's status bar inset is the top bar's `surface`, not the page's `bg`.
  for (final variant in goldenVariants.entries) {
    testWidgets('shell mobile top bar under a status bar ${variant.key}', (
      tester,
    ) async {
      const statusBar = EdgeInsets.only(top: 48);
      await pumpScreen(
        tester,
        Builder(
          builder:
              (context) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(padding: statusBar, viewPadding: statusBar),
                child: GlitchShell(
                  selected: ShellDestination.home,
                  onSelected: (_) {},
                  onToggleTheme: () {},
                  body: const _Placeholder(),
                ),
              ),
        ),
        mode: ShellMode.mobile,
        variant: variant.value,
      );

      await expectLater(
        find.byType(GlitchShell),
        matchesGoldenFile(
          'goldens/shell_top_bar_status_bar_mobile_${variant.key}.png',
        ),
      );
    });
  }

  // A phone's status bar inset belongs to the pushed header's `surface`, not to
  // the page's `bg` above it; the shell goldens above zero the inset out.
  for (final variant in goldenVariants.entries) {
    testWidgets(
      'shell mobile pushed screen under a status bar ${variant.key}',
      (tester) async {
        const statusBar = EdgeInsets.only(top: 48);
        await pumpScreen(
          tester,
          Builder(
            builder:
                (context) => MediaQuery(
                  data: MediaQuery.of(
                    context,
                  ).copyWith(padding: statusBar, viewPadding: statusBar),
                  child: GlitchShell(
                    selected: ShellDestination.settings,
                    onSelected: (_) {},
                    onToggleTheme: () {},
                    body: GlitchPushedScreen(
                      title: 'Routing',
                      onBack: () {},
                      body: const _Placeholder(),
                    ),
                  ),
                ),
          ),
          mode: ShellMode.mobile,
          variant: variant.value,
          settle: false,
        );
        await tester.pump();
        await tester.pump();

        await expectLater(
          find.byType(GlitchShell),
          matchesGoldenFile(
            'goldens/shell_pushed_status_bar_mobile_${variant.key}.png',
          ),
        );
      },
    );
  }

  // The phone's pushed screen stands where the top bar was: the frames show its
  // header alone at the top.
  for (final variant in goldenVariants.entries) {
    testWidgets('shell mobile pushed screen ${variant.key}', (tester) async {
      await pumpScreen(
        tester,
        GlitchShell(
          selected: ShellDestination.settings,
          onSelected: (_) {},
          onToggleTheme: () {},
          body: GlitchPushedScreen(
            title: 'Routing',
            onBack: () {},
            body: const _Placeholder(),
          ),
        ),
        mode: ShellMode.mobile,
        variant: variant.value,
        settle: false,
      );
      await tester.pump();
      await tester.pump();

      await expectLater(
        find.byType(GlitchShell),
        matchesGoldenFile('goldens/shell_pushed_mobile_${variant.key}.png'),
      );
    });
  }
}
