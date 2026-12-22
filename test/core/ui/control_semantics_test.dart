// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_settings_group.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/core/ui/glitch_tap_target.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/core/ui/selectable_button_semantics.dart';

import '../../support/pump_screen.dart';

// The node a screen reader names is the one that takes the focus and the press.

void main() {
  setUpAll(loadAppFonts);

  Widget surface({VoidCallback? onTap, String? semanticLabel}) => GlitchSurface(
    calm: Colors.transparent,
    hovered: Colors.transparent,
    pressed: Colors.transparent,
    onTap: onTap,
    semanticLabel: semanticLabel,
    decoration: (fill, _) => BoxDecoration(color: fill),
    child: const SizedBox(width: 120, height: 40, child: Text('32 ms')),
  );

  final controls = <String, Widget Function(VoidCallback onTap)>{
    'a switch row':
        (onTap) => GlitchSettingsRow(
          label: 'Named',
          control: const GlitchRowToggle(value: true),
          onTap: onTap,
        ),
    'a tap target':
        (onTap) => GlitchTapTarget(
          semanticLabel: 'Named',
          checked: true,
          onTap: onTap,
          child: const Text('32 ms'),
        ),
    'a selectable button':
        (onTap) => SelectableButtonSemantics(
          label: 'Named',
          selected: true,
          onTap: onTap,
          child: surface(onTap: onTap),
        ),
    'a surface': (onTap) => surface(onTap: onTap, semanticLabel: 'Named'),
  };

  for (final MapEntry(key: name, value: control) in controls.entries) {
    testWidgets('$name takes the focus and the press where it is named', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var presses = 0;
      await pumpScreen(tester, Center(child: control(() => presses++)));

      final named = find.bySemanticsLabel(RegExp('^Named'));
      expect(named, findsOneWidget);
      expect(
        tester.getSemantics(named).flagsCollection.isFocused,
        Tristate.isFalse,
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final node = tester.getSemantics(named);
      expect(node.flagsCollection.isFocused, Tristate.isTrue);

      final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
      owner.performAction(node.id, SemanticsAction.tap);
      expect(presses, 1);

      FocusManager.instance.primaryFocus!.unfocus();
      await tester.pump();
      owner.performAction(tester.getSemantics(named).id, SemanticsAction.focus);
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(named).flagsCollection.isFocused,
        Tristate.isTrue,
      );
      handle.dispose();
    });
  }

  testWidgets('a disabled control keeps a node apart from the one beside it', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpScreen(
      tester,
      Center(
        child: Semantics(
          container: true,
          explicitChildNodes: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GlitchTapTarget(
                semanticLabel: 'Disabled',
                onTap: null,
                child: Text('32 ms'),
              ),
              GestureDetector(onTap: () {}, child: const Text('Tappable')),
            ],
          ),
        ),
      ),
    );

    final disabled = tester.getSemantics(find.bySemanticsLabel('Disabled'));
    expect(disabled.flagsCollection.isEnabled, Tristate.isFalse);
    expect(disabled.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });
}
