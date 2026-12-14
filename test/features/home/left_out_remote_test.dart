// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/tv_remote_controls.dart';
import 'package:glitch/core/ui/tv_settings_rows.dart';
import 'package:glitch/features/home/presentation/left_out_line.dart';

import '../../support/fake_remote_controls.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

Widget _line({FakeRemoteControls? fake, bool tv = false, List<String>? keys}) =>
    Scaffold(
      body: CustomScrollView(
        slivers: [
          LeftOutSliver(
            servers: [hysteriaServer(3, 'Hy1', providerId: 2)],
            remote: tv ? const TvRemoteControls() : fake,
            focusNode: tv ? FocusNode(debugLabel: 'left out') : null,
            onKeyEvent: (event) {
              keys?.add(event.logicalKey.keyLabel);
              return KeyEventResult.ignored;
            },
          ),
        ],
      ),
    );

void main() {
  setUpAll(loadAppFonts);

  testWidgets('given no remote the line is a plain tap target', (tester) async {
    await pumpScreen(tester, _line(), mode: ShellMode.television);

    expect(find.byType(TvFocusBox), findsNothing);
    await tester.tap(find.byType(LeftOutLine));
    await pumpFrames(tester);
    expect(find.text('Hy1'), findsOneWidget);
  });

  testWidgets('a remote is asked for one stop that expands the line', (
    tester,
  ) async {
    final fake = FakeRemoteControls();
    await pumpScreen(tester, _line(fake: fake), mode: ShellMode.television);

    expect(fake.stops, hasLength(1));
    expect(fake.stops.single.hasSelect, isTrue);
  });

  testWidgets('on the television OK expands the line and other keys pass on', (
    tester,
  ) async {
    final keys = <String>[];
    await pumpScreen(
      tester,
      _line(tv: true, keys: keys),
      mode: ShellMode.television,
    );
    expect(find.byType(TvFocusBox), findsOneWidget);
    expect(find.text('Hy1'), findsNothing);

    await pressKeys(tester, [LogicalKeyboardKey.arrowDown]);
    await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
    expect(keys, isNotEmpty);

    await pressKeys(tester, [LogicalKeyboardKey.select]);
    expect(find.text('Hy1'), findsOneWidget);
  });
}
