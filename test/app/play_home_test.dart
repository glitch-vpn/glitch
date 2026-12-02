// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/play_home.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart';

import '../support/fixtures.dart' as fixtures;
import '../support/pump_screen.dart';

/// A tablet held upright, which the mobile shell draws in a column (K36).
const _portraitTablet = Size(800, 1280);

void main() {
  Future<bool> read({required bool? chosen}) async {
    final container = ProviderContainer(
      overrides: [
        preferencesProvider.overrideWith(
          (ref) =>
              chosen == null
                  ? const Stream.empty()
                  : Stream.value(fixtures.preferences(playHome: chosen)),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(preferencesProvider, (_, _) {});
    await pumpEventQueue();
    return container.read(playHomeProvider);
  }

  test('Home with Play is off while the preferences load', () async {
    expect(await read(chosen: null), isFalse);
  });

  test('Home with Play follows the stored choice', () async {
    expect(await read(chosen: true), isTrue);
    expect(await read(chosen: false), isFalse);
  });

  group('the windows Home with Play is built for', () {
    Future<PlayHomeLayout?> layoutOf(
      WidgetTester tester, {
      required ShellMode mode,
      required Size size,
    }) async {
      PlayHomeLayout? answer;
      await pumpScreen(
        tester,
        Builder(
          builder: (context) {
            answer = PlayHomeLayout.of(context);
            return const SizedBox();
          },
        ),
        mode: mode,
        size: size,
      );
      return answer;
    }

    testWidgets('the phone, in either orientation', (tester) async {
      final frame = ShellMode.mobile.frame;

      expect(
        await layoutOf(tester, mode: ShellMode.mobile, size: frame),
        PlayHomeLayout.phone,
      );
      expect(
        await layoutOf(
          tester,
          mode: ShellMode.mobile,
          size: Size(frame.height, frame.width),
        ),
        PlayHomeLayout.phone,
      );
    });

    testWidgets('a tablet held upright, drawn in the phone shell', (
      tester,
    ) async {
      expect(
        await layoutOf(tester, mode: ShellMode.mobile, size: _portraitTablet),
        PlayHomeLayout.portrait,
      );
    });

    testWidgets('the desktop in Standard', (tester) async {
      expect(
        await layoutOf(
          tester,
          mode: ShellMode.desktopSimple,
          size: ShellMode.desktopSimple.frame,
        ),
        PlayHomeLayout.desktop,
      );
    });

    testWidgets('not the tablet in landscape, Advanced or the television', (
      tester,
    ) async {
      for (final mode in [
        ShellMode.tablet,
        ShellMode.desktopAdvanced,
        ShellMode.television,
      ]) {
        expect(
          await layoutOf(tester, mode: mode, size: mode.frame),
          isNull,
          reason: mode.name,
        );
      }
    });
  });
}
