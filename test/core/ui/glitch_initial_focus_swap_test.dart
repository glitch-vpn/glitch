// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';

import '../../support/pump_screen.dart';

/// A golden cannot see which node holds the focus.
void main() {
  setUpAll(loadAppFonts);

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    group('$mode', () {
      Future<ValueNotifier<int>> openWith(
        WidgetTester tester,
        Widget Function(int body) bodyOf,
      ) async {
        final body = ValueNotifier(0);
        addTearDown(body.dispose);
        await pumpScreen(
          tester,
          const Scaffold(body: Center(child: Text('home'))),
          mode: mode,
        );
        unawaited(
          showGlitchPanel<void>(
            tester.element(find.text('home')),
            mode: mode,
            rebuildOn: body,
            builder:
                (context) => GlitchPanelContent(
                  title: 'Title',
                  bodyKey: body.value,
                  body: bodyOf(body.value),
                ),
          ),
        );
        await tester.pumpAndSettle();
        return body;
      }

      bool hasFocus(WidgetTester tester, Key key) =>
          tester
              .state<EditableTextState>(
                find.descendant(
                  of: find.byKey(key),
                  matching: find.byType(EditableText),
                ),
              )
              .widget
              .focusNode
              .hasFocus;

      Widget field(int body) => TextField(key: ValueKey('field-$body'));

      testWidgets(
        'a body swapped in over one that held the focus takes the focus as a '
        'freshly opened one does',
        (tester) async {
          final body = await openWith(
            tester,
            (body) => body == 0 ? field(0) : field(1),
          );
          expect(hasFocus(tester, const ValueKey('field-0')), isTrue);

          body.value = 1;
          await tester.pumpAndSettle();

          expect(hasFocus(tester, const ValueKey('field-1')), isTrue);
        },
      );

      testWidgets(
        'a body swapped in over one with nothing to focus takes the focus too',
        (tester) async {
          final body = await openWith(
            tester,
            (body) => body == 0 ? const Text('scanner') : field(1),
          );

          body.value = 1;
          await tester.pumpAndSettle();

          expect(hasFocus(tester, const ValueKey('field-1')), isTrue);
        },
      );
    });
  }

  testWidgets('a body swapped into a short sheet leaves the focus off the '
      'footer that scrolls with it', (tester) async {
    final body = ValueNotifier(0);
    addTearDown(body.dispose);
    await pumpScreen(
      tester,
      const Scaffold(body: Center(child: Text('home'))),
      size: const Size(390, 200),
    );
    final footer = GlitchButton.secondary(
      label: 'Add',
      block: true,
      onPressed: () {},
    );
    unawaited(
      showGlitchPanel<void>(
        tester.element(find.text('home')),
        mode: ShellMode.mobile,
        rebuildOn: body,
        builder:
            (context) => GlitchPanelContent(
              title: 'Title',
              bodyKey: body.value,
              onBack: () {},
              body:
                  body.value == 0
                      ? const TextField()
                      : const Text('the second step'),
              footer: footer,
              footerWhenShort: footer,
            ),
      ),
    );
    await tester.pumpAndSettle();

    body.value = 1;
    await tester.pumpAndSettle();
    expect(find.text('the second step'), findsOneWidget);
    expect(
      FocusManager.instance.primaryFocus!.context!
          .findAncestorWidgetOfExactType<GlitchButton>(),
      isNull,
    );
  });
}
