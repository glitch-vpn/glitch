// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_metrics.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_sheet.dart';
import 'package:glitch/core/ui/own_route.dart';
import 'package:glitch/i18n/translations.g.dart' show AppLocale;

import '../../support/pump_screen.dart';

final _t = AppLocale.en.translations;

const _title = 'Container title';
const _bodyText = 'Container body';

GlitchPanelContent _content(BuildContext context) =>
    const GlitchPanelContent(title: _title, body: Text(_bodyText));

Future<void> _pumpHome(
  WidgetTester tester, {
  ShellMode mode = ShellMode.mobile,
}) => pumpScreen(
  tester,
  const Scaffold(body: Center(child: Text('home'))),
  mode: mode,
);

BuildContext _homeContext(WidgetTester tester) =>
    tester.element(find.text('home'));

/// Opens a container and lets its entrance finish. The future is the route's
/// result, which no test of an entrance waits on.
Future<void> _open(WidgetTester tester, Future<Object?> Function() show) async {
  unawaited(show());
  await tester.pumpAndSettle();
}

Future<void> _openSheet(
  WidgetTester tester, {
  bool showClose = false,
  GlitchPanelBuilder builder = _content,
}) => _open(
  tester,
  () => showGlitchSheet<void>(
    _homeContext(tester),
    builder: builder,
    showClose: showClose,
  ),
);

Future<void> _openDrawer(
  WidgetTester tester, {
  GlitchPanelBuilder builder = _content,
}) => _open(
  tester,
  () => showGlitchDrawer<void>(_homeContext(tester), builder: builder),
);

Future<bool?> _openDialog(
  WidgetTester tester, {
  ShellMode mode = ShellMode.mobile,
}) {
  final result = Completer<bool?>();
  unawaited(
    showGlitchDialog(
      _homeContext(tester),
      title: 'Remove device?',
      cancel: 'Cancel',
      verb: 'Remove',
      mode: mode,
      icon: Icons.delete,
      body: 'It signs out and is removed from the list.',
    ).then(result.complete),
  );
  return result.future;
}

/// A body taller than any sheet can be, to push the panel to its limit.
Widget _tall(BuildContext context) =>
    const SizedBox(height: 2000, child: Text(_bodyText));

GlitchPanelContent _tallContent(BuildContext context) =>
    GlitchPanelContent(title: _title, body: _tall(context));

/// Asks the route to close the way a hold on unfinished work would refuse.
GlitchPanelContent _guardedContent(BuildContext context) =>
    const GlitchPanelContent(
      title: _title,
      body: PopScope(canPop: false, child: Text(_bodyText)),
    );

const _rowCount = 1000;
const _rowHeight = 48.0;

/// A body of [_rowCount] rows that build only when scrolled near.
GlitchPanelContent _lazyContent(BuildContext context) =>
    GlitchPanelContent.slivers(
      title: _title,
      slivers: [
        const SliverToBoxAdapter(child: Text(_bodyText)),
        SliverList.builder(
          itemCount: _rowCount,
          itemBuilder:
              (_, index) => SizedBox(
                height: _rowHeight,
                child: Text('Row $index', key: ValueKey('row-$index')),
              ),
        ),
      ],
    );

/// What a lazy body must show: a fraction of the rows built, and one scroll.
void _expectOneLazyScroll(WidgetTester tester) {
  final built = find.byWidgetPredicate(
    (widget) => widget.key.toString().startsWith("[<'row-"),
  );
  expect(built, findsWidgets);
  expect(built.evaluate().length, lessThan(_rowCount ~/ 10));
  expect(find.text('Row 0'), findsOneWidget);
  expect(find.text('Row 999'), findsNothing);
  expect(find.byType(Scrollable), findsOneWidget);
}

/// Opens a container whose body is one field and checks the field's focus ring
/// lies inside the body's clip on every side while the field itself stays on
/// the container's 16 gutter.
Future<void> _expectRingRoom(
  WidgetTester tester, {
  required Finder container,
  required Future<void> Function(GlitchPanelBuilder builder) open,
}) async {
  final controller = TextEditingController();
  addTearDown(controller.dispose);
  await open(
    (_) => GlitchPanelContent(
      title: _title,
      body: GlitchField(type: GlitchFieldType.appInput, controller: controller),
    ),
  );

  final ring = tester.getRect(
    find.descendant(of: container, matching: find.byType(GlitchFocusRing)),
  );
  final clip = tester.getRect(
    find.descendant(of: container, matching: find.byType(CustomScrollView)),
  );
  expect(ring.left, greaterThanOrEqualTo(clip.left));
  expect(ring.right, lessThanOrEqualTo(clip.right));
  expect(ring.top, greaterThanOrEqualTo(clip.top));
  expect(ring.bottom, lessThanOrEqualTo(clip.bottom));
  final field = tester.getRect(find.byType(GlitchField));
  expect(
    field.left - tester.getRect(container).left,
    tester.element(container).tokens.metrics.spacingMd,
  );
}

/// The goldens see a container at rest. These pin what a picture cannot: each
/// way of closing it, what a held close does to a swipe, its entrance and exit
/// timing, the order Tab walks and a focused field's ring staying inside the
/// body's clip.
void main() {
  setUpAll(loadAppFonts);

  group('a panel that follows the state of its caller', () {
    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      testWidgets('is rebuilt when rebuildOn notifies on ${mode.name}', (
        tester,
      ) async {
        final step = ValueNotifier('first');
        addTearDown(step.dispose);
        await _pumpHome(tester, mode: mode);

        await _open(
          tester,
          () => showGlitchPanel<void>(
            _homeContext(tester),
            mode: mode,
            rebuildOn: step,
            builder:
                (_) => GlitchPanelContent(
                  title: 'Title ${step.value}',
                  body: const Text(_bodyText),
                ),
          ),
        );
        expect(find.text('Title first'), findsOneWidget);

        step.value = 'second';
        await tester.pumpAndSettle();

        expect(find.text('Title second'), findsOneWidget);
        expect(find.text('Title first'), findsNothing);
      });
    }
  });

  group('a panel with steps', () {
    late ValueNotifier<int?> step;

    /// A long list of rows, each of which opens a step of its own under ←.
    Future<void> openSteps(
      WidgetTester tester,
      ShellMode mode, {
      Widget? footer,
    }) async {
      step = ValueNotifier(null);
      addTearDown(step.dispose);
      await _pumpHome(tester, mode: mode);
      await _open(
        tester,
        () => showGlitchPanel<void>(
          _homeContext(tester),
          mode: mode,
          rebuildOn: step,
          builder:
              (_) => switch (step.value) {
                null => GlitchPanelContent.slivers(
                  title: 'List',
                  bodyKey: 'list',
                  footer: footer,
                  slivers: [
                    SliverList.builder(
                      itemCount: _rowCount,
                      itemBuilder:
                          (_, index) => SizedBox(
                            height: _rowHeight,
                            child: GestureDetector(
                              onTap: () => step.value = index,
                              child: Text('Row $index'),
                            ),
                          ),
                    ),
                  ],
                ),
                final row => GlitchPanelContent(
                  title: 'Step $row',
                  bodyKey: 'step:$row',
                  onBack: () => step.value = null,
                  footer: footer,
                  body: const Text(_bodyText),
                ),
              },
        ),
      );
    }

    Finder panel(ShellMode mode) =>
        find.byType(mode.isWide ? GlitchDrawer : GlitchSheet);

    Future<void> systemBack(WidgetTester tester) async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    Future<void> arrow(WidgetTester tester) async {
      final back = tester.element(find.text(_bodyText)).tokens.icons.back;
      await tester.tap(find.byIcon(back));
      await tester.pumpAndSettle();
    }

    Future<void> scrim(WidgetTester tester) async {
      await tester.tapAt(const Offset(8, 200));
      await tester.pumpAndSettle();
    }

    for (final mode in [
      ShellMode.mobile,
      ShellMode.tablet,
      ShellMode.desktopSimple,
    ]) {
      for (final (name, goBack) in [
        ("the system's back", systemBack),
        ('←', arrow),
      ]) {
        testWidgets('$name returns to the list where it was left, on '
            '${mode.name}', (tester) async {
          await openSteps(tester, mode);
          await tester.drag(find.text('Row 5'), const Offset(0, -900));
          await tester.pumpAndSettle();
          final row = find.textContaining('Row ').hitTestable().at(3);
          final label = tester.widget<Text>(row).data!;
          final before = tester.getTopLeft(find.text(label));
          await tester.tap(find.text(label));
          await tester.pumpAndSettle();
          expect(find.text(_bodyText), findsOneWidget);

          await goBack(tester);

          expect(find.text('List'), findsOneWidget);
          expect(find.text(_bodyText), findsNothing);
          expect(tester.getTopLeft(find.text(label)), before);

          await systemBack(tester);
          expect(panel(mode), findsNothing);
        });
      }

      final closes = <(String, Future<void> Function(WidgetTester))>[
        ('a tap on the scrim', scrim),
        (
          'Esc',
          (tester) async {
            await tester.sendKeyEvent(LogicalKeyboardKey.escape);
            await tester.pumpAndSettle();
          },
        ),
        if (mode.isWide)
          (
            '×',
            (tester) async {
              await tester.tap(
                find.bySemanticsLabel(_t.accessibility.close).last,
              );
              await tester.pumpAndSettle();
            },
          )
        else
          (
            'a swipe',
            (tester) async {
              await tester.fling(
                find.textContaining('Step'),
                const Offset(0, 300),
                2000,
              );
              await tester.pumpAndSettle();
            },
          ),
        (
          'what closes it from outside',
          (tester) async {
            unawaited(closeOpenPanel(_homeContext(tester)));
            await tester.pumpAndSettle();
          },
        ),
      ];
      for (final (name, close) in closes) {
        testWidgets('$name closes the whole from a step on ${mode.name}', (
          tester,
        ) async {
          await openSteps(tester, mode);
          await tester.tap(find.text('Row 1'));
          await tester.pumpAndSettle();

          await close(tester);

          expect(panel(mode), findsNothing);
          expect(step.value, 1);
        });

        testWidgets('$name asks a guard of the whole from a step on '
            '${mode.name}, and back does not', (tester) async {
          var asked = 0;
          await openSteps(
            tester,
            mode,
            footer: PopScope<Object?>(
              canPop: false,
              onPopInvokedWithResult: (_, _) => asked++,
              child: const Text('Guard'),
            ),
          );
          await tester.tap(find.text('Row 1'));
          await tester.pumpAndSettle();

          await close(tester);

          expect(asked, 1);
          expect(find.text(_bodyText), findsOneWidget);

          await systemBack(tester);
          expect(asked, 1);
          expect(find.text('List'), findsOneWidget);

          await systemBack(tester);
          expect(asked, 2);
        });
      }
    }

    testWidgets('a step opened again starts at its top', (tester) async {
      final step = ValueNotifier('list');
      addTearDown(step.dispose);
      await _pumpHome(tester);
      await _open(
        tester,
        () => showGlitchSheet<void>(
          _homeContext(tester),
          rebuildOn: step,
          builder:
              (_) => GlitchPanelContent(
                title: step.value,
                bodyKey: step.value,
                onBack: step.value == 'list' ? null : () => step.value = 'list',
                body: SizedBox(
                  height: 3000,
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Text('Top of ${step.value}'),
                  ),
                ),
              ),
        ),
      );
      step.value = 'deeper';
      await tester.pumpAndSettle();
      final top = tester.getTopLeft(find.text('Top of deeper'));
      await tester.drag(find.text('Top of deeper'), const Offset(0, -400));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Top of deeper')), isNot(top));

      await systemBack(tester);
      step.value = 'deeper';
      await tester.pumpAndSettle();

      expect(tester.getTopLeft(find.text('Top of deeper')), top);
    });

    testWidgets('tells Android beforehand that a step takes back', (
      tester,
    ) async {
      await openSteps(tester, ShellMode.mobile);
      final route = ModalRoute.of(tester.element(find.text('List')))!;
      expect(route.popDisposition, RoutePopDisposition.pop);
      final told = <bool>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'SystemNavigator.setFrameworkHandlesBack') {
            told.add(call.arguments as bool);
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await tester.tap(find.text('Row 1'));
      await tester.pumpAndSettle();

      expect(route.popDisposition, RoutePopDisposition.doNotPop);
      expect(told, isNot(contains(false)));
    });
  });

  group('a panel that frees what its content holds', () {
    for (final waiting in [false, true]) {
      testWidgets('only the last replacement opens when both arrive '
          '${waiting ? "during" : "before"} the question', (tester) async {
        await _pumpHome(tester);
        await _openSheet(
          tester,
          builder:
              (_) => GlitchPanelContent(
                title: _title,
                body: GlitchPanelExitGuard(
                  canPop: false,
                  confirm:
                      (context) => showGlitchDialog(
                        context,
                        title: 'Discard changes?',
                        cancel: 'Cancel',
                        verb: 'Discard',
                        mode: ShellMode.mobile,
                      ),
                  child: const Text(_bodyText),
                ),
              ),
        );
        final events = <String>[];
        void request(String name) => unawaited(
          showGlitchSheet<void>(
            _homeContext(tester),
            builder:
                (_) => GlitchPanelContent(
                  title: name,
                  body: const Text(_bodyText),
                ),
            onClosed: () => events.add('closed $name'),
            onGone: () => events.add('gone $name'),
          ),
        );
        request('First');
        if (waiting) await tester.pumpAndSettle();
        request('Last');
        await tester.pumpAndSettle();
        expect(find.text('Last'), findsNothing);
        await tester.tap(find.text('Discard'));
        await tester.pumpAndSettle();
        expect(find.text('Last'), findsOneWidget);
        expect(find.text('First'), findsNothing);
        expect(events, ['closed First', 'gone First']);
      });
    }

    for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
      testWidgets('closes at the pop and is gone after the exit on '
          '${mode.name}', (tester) async {
        final events = <String>[];
        await _pumpHome(tester, mode: mode);
        await _open(
          tester,
          () => showGlitchPanel<void>(
            _homeContext(tester),
            mode: mode,
            builder: _content,
            onClosed: () => events.add('closed'),
            onGone: () => events.add('gone'),
          ),
        );
        expect(events, isEmpty);

        await tester.binding.handlePopRoute();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text(_bodyText), findsOneWidget);
        expect(events, ['closed']);

        await tester.pumpAndSettle();

        expect(find.text(_bodyText), findsNothing);
        expect(events, ['closed', 'gone']);
      });
    }

    testWidgets('both run at once, closed first, when a held panel stays', (
      tester,
    ) async {
      final events = <String>[];
      await _pumpHome(tester);
      await _openSheet(tester, builder: _guardedContent);

      final shown = showGlitchPanel<Object>(
        _homeContext(tester),
        mode: ShellMode.mobile,
        builder: _content,
        onClosed: () => events.add('closed'),
        onGone: () => events.add('gone'),
      );
      await tester.pumpAndSettle();

      expect(await shown, isNull);
      expect(events, ['closed', 'gone']);
      expect(find.text(_bodyText), findsOneWidget);
    });
  });

  group('sheet', () {
    testWidgets('fades the last 36 of the content, not of the ring room', (
      tester,
    ) async {
      await _pumpHome(tester);
      await _openSheet(tester, builder: _lazyContent);

      final fade = find.descendant(
        of: find.byType(GlitchSheet),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              (widget.decoration as BoxDecoration).gradient != null,
        ),
      );
      final ringReach = GlitchFocusRing.reach(const GlitchMetrics());
      final clip = tester.getRect(
        find.descendant(
          of: find.byType(GlitchSheet),
          matching: find.byType(CustomScrollView),
        ),
      );
      final box = tester.getRect(fade);
      expect(box.bottom, clip.bottom);
      expect(
        (clip.bottom - ringReach) - box.top,
        GlitchSheet.fadeHeight,
        reason: 'the content under the fade is the designed 36 high',
      );
    });

    testWidgets('keeps the ring of a focused field inside the body clip', (
      tester,
    ) async {
      await _pumpHome(tester);
      await _expectRingRoom(
        tester,
        container: find.byType(GlitchSheet),
        open: (builder) => _openSheet(tester, builder: builder),
      );
    });

    testWidgets('closes on the close button', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester, showClose: true);
      expect(find.byType(GlitchSheet), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byType(GlitchSheet),
          matching: find.byIcon(
            tester.element(find.byType(GlitchSheet)).tokens.icons.close,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsNothing);
    });

    testWidgets('has no close button on a phone', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester);

      expect(
        find.descendant(
          of: find.byType(GlitchSheet),
          matching: find.byIcon(
            tester.element(find.byType(GlitchSheet)).tokens.icons.close,
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('closes on Esc even when nothing in it takes focus', (
      tester,
    ) async {
      await _pumpHome(tester);
      await _openSheet(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsNothing);
    });

    testWidgets('closes on a tap on the scrim', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester);

      await tester.tapAt(const Offset(195, 40));
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsNothing);
    });

    testWidgets('a screen reader closes it by the scrim', (tester) async {
      final handle = tester.ensureSemantics();
      await _pumpHome(tester);
      await _openSheet(tester);

      tester.semantics.tap(
        find.semantics.byLabel(AppLocale.en.translations.accessibility.close),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsNothing);
      handle.dispose();
    });

    testWidgets('stays on a tap inside the panel', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester);

      await tester.tap(find.text(_bodyText));
      await tester.tapAt(
        tester.getTopLeft(find.byType(GlitchSheet)) + const Offset(8, 80),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsOneWidget);
    });

    testWidgets('closes on the system back', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsNothing);
    });

    testWidgets('closes on a swipe down past 30 % of its height', (
      tester,
    ) async {
      await _pumpHome(tester);
      await _openSheet(tester);
      final height = tester.getSize(find.byType(GlitchSheet)).height;

      await tester.drag(find.text(_title), Offset(0, height));
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsNothing);
    });

    testWidgets('closes on a fast flick shorter than 30 %', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester, builder: _tallContent);

      await tester.fling(find.text(_title), const Offset(0, 60), 2000);
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsNothing);
    });

    testWidgets('springs back from a short slow swipe', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester);
      final rest = tester.getTopLeft(find.byType(GlitchSheet)).dy;

      final gesture = await tester.startGesture(
        tester.getCenter(find.text(_title)),
      );
      await gesture.moveBy(const Offset(0, 20));
      await gesture.moveBy(const Offset(0, 20));
      await tester.pump();
      expect(tester.getTopLeft(find.byType(GlitchSheet)).dy, greaterThan(rest));

      await gesture.up();
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsOneWidget);
      expect(tester.getTopLeft(find.byType(GlitchSheet)).dy, rest);
    });

    testWidgets('springs back when the close is held', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester, builder: _guardedContent);
      final rest = tester.getTopLeft(find.byType(GlitchSheet)).dy;

      await tester.fling(find.text(_title), const Offset(0, 300), 2000);
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsOneWidget);
      expect(tester.getTopLeft(find.byType(GlitchSheet)).dy, rest);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(GlitchSheet), findsOneWidget);
    });

    testWidgets('is at most 80 % of the screen and 500 wide', (tester) async {
      await tester.binding.setSurfaceSize(const Size(900, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpScreen(
        tester,
        const Scaffold(body: Center(child: Text('home'))),
        size: const Size(900, 844),
      );
      await _openSheet(tester, builder: _tallContent);

      final size = tester.getSize(find.byType(GlitchSheet));
      expect(size.height, closeTo(844 * 0.8, 0.01));
      expect(size.width, 500);
    });

    testWidgets('fades a body that scrolls under it', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester, builder: _tallContent);

      expect(
        find.descendant(
          of: find.byType(GlitchSheet),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).gradient != null,
          ),
        ),
        findsOneWidget,
      );
    });

    testWidgets('has no fade when the body fits', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester);

      expect(
        find.descendant(
          of: find.byType(GlitchSheet),
          matching: find.byWidgetPredicate(
            (widget) =>
                widget is DecoratedBox &&
                widget.decoration is BoxDecoration &&
                (widget.decoration as BoxDecoration).gradient != null,
          ),
        ),
        findsNothing,
      );
    });

    testWidgets('a second sheet replaces the first', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester);
      await _openSheet(
        tester,
        builder:
            (_) => const GlitchPanelContent(
              title: 'Second',
              body: Text(_bodyText),
            ),
      );

      expect(find.byType(GlitchSheet), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
      expect(find.text(_title), findsNothing);
    });

    testWidgets('slides up over 300 ms and down over 200 ms', (tester) async {
      await _pumpHome(tester);
      unawaited(showGlitchSheet<void>(_homeContext(tester), builder: _content));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));
      final midway = tester.getTopLeft(find.byType(GlitchSheet)).dy;
      await tester.pump(const Duration(milliseconds: 160));
      final landed = tester.getTopLeft(find.byType(GlitchSheet)).dy;
      await tester.pumpAndSettle();

      expect(midway, greaterThan(landed));
      expect(landed, tester.getTopLeft(find.byType(GlitchSheet)).dy);

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(GlitchSheet), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pump();
      expect(find.byType(GlitchSheet), findsNothing);
    });

    testWidgets('reduced motion fades in 150 ms without moving', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await _pumpHome(tester);
      unawaited(showGlitchSheet<void>(_homeContext(tester), builder: _content));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 75));
      final midway = tester.getTopLeft(find.byType(GlitchSheet)).dy;
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pump();

      expect(tester.getTopLeft(find.byType(GlitchSheet)).dy, midway);
    });

    testWidgets('focuses the first field of the body, not the close button', (
      tester,
    ) async {
      await _pumpHome(tester);
      await _openSheet(
        tester,
        showClose: true,
        builder:
            (_) => const GlitchPanelContent(
              title: _title,
              body: TextField(key: Key('field')),
            ),
      );

      final field = tester.state<EditableTextState>(find.byType(EditableText));
      expect(field.widget.focusNode.hasFocus, isTrue);
    });

    testWidgets('keeps the focus content asked for itself', (tester) async {
      await _pumpHome(tester);
      await _openSheet(
        tester,
        builder:
            (_) => const GlitchPanelContent(
              title: _title,
              body: Column(
                children: [
                  TextField(key: Key('first')),
                  TextField(key: Key('second'), autofocus: true),
                ],
              ),
            ),
      );

      final fields = tester.stateList<EditableTextState>(
        find.byType(EditableText),
      );
      expect(fields.map((field) => field.widget.focusNode.hasFocus), [
        false,
        true,
      ]);
    });

    testWidgets('keeps the close button last, after the footer', (
      tester,
    ) async {
      await _pumpHome(tester);
      await _openSheet(
        tester,
        showClose: true,
        builder:
            (_) => const GlitchPanelContent(
              title: _title,
              body: Text(_bodyText),
              footer: TextField(key: Key('footer')),
            ),
      );

      final footer = tester.state<EditableTextState>(find.byType(EditableText));
      expect(footer.widget.focusNode.hasFocus, isTrue);
    });

    testWidgets('reduced motion fades a step in 150 ms and does not ease the '
        'height', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      final step = ValueNotifier('one');
      await _pumpHome(tester);
      await _openSheet(
        tester,
        builder:
            (_) => GlitchPanelContent(
              title: _title,
              bodyKey: 'one',
              body: ValueListenableBuilder<String>(
                valueListenable: step,
                builder:
                    (context, value, _) =>
                        SizedBox(height: value == 'one' ? 100 : 300),
              ),
            ),
      );
      final before = tester.getSize(find.byType(GlitchSheet)).height;

      step.value = 'two';
      await tester.pump();

      expect(
        tester.getSize(find.byType(GlitchSheet)).height,
        greaterThan(before),
        reason: 'the panel is its new size at once',
      );
    });

    testWidgets(
      'stays put when a second panel is asked for over a held close',
      (tester) async {
        await _pumpHome(tester);
        await _openSheet(tester, builder: _guardedContent);

        unawaited(
          showGlitchPanel<void>(
            _homeContext(tester),
            mode: ShellMode.mobile,
            builder:
                (_) => const GlitchPanelContent(
                  title: 'Second',
                  body: Text(_bodyText),
                ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text(_title), findsOneWidget);
        expect(find.text('Second'), findsNothing);
      },
    );

    testWidgets('closing a panel that is already leaving leaves the screen '
        'under it alone', (tester) async {
      late BuildContext panelContext;
      await _pumpHome(tester);
      await _openSheet(
        tester,
        builder: (context) {
          panelContext = context;
          return _content(context);
        },
      );

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(panelContext.mounted, isTrue);
      closeOwnRoute(panelContext);
      await tester.pumpAndSettle();

      expect(find.text('home'), findsOneWidget);
    });
  });

  group('drawer', () {
    testWidgets('keeps the ring of a focused field inside the body clip', (
      tester,
    ) async {
      await _pumpHome(tester, mode: ShellMode.desktopSimple);
      await _expectRingRoom(
        tester,
        container: find.byType(GlitchDrawer),
        open: (builder) => _openDrawer(tester, builder: builder),
      );
    });

    testWidgets('is 536 wide and runs the full height of its region', (
      tester,
    ) async {
      await _pumpHome(tester, mode: ShellMode.desktopSimple);
      await _openDrawer(tester);

      final rect = tester.getRect(find.byType(GlitchDrawer));
      expect(rect.width, GlitchDrawer.width);
      expect(rect.right, ShellMode.desktopSimple.frame.width);
      expect(rect.top, 0);
      expect(rect.bottom, ShellMode.desktopSimple.frame.height);
    });

    testWidgets('focuses the first field of the body, not the close button', (
      tester,
    ) async {
      await _pumpHome(tester, mode: ShellMode.desktopSimple);
      await _openDrawer(
        tester,
        builder:
            (_) => const GlitchPanelContent(
              title: _title,
              body: TextField(key: Key('field')),
            ),
      );

      final field = tester.state<EditableTextState>(find.byType(EditableText));
      expect(field.widget.focusNode.hasFocus, isTrue);
    });

    testWidgets('closes on the close button', (tester) async {
      await _pumpHome(tester, mode: ShellMode.desktopSimple);
      await _openDrawer(tester);

      await tester.tap(
        find.descendant(
          of: find.byType(GlitchDrawer),
          matching: find.byIcon(
            tester.element(find.byType(GlitchDrawer)).tokens.icons.close,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(GlitchDrawer), findsNothing);
    });

    testWidgets('closes on Esc', (tester) async {
      await _pumpHome(tester, mode: ShellMode.desktopSimple);
      await _openDrawer(tester);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(find.byType(GlitchDrawer), findsNothing);
    });

    testWidgets('closes on a click on the scrim', (tester) async {
      await _pumpHome(tester, mode: ShellMode.desktopSimple);
      await _openDrawer(tester);

      await tester.tapAt(const Offset(100, 300));
      await tester.pumpAndSettle();

      expect(find.byType(GlitchDrawer), findsNothing);
    });

    testWidgets('closes on the system back', (tester) async {
      await _pumpHome(tester, mode: ShellMode.desktopSimple);
      await _openDrawer(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(find.byType(GlitchDrawer), findsNothing);
    });

    testWidgets('puts the back arrow before the title in replaced content', (
      tester,
    ) async {
      var backed = false;
      await _pumpHome(tester, mode: ShellMode.desktopSimple);
      await _openDrawer(
        tester,
        builder:
            (_) => GlitchPanelContent(
              title: _title,
              body: const Text(_bodyText),
              onBack: () => backed = true,
            ),
      );

      final tokens = tester.element(find.byType(GlitchDrawer)).tokens;
      final back = find.byIcon(tokens.icons.back);
      expect(back, findsOneWidget);
      expect(
        tester.getTopLeft(back).dx,
        lessThan(tester.getTopLeft(find.text(_title)).dx),
      );

      await tester.tap(back);
      expect(backed, isTrue);
    });

    testWidgets('never opens another drawer: the new one replaces it', (
      tester,
    ) async {
      await _pumpHome(tester, mode: ShellMode.desktopSimple);
      await _openDrawer(tester);
      await _openDrawer(
        tester,
        builder:
            (_) => const GlitchPanelContent(
              title: 'Second',
              body: Text(_bodyText),
            ),
      );

      expect(find.byType(GlitchDrawer), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
    });

    testWidgets('is the drawer on the desktop when opened as a panel', (
      tester,
    ) async {
      await _pumpHome(tester, mode: ShellMode.desktopAdvanced);
      await _open(
        tester,
        () => showGlitchPanel<void>(
          _homeContext(tester),
          mode: ShellMode.desktopAdvanced,
          builder: _content,
        ),
      );

      expect(find.byType(GlitchDrawer), findsOneWidget);
      expect(find.byType(GlitchSheet), findsNothing);
    });

    testWidgets('is the sheet on the phone when opened as a panel', (
      tester,
    ) async {
      await _pumpHome(tester);
      await _open(
        tester,
        () => showGlitchPanel<void>(
          _homeContext(tester),
          mode: ShellMode.mobile,
          builder: _content,
        ),
      );

      expect(find.byType(GlitchSheet), findsOneWidget);
      expect(find.byType(GlitchDrawer), findsNothing);
    });
  });

  group('a lazy body', () {
    testWidgets('builds the visible rows in one scroll on a sheet', (
      tester,
    ) async {
      await _pumpHome(tester);
      await _openSheet(tester, builder: _lazyContent);

      _expectOneLazyScroll(tester);

      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.text('Row 0'), findsNothing);
      expect(find.text('Row 999'), findsOneWidget);
    });

    testWidgets('builds the visible rows in one scroll on a drawer', (
      tester,
    ) async {
      await _pumpHome(tester, mode: ShellMode.desktopSimple);
      await _openDrawer(tester, builder: _lazyContent);

      _expectOneLazyScroll(tester);

      final position =
          tester.state<ScrollableState>(find.byType(Scrollable)).position;
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
      expect(find.text('Row 999'), findsOneWidget);
    });
  });

  group('dialog', () {
    testWidgets('Cancel resolves false', (tester) async {
      await _pumpHome(tester);
      final result = _openDialog(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(await result, isFalse);
      expect(find.byType(GlitchDialog), findsNothing);
    });

    testWidgets('the verb resolves true', (tester) async {
      await _pumpHome(tester);
      final result = _openDialog(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      expect(await result, isTrue);
      expect(find.byType(GlitchDialog), findsNothing);
    });

    testWidgets('a neutral dialog draws its verb as a primary button', (
      tester,
    ) async {
      await _pumpHome(tester);
      final result = Completer<bool?>();
      unawaited(
        showGlitchDialog(
          _homeContext(tester),
          title: 'Switch to Fast Weather?',
          cancel: 'Cancel',
          verb: 'Switch',
          mode: ShellMode.mobile,
          tone: GlitchDialogTone.neutral,
          body: 'The app closes. The VPN stays on.',
        ).then(result.complete),
      );
      await tester.pumpAndSettle();

      expect(
        tester
            .widget<GlitchButton>(find.widgetWithText(GlitchButton, 'Switch'))
            .type,
        GlitchButtonType.primary,
      );
      await tester.tap(find.text('Switch'));
      await tester.pumpAndSettle();

      expect(await result.future, isTrue);
    });

    testWidgets('Esc resolves false', (tester) async {
      await _pumpHome(tester);
      final result = _openDialog(tester);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(await result, isFalse);
      expect(find.byType(GlitchDialog), findsNothing);
    });

    testWidgets('the system back resolves false', (tester) async {
      await _pumpHome(tester);
      final result = _openDialog(tester);
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();

      expect(await result, isFalse);
      expect(find.byType(GlitchDialog), findsNothing);
    });

    testWidgets('Enter presses Cancel, which holds focus', (tester) async {
      // Enter activates a focused control on the desktop platforms only.
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      await _pumpHome(tester);
      final result = _openDialog(tester);
      await tester.pumpAndSettle();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      debugDefaultTargetPlatformOverride = null;

      expect(await result, isFalse);
      expect(find.byType(GlitchDialog), findsNothing);
    });

    testWidgets('a tap on the scrim does nothing', (tester) async {
      await _pumpHome(tester);
      unawaited(_openDialog(tester));
      await tester.pumpAndSettle();

      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(find.byType(GlitchDialog), findsOneWidget);
    });

    testWidgets('is the column minus 16 a side on a phone', (tester) async {
      await _pumpHome(tester);
      unawaited(_openDialog(tester));
      await tester.pumpAndSettle();

      final rect = tester.getRect(find.byType(GlitchDialog));
      expect(rect.width, 358);
      expect(rect.center.dx, 195);
    });

    testWidgets('is 400 wide on the desktop at any window width', (
      tester,
    ) async {
      await _pumpHome(tester, mode: ShellMode.desktopAdvanced);
      unawaited(_openDialog(tester, mode: ShellMode.desktopAdvanced));
      await tester.pumpAndSettle();

      final rect = tester.getRect(find.byType(GlitchDialog));
      expect(rect.width, GlitchDialog.desktopWidth);
      expect(rect.center.dx, 590);
    });

    testWidgets('fades out in 150 ms', (tester) async {
      await _pumpHome(tester);
      unawaited(_openDialog(tester));
      await tester.pumpAndSettle();

      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 75));
      expect(find.byType(GlitchDialog), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 80));
      await tester.pump();
      expect(find.byType(GlitchDialog), findsNothing);
    });

    testWidgets('shows the scope the verb acts on', (tester) async {
      await _pumpHome(tester);
      unawaited(
        showGlitchDialog(
          _homeContext(tester),
          title: 'Remove device?',
          cancel: 'Cancel',
          verb: 'Remove',
          mode: ShellMode.mobile,
          scope: const GlitchDialogScope(
            name: 'Pixel 8',
            detail: 'Google Pixel 8, Android',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pixel 8'), findsOneWidget);
      expect(find.text('Google Pixel 8, Android'), findsOneWidget);
    });

    testWidgets('opens over a sheet and leaves it standing', (tester) async {
      await _pumpHome(tester);
      await _openSheet(tester);
      final result = _openDialog(tester);
      await tester.pumpAndSettle();

      expect(find.byType(GlitchSheet), findsOneWidget);
      expect(find.byType(GlitchDialog), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(await result, isFalse);
      expect(find.byType(GlitchSheet), findsOneWidget);
    });
  });
}
