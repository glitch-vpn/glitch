// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_header.dart';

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

  for (final (name, button) in <(String, GlitchButton)>[
    (
      'an icon button',
      GlitchButton.icon(
        icon: Icons.close,
        semanticLabel: 'Close it',
        onPressed: noop,
      ),
    ),
    (
      'a worded button that names itself',
      GlitchButton.secondary(
        label: 'Stop',
        icon: Icons.close,
        semanticLabel: 'Stop ping, 1 of 2',
        onPressed: noop,
      ),
    ),
  ]) {
    testWidgets('$name with a semantic label can be tapped and focused', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpScreen(tester, button, size: const Size(393, 400));

      final label = button.semanticLabel!;
      final node = tester.getSemantics(find.bySemanticsLabel(label));
      expect(node.label, label);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
      expect(
        node.getSemanticsData().flagsCollection.isFocused,
        isNot(Tristate.none),
      );
      tester.semantics.tap(find.semantics.byLabel(label));
      semantics.dispose();
    });
  }
}
