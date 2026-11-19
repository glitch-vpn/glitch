// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/keyboard_forcer.dart';
import 'package:glitch_vpn/core/ui/tv_typing_overlay.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';

final _labels = AppLocale.en.buildSync();

void main() {
  setUpAll(loadAppFonts);

  late void Function() hostSaysHidden;

  Future<void> pumpOverlay(WidgetTester tester) async {
    await pumpScreen(
      tester,
      Builder(
        builder:
            (context) => TextButton(
              onPressed:
                  () => showTvTypingOverlay(
                    context,
                    label: 'Field',
                    commit: (_) => null,
                  ),
              child: const Text('open'),
            ),
      ),
      mode: ShellMode.television,
      overrides: [
        keyboardForcerProvider.overrideWithValue(() async {}),
        keyboardWatcherProvider.overrideWithValue((onHidden) {
          hostSaysHidden = onHidden;
          return () {};
        }),
      ],
      // The overlay's field keeps a caret blinking, which never settles.
      settle: false,
    );
    await tester.tap(find.text('open'));
    await pumpFrames(tester, frames: 3);
  }

  testWidgets('the system hiding the keyboard shows Cancel and Save', (
    tester,
  ) async {
    await pumpOverlay(tester);
    expect(find.text(_labels.common.save), findsNothing);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await pumpFrames(tester, frames: 2);
    expect(find.text(_labels.common.save), findsNothing);

    tester.view.resetViewInsets();
    await pumpFrames(tester, frames: 2);

    expect(find.text(_labels.common.cancel), findsOneWidget);
    expect(find.text(_labels.common.save), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, _labels.common.save);
  });

  testWidgets('the host telling the keyboard is hidden shows Cancel and Save '
      'though no inset ever moved', (tester) async {
    await pumpOverlay(tester);
    expect(find.text(_labels.common.save), findsNothing);

    hostSaysHidden();
    await pumpFrames(tester, frames: 2);

    expect(find.text(_labels.common.cancel), findsOneWidget);
    expect(FocusManager.instance.primaryFocus?.debugLabel, _labels.common.save);
  });
}
