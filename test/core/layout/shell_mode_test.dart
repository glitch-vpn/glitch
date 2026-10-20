// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';

void main() {
  test('each shell carries the frame the design draws it at', () {
    expect(ShellMode.mobile.frame, const Size(390, 844));
    expect(ShellMode.desktopSimple.frame, const Size(900, 730));
    expect(ShellMode.desktopAdvanced.frame, const Size(1180, 730));
  });

  test('the rail and the window controls belong to the desktop shells', () {
    expect(ShellMode.mobile.isDesktop, isFalse);
    expect(ShellMode.desktopSimple.isDesktop, isTrue);
    expect(ShellMode.desktopAdvanced.isDesktop, isTrue);
  });

  testWidgets('a widget reads the mode the scope above it holds', (
    tester,
  ) async {
    ShellMode? read;
    final reader = Builder(
      builder: (context) {
        read = context.shellMode;
        return const SizedBox.shrink();
      },
    );

    await tester.pumpWidget(
      ShellModeScope(mode: ShellMode.desktopSimple, child: reader),
    );
    expect(read, ShellMode.desktopSimple);

    await tester.pumpWidget(
      ShellModeScope(mode: ShellMode.desktopAdvanced, child: reader),
    );
    expect(read, ShellMode.desktopAdvanced);
  });
}
