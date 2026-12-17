// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';

import '../../support/pump_screen.dart';

/// What lies under a closing container: a press that must not land on it
/// while the container leaves and for a double tap's time after.
const _under = 'under';
const _pick = 'pick';

GlitchPanelContent _pickContent(BuildContext context) => GlitchPanelContent(
  title: 'Container title',
  body: TextButton(
    onPressed: () => Navigator.of(context).pop(),
    child: const Text(_pick),
  ),
);

typedef _Open = Future<void> Function(WidgetTester tester, BuildContext home);

Future<int Function()> _pumpHome(WidgetTester tester) async {
  var presses = 0;
  await pumpScreen(
    tester,
    Scaffold(
      body: Align(
        alignment: Alignment.topLeft,
        child: TextButton(
          onPressed: () => presses++,
          child: const Text(_under),
        ),
      ),
    ),
    mode: ShellMode.mobile,
  );
  return () => presses;
}

Future<void> _openSheet(WidgetTester tester, BuildContext home) async {
  unawaited(showGlitchSheet<void>(home, builder: _pickContent));
  await tester.pumpAndSettle();
}

Future<void> _openDrawer(WidgetTester tester, BuildContext home) async {
  unawaited(showGlitchDrawer<void>(home, builder: _pickContent));
  await tester.pumpAndSettle();
}

Future<void> _openDialog(WidgetTester tester, BuildContext home) async {
  unawaited(
    showGlitchDialog(
      home,
      title: 'Remove?',
      cancel: 'Cancel',
      verb: _pick,
      mode: ShellMode.mobile,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tapUnder(WidgetTester tester) async {
  await tester.tap(find.text(_under), warnIfMissed: false);
}

void main() {
  setUpAll(loadAppFonts);

  final containers = <String, _Open>{
    'sheet': _openSheet,
    'drawer': _openDrawer,
    'dialog': _openDialog,
  };

  for (final MapEntry(key: name, value: open) in containers.entries) {
    for (final reduced in [false, true]) {
      testWidgets(
        'a $name takes no press under it for a double tap\'s time after its '
        'pick${reduced ? ' with reduced motion' : ''}',
        (tester) async {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              FakeAccessibilityFeatures(disableAnimations: reduced);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
          final presses = await _pumpHome(tester);
          await open(tester, tester.element(find.text(_under)));

          await tester.tap(find.text(_pick));
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 100));
          await _tapUnder(tester);
          await tester.pump(const Duration(milliseconds: 190));
          await _tapUnder(tester);
          expect(presses(), 0);

          await tester.pump(const Duration(milliseconds: 30));
          await tester.pumpAndSettle();
          await _tapUnder(tester);
          expect(presses(), 1);
        },
      );
    }
  }

  testWidgets('a container the pick opens at once takes its own presses', (
    tester,
  ) async {
    await _pumpHome(tester);
    final home = tester.element(find.text(_under));
    var picked = false;
    unawaited(
      showGlitchSheet<void>(
        home,
        builder:
            (context) => GlitchPanelContent(
              title: 'First',
              body: TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  unawaited(
                    showGlitchDialog(
                      home,
                      title: 'Second',
                      cancel: 'Cancel',
                      verb: 'inside',
                      mode: ShellMode.mobile,
                    ).then((verbChosen) => picked = verbChosen),
                  );
                },
                child: const Text(_pick),
              ),
            ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(_pick));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('inside'));

    await tester.pumpAndSettle();
    expect(picked, isTrue);
  });
}
