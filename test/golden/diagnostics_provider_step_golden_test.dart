// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/net/check_addresses.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../support/diagnostics_step_host.dart';
import '../support/pump_screen.dart';

// K26, the provider step of the diagnostics wizard in the container the shell
// opens: DS1, DS2 and DP1 in the desktop drawer, DM1, DM2 and DM5 in the
// phone's sheet. The providers and the addresses are made up.

final _labels = AppLocale.en.buildSync();

/// The provider each frame has picked: DM1 My own servers, DS1 Glitch VPN, DP1
/// SecureNet VPN.
const _pickedIn = {
  ShellMode.mobile: 'My own servers',
  ShellMode.desktopSimple: 'Glitch VPN',
  ShellMode.desktopAdvanced: 'SecureNet VPN',
};

/// The section is opened, and a step that scrolls shows its end.
Future<void> _openAddresses(WidgetTester tester) async {
  await tester.tap(find.text(_labels.diagnostics.checkAddresses.toUpperCase()));
  await pumpFrames(tester);
}

Future<void> _scrollToAdd(WidgetTester tester) async {
  await tester.ensureVisible(
    find.widgetWithText(GlitchButton, _labels.diagnostics.addAddress),
  );
  await pumpFrames(tester);
}

typedef _Setup = Future<void> Function(WidgetTester tester, ShellMode mode);

Future<void> _picked(WidgetTester tester, ShellMode mode) async {
  await tester.tap(find.text(_pickedIn[mode]!));
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  setUp(() => db = AppDatabase.inMemory());
  tearDown(() => db.close());

  void states(
    String name, {
    required Iterable<ShellMode> shells,
    required Iterable<String> variants,
    required _Setup setup,
    List<String> addresses = defaultCheckAddresses,
    List<ProviderWithServers>? groups,
  }) {
    for (final variant in goldenVariants.entries) {
      if (!variants.contains(variant.key)) continue;
      for (final shell in goldenShells.entries) {
        if (!shells.contains(shell.value)) continue;
        testWidgets('$name ${shell.key} ${variant.key}', (tester) async {
          await pumpDiagnosticsStep(
            tester,
            settings: FakeCheckSettings(addresses, db),
            groups: groups ?? threeProviders(),
            onRun: (_) {},
            mode: shell.value,
            variant: variant.value,
          );
          await setup(tester, shell.value);

          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile(
              'goldens/diagnostics_step_${name}_${shell.key}_${variant.key}.png',
            ),
          );
        });
      }
    }
  }

  const allShells = ShellMode.values;
  const bothThemes = ['dark', 'light'];
  const phoneAndSimple = [ShellMode.mobile, ShellMode.desktopSimple];

  // Design golden: DS1 goldens/diagnostics_step_collapsed_simple
  // Design golden: DP1 goldens/diagnostics_step_collapsed_advanced
  // Design golden: DM1 goldens/diagnostics_step_collapsed_mobile
  states('collapsed', shells: allShells, variants: bothThemes, setup: _picked);

  states(
    // Design golden: DS2 goldens/diagnostics_step_expanded_simple
    // Design golden: DM2 goldens/diagnostics_step_expanded_mobile
    'expanded',
    shells: allShells,
    variants: bothThemes,
    setup: (tester, mode) async {
      await _picked(tester, mode);
      await _openAddresses(tester);
    },
  );

  states(
    'one_provider',
    shells: phoneAndSimple,
    variants: const ['dark'],
    groups: [threeProviders()[1]],
    setup: (tester, mode) async {
      await tester.tap(find.text('Glitch VPN'));
      await pumpFrames(tester);
    },
  );

  states(
    'empty_list',
    shells: phoneAndSimple,
    variants: const ['dark'],
    addresses: const [],
    setup: (tester, mode) async {
      await _picked(tester, mode);
      await _openAddresses(tester);
    },
  );

  states(
    'full_list',
    shells: phoneAndSimple,
    variants: const ['dark'],
    addresses: [
      ...defaultCheckAddresses,
      for (var index = 1; index <= 4; index++) 'https://example.com/ping$index',
    ],
    setup: (tester, mode) async {
      await _picked(tester, mode);
      await _openAddresses(tester);
      await _scrollToAdd(tester);
    },
  );

  states(
    'invalid',
    shells: phoneAndSimple,
    variants: const ['dark'],
    setup: (tester, mode) async {
      await _picked(tester, mode);
      await _openAddresses(tester);
      await tester.enterText(
        find
            .descendant(
              of: find.byType(GlitchField).at(1),
              matching: find.byType(EditableText),
            )
            .first,
        'htps://example.com/ping',
      );
      FocusManager.instance.primaryFocus?.unfocus();
      await pumpFrames(tester);
    },
  );

  // Design golden: DM5 goldens/diagnostics_step_edit_mobile
  // DM5: the phone's Edit mode a moment after Microsoft's address was removed.
  states(
    'edit',
    shells: const [ShellMode.mobile],
    variants: bothThemes,
    setup: (tester, mode) async {
      await _picked(tester, mode);
      await _openAddresses(tester);
      await tester.tap(find.text(_labels.common.edit));
      await pumpFrames(tester);
      await tester.tap(
        find
            .byWidgetPredicate(
              (widget) =>
                  widget is GlitchButton &&
                  widget.semanticLabel == _labels.common.delete,
            )
            .at(2),
      );
      await pumpFrames(tester);
      await _scrollToAdd(tester);
    },
  );
}
