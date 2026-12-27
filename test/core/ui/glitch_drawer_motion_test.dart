// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/container_regions.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/ui/external_input_hold.dart';
import 'package:glitch/core/ui/glitch_container_motion.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';

import '../../support/pump_screen.dart';

// F14's drawer: a spring from the edge and a faster one back, the dimming on
// springs of its own, a press midway carrying on from where the panel is, and
// one drawer coming over another. The shares are those springs' own at the
// moment named.

BuildContext _home(WidgetTester tester) => tester.element(find.text('home'));

ContainerRegionsState _regions(WidgetTester tester) =>
    tester.state(find.byType(ContainerRegions));

double _pageAside(WidgetTester tester) => _regions(tester).drawerProgress.value;

Finder _drawer(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(GlitchDrawer));

/// How far the drawer has come, 0 to 1.
double _come(WidgetTester tester, String title) {
  final panel = tester.getRect(_drawer(title));
  final window = tester.view.physicalSize.width / tester.view.devicePixelRatio;
  return (window - panel.left) / panel.width;
}

/// The strength of each dimming that is up, the lowest first.
List<double> _dimmings(WidgetTester tester) => [
  for (final element
      in find
          .byWidgetPredicate(
            (widget) =>
                widget is ColoredBox &&
                widget.color == _home(tester).tokens.colors.overlay,
          )
          .evaluate())
    element.findAncestorWidgetOfExactType<FadeTransition>()!.opacity.value,
];

Future<void> _pump(WidgetTester tester, {bool reducedMotion = false}) =>
    pumpScreen(
      tester,
      MediaQuery(
        data: MediaQueryData(disableAnimations: reducedMotion),
        child: const Scaffold(body: Center(child: Text('home'))),
      ),
      mode: ShellMode.desktopSimple,
    );

/// Opens a drawer; the frame it is pumped to is its first, at the edge.
Future<void> _open(
  WidgetTester tester,
  String title, {
  VoidCallback? onClosed,
  VoidCallback? onGone,
}) async {
  unawaited(
    showGlitchDrawer<void>(
      _home(tester),
      builder:
          (_) => GlitchPanelContent(title: title, body: const Text('body')),
      onClosed: onClosed,
      onGone: onGone,
    ),
  );
  // The drawer already open is asked to close first, before the next frame.
  await tester.idle();
  await tester.pump();
}

Future<void> _close(WidgetTester tester) async {
  Navigator.of(_home(tester)).pop();
  await tester.pump();
}

Future<void> _wait(WidgetTester tester, int milliseconds) =>
    tester.pump(Duration(milliseconds: milliseconds));

void main() {
  setUpAll(loadAppFonts);

  testWidgets('comes from the edge, the dimming a little after it', (
    tester,
  ) async {
    await _pump(tester);
    await _open(tester, 'Servers');
    expect(_come(tester, 'Servers'), 0);

    await _wait(tester, 50);
    expect(_come(tester, 'Servers'), closeTo(0.191, 0.002));
    expect(_dimmings(tester).single, closeTo(0.156, 0.002));

    await _wait(tester, 195);
    expect(_come(tester, 'Servers'), closeTo(0.902, 0.002));
    expect(_dimmings(tester).single, closeTo(0.856, 0.002));
    expect(_pageAside(tester), closeTo(0.902, 0.002));

    await tester.pumpAndSettle();
    expect(_come(tester, 'Servers'), 1);
    expect(_dimmings(tester).single, 1);
    expect(_pageAside(tester), 1);
  });

  testWidgets('leaves with the press, and is over the edge in 180 ms', (
    tester,
  ) async {
    await _pump(tester);
    await _open(tester, 'Servers');
    await tester.pumpAndSettle();
    await _close(tester);

    await _wait(tester, 50);
    expect(_come(tester, 'Servers'), closeTo(0.669, 0.002));
    expect(_dimmings(tester).single, closeTo(0.772, 0.002));

    await _wait(tester, 130);
    expect(_come(tester, 'Servers'), closeTo(0, 0.005));
    expect(_dimmings(tester).single, closeTo(0.166, 0.002));

    await tester.pumpAndSettle();
    expect(find.byType(GlitchDrawer), findsNothing);
    expect(_pageAside(tester), 0);
  });

  testWidgets('turns round from where it is when closed midway', (
    tester,
  ) async {
    await _pump(tester);
    await _open(tester, 'Servers');
    await _wait(tester, 100);
    final here = _come(tester, 'Servers');
    final dimming = _dimmings(tester).single;

    await _close(tester);
    expect(_come(tester, 'Servers'), closeTo(here, 0.001));
    expect(_dimmings(tester).single, closeTo(dimming, 0.001));

    // It was on its way in, so it slows before it goes back.
    await _wait(tester, 10);
    expect(_come(tester, 'Servers'), greaterThan(here));
    await _wait(tester, 100);
    expect(_come(tester, 'Servers'), lessThan(here));
    await tester.pumpAndSettle();
    expect(find.byType(GlitchDrawer), findsNothing);
  });

  testWidgets('takes over from one that is leaving, where that one is', (
    tester,
  ) async {
    await _pump(tester);
    await _open(tester, 'Servers');
    await tester.pumpAndSettle();
    await _close(tester);
    await _wait(tester, 60);
    final here = _come(tester, 'Servers');
    final dimming = _dimmings(tester).single;

    await _open(tester, 'Notifications');

    expect(find.byType(GlitchDrawer), findsOneWidget);
    expect(_come(tester, 'Notifications'), closeTo(here, 0.001));
    expect(_dimmings(tester).single, closeTo(dimming, 0.001));
    expect(_pageAside(tester), closeTo(here, 0.001));
    await _wait(tester, 10);
    expect(_come(tester, 'Notifications'), lessThan(here));

    await tester.pumpAndSettle();
    expect(_come(tester, 'Notifications'), 1);
    expect(_pageAside(tester), 1);
  });

  group('one drawer over another', () {
    testWidgets('covers the first, which stands still with its dimming and the '
        'page beside', (tester) async {
      var closed = false;
      var gone = false;
      await _pump(tester);
      await _open(
        tester,
        'Servers',
        onClosed: () => closed = true,
        onGone: () => gone = true,
      );
      await tester.pumpAndSettle();
      await _open(tester, 'Notifications');

      for (var frame = 0; frame < 30; frame++) {
        expect(_come(tester, 'Servers'), 1);
        expect(_dimmings(tester), [1, 0]);
        expect(_pageAside(tester), 1);
        expect(closed, isTrue);
        expect(gone, isFalse);
        await _wait(tester, 16);
      }

      await tester.pumpAndSettle();
      expect(find.byType(GlitchDrawer), findsOneWidget);
      expect(_dimmings(tester), [1]);
      expect(_pageAside(tester), 1);
      expect(gone, isTrue);

      await _close(tester);
      await tester.pumpAndSettle();
      expect(_pageAside(tester), 0);
    });

    testWidgets('takes both away when closed before it has come', (
      tester,
    ) async {
      await _pump(tester);
      await _open(tester, 'Servers');
      await tester.pumpAndSettle();
      await _open(tester, 'Notifications');
      await _wait(tester, 100);
      await _close(tester);

      await _wait(tester, 100);
      expect(_come(tester, 'Servers'), closeTo(0.29, 0.01));
      expect(_come(tester, 'Notifications'), lessThan(0.29));
      expect(_dimmings(tester).last, 0);
      expect(_pageAside(tester), closeTo(_come(tester, 'Servers'), 0.001));

      await tester.pumpAndSettle();
      expect(find.byType(GlitchDrawer), findsNothing);
      expect(_pageAside(tester), 0);
    });

    testWidgets('lets the first go when what opened over it is taken off the '
        'stack', (tester) async {
      await _pump(tester);
      await _open(tester, 'Servers');
      await tester.pumpAndSettle();
      await _open(tester, 'Notifications');
      await _wait(tester, 100);
      final over = ModalRoute.of(tester.element(_drawer('Notifications')))!;
      Navigator.of(_home(tester)).removeRoute(over);

      await tester.pumpAndSettle();
      expect(find.byType(GlitchDrawer), findsNothing);
      expect(_pageAside(tester), 0);
    });

    testWidgets('gives way to a third with both still under it', (
      tester,
    ) async {
      await _pump(tester);
      await _open(tester, 'Servers');
      await tester.pumpAndSettle();
      await _open(tester, 'Notifications');
      await _wait(tester, 100);
      final second = _come(tester, 'Notifications');
      await _open(tester, 'Add');

      expect(find.byType(GlitchDrawer), findsNWidgets(3));
      await _wait(tester, 100);
      expect(_come(tester, 'Servers'), 1);
      expect(_come(tester, 'Notifications'), greaterThan(second));
      expect(_dimmings(tester), [1, 0, 0]);

      await tester.pumpAndSettle();
      expect(find.byType(GlitchDrawer), findsOneWidget);
      expect(_come(tester, 'Add'), 1);
      expect(_dimmings(tester), [1]);
      expect(_pageAside(tester), 1);
    });

    testWidgets('a third opened as both leave starts from the farther in, '
        'under the one dimming', (tester) async {
      await _pump(tester);
      await _open(tester, 'Servers');
      await tester.pumpAndSettle();
      await _open(tester, 'Notifications');
      await _wait(tester, 100);
      await _close(tester);
      await _wait(tester, 50);
      final here = _come(tester, 'Servers');
      final dimming = _dimmings(tester).first;

      await _open(tester, 'Add');

      expect(find.byType(GlitchDrawer), findsOneWidget);
      expect(_come(tester, 'Add'), closeTo(here, 0.001));
      expect(_dimmings(tester).single, closeTo(dimming, 0.001));
      await tester.pumpAndSettle();
      expect(_pageAside(tester), 1);
    });

    testWidgets('leaves the first where it is when a guard keeps it open', (
      tester,
    ) async {
      await _pump(tester);
      unawaited(
        showGlitchDrawer<void>(
          _home(tester),
          builder:
              (_) => const GlitchPanelContent(
                title: 'Servers',
                body: PopScope(canPop: false, child: Text('body')),
              ),
        ),
      );
      await tester.pumpAndSettle();
      await _open(tester, 'Notifications');
      await tester.pumpAndSettle();

      expect(_drawer('Notifications'), findsNothing);
      expect(_come(tester, 'Servers'), 1);
      expect(_pageAside(tester), 1);
    });
  });

  testWidgets('under reduced motion fades in its place, the page beside moving '
      'at the press both ways', (tester) async {
    await _pump(tester, reducedMotion: true);
    await _open(tester, 'Servers');
    double faded() =>
        tester
            .widget<FadeTransition>(
              find
                  .ancestor(
                    of: _drawer('Servers'),
                    matching: find.byType(FadeTransition),
                  )
                  .first,
            )
            .opacity
            .value;

    expect(_come(tester, 'Servers'), 1);
    expect(_pageAside(tester), 1);
    await _wait(tester, 75);
    expect(faded(), closeTo(Curves.ease.transform(0.5), 0.001));
    expect(_dimmings(tester).single, faded());
    await _wait(tester, 75);
    expect(faded(), 1);

    await _close(tester);
    expect(_come(tester, 'Servers'), 1);
    expect(_pageAside(tester), 0);
    await _wait(tester, 75);
    expect(faded(), closeTo(1 - Curves.ease.transform(0.5), 0.001));
    await tester.pumpAndSettle();
    expect(find.byType(GlitchDrawer), findsNothing);
  });

  testWidgets('what a link filled waits for the panel to stand, not for the '
      'springs to run out', (tester) async {
    await _pump(tester);
    final changed = ValueNotifier(0);
    addTearDown(changed.dispose);
    final hold = ExternalInputHold(() => changed.value++);
    addTearDown(hold.dispose);
    hold.start();
    unawaited(
      showGlitchDrawer<void>(
        _home(tester),
        rebuildOn: changed,
        builder:
            (_) => const GlitchPanelContent(
              title: 'Servers',
              body: Text('body'),
            ).withInputHeld(hold.held, onTransitionEnded: hold.transitionEnded),
      ),
    );
    await tester.pump();

    var waited = Duration.zero;
    const frame = Duration(milliseconds: 16);
    while (hold.held && waited < const Duration(seconds: 3)) {
      await tester.pump(frame);
      waited += frame;
    }

    const standsAt = Duration(milliseconds: 415);
    expect(
      waited,
      greaterThan(standsAt + GlitchContainerMotion.externalInputGuard),
    );
    expect(
      waited,
      lessThan(standsAt + GlitchContainerMotion.externalInputGuard + frame * 4),
    );
  });
}
