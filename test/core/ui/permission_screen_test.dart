// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/permission_screen.dart';

import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';

// TV129: the two ways stand side by side, and the D-pad walks them with → and
// ←; Back is Not now.

String? _focusedLabel(WidgetTester tester) {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return null;
  final text = find.descendant(
    of: find.byWidget(context.widget),
    matching: find.byType(Text),
  );
  return tester.widgetList<Text>(text).map((text) => text.data).firstOrNull;
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('right and left walk Continue and Not now, Back is Not now', (
    tester,
  ) async {
    var notNow = 0;
    await pumpScreen(
      tester,
      PermissionScreen(
        icon: Icons.shield,
        title: 'Title',
        subtitle: 'Subtitle',
        systemNote: 'Note',
        continueLabel: 'Continue',
        notNowLabel: 'Not now',
        onContinue: () {},
        onNotNow: () => notNow++,
      ),
      mode: ShellMode.television,
    );
    await tester.pump();
    await tester.pump();
    expect(_focusedLabel(tester), 'Continue');

    await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
    expect(_focusedLabel(tester), 'Not now');
    await pressKeys(tester, [LogicalKeyboardKey.arrowRight]);
    expect(_focusedLabel(tester), 'Not now');

    await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
    expect(_focusedLabel(tester), 'Continue');
    await pressKeys(tester, [LogicalKeyboardKey.arrowLeft]);
    expect(_focusedLabel(tester), 'Continue');

    await tester.binding.handlePopRoute();
    await tester.pump();
    expect(notNow, 1);
  });
}
