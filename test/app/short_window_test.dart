// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/device_shell.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_tab_strip.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/presentation/home_connect.dart';
import 'package:glitch/features/home/presentation/home_play_button.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/advanced_routing_host.dart';
import '../support/first_run_host.dart';
import '../support/fixtures.dart';
import '../support/overflow_collector.dart';
import '../support/pump_screen.dart';
import '../support/settings_host.dart';
import '../support/standard_routing_host.dart';
import '../support/tv_harness.dart';

/// A window its screen holds less of than the shell's frame, and the interface
/// scale the person has set in it.
typedef _Window = ({ShellMode mode, Size size, double scale});

/// What a walk is run in.
typedef _Run = ({_Window window, AppLocale locale});

const _short = <_Window>[
  // Less than Full HD at 150 % leaves.
  (mode: ShellMode.desktopSimple, size: Size(744, 620), scale: 1),
  (mode: ShellMode.desktopAdvanced, size: Size(1180, 620), scale: 1),
  // What it leaves, at each interface scale the settings offer.
  (mode: ShellMode.desktopSimple, size: Size(744, 672), scale: 0.75),
  (mode: ShellMode.desktopSimple, size: Size(744, 672), scale: 1),
  (mode: ShellMode.desktopSimple, size: Size(744, 672), scale: 1.25),
  (mode: ShellMode.desktopSimple, size: Size(744, 672), scale: 1.5),
];

/// Russian has the longest words.
const _locales = [AppLocale.en, AppLocale.ru];

extension on _Window {
  String get name => '${size.width.toInt()}x${size.height.toInt()} at $scale';
}

/// [action] is whole inside the window with nothing scrolled, and a click on it
/// lands.
void _expectSeen(WidgetTester tester, _Run run, Finder action) {
  final rect = tester.getRect(action);
  expect(
    (Offset.zero & run.window.size).expandToInclude(rect),
    Offset.zero & run.window.size,
    reason: '$action $rect',
  );
  expect(action.hitTestable(), findsOneWidget, reason: '$action');
}

Future<void> _home(
  WidgetTester tester,
  _Run run, {
  HomeStyle style = HomeStyle.button,
  ConnectLookChoice? look,
  bool connected = false,
  bool empty = false,
}) => pumpHomeOver(
  tester,
  root: const HomeShell(animate: false),
  mode: run.window.mode,
  size: run.window.size,
  locale: run.locale,
  scale: run.window.scale,
  groups: empty ? const [] : null,
  subscriptions: empty ? const {} : null,
  selection: empty ? null : const SelectedServer(11),
  connected: connected,
  liveServerId: connected ? 11 : null,
  preferences: preferences(homeStyle: style, connectLook: look),
  extraOverrides: [
    deviceShellProvider.overrideWithValue(ShellMode.desktopBeforeSettings),
  ],
);

Future<void> _settings(
  WidgetTester tester,
  _Run run, {
  required bool advanced,
}) async {
  final db = AppDatabase.inMemory();
  addTearDown(db.close);
  await pumpScreen(
    tester,
    GlitchShell(
      selected: ShellDestination.settings,
      onSelected: (_) {},
      onToggleTheme: () {},
      onAdd: () {},
      onNotifications: () {},
      onMinimize: () {},
      onClose: () {},
      body: const SettingsScreen(),
    ),
    mode: run.window.mode,
    size: run.window.size,
    locale: run.locale,
    scale: run.window.scale,
    overrides: <Override>[
      if (advanced) ...[
        ...advancedRoutingOverrides(repository: RecordingRuleRepository(db)),
        ...settingsStoreOverrides(db),
      ] else ...[
        ...settingsOverrides(db, advanced: false),
        ...standardRoutingOverrides(),
      ],
    ],
    settle: false,
    tickersEnabled: true,
  );
  await pumpFrames(tester);
}

/// Opens each tab of the page and scrolls it to its end.
Future<void> _walkTabs(WidgetTester tester) async {
  final strip = tester.widget<GlitchTabStrip<Object?>>(
    find.byWidgetPredicate((widget) => widget is GlitchTabStrip),
  );
  for (final tab in strip.tabs) {
    await tester.tap(find.bySemanticsLabel(tab.label).first);
    await pumpFrames(tester);
    await _scrollThrough(tester);
  }
}

/// Lays out every row of the page's lists, which build only what is in view.
Future<void> _scrollThrough(WidgetTester tester) async {
  final lists =
      tester.stateList<ScrollableState>(find.byType(Scrollable)).toList();
  for (final list in lists) {
    if (!list.mounted || list.position.axis != Axis.vertical) continue;
    while (list.mounted && list.position.extentAfter > 0) {
      final position = list.position;
      position.jumpTo(
        math.min(
          position.pixels + position.viewportDimension,
          position.maxScrollExtent,
        ),
      );
      await tester.pump();
    }
  }
}

/// A window on a short screen is lower than its shell's frame, and a page that
/// counts on the frame's height paints past its place or hides its action.
void main() {
  setUpAll(loadAppFonts);

  for (final (window, locale) in [
    for (final window in _short)
      for (final locale in _locales) (window, locale),
  ]) {
    final simple = window.mode == ShellMode.desktopSimple;
    final run = (window: window, locale: locale);

    group('${window.name}, ${locale.name}:', () {
      void holds(String what, Future<void> Function(WidgetTester tester) walk) {
        testWidgets(what, (tester) async {
          final collector = OverflowCollector();
          await collector.collecting(() => walk(tester));
          expect(collector.overflows, isEmpty);
        });
      }

      if (simple) {
        holds('the first run keeps its action on the page', (tester) async {
          await pumpFirstRun(
            tester,
            mode: run.window.mode,
            size: run.window.size,
            locale: run.locale,
            scale: run.window.scale,
            statusBar: false,
          );
          final labels = run.locale.translations;
          for (final onward in [
            labels.common.skip,
            labels.common.next,
            labels.common.done,
          ]) {
            final action = find.widgetWithText(GlitchButton, onward);
            // At a larger interface scale the step scrolls to its action.
            if (run.window.scale > 1) {
              await tester.ensureVisible(action);
              await pumpFrames(tester);
            }
            _expectSeen(tester, run, action);
            await tester.tap(action);
            await pumpFrames(tester, frames: 12);
          }
          expect(find.byKey(homeReached), findsOneWidget);
        });
      }

      for (final (name, style, look) in [
        if (simple) ...[
          ('Button', HomeStyle.button, ConnectLookChoice.glitchDog),
          ('Power Comet', HomeStyle.button, ConnectLookChoice.powerComet),
          ('List', HomeStyle.list, null),
        ] else
          ('Table', HomeStyle.table, null),
      ]) {
        for (final (state, connected, empty) in [
          ('disconnected', false, false),
          ('connected', true, false),
          ('empty', false, true),
        ]) {
          holds('Home, $name, $state, shows Connect', (tester) async {
            await _home(
              tester,
              run,
              style: style,
              look: look,
              connected: connected,
              empty: empty,
            );
            // The List style has nothing to connect with no server added.
            if (style == HomeStyle.list && empty) return;
            _expectSeen(
              tester,
              run,
              find.byType(
                style == HomeStyle.list ? HomePlayButton : HomeConnect,
              ),
            );
          });
        }
      }

      holds('Info', (tester) async {
        await _home(tester, run, connected: true);
        ProviderScope.containerOf(
          tester.element(find.byType(HomeShell)),
        ).read(shellControllerProvider.notifier).select(ShellDestination.info);
        await pumpFrames(tester);
        await _walkTabs(tester);
      });

      for (final advanced in [false, true]) {
        final detail = advanced ? 'Advanced' : 'Standard';
        holds('Settings, $detail', (tester) async {
          await _settings(tester, run, advanced: advanced);
          await _walkTabs(tester);
        });
      }

      if (simple) {
        holds('the server choice over Home', (tester) async {
          await _home(tester, run);
          final change = find.text(
            run.locale.translations.serverSelection.change,
          );
          await tester.ensureVisible(change);
          await pumpFrames(tester);
          await tester.tap(change);
          await pumpFrames(tester, frames: 12);
          _expectSeen(
            tester,
            run,
            find.text(run.locale.translations.serverSelection.chooseProvider),
          );
        });
      }
    });
  }
}
