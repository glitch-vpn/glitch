// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/content_panel.dart';
import 'package:glitch/app/shell/glitch_shell.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';

import '../../support/pump_screen.dart';

const _bodyKey = Key('shell-body');

Widget _shell({Widget? body, bool statusBar = false}) => GlitchShell(
  selected: ShellDestination.settings,
  onSelected: (_) {},
  onToggleTheme: () {},
  statusBar: statusBar ? const SizedBox(height: 48) : null,
  statusBarHeight: 48,
  body: body ?? const SizedBox.expand(key: _bodyKey),
);

/// The corners the desktop content is clipped by.
BorderRadius _corners(WidgetTester tester) =>
    tester
            .widget<ClipRRect>(
              find
                  .descendant(
                    of: find.byType(ContentPanel),
                    matching: find.byType(ClipRRect),
                  )
                  .first,
            )
            .borderRadius
        as BorderRadius;

/// The rects of the fades the panel paints over its content, in the window's
/// coordinates.
List<Rect> _fades(WidgetTester tester) {
  final panel = tester.renderObject(find.byType(ContentPanel));
  final canvas = TestRecordingCanvas();
  panel.paint(
    TestRecordingPaintingContext(canvas),
    tester.getTopLeft(find.byType(ContentPanel)),
  );
  return [
    for (final call in canvas.invocations)
      if (call.invocation.memberName == #drawRect &&
          (call.invocation.positionalArguments[1] as Paint).shader != null)
        call.invocation.positionalArguments[0] as Rect,
  ];
}

Widget _list(ScrollController controller) => ListView(
  controller: controller,
  children: [for (var row = 0; row < 60; row++) SizedBox(height: 40)],
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('the desktop header draws no line, the phone one does', (
    tester,
  ) async {
    Border? border() {
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(GlitchTopBar),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      return (box.decoration as BoxDecoration).border as Border?;
    }

    await pumpScreen(tester, _shell(), mode: ShellMode.desktopSimple);
    expect(border(), isNull);

    await pumpScreen(tester, _shell());
    expect(border(), isNotNull);
  });

  testWidgets('the content is rounded where the shell meets itself', (
    tester,
  ) async {
    await pumpScreen(tester, _shell(), mode: ShellMode.desktopAdvanced);
    expect(
      _corners(tester),
      const BorderRadius.only(topLeft: Radius.circular(16)),
    );

    await pumpScreen(
      tester,
      _shell(statusBar: true),
      mode: ShellMode.desktopSimple,
    );
    expect(
      _corners(tester),
      const BorderRadius.only(
        topLeft: Radius.circular(16),
        bottomLeft: Radius.circular(16),
      ),
    );
  });

  testWidgets('a short page stays centred on a panel that fills its place', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _shell(body: const SizedBox(key: _bodyKey, height: 100), statusBar: true),
      mode: ShellMode.desktopSimple,
    );

    final panel = tester.getRect(find.byType(ContentPanel));
    final header = tester.getRect(find.byType(GlitchTopBar));
    expect(panel.top, header.bottom);
    expect(panel.bottom, tester.view.physicalSize.height - 48);
    expect(
      tester.getRect(find.byKey(_bodyKey)),
      Rect.fromCenter(center: panel.center, width: panel.width, height: 100),
    );
  });

  testWidgets('the phone, which has no rail, has no panel', (tester) async {
    await pumpScreen(tester, _shell());

    expect(find.byType(ContentPanel), findsNothing);
  });

  testWidgets('a list fades over the status bar only while more is below', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpScreen(
      tester,
      _shell(body: _list(controller), statusBar: true),
      mode: ShellMode.desktopSimple,
    );

    final panel = tester.getRect(find.byType(ContentPanel));
    final top = Rect.fromLTWH(panel.left, panel.top, panel.width, 36);
    final foot = Rect.fromLTWH(panel.left, panel.bottom - 36, panel.width, 36);
    expect(_fades(tester), [foot]);
    expect(tester.binding.hasScheduledFrame, isFalse);

    // Scrolled into the middle, it fades at both ends; at its end only under
    // the header.
    controller.jumpTo(100);
    await tester.pump();
    expect(_fades(tester), [top, foot]);

    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pump();
    expect(_fades(tester), [top]);
  });

  testWidgets('the fade is in the first frame a long list is drawn in', (
    tester,
  ) async {
    const red = Color(0xFFFF0000);
    final rows = ValueNotifier(1);
    addTearDown(rows.dispose);
    await pumpScreen(
      tester,
      _shell(
        body: ValueListenableBuilder(
          valueListenable: rows,
          builder:
              (_, count, _) => ListView(
                children: [
                  for (var row = 0; row < count; row++)
                    const SizedBox(height: 40, child: ColoredBox(color: red)),
                ],
              ),
        ),
        statusBar: true,
      ),
      mode: ShellMode.desktopSimple,
    );
    rows.value = 60;
    await tester.pump();

    final panel = tester.getRect(find.byType(ContentPanel));
    final element = tester.element(find.byType(ContentPanel));
    final pixel = await tester.runAsync(() async {
      final image = await captureImage(element);
      final bytes = await image.toByteData();
      final x = panel.center.dx.floor();
      final y = panel.bottom.floor() - 2;
      final at = (y * image.width + x) * 4;
      final colour = (
        bytes!.getUint8(at),
        bytes.getUint8(at + 1),
        bytes.getUint8(at + 2),
      );
      image.dispose();
      return colour;
    });

    expect(pixel, isNot((255, 0, 0)));
  });

  testWidgets('a list inside another list does not fade', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpScreen(
      tester,
      _shell(
        body: ListView(
          physics: const NeverScrollableScrollPhysics(),
          children: [SizedBox(height: 4000, child: _list(controller))],
        ),
        statusBar: true,
      ),
      mode: ShellMode.desktopSimple,
    );
    controller.jumpTo(100);
    await tester.pump();

    final panel = tester.getRect(find.byType(ContentPanel));
    expect(_fades(tester), [
      Rect.fromLTWH(panel.left, panel.bottom - 36, panel.width, 36),
    ]);
  });

  testWidgets('the fade stands aside for a focus ring under it', (
    tester,
  ) async {
    final controller = ScrollController();
    final node = FocusNode();
    addTearDown(controller.dispose);
    addTearDown(node.dispose);
    await pumpScreen(
      tester,
      _shell(
        body: ListView(
          controller: controller,
          children: [
            for (var row = 0; row < 60; row++)
              SizedBox(
                height: 40,
                child:
                    row == 30 ? Focus(focusNode: node, child: Text('')) : null,
              ),
          ],
        ),
        statusBar: true,
      ),
      mode: ShellMode.desktopSimple,
    );
    final panel = tester.getRect(find.byType(ContentPanel));
    node.requestFocus();
    controller.jumpTo(31 * 40 - panel.height);
    await tester.pumpAndSettle();
    expect(_fades(tester), hasLength(2), reason: 'no ring without a keyboard');

    GlitchFocusVisibility.instance.showAlways();
    addTearDown(GlitchFocusVisibility.instance.reset);
    await tester.pump();

    expect(_fades(tester), [
      Rect.fromLTWH(panel.left, panel.top, panel.width, 36),
    ]);
  });

  testWidgets('with no status bar a list is cut at the window edge', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpScreen(
      tester,
      _shell(body: _list(controller)),
      mode: ShellMode.desktopAdvanced,
    );

    expect(_fades(tester), isEmpty);
  });

  testWidgets('a list under a strip does not fade under the header', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpScreen(
      tester,
      _shell(
        body: Column(
          children: [
            const SizedBox(height: 40),
            Expanded(child: _list(controller)),
          ],
        ),
      ),
      mode: ShellMode.desktopAdvanced,
    );
    controller.jumpTo(100);
    await tester.pump();

    expect(_fades(tester), isEmpty);
  });

  testWidgets('a page swapped for one that fits loses its fade', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpScreen(
      tester,
      _shell(body: _list(controller), statusBar: true),
      mode: ShellMode.desktopSimple,
    );
    expect(_fades(tester), hasLength(1));

    await pumpScreen(
      tester,
      _shell(statusBar: true),
      mode: ShellMode.desktopSimple,
    );

    expect(_fades(tester), isEmpty);
  });

  testWidgets('a drawer is cut to the panel and lined along its chrome', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      _shell(statusBar: true),
      mode: ShellMode.desktopSimple,
    );
    unawaited(
      showGlitchDrawer<void>(
        tester.element(find.byKey(_bodyKey)),
        builder:
            (_) =>
                const GlitchPanelContent(title: 'Drawer', body: Text('Body')),
      ),
    );
    await tester.pumpAndSettle();

    final border =
        tester
            .widgetList<DecoratedBox>(
              find.descendant(
                of: find.byType(GlitchDrawer),
                matching: find.byType(DecoratedBox),
              ),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .map((decoration) => decoration.border)
            .whereType<Border>()
            .first;
    expect(border.top, isNot(BorderSide.none));
    expect(border.bottom, isNot(BorderSide.none));

    // The corners cut off the scrim show the shell, and a press there does
    // not close the drawer.
    final panel = tester.getRect(find.byType(ContentPanel));
    for (final corner in [
      panel.topLeft + const Offset(2, 2),
      panel.bottomLeft + const Offset(2, -2),
    ]) {
      await tester.tapAt(corner);
      await tester.pumpAndSettle();
      expect(find.byType(GlitchDrawer), findsOneWidget);
    }

    await tester.tapAt(panel.topLeft + const Offset(30, 30));
    await tester.pumpAndSettle();
    expect(find.byType(GlitchDrawer), findsNothing);
  });
}
