// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show PointerDeviceKind, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/glitch_top_bar.dart';
import 'package:glitch/app/shell/glitch_wordmark.dart';
import 'package:glitch/app/window_seen.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/core/ui/glyph_slot.dart';
import 'package:glitch/core/ui/keyboard_focus.dart';

import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

// K1's desktop header: where the wordmark and the four buttons stand, and how
// each answers the pointer, a press, the keyboard, a window behind another and
// an open dialog.

class _Front extends WindowInFront {
  _Front(this.inFront);

  final bool inFront;

  @override
  bool build() => inFront;

  void set(bool value) => state = value;
}

class _Seen extends WindowSeen {
  @override
  bool build() => true;

  void set(bool value) => state = value;
}

/// The window the header stands in, as a test moves it.
class _Window {
  _Window.of(WidgetTester tester)
    : this._(
        ProviderScope.containerOf(tester.element(find.byType(GlitchTopBar))),
      );

  _Window._(ProviderContainer container)
    : front = container.read(windowInFrontProvider.notifier) as _Front,
      seen = container.read(windowSeenProvider.notifier) as _Seen;

  final _Front front;
  final _Seen seen;
}

void main() {
  setUpAll(loadAppFonts);

  setUp(GlitchFocusVisibility.instance.reset);

  final simple = ShellMode.desktopSimple.frame.width;
  final advanced = ShellMode.desktopAdvanced.frame.width;

  Future<List<String>> pump(
    WidgetTester tester, {
    double? width,
    double scale = 1,
    bool hasRail = true,
    bool inFront = true,
    bool held = false,
  }) async {
    final log = <String>[];
    await pumpScreen(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: GlitchTopBar(
          mode: ShellMode.desktopSimple,
          hasRail: hasRail,
          unreadNotifications: true,
          onAdd: held ? null : () => log.add('add'),
          onNotifications: held ? null : () => log.add('notifications'),
          onDragWindow: () => log.add('drag'),
          onMinimize: () => log.add('minimize'),
          onClose: () => log.add('close'),
        ),
      ),
      mode: ShellMode.desktopSimple,
      size: Size(width ?? simple, 200),
      scale: scale,
      // The fills and the glyphs ease into their states; the wordmark holds a
      // frame, so the pumps settle.
      tickersEnabled: true,
      reduceMotion: true,
      overrides: [
        windowInFrontProvider.overrideWith(() => _Front(inFront)),
        windowSeenProvider.overrideWith(_Seen.new),
      ],
    );
    return log;
  }

  Finder control(int index) => find.byType(GlitchSurface).at(index);
  Finder minimise() => control(0);
  Finder close() => control(1);

  /// The fill a window control draws.
  Color? fill(WidgetTester tester, Finder button) =>
      (tester
                  .widget<AnimatedContainer>(
                    find.descendant(
                      of: button,
                      matching: find.byType(AnimatedContainer),
                    ),
                  )
                  .decoration!
              as BoxDecoration)
          .color;

  GlitchTokens tokens(WidgetTester tester) =>
      tester.element(find.byType(GlitchTopBar)).tokens;

  /// The painted sign of a window control, apart from whatever else paints
  /// inside it.
  Finder glyphIn(Finder button) => find.descendant(
    of: button,
    matching: find.byKey(const ValueKey('window-sign')),
  );

  Finder appButton(WidgetTester tester, IconData icon) =>
      find.ancestor(of: find.byIcon(icon), matching: find.byType(GlitchButton));

  group('the wordmark', () {
    for (final (width, hasRail, scale, centre) in [
      (simple, true, 1.0, 400.0),
      (simple, false, 1.0, 372.0),
      (advanced, true, 1.0, 618.0),
      (simple, true, 1.25, 407.0),
      (simple, true, 1.5, 379.0),
      (simple, false, 1.5, 372.0),
      (advanced, true, 1.5, 632.0),
    ]) {
      testWidgets(
        'stands at $centre in $width wide at scale $scale, rail: $hasRail',
        (tester) async {
          await pump(tester, width: width, scale: scale, hasRail: hasRail);

          final word = tester.getRect(find.byType(GlitchWordmark));
          final header = tester.getRect(find.byType(GlitchTopBar));
          expect(word.center.dx, closeTo(centre, 1));
          expect(word.center.dy, closeTo(header.center.dy, 0.01));
          expect(
            tester.getRect(appButton(tester, tokens(tester).icons.add)).left -
                word.right,
            greaterThanOrEqualTo(24 * scale - 0.01),
          );
        },
      );
    }
  });

  for (final scale in [1.0, 1.5]) {
    testWidgets('the four buttons stand in their places at scale $scale', (
      tester,
    ) async {
      await pump(tester, width: advanced, scale: scale);
      final icons = tokens(tester).icons;

      final closeRect = tester.getRect(close());
      final minimiseRect = tester.getRect(minimise());
      final bell = tester.getRect(appButton(tester, icons.notifications));
      final add = tester.getRect(appButton(tester, icons.add));

      expect(closeRect.right, advanced);
      expect(closeRect.top, 0);
      expect(closeRect.size, Size(46 * scale, 40 * scale));
      expect(minimiseRect.size, closeRect.size);
      expect(minimiseRect.right, closeRect.left);
      expect(bell.size, Size.square(28 * scale));
      expect(add.size, bell.size);
      expect(minimiseRect.left - bell.right, 24 * scale);
      expect(bell.left - add.right, 8 * scale);
    });
  }

  group('a button of the app', () {
    for (final (name, stops) in [('add', 1), ('notifications', 2)]) {
      testWidgets('$name answers the pointer, a press and the keyboard', (
        tester,
      ) async {
        await pump(tester);
        final colors = tokens(tester).colors;
        final icons = tokens(tester).icons;
        final glyph = stops == 2 ? icons.notifications : icons.add;
        Color? fill() => decorationAroundIcon(tester, glyph).color;
        Color? glyphColor() =>
            tester
                .widget<GlyphSlot>(
                  find.ancestor(
                    of: find.byIcon(glyph),
                    matching: find.byType(GlyphSlot),
                  ),
                )
                .color;

        expect(fill()!.a, 0);
        expect(glyphColor(), colors.strongMuted);

        final pointer = await hoverOver(tester, find.byIcon(glyph));
        expect(fill(), colors.surface3);
        expect(glyphColor(), colors.fg);

        await pointer.down(tester.getCenter(find.byIcon(glyph)));
        await tester.pumpAndSettle();
        expect(fill(), colors.border);
        expect(glyphColor(), colors.fg);
        await pointer.up();
        await tester.pumpAndSettle();

        GlitchFocusVisibility.instance.reset();
        expect(focusRing(), findsNothing);
        for (var stop = 0; stop < stops; stop++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }
        final ring = tester.getRect(focusRing());
        expect(ring, tester.getRect(appButton(tester, glyph)).inflate(4));
      });
    }
  });

  group('a window control', () {
    for (final (name, index) in [('minimise', 0), ('close', 1)]) {
      testWidgets('$name answers the pointer and a press', (tester) async {
        await pump(tester);
        final colors = tokens(tester).colors;
        final isClose = index == 1;
        final button = control(index);
        final glyph = glyphIn(button);
        void expectGlyph(Color color) => expect(
          glyph,
          isClose ? (paints..line(color: color)) : (paints..rect(color: color)),
        );

        expect(fill(tester, button)!.a, 0);
        expectGlyph(colors.fg);

        final pointer = await hoverOver(tester, button);
        expect(fill(tester, button), isClose ? colors.danger : colors.surface3);
        expectGlyph(isClose ? colors.onDanger : colors.fg);

        await pointer.down(tester.getCenter(button));
        await tester.pumpAndSettle();
        expect(
          fill(tester, button),
          isClose
              ? Color.lerp(colors.surface, colors.danger, 0.8)
              : colors.border,
        );
        expectGlyph(isClose ? colors.onDanger : colors.fg);
        await pointer.up();
        await tester.pumpAndSettle();
      });

      testWidgets('$name rings inside its edge under the keyboard', (
        tester,
      ) async {
        await pump(tester);
        for (var stop = 0; stop < 3 + index; stop++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pumpAndSettle();
        }

        expect(tester.getRect(focusRing()), tester.getRect(control(index)));
      });
    }

    // A golden is one still frame, so it cannot see a ripple.
    testWidgets('has no ripple', (tester) async {
      await pump(tester);

      final ink = tester.widget<InkWell>(
        find.descendant(of: close(), matching: find.byType(InkWell)),
      );
      expect(
        ink.overlayColor?.resolve({WidgetState.pressed}),
        Colors.transparent,
      );
    });

    // Both take the window off the screen, close to the tray, and the pointer
    // may never be seen to leave the button.
    for (final (name, index) in [('minimise', 0), ('close', 1)]) {
      for (final (how, leave) in <(String, void Function(_Window))>[
        ('loses the focus', (window) => window.front.set(false)),
        (
          'is hidden while behind another',
          (window) =>
              window
                ..front.set(false)
                ..seen.set(false),
        ),
      ]) {
        testWidgets('$name drops its hover once the window $how', (
          tester,
        ) async {
          await pump(tester);
          final window = _Window.of(tester);
          final button = control(index);
          final colors = tokens(tester).colors;
          final hovered = index == 1 ? colors.danger : colors.surface3;
          final pointer = await hoverOver(tester, button);
          expect(fill(tester, button), hovered);

          leave(window);
          await tester.pumpAndSettle();
          window
            ..seen.set(true)
            ..front.set(true);
          await tester.pumpAndSettle();

          expect(fill(tester, button)!.a, 0);
          expect(
            glyphIn(button),
            index == 1
                ? (paints..line(color: colors.fg))
                : (paints..rect(color: colors.fg)),
          );

          await pointer.moveBy(const Offset(1, 0));
          await tester.pumpAndSettle();

          expect(fill(tester, button), hovered);
        });
      }
    }

    testWidgets('is named and can be tapped', (tester) async {
      final semantics = tester.ensureSemantics();
      final log = await pump(tester);

      for (final label in ['Minimize', 'Close']) {
        final node = tester.getSemantics(find.bySemanticsLabel(label));
        final data = node.getSemanticsData();
        expect(data.flagsCollection.isButton, isTrue);
        expect(data.flagsCollection.isEnabled, Tristate.isTrue);
        tester.semantics.tap(find.semantics.byLabel(label));
      }
      expect(log, ['minimize', 'close']);
      semantics.dispose();
    });

    // Goldens are drawn at a pixel ratio of 1, so they cannot see where the
    // glyph falls on a denser screen.
    for (final (ratio, side) in [(1.0, 10.0), (1.25, 10.4), (1.5, 10.0)]) {
      testWidgets('draws its glyph in whole physical pixels at $ratio', (
        tester,
      ) async {
        await pump(tester);
        tester.view
          ..devicePixelRatio = ratio
          ..physicalSize = Size(simple * ratio, 200 * ratio);
        await tester.pumpAndSettle();

        final glyph = glyphIn(close());
        expect(tester.getSize(glyph).width, closeTo(side, 0.001));
        // The box is moved onto a whole physical pixel before anything draws.
        final origin = tester.getTopLeft(glyph) * ratio;
        expect(
          glyph,
          paints..translate(
            x: (origin.dx.roundToDouble() - origin.dx) / ratio,
            y: (origin.dy.roundToDouble() - origin.dy) / ratio,
          ),
        );
      });
    }
  });

  group('in a window behind another', () {
    Iterable<double> opacitiesAbove(WidgetTester tester, Finder finder) =>
        tester
            .widgetList<Opacity>(
              find.ancestor(of: finder, matching: find.byType(Opacity)),
            )
            .map((opacity) => opacity.opacity);

    double opacityOf(WidgetTester tester, Finder finder) => opacitiesAbove(
      tester,
      finder,
    ).fold(1, (product, opacity) => product * opacity);

    testWidgets('the content is half drawn', (tester) async {
      await pump(tester, inFront: false);
      final icons = tokens(tester).icons;

      expect(opacityOf(tester, find.byType(GlitchWordmark)), 0.5);
      expect(opacityOf(tester, find.byIcon(icons.add)), 0.5);
      expect(opacityOf(tester, find.byIcon(icons.notifications)), 0.5);
      expect(opacityOf(tester, glyphIn(close())), 0.5);
    });

    testWidgets('a button under the pointer is whole', (tester) async {
      await pump(tester, inFront: false);
      final icons = tokens(tester).icons;

      await hoverOver(tester, close());

      expect(opacityOf(tester, glyphIn(close())), 1);
      expect(opacityOf(tester, find.byIcon(icons.add)), 0.5);
    });

    testWidgets('a window in front draws it whole', (tester) async {
      await pump(tester);

      expect(opacityOf(tester, find.byType(GlitchWordmark)), 1);
      expect(opacityOf(tester, find.byIcon(tokens(tester).icons.add)), 1);
    });
  });

  testWidgets('under a dialog the app\'s buttons are dimmed and hold', (
    tester,
  ) async {
    final log = await pump(tester, held: true);
    final icons = tokens(tester).icons;

    for (final icon in [icons.add, icons.notifications]) {
      expect(
        tester
            .widgetList<Opacity>(
              find.ancestor(
                of: find.byIcon(icon),
                matching: find.byType(Opacity),
              ),
            )
            .map((opacity) => opacity.opacity),
        contains(0.4),
      );
      await tester.tap(find.byIcon(icon));
    }
    await tester.tap(close());

    expect(log, ['close']);
  });

  group('a drag', () {
    Future<List<String>> dragged(
      WidgetTester tester,
      Offset Function(WidgetTester tester) from,
    ) async {
      final log = await pump(tester);
      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(pointer.removePointer);
      await pointer.down(from(tester));
      await pointer.moveBy(const Offset(60, 20));
      await pointer.up();
      await tester.pumpAndSettle();
      return log;
    }

    for (final (name, from) in <(String, Offset Function(WidgetTester))>[
      ('the empty bar', (tester) => const Offset(10, 20)),
      (
        'the wordmark',
        (tester) => tester.getCenter(find.byType(GlitchWordmark)),
      ),
      (
        'the gap before minimise',
        (tester) => Offset(
          tester.getRect(find.byType(GlitchSurface).at(0)).left - 12,
          20,
        ),
      ),
    ]) {
      testWidgets('on $name moves the window', (tester) async {
        expect(await dragged(tester, from), ['drag']);
      });
    }

    testWidgets('on a control does not', (tester) async {
      final log = await dragged(
        tester,
        (tester) => tester.getCenter(find.byType(GlitchSurface).at(1)),
      );

      expect(log, isNot(contains('drag')));
    });
  });

  testWidgets('the header is surface with no line under it', (tester) async {
    for (final variant in [ThemeVariant.dark, ThemeVariant.lightNeutral]) {
      await pumpScreen(
        tester,
        const Align(
          alignment: Alignment.topCenter,
          child: GlitchTopBar(mode: ShellMode.desktopSimple),
        ),
        mode: ShellMode.desktopSimple,
        variant: variant,
      );

      expect(
        tester
            .widget<ColoredBox>(
              find
                  .descendant(
                    of: find.byType(GlitchTopBar),
                    matching: find.byType(ColoredBox),
                  )
                  .first,
            )
            .color,
        tokens(tester).colors.surface,
      );
    }
  });
}
