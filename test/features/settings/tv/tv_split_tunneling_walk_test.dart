// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show SemanticsFlag;

import 'package:flutter/rendering.dart' show SemanticsNode;
import 'package:flutter/services.dart';
import 'package:flutter/material.dart' show showDialog;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/features/settings/presentation/app_choice_row.dart';
import 'package:glitch_vpn/features/settings/presentation/tv/tv_split_tunneling_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import 'package:glitch_vpn/core/ui/tv_lazy_list.dart' show tvLazyAnchorLabel;

import '../../../support/fixtures.dart' show routingRule;
import '../../../support/pump_screen.dart';
import '../../../support/tv_harness.dart';
import '../../../support/tv_held_arrow.dart';
import '../../../support/tv_split_tunneling_host.dart';

// A held arrow on K35's split tunnelling (TV60) walks the apps row by row, the
// apps lazy and of two heights (one that moves from the other list is taller),
// with Android's key repeats arriving faster than frames.

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

const _apps = 150;

String _name(int index) => 'App ${index.toString().padLeft(3, '0')}';

/// Opens the screen with [_apps] apps, those of [movesFrom] placed in the other
/// list so their row is taller.
Future<LiveRuleRepository> _open(
  WidgetTester tester, {
  bool Function(int index) movesFrom = _none,
}) => openTvSplitTunneling(
  tester,
  installedApps: FakeInstalledApps(
    launchableApps: [
      for (var i = 0; i < _apps; i++)
        FakeInstalledApps.app(_name(i), 'com.example.app$i'),
    ],
  ),
  rules: [
    for (var i = 0; i < _apps; i++)
      if (movesFrom(i))
        routingRule(
          100 + i,
          RuleKind.app,
          'com.example.app$i',
          RuleOutcome.proxy,
          groupId: 1,
        ),
  ],
);

bool _none(int index) => false;

/// The app whose row is drawn with the ring.
String? _ringedApp(WidgetTester tester) =>
    [
      for (final row in tester.widgetList<AppChoiceRow>(
        find.byType(AppChoiceRow),
      ))
        if (row.lifted) row.app.label,
    ].singleOrNull;

bool _onApp(String? spot) => spot != null && spot.startsWith('App ');

/// On an app, or waiting at the list's anchor for the app the walk is going to.
bool _inList(String? spot) => _onApp(spot) || spot == tvLazyAnchorLabel;

void main() {
  setUpAll(loadAppFonts);

  final shapes = <String, bool Function(int)>{
    'short rows': _none,
    'alternating heights': (i) => i.isOdd,
    'tall rows first': (i) => i < 40,
  };

  for (final shape in shapes.entries) {
    for (final perFrame in <int?>[null, 1, 3, 10, 40]) {
      testWidgets('held ↓ then ↑ never leaves the apps and ends in view '
          '(${shape.key}, ${perFrame ?? 'no'} repeats per frame)', (
        tester,
      ) async {
        await _open(tester, movesFrom: shape.value);
        expect(focusedSpot(), _name(0));

        final down = await holdArrow(
          tester,
          _down,
          100,
          spot: focusedSpot,
          perFrame: perFrame,
        );
        expect(down.where((spot) => !_inList(spot)), isEmpty, reason: '$down');
        expect(focusedSpot(), _name(101));
        expect(_ringedApp(tester), _name(101));
        expectFocusInView(tester);

        final up = await holdArrow(
          tester,
          _up,
          70,
          spot: focusedSpot,
          perFrame: perFrame,
        );
        expect(up.where((spot) => !_inList(spot)), isEmpty, reason: '$up');
        expect(focusedSpot(), _name(30));
        expect(_ringedApp(tester), _name(30));
        expectFocusInView(tester);
      });
    }
  }

  testWidgets('held ↓ stops on the last app and held ↑ on the first, '
      'and one more ↑ goes to the way back', (tester) async {
    await _open(tester, movesFrom: (i) => (i ~/ 7).isOdd);

    await holdArrow(tester, _down, 400, spot: focusedSpot, perFrame: 7);
    expect(focusedSpot(), _name(_apps - 1));
    expectFocusInView(tester);

    await holdArrow(tester, _up, 148, spot: focusedSpot, perFrame: 7);
    expect(focusedSpot(), _name(0));
    expectFocusInView(tester);

    await pressKeys(tester, [_up]);
    expect(focusedSpot(), AppLocale.en.translations.navigation.settings);
  });

  group('entering the list', () {
    testWidgets('→ returns to the row last stood on while it is in view', (
      tester,
    ) async {
      await _open(tester);
      await holdArrow(tester, _down, 29, spot: focusedSpot, perFrame: 5);
      expect(focusedSpot(), _name(30));

      await pressKeys(tester, [_left]);
      expect(_onApp(focusedSpot()), isFalse, reason: 'the lead has the D-pad');
      await pressKeys(tester, [_right]);

      expect(focusedSpot(), _name(30));
    });

    testWidgets('→ lands on the first row in view when the row last stood on '
        'is out of it', (tester) async {
      await _open(tester);
      await holdArrow(tester, _down, 29, spot: focusedSpot, perFrame: 5);
      await pressKeys(tester, [_left]);

      final scrollable = tester.state<ScrollableState>(
        find.byType(Scrollable).last,
      );
      scrollable.position.jumpTo(0);
      await settleTv(tester);
      await pressKeys(tester, [_right]);

      expect(focusedSpot(), _name(0));
      expectFocusInView(tester);
    });
  });

  testWidgets('OK during a burst ticks only the app drawn with the ring', (
    tester,
  ) async {
    final repository = await _open(tester);
    await holdArrow(tester, _down, 9, spot: focusedSpot, perFrame: 5);
    expect(_ringedApp(tester), _name(10));

    // Five repeats and OK with no frame between them.
    await tester.sendKeyDownEvent(_down);
    for (var repeat = 0; repeat < 5; repeat++) {
      await tester.sendKeyRepeatEvent(_down);
    }
    final ringed = _ringedApp(tester);
    await tester.sendKeyUpEvent(_down);
    await tester.sendKeyEvent(_select);
    await settleTv(tester);

    expect(ringed, _name(10), reason: 'the ring has not moved yet');
    final ticked = [
      for (final rule in repository.rules)
        if (rule.id >= 10 && rule.id < 100) rule.value,
    ];
    expect(ticked, anyOf(isEmpty, ['com.example.app10']));
    expect(focusedSpot(), _name(16));
  });

  group('a move waiting on a row takes the focus only while it is the '
      "walk's own", () {
    /// A burst of ↓ with no frame between, then one frame: the rows are tall
    /// at first, so the walk scrolls several frames toward an app not built yet
    /// and the focus waits at its anchor.
    Future<void> chase(WidgetTester tester) async {
      await _open(tester, movesFrom: (i) => i < 40);
      await tester.sendKeyDownEvent(_down);
      for (var repeat = 0; repeat < 100; repeat++) {
        await tester.sendKeyRepeatEvent(_down);
      }
      await tester.sendKeyUpEvent(_down);
      await tester.pump(const Duration(milliseconds: 16));
      expect(focusedSpot(), tvLazyAnchorLabel, reason: 'the chase is on');
    }

    testWidgets('← leaves it with the lead', (tester) async {
      await chase(tester);

      await tester.sendKeyEvent(_left);
      final seen = <String?>[focusedSpot()];
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(focusedSpot());
      }

      expect(seen.last, isNot(startsWith('App ')), reason: '$seen');
      expect(seen.where(_onApp), isEmpty, reason: '$seen');
    });

    testWidgets('the anchor holding the focus is no focused node to a screen '
        'reader', (tester) async {
      final semantics = tester.ensureSemantics();
      await chase(tester);

      final focused = <String>[];
      void visit(SemanticsNode node) {
        final data = node.getSemanticsData();
        // ignore: deprecated_member_use
        if (data.hasFlag(SemanticsFlag.isFocused)) focused.add(data.label);
        node.visitChildren((child) {
          visit(child);
          return true;
        });
      }

      visit(tester.getSemantics(find.byType(TvSplitTunnelingScreen)));

      expect(focused, isEmpty);
      semantics.dispose();
    });

    testWidgets('a dialog opened meanwhile keeps the focus', (tester) async {
      await chase(tester);
      final dialogNode = FocusNode(debugLabel: 'dialog');
      addTearDown(dialogNode.dispose);

      showDialog<void>(
        context: tester.element(find.byType(TvSplitTunnelingScreen)),
        builder:
            (_) => Focus(
              focusNode: dialogNode,
              autofocus: true,
              child: const SizedBox(width: 50, height: 50),
            ),
      );
      final seen = <String?>[];
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        seen.add(focusedSpot());
      }

      expect(seen.last, 'dialog', reason: '$seen');
      expect(seen.where(_onApp), isEmpty, reason: '$seen');
    });

    testWidgets('a toast raised meanwhile keeps the focus', (tester) async {
      await underAndroid(() async {
        await chase(tester);

        GlitchToastMessenger.maybeOf(
          tester.element(find.byType(TvSplitTunnelingScreen)),
        )!.show(
          type: GlitchToastType.warning,
          message: 'Applies on next connection',
          actionLabel: 'Reconnect',
          onAction: () {},
        );
        final seen = <String?>[];
        for (var frame = 0; frame < 20; frame++) {
          await tester.pump(const Duration(milliseconds: 16));
          seen.add(focusedSpot());
        }

        expect(seen.last, 'toast action', reason: '$seen');
        expect(seen.where(_onApp), isEmpty, reason: '$seen');
      });
    });
  });
}
