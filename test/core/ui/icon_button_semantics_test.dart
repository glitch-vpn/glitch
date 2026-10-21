// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/glitch_top_bar.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_container_header.dart';
import 'package:glitch_vpn/core/ui/no_servers_card.dart';

import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  void noop() {}

  final screens = <String, Widget>{
    'the top bar on the phone': GlitchTopBar(
      mode: ShellMode.mobile,
      onAdd: noop,
      onScanQr: noop,
      onNotifications: noop,
    ),
    'the top bar on the desktop': GlitchTopBar(
      mode: ShellMode.desktopSimple,
      onAdd: noop,
      onNotifications: noop,
    ),
    'a container header with back and close': GlitchContainerHeader(
      title: 'Title',
      minHeight: 56,
      showClose: true,
      onBack: noop,
    ),
    'the empty list': NoServersCard(
      title: 'Title',
      subtitle: 'Subtitle',
      onAdd: noop,
      onScanQr: noop,
      onPaste: noop,
    ),
  };

  for (final MapEntry(key: name, value: screen) in screens.entries) {
    testWidgets('every icon-only button in $name has an accessible name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester, screen, size: const Size(393, 400));

      final buttons =
          tester
              .widgetList<GlitchButton>(find.byType(GlitchButton))
              .where((button) => button.label == null)
              .toList();
      expect(buttons, isNotEmpty);

      for (final button in buttons) {
        expect(button.semanticLabel, isNotEmpty, reason: '${button.icon}');
        expect(
          find.bySemanticsLabel(button.semanticLabel!),
          findsWidgets,
          reason: '${button.icon}',
        );
      }
      semantics.dispose();
    });
  }
}
