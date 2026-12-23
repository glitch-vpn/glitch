// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' show LazyDatabase;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/first_run/first_run_gate.dart';
import 'package:glitch/app/first_run/first_run_stepper.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/store_failure_card.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

void main() {
  for (final (name, error, words) in <(String, Object, String Function())>[
    (
      'the key is unavailable',
      const DatabaseKeyUnavailable(),
      () => t.storeFailure.keyUnavailable,
    ),
    (
      'the database does not open',
      StateError('the file is damaged'),
      () => t.storeFailure.unreadable,
    ),
  ]) {
    for (final mode in ShellMode.values) {
      testWidgets('$name: ${mode.name} says so, and Retry gets past', (
        tester,
      ) async {
        var answers = false;
        await pumpHome(
          tester,
          mode: mode,
          root: const FirstRunGate(child: HomeShell()),
          overrides: [
            vpnServiceProvider.overrideWithValue(FakeVpnService()),
            appDatabaseProvider.overrideWith((ref) {
              final database = AppDatabase(
                answers
                    ? NativeDatabase.memory()
                    : LazyDatabase(() => throw error),
              );
              ref.onDispose(() => database.close().catchError((_) {}));
              return database;
            }),
          ],
        );

        expect(find.text(words()), findsOneWidget);
        expect(tester.takeException(), isNull);

        final retry = find.descendant(
          of: find.byType(StoreFailureCard),
          matching: find.text(t.storeFailure.retry),
        );
        // The phone's Home scrolls, and the card stands below Connect.
        await tester.ensureVisible(retry);
        await pumpFrames(tester);

        // The desktop's window moves and closes by the title bar it draws.
        if (mode == ShellMode.desktopSimple ||
            mode == ShellMode.desktopAdvanced) {
          expect(find.byType(GlitchTopBar), findsOneWidget);
        }

        answers = true;
        if (mode.isTelevision) {
          // The remote alone: the focus starts on the navigation pill.
          await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          await pumpFrames(tester);
          await tester.sendKeyEvent(LogicalKeyboardKey.select);
        } else {
          await tester.tap(retry);
        }
        await pumpFrames(tester);

        // The new store has never been through the first run.
        expect(find.byType(FirstRunStepper), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
