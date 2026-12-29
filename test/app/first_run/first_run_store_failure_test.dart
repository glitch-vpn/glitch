// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:drift/drift.dart'
    show ApplyInterceptor, LazyDatabase, QueryExecutor, QueryInterceptor;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/first_run/first_run_gate.dart';
import 'package:glitch/app/first_run/first_run_stepper.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/app/start_with_system.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/store_failure_card.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:glitch/data/db/key_protection.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/vpn/windows_kill_switch.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/home_connect.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/home_harness.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/pump_screen.dart';

/// Fails every read of [table] as a damaged file does.
class _DamagedTable extends QueryInterceptor {
  _DamagedTable(this.table, this.reset);

  final String table;
  final Future<bool> Function() reset;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) =>
      statement.contains('"$table"')
          ? throw DatabaseDamaged(11, reset)
          : super.runSelect(executor, statement, args);
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a blocked reset reports that the change did not apply', (
    tester,
  ) async {
    Future<bool> blocked() async => false;
    final lost = DatabaseKeyLost('missing', blocked);
    await pumpHome(
      tester,
      root: const FirstRunGate(child: SizedBox()),
      overrides: [
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
        appDatabaseProvider.overrideWith((ref) {
          final database = AppDatabase(LazyDatabase(() => throw lost));
          ref.onDispose(() => database.close().catchError((_) {}));
          return database;
        }),
      ],
    );
    await tester.tap(find.text(t.storeFailure.startOver));
    await pumpFrames(tester);
    await tester.tap(find.text(t.storeFailure.deleteData));
    await pumpFrames(tester);
    expect(find.text(t.connectFailure.changeNotApplied), findsOneWidget);
    expect(find.text(t.storeFailure.startOver), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final live in [true, false]) {
    testWidgets(
      'after reset Home can stop the ${live ? 'VPN' : 'Kill switch'}',
      (tester) async {
        final hold = KillSwitchHold(
          phase:
              live ? ConnectionPhase.connected : ConnectionPhase.disconnected,
        );
        if (live) hold.killSwitch.held = const WindowsKillSwitchState();
        var deleted = false;
        await pumpHome(
          tester,
          mode: ShellMode.desktopSimple,
          root: const FirstRunGate(child: HomeShell(animate: false)),
          overrides: [
            ...hold.overrides,
            connectSeedProvider.overrideWithValue(11),
            homeCollectingProvider.overrideWithValue(false),
            appDatabaseProvider.overrideWith((ref) {
              final database = AppDatabase(
                deleted
                    ? NativeDatabase.memory()
                    : LazyDatabase(
                      () =>
                          throw DatabaseKeyLost('missing', () async {
                            deleted = true;
                            return true;
                          }),
                    ),
              );
              ref.onDispose(() => database.close().catchError((_) {}));
              return database;
            }),
          ],
        );
        await tester.tap(find.text(t.storeFailure.startOver));
        await pumpFrames(tester);
        await tester.tap(find.text(t.storeFailure.deleteData));
        await pumpFrames(tester);
        expect(find.byType(HomeShell), findsOneWidget);
        if (live) {
          await tester.tap(find.byType(HomeConnect));
          await pumpFrames(tester);
          expect(hold.vpn.disconnects, 1);
        } else {
          expect(find.text(t.home.killSwitchHolds), findsOneWidget);
          await tester.tap(find.byIcon(const AppIcons().settings));
          await pumpFrames(tester);
          await tester.tap(find.text(t.settings.tab.connection));
          await pumpFrames(tester);
          final row = find.text(t.settings.killSwitch.title);
          await tester.ensureVisible(row);
          await pumpFrames(tester);
          await tester.tap(row);
          await pumpFrames(tester);
          expect(hold.killSwitch.turnedOff, isTrue);
        }
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      },
      variant: const TargetPlatformVariant({TargetPlatform.windows}),
    );
  }

  for (final deleting in [true, false]) {
    testWidgets(
      'only one open while ${deleting ? 'deleting' : 'retrying'} and autostart follows it',
      (tester) async {
        var attempts = 0;
        final answer = Completer<void>();
        final applied = <bool>[];
        final lost = DatabaseKeyLost(windowsBadKeyState, () async => true);
        await pumpHome(
          tester,
          mode: ShellMode.desktopSimple,
          root: const FirstRunGate(child: SizedBox()),
          overrides: [
            vpnServiceProvider.overrideWithValue(FakeVpnService()),
            startWithSystemApplyProvider.overrideWithValue(
              (enabled) async => applied.add(enabled),
            ),
            appDatabaseProvider.overrideWith((ref) {
              final first = attempts++ == 0;
              final database = AppDatabase(
                LazyDatabase(() async {
                  if (first) throw lost;
                  await answer.future;
                  return NativeDatabase.memory();
                }),
              );
              ref.onDispose(() => database.close().catchError((_) {}));
              return database;
            }),
          ],
        );
        final container = ProviderScope.containerOf(
          tester.element(find.byType(FirstRunGate)),
          listen: false,
        );
        await container.read(startWithSystemSyncProvider.future);
        final words = t.storeFailure;
        await tester.tap(find.text(deleting ? words.startOver : words.retry));
        await pumpFrames(tester);
        if (deleting) {
          await tester.tap(find.text(words.deleteData));
          await pumpFrames(tester);
        }
        final buttons = tester.widgetList<GlitchButton>(
          find.byType(GlitchButton),
        );
        final busy = buttons.where((button) => button.loading);
        expect(busy, hasLength(1));
        expect(busy.single.label, deleting ? words.startOver : words.retry);
        for (final button in buttons.where(
          (button) => [words.startOver, words.retry].contains(button.label),
        )) {
          expect(button.loading || button.onPressed == null, isTrue);
        }
        expect(attempts, 2);
        answer.complete();
        await pumpFrames(tester);
        await container
            .read(settingsRepositoryProvider)
            .setStartWithSystem(true);
        await pumpFrames(tester);
        expect(applied, [false, true]);
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(seconds: 1));
      },
    );
  }

  for (final (name, damaged) in [
    ('the settings', 'app_settings'),
    ('the servers', 'servers'),
    ('the providers', 'providers'),
  ]) {
    for (final live in [false, true]) {
      testWidgets(
        'with $name damaged '
        '${live ? 'a running VPN keeps Home' : 'Try again and Start over stand'}',
        (tester) async {
          final hold = KillSwitchHold(
            phase:
                live ? ConnectionPhase.connected : ConnectionPhase.disconnected,
          )..killSwitch.held = const WindowsKillSwitchState();
          var deleted = false;
          var opens = 0;
          await pumpHome(
            tester,
            mode: ShellMode.desktopSimple,
            root: FirstRunGate(
              child: live ? const HomeShell(animate: false) : const SizedBox(),
            ),
            overrides: [
              ...hold.overrides,
              connectSeedProvider.overrideWithValue(11),
              homeCollectingProvider.overrideWithValue(false),
              appDatabaseProvider.overrideWith((ref) {
                opens++;
                final store = NativeDatabase.memory();
                final database = AppDatabase(
                  deleted
                      ? store
                      : store.interceptWith(
                        _DamagedTable(damaged, () async => deleted = true),
                      ),
                );
                ref.onDispose(() => database.close().catchError((_) {}));
                return database;
              }),
            ],
          );
          final words = t.storeFailure;
          if (live) {
            expect(find.text(words.startOver), findsNothing);
            if (damaged == 'app_settings') {
              await tester.tap(find.byType(HomeConnect));
              await pumpFrames(tester);
              expect(hold.vpn.disconnects, 1);
            }
            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(const Duration(seconds: 1));
            return;
          }
          expect(find.text(words.unavailableHere), findsOneWidget);
          expect(find.text(words.windowsPassword), findsNothing);
          expect(find.text(words.startOver), findsOneWidget);
          expect(
            Focus.of(tester.element(find.text(words.retry))).hasFocus,
            isTrue,
          );

          await tester.tap(find.text(words.retry));
          await pumpFrames(tester);
          expect(opens, 2);
          expect(
            tester
                .widgetList<GlitchButton>(find.byType(GlitchButton))
                .where((button) => button.loading),
            isEmpty,
          );

          await tester.tap(find.text(words.startOver));
          await pumpFrames(tester);
          await tester.tap(find.text(words.deleteData));
          await pumpFrames(tester);
          expect(deleted, isTrue);
          expect(find.text(words.unavailableHere), findsNothing);
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        },
        variant: const TargetPlatformVariant({TargetPlatform.windows}),
      );
    }
  }

  testWidgets('a page gone during the deletion still leaves an open store', (
    tester,
  ) async {
    final answer = Completer<bool>();
    var opens = 0;
    final shown = ValueNotifier(true);
    addTearDown(shown.dispose);
    await pumpHome(
      tester,
      root: ValueListenableBuilder(
        valueListenable: shown,
        builder:
            (_, visible, _) =>
                visible
                    ? const FirstRunGate(child: SizedBox())
                    : Consumer(
                      builder: (_, ref, _) {
                        ref.watch(preferencesProvider);
                        return const SizedBox();
                      },
                    ),
      ),
      overrides: [
        vpnServiceProvider.overrideWithValue(FakeVpnService()),
        appDatabaseProvider.overrideWith((ref) {
          final store = NativeDatabase.memory();
          final database = AppDatabase(
            opens++ == 0
                ? store.interceptWith(
                  _DamagedTable('app_settings', () => answer.future),
                )
                : store,
          );
          ref.onDispose(() => database.close().catchError((_) {}));
          return database;
        }),
      ],
    );
    await tester.tap(find.text(t.storeFailure.startOver));
    await pumpFrames(tester);
    await tester.tap(find.text(t.storeFailure.deleteData));
    await pumpFrames(tester);
    shown.value = false;
    await pumpFrames(tester);
    expect(opens, 1);
    answer.complete(true);
    await pumpFrames(tester);
    expect(opens, 2);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  for (final mode in ShellMode.values) {
    testWidgets('${mode.name} opens a locked store only after confirmation', (
      tester,
    ) async {
      var deletions = 0;
      final windows = mode.isDesktopScope && !mode.isTelevision;
      final lost = DatabaseKeyLost(
        windows ? windowsBadKeyState : 'missing',
        () async {
          deletions++;
          return true;
        },
      );
      await pumpHome(
        tester,
        mode: mode,
        root: const FirstRunGate(child: Text('Home behind gate')),
        overrides: [
          vpnServiceProvider.overrideWithValue(FakeVpnService()),
          appDatabaseProvider.overrideWith((ref) {
            final database = AppDatabase(
              deletions == 0
                  ? LazyDatabase(() => throw lost)
                  : NativeDatabase.memory(),
            );
            ref.onDispose(() => database.close().catchError((_) {}));
            return database;
          }),
        ],
      );

      final words = t.storeFailure;
      expect(find.text('Home behind gate'), findsNothing);
      expect(find.text(words.unavailableHere), findsOneWidget);
      expect(
        find.text(words.windowsPassword),
        windows ? findsOneWidget : findsNothing,
      );
      expect(find.text(words.retry), windows ? findsOneWidget : findsNothing);
      if (windows) {
        expect(
          Focus.of(tester.element(find.text(words.retry))).hasFocus,
          isTrue,
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await pumpFrames(tester);
      }
      expect(
        find.byType(GlitchTopBar),
        windows ? findsOneWidget : findsNothing,
      );

      Future<void> press(String label) async {
        if (mode.isDesktopScope) {
          await tester.sendKeyEvent(
            mode.isTelevision
                ? LogicalKeyboardKey.select
                : LogicalKeyboardKey.enter,
          );
        } else {
          await tester.tap(find.text(label));
        }
        await pumpFrames(tester);
      }

      await press(words.startOver);
      expect(find.text(words.loss), findsOneWidget);
      expect(deletions, 0);
      await press(t.common.cancel);
      expect(find.text(words.loss), findsNothing);
      expect(deletions, 0);
      await press(words.startOver);
      expect(find.text(words.loss), findsOneWidget);
      if (mode.isDesktopScope) {
        final cancel = tester.getCenter(find.text(t.common.cancel));
        final delete = tester.getCenter(find.text(words.deleteData));
        await tester.sendKeyEvent(
          !mode.isTelevision
              ? LogicalKeyboardKey.tab
              : delete.dy < cancel.dy
              ? LogicalKeyboardKey.arrowUp
              : LogicalKeyboardKey.arrowRight,
        );
        await pumpFrames(tester);
        expect(
          Focus.of(tester.element(find.text(words.deleteData))).hasFocus,
          isTrue,
        );
      }
      await press(words.deleteData);
      expect(deletions, 1);
      expect(find.byType(FirstRunStepper), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 1));
    });
  }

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

        final keyLocked = error is DatabaseKeyUnavailable;
        if (keyLocked) {
          expect(find.byType(HomeShell), findsNothing);
          expect(find.text(t.storeFailure.startOver), findsNothing);
        }
        final retry =
            keyLocked
                ? find.text(t.storeFailure.retry)
                : find.descendant(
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
          if (!keyLocked) {
            await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
          }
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
