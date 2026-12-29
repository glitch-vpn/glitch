// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/device_shell.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_content_warning.dart';
import 'package:glitch/core/ui/glitch_tab_strip.dart';
import 'package:glitch/core/ui/measure_line_width.dart';
import 'package:glitch/core/ui/notice_text.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/presentation/country_server_list.dart';
import 'package:glitch/features/home/presentation/home_connect.dart';
import 'package:glitch/features/home/presentation/home_play_button.dart';
import 'package:glitch/features/home/presentation/tv/tv_server_list.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/advanced_routing_host.dart';
import '../support/first_run_host.dart';
import '../support/fixtures.dart';
import '../support/no_servers_store.dart';
import '../support/overflow_collector.dart';
import '../support/pump_screen.dart';
import '../support/settings_host.dart';
import '../support/standard_routing_host.dart';
import '../support/tablet_harness.dart' show betweenTabletBars, tabletCompact;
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
  NoServersStore? store,
  bool empty = false,
}) => pumpHomeOver(
  tester,
  root:
      run.window.mode == ShellMode.tablet
          ? betweenTabletBars(const HomeShell(animate: false))
          : const HomeShell(animate: false),
  mode: run.window.mode,
  size: run.window.size,
  locale: run.locale,
  scale: run.window.scale,
  groups: empty ? const [] : null,
  subscriptions: empty ? const {} : null,
  noServersStore: store,
  selection: empty ? null : const SelectedServer(11),
  connected: connected,
  liveServerId: connected ? 11 : null,
  preferences: preferences(homeStyle: style, connectLook: look),
  extraOverrides: [
    deviceShellProvider.overrideWithValue(
      run.window.mode == ShellMode.tablet
          ? ShellMode.tablet
          : ShellMode.desktopBeforeSettings,
    ),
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

void _expectOpens(WidgetTester tester, Finder warning, String label) {
  final context = tester.element(warning);
  final arrow = find.descendant(
    of: warning,
    matching: find.byIcon(context.tokens.icons.expand),
  );
  final title = find.descendant(of: warning, matching: find.text(label));
  final paragraph = tester.renderObject<RenderParagraph>(title);
  expect(paragraph.didExceedMaxLines, isFalse);
  final bounds = tester.getRect(warning);
  final sign = tester.getRect(arrow);
  expect(sign.width, greaterThan(0));
  expect(bounds.intersect(sign), sign);
  expect(arrow.hitTestable(), findsOneWidget);
  final boxes = paragraph.getBoxesForSelection(
    TextSelection(baseOffset: 0, extentOffset: label.length),
  );
  expect(boxes, isNotEmpty);
  for (final box in boxes) {
    final line = box.toRect().shift(tester.getTopLeft(title));
    expect(bounds.intersect(line), line);
    expect(line.overlaps(sign), isFalse);
  }
}

/// A window on a short screen is lower than its shell's frame, and a page that
/// counts on the frame's height paints past its place or hides its action.
void main() {
  setUpAll(loadAppFonts);

  // A golden cannot tell whether the warning still accepts a press.
  for (final window in [
    (mode: ShellMode.tablet, size: ShellMode.tabletMinimum, scale: 1.0),
    // At 1.5×, Home exceeds the minimum tablet height even without a warning.
    (mode: ShellMode.tablet, size: ShellMode.tabletMinimum, scale: 1.25),
    for (final scale in [1.25, 1.5]) ...[
      (mode: ShellMode.tablet, size: tabletCompact, scale: scale),
      for (final height in [620.0, 672.0])
        (mode: ShellMode.desktopSimple, size: Size(744, height), scale: scale),
    ],
  ]) {
    for (final locale in AppLocale.values) {
      testWidgets(
        '${window.name}, ${locale.name}: both warnings show the arrow',
        (tester) async {
          final run = (window: window, locale: locale);
          final warning = find.byType(GlitchContentWarning);
          final store = NoServersStore();
          final collector = OverflowCollector();
          await collector.collecting(() async {
            for (final reason in [null, RefusalReason.deviceLimit]) {
              void answer(String? words) {
                store.row = subscriptionWithProvider(
                  providerId: 2,
                  state: SubscriptionState.rejected,
                  noServers:
                      reason == null
                          ? null
                          : const NoServers(
                            NoServersReason.deviceLimit,
                            keepsServers: true,
                          ),
                  refusalText: words,
                  noticeReason: reason,
                );
              }

              answer(null);
              if (reason == null) {
                await _home(tester, run, style: HomeStyle.list, store: store);
              } else {
                await pumpFrames(tester);
              }
              final bounds = tester.getRect(warning);
              // Enlarged tablets can overflow elsewhere even without the quote.
              final existing = collector.overflows.toSet();
              collector.overflows.clear();
              answer('x' * 300);
              await pumpFrames(tester);
              expect(collector.overflows.toSet().difference(existing), isEmpty);
              _expectSeen(tester, run, warning);
              final labels = locale.translations.subscription;
              _expectOpens(
                tester,
                warning,
                reason == null
                    ? labels.updateRejected
                    : labels.noServers.deviceLimit,
              );
              expect(tester.getRect(warning), bounds);
            }
          });
        },
      );
    }
  }

  // A golden cannot compare the usable list height with and without the quote.
  for (final window in [
    (mode: ShellMode.tablet, size: ShellMode.tabletMinimum, scale: 1.0),
    (mode: ShellMode.tablet, size: tabletCompact, scale: 1.25),
    (mode: ShellMode.desktopSimple, size: const Size(744, 620), scale: 1.5),
    (mode: ShellMode.desktopSimple, size: const Size(744, 672), scale: 1.5),
  ]) {
    for (final locale in _locales) {
      testWidgets(
        '${window.name}, ${locale.name}: a long refusal fits the visible warning',
        (tester) async {
          final run = (window: window, locale: locale);
          final warning = find.byType(GlitchContentWarning);
          final list = find.byType(CountryServerList);
          final words = 'Renew at https://pay.example/plan ${'x' * 260}';
          final store = NoServersStore(
            subscriptionWithProvider(
              providerId: 2,
              state: SubscriptionState.rejected,
              refusalText: words,
            ),
          );
          await _home(tester, run, style: HomeStyle.list, store: store);
          final bounds = tester.getRect(warning);
          final servers = tester.getRect(list);
          expect(servers.height, greaterThan(0));
          _expectSeen(tester, run, warning);
          for (final edge in [-0.95, 0.95]) {
            expect(warning.hitTestable(at: Alignment(0, edge)), findsOneWidget);
          }
          _expectOpens(
            tester,
            warning,
            locale.translations.subscription.updateRejected,
          );
          final quote = find.descendant(
            of: warning,
            matching: find.text(words),
          );
          expect(
            tester.renderObject<RenderParagraph>(quote).didExceedMaxLines,
            isTrue,
          );
          _expectSeen(tester, run, quote);
          await tester.tap(warning);
          await pumpFrames(tester);
          expect(
            tester.widget<NoticeText>(find.byType(NoticeText)).text,
            words,
          );
          await tester.binding.handlePopRoute();
          await pumpFrames(tester);
          store.row = subscriptionWithProvider(
            providerId: 2,
            state: SubscriptionState.rejected,
          );
          await pumpFrames(tester);
          expect(quote, findsNothing);
          expect(tester.getRect(warning), bounds);
          expect(tester.getRect(list), servers);
        },
      );
    }
  }

  testWidgets(
    'the TV keeps the refusal visible as the remote reaches two rows',
    (tester) async {
      await pumpHomeOver(
        tester,
        locale: AppLocale.ru,
        selection: const SelectedServer(11),
        subscriptions: {
          2: subscriptionWithProvider(
            providerId: 2,
            state: SubscriptionState.rejected,
            refusalText: 'x' * 300,
          ),
        },
      );
      await pressKeys(tester, [
        LogicalKeyboardKey.arrowRight,
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowDown,
      ]);
      await settleTv(tester);
      expect(find.byType(GlitchContentWarning).hitTestable(), findsOneWidget);
      final quote = find.text('x' * 300);
      final paragraph = tester.renderObject<RenderParagraph>(quote);
      expect(paragraph.overflow, TextOverflow.ellipsis);
      expect(paragraph.didExceedMaxLines, isTrue);
      expect(
        paragraph.size.width,
        greaterThanOrEqualTo(
          measureLineWidth(
            tester.element(quote),
            '…',
            tester.widget<Text>(quote).style!,
          ),
        ),
      );
      final list = tester.getRect(find.byType(CountryServerList));
      for (final id in [11, 12]) {
        final row = tester.getRect(
          find.byWidgetPredicate(
            (widget) => widget is TvServerRow && widget.server.id == id,
          ),
        );
        expect(list.intersect(row), row);
      }
    },
  );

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
