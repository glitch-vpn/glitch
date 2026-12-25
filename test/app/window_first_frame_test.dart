// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/desktop_window.dart';

/// The app's own binding: a widget test's draws without the first frame's
/// report. A process has one, so one test here makes it.
class _AppBinding extends WidgetsFlutterBinding
    with TestDefaultBinaryMessengerBinding {}

void main() {
  test('the window comes with the first frame on it, not before', () {
    FakeAsync().run((time) {
      final binding = _AppBinding();
      final asked = <String>[];
      binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('window_manager'),
        (call) async {
          asked.add(call.method);
          return call.method == 'isMinimized' ? false : null;
        },
      );

      runApp(const SizedBox());
      unawaited(revealDrawnWindow());
      time.elapse(const Duration(minutes: 1));
      expect(asked, isEmpty);

      binding.platformDispatcher.onReportTimings!([]);
      time.flushMicrotasks();
      expect(asked, contains('show'));
    });
  });

  // Read, not run: main takes Windows from Platform, which no test can set.
  test('a start on Windows sizes the window, then draws, then shows it', () {
    final source = File('lib/main.dart').readAsStringSync();
    final main = source.substring(
      0,
      source.indexOf("@pragma('vm:entry-point')"),
    );
    final steps = RegExp(
      r'\b(sizeWindowForFirstPage|runApp|reveal\w*Window)\(',
    ).allMatches(main).map((step) => step[1]);

    expect(steps, ['sizeWindowForFirstPage', 'runApp', 'revealDrawnWindow']);
  });
}
