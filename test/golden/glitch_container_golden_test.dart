// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_shell.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_container_route.dart';
import 'package:glitch_vpn/core/ui/glitch_dialog.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';

import '../support/pump_screen.dart';

const _homeText = 'Main frame';

/// A stand-in for the card a container usually holds: enough to show the
/// panel's spacing, never a design of its own.
class _Row extends StatelessWidget {
  const _Row(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(tokens.metrics.roundCard),
        border: Border.all(color: colors.border, width: tokens.metrics.scale),
      ),
      child: Padding(
        padding: EdgeInsets.all(tokens.metrics.spacingSm),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: tokens.typography.label.copyWith(color: colors.fg),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _rows(BuildContext context, int count) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: context.tokens.metrics.spacingXs,
  children: [for (var i = 1; i <= count; i++) _Row('Provider $i')],
);

class _Placeholder extends StatelessWidget {
  const _Placeholder();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Center(child: Text(_homeText, style: tokens.typography.headline));
  }
}

Future<void> _pumpShell(
  WidgetTester tester, {
  required ShellMode mode,
  required ThemeVariant variant,
}) => pumpScreen(
  tester,
  GlitchShell(
    selected: ShellDestination.home,
    onSelected: (_) {},
    onToggleTheme: () {},
    onMinimize: mode.isDesktopScope ? () {} : null,
    onClose: mode.isDesktopScope ? () {} : null,
    body: const _Placeholder(),
  ),
  mode: mode,
  variant: variant,
);

BuildContext _homeContext(WidgetTester tester) =>
    tester.element(find.text(_homeText));

Future<void> _show(WidgetTester tester, Future<Object?> Function() open) async {
  unawaited(open());
  await tester.pumpAndSettle();
}

Future<void> _expectGolden(WidgetTester tester, String name) => expectLater(
  find.byType(MaterialApp),
  matchesGoldenFile('goldens/$name.png'),
);

void main() {
  setUpAll(loadAppFonts);

  for (final variant in goldenVariants.entries) {
    group('containers ${variant.key}', () {
      testWidgets('sheet mobile', (tester) async {
        await _pumpShell(
          tester,
          mode: ShellMode.mobile,
          variant: variant.value,
        );
        await _show(
          tester,
          () => showGlitchSheet<void>(
            _homeContext(tester),
            builder:
                (context) => GlitchPanelContent(
                  title: 'Choose a provider',
                  icon: context.tokens.icons.vpnLock,
                  body: _rows(context, 3),
                ),
          ),
        );

        await _expectGolden(tester, 'container_sheet_mobile_${variant.key}');
      });

      testWidgets('sheet mobile scrolling with back and a long title', (
        tester,
      ) async {
        await _pumpShell(
          tester,
          mode: ShellMode.mobile,
          variant: variant.value,
        );
        await _show(
          tester,
          () => showGlitchSheet<void>(
            _homeContext(tester),
            builder:
                (context) => GlitchPanelContent(
                  title: 'A provider with a name long enough to take two lines',
                  onBack: () {},
                  body: _rows(context, 24),
                ),
          ),
        );

        await _expectGolden(
          tester,
          'container_sheet_scrolling_mobile_${variant.key}',
        );
      });

      testWidgets('dialog mobile', (tester) async {
        await _pumpShell(
          tester,
          mode: ShellMode.mobile,
          variant: variant.value,
        );
        await _show(
          tester,
          () => showGlitchDialog(
            _homeContext(tester),
            icon: _homeContext(tester).tokens.icons.delete,
            title: 'Remove device?',
            body: 'It signs out and is removed from the list.',
            scope: GlitchDialogScope(
              icon: _homeContext(tester).tokens.icons.info,
              name: 'Pixel 8',
              detail: 'Google Pixel 8, Android 15',
            ),
            cancel: 'Cancel',
            verb: 'Remove',
            mode: ShellMode.mobile,
          ),
        );

        await _expectGolden(tester, 'container_dialog_mobile_${variant.key}');
      });

      // NM35: a confirmation of a step with a consequence, not a destructive one.
      testWidgets('neutral dialog mobile', (tester) async {
        await _pumpShell(
          tester,
          mode: ShellMode.mobile,
          variant: variant.value,
        );
        await _show(
          tester,
          () => showGlitchDialog(
            _homeContext(tester),
            icon: _homeContext(tester).tokens.icons.disguise,
            title: 'Switch to Fast Weather?',
            body: 'The app closes. The VPN stays on.',
            cancel: 'Cancel',
            verb: 'Switch',
            tone: GlitchDialogTone.neutral,
            mode: ShellMode.mobile,
          ),
        );

        await _expectGolden(
          tester,
          'container_dialog_neutral_mobile_${variant.key}',
        );
      });

      for (final shell in goldenShells.entries.where(
        (entry) => entry.value.isWide,
      )) {
        testWidgets('drawer ${shell.key}', (tester) async {
          await _pumpShell(tester, mode: shell.value, variant: variant.value);
          await _show(
            tester,
            () => showGlitchDrawer<void>(
              _homeContext(tester),
              builder:
                  (context) => GlitchPanelContent(
                    title: 'Choose a provider',
                    body: _rows(context, 6),
                  ),
            ),
          );

          await _expectGolden(
            tester,
            'container_drawer_${shell.key}_${variant.key}',
          );
        });

        testWidgets('dialog ${shell.key}', (tester) async {
          await _pumpShell(tester, mode: shell.value, variant: variant.value);
          await _show(
            tester,
            () => showGlitchDialog(
              _homeContext(tester),
              icon: _homeContext(tester).tokens.icons.delete,
              title: 'Remove device?',
              body: 'It signs out and is removed from the list.',
              cancel: 'Cancel',
              verb: 'Remove',
              mode: shell.value,
            ),
          );

          await _expectGolden(
            tester,
            'container_dialog_${shell.key}_${variant.key}',
          );
        });
      }
    });
  }
}
