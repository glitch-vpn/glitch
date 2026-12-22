// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_colors.dart';
import 'package:glitch/core/theme/glitch_effects.dart';
import 'package:glitch/core/theme/glitch_metrics.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/measure_line_width.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_button_loader.dart';
import 'package:glitch/core/ui/glitch_button_look.dart';
import 'package:glitch/core/ui/glyph_slot.dart';

import '../../support/focus_ring.dart';
import '../../support/pump_screen.dart';

const _label = 'Add configuration';

BoxDecoration _decoration(WidgetTester tester) =>
    decorationOf(tester, GlitchButton);

GlitchEffects _effects(WidgetTester tester) =>
    tester.element(find.byType(GlitchButton)).tokens.effects;

bool _buttonHasFocus(WidgetTester tester) {
  final focused = FocusManager.instance.primaryFocus?.context;

  return focused != null &&
      find
          .descendant(
            of: find.byType(GlitchButton),
            matching: find.byElementPredicate((element) => element == focused),
          )
          .evaluate()
          .isNotEmpty;
}

BorderSide? _linkRule(WidgetTester tester, String text) =>
    (tester
                .widget<DecoratedBox>(
                  find.ancestor(
                    of: find.text(text),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration)
        .border
        ?.bottom;

void main() {
  setUpAll(loadAppFonts);

  const icons = AppIcons();
  final colors = GlitchColors.of(ThemeVariant.dark);

  /// [animated] runs the tickers, which the label's colour change needs to land;
  /// the fills a test reads are laid out whether or not they run.
  Future<void> pump(
    WidgetTester tester,
    GlitchButton button, {
    bool animated = false,
  }) => pumpScreen(
    tester,
    Center(child: button),
    size: const Size(393, 200),
    tickersEnabled: animated,
  );

  Future<TestGesture> press(WidgetTester tester) async {
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(GlitchButton)),
    );
    await tester.pumpAndSettle();
    return gesture;
  }

  group('the primary button', () {
    testWidgets('widens its aberration on hover and narrows it on press', (
      tester,
    ) async {
      await pump(tester, GlitchButton.primary(label: _label, onPressed: () {}));
      expect(_decoration(tester).color, colors.bg);
      expect(_decoration(tester).boxShadow, _effects(tester).buttonPrimary);

      await hoverOver(tester, find.byType(GlitchButton));
      expect(_decoration(tester).color, colors.surface2);
      expect(
        _decoration(tester).boxShadow,
        _effects(tester).buttonPrimaryHovered,
      );

      final gesture = await press(tester);
      expect(_decoration(tester).color, colors.bg);
      expect(
        _decoration(tester).boxShadow,
        _effects(tester).buttonPrimaryPressed,
      );

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('the secondary button', () {
    testWidgets('picked wears the picked green in every state, nothing outside '
        'its box', (tester) async {
      await pump(
        tester,
        GlitchButton.secondary(label: _label, picked: true, onPressed: () {}),
        animated: true,
      );

      void expectPicked() {
        final decoration = _decoration(tester);
        expect(decoration.color, colors.accentBgGreen);
        expect(decoration.border!.top.color, colors.accentGreen);
        expect(decoration.boxShadow, anyOf(isNull, isEmpty));
        expect(
          tester.widget<Text>(find.text(_label)).style!.color,
          colors.accentGreen,
        );
      }

      expectPicked();
      for (final state in GlitchButtonState.values.where(
        (state) => state != GlitchButtonState.disabled,
      )) {
        expect(
          GlitchButtonLook.of(
            GlitchButtonType.secondary,
            state,
            colors: colors,
            effects: _effects(tester),
            picked: true,
          ).outline,
          isEmpty,
        );
      }

      await hoverOver(tester, find.byType(GlitchButton));
      expectPicked();

      final gesture = await press(tester);
      expectPicked();
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('outlines hover in four accents and dims its label on press', (
      tester,
    ) async {
      await pump(
        tester,
        GlitchButton.secondary(label: _label, onPressed: () {}),
        animated: true,
      );
      expect(_decoration(tester).border!.top.color, colors.border);

      await hoverOver(tester, find.byType(GlitchButton));
      expect(_decoration(tester).color, colors.surface);
      expect(_decoration(tester).boxShadow, anyOf(isNull, isEmpty));
      expect(
        GlitchButtonLook.of(
          GlitchButtonType.secondary,
          GlitchButtonState.hover,
          colors: colors,
          effects: _effects(tester),
        ).outline,
        _effects(tester).buttonSecondaryHovered,
      );

      final gesture = await press(tester);
      expect(_decoration(tester).color, colors.surface2);
      expect(
        tester.widget<Text>(find.text(_label)).style!.color,
        colors.mutedFg,
      );

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('the danger button', () {
    testWidgets('fills with the danger colour on hover and press', (
      tester,
    ) async {
      await pump(
        tester,
        GlitchButton.danger(label: _label, onPressed: () {}),
        animated: true,
      );
      expect(_decoration(tester).color, colors.surface);
      expect(
        tester.widget<Text>(find.text(_label)).style!.color,
        colors.accentPinkFg,
      );

      await hoverOver(tester, find.byType(GlitchButton));
      expect(_decoration(tester).color, colors.danger);
      expect(
        tester.widget<Text>(find.text(_label)).style!.color,
        colors.onDanger,
      );

      final gesture = await press(tester);
      expect(_decoration(tester).color, colors.danger);
      expect(
        tester.widget<Text>(find.text(_label)).style!.color,
        colors.onDanger,
      );

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('rings the press 2px in bg and keeps its text light on a '
        'light theme', (tester) async {
      final light = GlitchColors.of(ThemeVariant.lightNeutral);
      await pumpScreen(
        tester,
        Center(child: GlitchButton.danger(label: _label, onPressed: () {})),
        size: const Size(393, 200),
        variant: ThemeVariant.lightNeutral,
        tickersEnabled: true,
      );
      final container = find.descendant(
        of: find.byType(GlitchButton),
        matching: find.byType(AnimatedContainer),
      );
      BoxDecoration? ring() =>
          tester.widget<AnimatedContainer>(container.first).foregroundDecoration
              as BoxDecoration?;
      expect(ring(), isNull);

      final gesture = await press(tester);
      final border = ring()!.border!.top;
      expect(border.color, light.bg);
      expect(border.width, 2);
      expect(
        tester.widget<Text>(find.text(_label)).style!.color,
        light.onDanger,
      );

      await gesture.up();
      await tester.pumpAndSettle();
    });
  });

  group('the icon button', () {
    testWidgets('is ghost: no fill or ring until the pointer is on it', (
      tester,
    ) async {
      await pump(
        tester,
        GlitchButton.icon(
          icon: icons.refresh,
          semanticLabel: 'Update',
          onPressed: () {},
        ),
      );
      expect(_decoration(tester).color!.a, 0);
      expect(_decoration(tester).border, isNull);

      await hoverOver(tester, find.byType(GlitchButton));
      expect(_decoration(tester).color, colors.surface2);
      expect(_decoration(tester).border, isNull);

      final gesture = await press(tester);
      expect(_decoration(tester).color, colors.surface3);
      expect(_decoration(tester).border, isNull);

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('tonal is a plate that climbs surface2, surface3, border', (
      tester,
    ) async {
      await pump(
        tester,
        GlitchButton.icon(
          icon: icons.close,
          semanticLabel: 'Close',
          tonal: true,
          onPressed: () {},
        ),
      );
      expect(_decoration(tester).color, colors.surface2);
      expect(_decoration(tester).border, isNull);

      await hoverOver(tester, find.byType(GlitchButton));
      expect(_decoration(tester).color, colors.surface3);

      final gesture = await press(tester);
      expect(_decoration(tester).color, colors.border);

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('a removing one keeps its danger glyph over the ladder', (
      tester,
    ) async {
      await pump(
        tester,
        GlitchButton.icon(
          icon: icons.delete,
          semanticLabel: 'Delete',
          dense: true,
          danger: true,
          onPressed: () {},
        ),
        animated: true,
      );
      expect(
        tester.widget<Icon>(find.byIcon(icons.delete)).color,
        colors.dangerFg,
      );
      expect(_decoration(tester).color!.a, 0);
      expect(_decoration(tester).border, isNull);

      await hoverOver(tester, find.byType(GlitchButton));
      await tester.pumpAndSettle();
      expect(_decoration(tester).color, colors.surface2);
      expect(
        tester.widget<Icon>(find.byIcon(icons.delete)).color,
        colors.dangerFg,
      );

      final gesture = await press(tester);
      await tester.pumpAndSettle();
      expect(_decoration(tester).color, colors.surface3);

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('draws a dense one with a 12 glyph in the 24 box', (
      tester,
    ) async {
      await pump(
        tester,
        GlitchButton.icon(
          icon: icons.close,
          semanticLabel: 'Remove',
          dense: true,
          glyphSize: GlitchButton.denseGlyphSize,
          onPressed: () {},
        ),
      );

      final metrics = tester.element(find.byType(GlitchButton)).tokens.metrics;
      expect(
        tester.getSize(find.byType(GlitchButton)),
        Size.square(metrics.iconButtonDense),
      );
      expect(
        tester.widget<Icon>(find.byIcon(icons.close)).size,
        metrics.icon(GlitchButton.denseGlyphSize),
      );
    });
  });

  group('the dismiss', () {
    GlitchButton dismiss({VoidCallback? onPressed}) => GlitchButton.dismiss(
      icon: icons.close,
      semanticLabel: 'Remove',
      onPressed: onPressed,
    );

    final dismissBox = find.descendant(
      of: find.byType(GlitchButton),
      matching: find.byType(AnimatedContainer),
    );

    Future<void> pumpIn(
      WidgetTester tester, {
      ShellMode mode = ShellMode.mobile,
      VoidCallback? onPressed,
    }) => pumpScreen(
      tester,
      Center(child: dismiss(onPressed: onPressed)),
      mode: mode,
      tickersEnabled: true,
    );

    testWidgets('is a 24 control in a 32 slot on the phone', (tester) async {
      await pumpIn(tester, onPressed: () {});

      expect(tester.getSize(find.byType(GlitchButton)), const Size.square(32));
      expect(tester.getSize(dismissBox), const Size.square(24));
    });

    testWidgets('takes the desktop icon-btn as its slot on the desktop', (
      tester,
    ) async {
      await pumpIn(tester, mode: ShellMode.desktopSimple, onPressed: () {});

      expect(tester.getSize(find.byType(GlitchButton)), const Size.square(28));
      expect(tester.getSize(dismissBox), const Size.square(24));
    });

    testWidgets('is ghost: no fill at rest, surface2 on hover, surface3 '
        'pressed', (tester) async {
      await pumpIn(tester, onPressed: () {});

      expect(_decoration(tester).color, colors.surface2.withAlpha(0));

      await hoverOver(tester, find.byType(GlitchButton));
      expect(_decoration(tester).color, colors.surface2);

      final gesture = await press(tester);
      expect(_decoration(tester).color, colors.surface3);
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('calls back, with a 12 glyph in muted-fg', (tester) async {
      var taps = 0;
      await pumpIn(tester, onPressed: () => taps++);

      await tester.tap(find.byType(GlitchButton));
      expect(taps, 1);
      final icon = tester.widget<Icon>(find.byType(Icon));
      expect(icon.color, colors.mutedFg);
      expect(icon.size, GlitchTokens.of(ThemeVariant.dark).metrics.iconXs);
    });
  });

  group('the icon button hit area', () {
    Future<void> pumpIn(
      WidgetTester tester,
      GlitchButton button, {
      required ShellMode mode,
    }) => pumpScreen(
      tester,
      Center(child: button),
      mode: mode,
      tickersEnabled: true,
    );

    testWidgets('is 48 on the phone round a 32 button', (tester) async {
      var taps = 0;
      await pumpIn(
        tester,
        GlitchButton.icon(
          icon: icons.copy,
          semanticLabel: 'Copy',
          onPressed: () => taps++,
        ),
        mode: ShellMode.mobile,
      );
      final box = tester.getRect(find.byType(GlitchButton));
      expect(box.size, const Size.square(32));

      await tester.tapAt(box.center + const Offset(22, 0));
      await tester.tapAt(box.center + const Offset(0, -22));
      expect(taps, 2);

      await tester.tapAt(box.center + const Offset(26, 0));
      expect(taps, 2);
    });

    testWidgets('reaches a dense dismiss to 48 as well', (tester) async {
      var taps = 0;
      await pumpIn(
        tester,
        GlitchButton.dismiss(
          icon: icons.close,
          semanticLabel: 'Remove',
          onPressed: () => taps++,
        ),
        mode: ShellMode.mobile,
      );
      final slot = tester.getRect(find.byType(GlitchButton));

      await tester.tapAt(slot.center + const Offset(0, 22));
      expect(taps, 1);
    });

    testWidgets('stays 28 on the desktop', (tester) async {
      var taps = 0;
      await pumpIn(
        tester,
        GlitchButton.icon(
          icon: icons.copy,
          semanticLabel: 'Copy',
          onPressed: () => taps++,
        ),
        mode: ShellMode.desktopSimple,
      );
      final box = tester.getRect(find.byType(GlitchButton));

      await tester.tapAt(box.center + const Offset(18, 0));
      expect(taps, 0);
    });
  });

  group('the link', () {
    testWidgets('turns from accent to foreground on hover, muted on press', (
      tester,
    ) async {
      Color? textColor() => tester.widget<Text>(find.text(_label)).style!.color;

      await pump(
        tester,
        GlitchButton.link(label: _label, onPressed: () {}),
        animated: true,
      );
      expect(textColor(), colors.accentBlue);

      await hoverOver(tester, find.byType(GlitchButton));
      expect(textColor(), colors.fg);

      final gesture = await press(tester);
      expect(textColor(), colors.mutedFg);

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('rules its text 1px and sets a leading icon 12 beside it', (
      tester,
    ) async {
      await pump(
        tester,
        GlitchButton.link(label: _label, icon: icons.refresh, onPressed: () {}),
      );

      expect(_linkRule(tester, _label)!.width, 1);
      final metrics = tester.element(find.byType(GlitchButton)).tokens.metrics;
      expect(
        tester.widget<Icon>(find.byIcon(icons.refresh)).size,
        metrics.icon(GlitchButton.linkIconSize),
      );
      final slot = find.ancestor(
        of: find.byIcon(icons.refresh),
        matching: find.byType(GlyphSlot),
      );
      expect(
        tester.getSize(slot),
        Size.square(GlitchButton.linkIconSize * metrics.scale),
      );
      expect(
        tester.getTopLeft(find.text(_label)).dx - tester.getTopRight(slot).dx,
        metrics.spacing2xs,
      );
    });

    testWidgets('ends an external one in the arrow and an internal one in '
        'none', (tester) async {
      await pump(
        tester,
        GlitchButton.link(label: _label, external: true, onPressed: () {}),
      );
      expect(find.byIcon(icons.externalLink), findsOneWidget);

      await pump(tester, GlitchButton.link(label: _label, onPressed: () {}));
      expect(find.byIcon(icons.externalLink), findsNothing);
    });
  });

  group('a disabled button', () {
    testWidgets('holds its calm look, dims, and ignores a tap', (tester) async {
      await pump(tester, GlitchButton.primary(label: _label, onPressed: null));

      expect(_decoration(tester).color, colors.bg);
      await hoverOver(tester, find.byType(GlitchButton));
      expect(_decoration(tester).color, colors.bg);

      final opacity = tester.widget<Opacity>(
        find.descendant(
          of: find.byType(GlitchButton),
          matching: find.byType(Opacity),
        ),
      );
      expect(opacity.opacity, GlitchMetrics.disabledOpacity);
      expect(
        tester.widget<Text>(find.text(_label)).style!.color,
        colors.mutedFg,
      );
    });
  });

  group('a loading button', () {
    testWidgets('keeps its width, shows the loader and stops answering', (
      tester,
    ) async {
      var taps = 0;
      await pump(tester, GlitchButton.primary(label: _label, onPressed: () {}));
      final calmWidth = tester.getSize(find.byType(GlitchButton)).width;

      await pump(
        tester,
        GlitchButton.primary(
          label: _label,
          loading: true,
          onPressed: () => taps++,
        ),
      );

      expect(find.byType(GlitchButtonLoader), findsOneWidget);
      expect(tester.getSize(find.byType(GlitchButton)).width, calmWidth);

      await tester.tap(find.byType(GlitchButton));
      await tester.pump();
      expect(taps, 0);
    });

    testWidgets('a loading link keeps its underline on the mark', (
      tester,
    ) async {
      await pump(
        tester,
        GlitchButton.link(label: _label, loading: true, onPressed: () {}),
      );

      expect(_linkRule(tester, GlitchButton.loadingLinkMark), isNotNull);
    });

    testWidgets('draws three bars in a square button and four in the rest', (
      tester,
    ) async {
      await pump(
        tester,
        GlitchButton.icon(
          icon: icons.refresh,
          semanticLabel: 'Update',
          loading: true,
          onPressed: () {},
        ),
      );
      expect(
        tester.widget<GlitchButtonLoader>(find.byType(GlitchButtonLoader)).bars,
        GlitchButtonLoader.squareBarCount,
      );

      await pump(
        tester,
        GlitchButton.secondary(label: _label, loading: true, onPressed: () {}),
      );
      expect(
        tester.widget<GlitchButtonLoader>(find.byType(GlitchButtonLoader)).bars,
        GlitchButtonLoader.fullBarCount,
      );
    });
  });

  group('the sizes', () {
    for (final (name, mode, density) in [
      ('phone', ShellMode.mobile, GlitchDensity.touch),
      ('desktop', ShellMode.desktopSimple, GlitchDensity.desktop),
    ]) {
      testWidgets('are the $name block of the metrics', (tester) async {
        final metrics = GlitchMetrics(density: density);
        final keys = <Key, double>{
          const Key('primary'): metrics.control,
          const Key('compact'): metrics.controlCompact,
          const Key('secondary-icon'): metrics.control,
          const Key('icon-btn'): metrics.iconButton,
          const Key('link'): GlitchButton.linkHeight * metrics.scale,
        };

        await pumpScreen(
          tester,
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GlitchButton.primary(
                  key: const Key('primary'),
                  label: _label,
                  icon: icons.add,
                  onPressed: () {},
                ),
                GlitchButton.secondary(
                  key: const Key('compact'),
                  label: _label,
                  size: GlitchButtonSize.compact,
                  onPressed: () {},
                ),
                GlitchButton.secondaryIcon(
                  key: const Key('secondary-icon'),
                  icon: icons.scanQr,
                  semanticLabel: 'Scan',
                  onPressed: () {},
                ),
                GlitchButton.icon(
                  key: const Key('icon-btn'),
                  icon: icons.close,
                  semanticLabel: 'Close',
                  onPressed: () {},
                ),
                GlitchButton.link(
                  key: const Key('link'),
                  label: _label,
                  onPressed: () {},
                ),
              ],
            ),
          ),
          mode: mode,
          size: const Size(393, 400),
        );

        for (final MapEntry(:key, :value) in keys.entries) {
          expect(tester.getSize(find.byKey(key)).height, value, reason: '$key');
        }
        expect(
          tester.getSize(find.byKey(const Key('secondary-icon'))).width,
          metrics.control,
        );
        expect(
          tester.getSize(find.byKey(const Key('icon-btn'))).width,
          metrics.iconButton,
        );
      });
    }

    testWidgets('a block label takes a second line, 4 clear of the edge, and '
        'its glyph stays beside it', (tester) async {
      await pumpScreen(
        tester,
        Material(
          child: Center(
            child: SizedBox(
              width: 120,
              child: GlitchButton.secondary(
                label: _label,
                icon: icons.add,
                block: true,
                onPressed: () {},
              ),
            ),
          ),
        ),
      );

      final label = tester.getRect(find.text(_label));
      final context = tester.element(find.byType(GlitchButton));
      final line = lineHeightOf(context, context.tokens.typography.label);
      expect(
        tester.getSize(find.byType(GlitchButton)).height,
        2 * line + 2 * context.tokens.metrics.spacing2xs,
      );
      expect(label.height, 2 * line);
      expect(
        label.left - tester.getRect(find.byType(GlyphSlot)).right,
        tester.element(find.byType(GlitchButton)).tokens.metrics.spacingXs,
      );
    });

    testWidgets('large text grows a button and the square beside it alike', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(
        tester,
        Material(
          child: Row(
            children: [
              GlitchButton.secondary(label: 'Paste', onPressed: () {}),
              GlitchButton.secondaryIcon(
                icon: icons.scanQr,
                semanticLabel: 'Scan',
                onPressed: () {},
              ),
            ],
          ),
        ),
      );

      final buttons = find.byType(GlitchButton);
      final context = tester.element(buttons.first);
      final height =
          lineHeightOf(context, context.tokens.typography.label) +
          2 * context.tokens.metrics.spacing2xs;
      expect(tester.getSize(buttons.first).height, height);
      expect(tester.getSize(buttons.last), Size.square(height));
    });

    testWidgets('a block button takes the width it is given', (tester) async {
      await pumpScreen(
        tester,
        Center(
          child: GlitchButton.secondary(
            label: _label,
            block: true,
            onPressed: () {},
          ),
        ),
        size: const Size(393, 200),
      );

      expect(tester.getSize(find.byType(GlitchButton)).width, 393);
    });
  });

  group('the copy confirmation', () {
    testWidgets('swaps the icon for a green check for a second and keeps the '
        'label', (tester) async {
      var copies = 0;
      await pump(
        tester,
        GlitchButton.secondary(
          label: _label,
          icon: icons.copy,
          confirmsCopy: true,
          onPressed: () => copies++,
        ),
      );
      expect(find.byIcon(icons.copy), findsOneWidget);

      await tester.tap(find.byType(GlitchButton));
      await tester.pump();

      expect(copies, 1);
      expect(find.byIcon(icons.copy), findsNothing);
      final check = tester.widget<Icon>(find.byIcon(icons.check));
      expect(check.color, colors.accentGreen);
      expect(find.text(_label), findsOneWidget);

      await tester.pump(GlitchButton.copiedDuration);
      await tester.pumpAndSettle();
      expect(find.byIcon(icons.copy), findsOneWidget);
      expect(find.byIcon(icons.check), findsNothing);
    });
  });

  group('focus', () {
    Finder ring() => focusRing(within: find.byType(GlitchButton));

    testWidgets('rings a button the keyboard reached', (tester) async {
      await pump(tester, GlitchButton.primary(label: _label, onPressed: () {}));
      expect(ring(), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(ring(), findsOneWidget);
    });

    testWidgets('leaves a clicked button unringed', (tester) async {
      await pump(tester, GlitchButton.primary(label: _label, onPressed: () {}));

      await tester.tap(find.byType(GlitchButton));
      await tester.pumpAndSettle();

      expect(ring(), findsNothing);
    });

    testWidgets('a loading button keeps the focus it had', (tester) async {
      final loading = ValueNotifier(false);
      addTearDown(loading.dispose);

      await pumpScreen(
        tester,
        Center(
          child: ValueListenableBuilder(
            valueListenable: loading,
            builder:
                (context, value, _) => GlitchButton.primary(
                  label: _label,
                  loading: value,
                  onPressed: () {},
                ),
          ),
        ),
        size: const Size(393, 200),
      );

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      expect(_buttonHasFocus(tester), isTrue);

      loading.value = true;
      await tester.pumpAndSettle();
      expect(_buttonHasFocus(tester), isTrue);
      expect(ring(), findsOneWidget);

      loading.value = false;
      await tester.pumpAndSettle();
      expect(_buttonHasFocus(tester), isTrue);
    });
  });

  testWidgets('the fills are the whole of the feedback', (tester) async {
    await pump(tester, GlitchButton.primary(label: _label, onPressed: () {}));

    final ink = tester.widget<InkWell>(
      find.descendant(
        of: find.byType(GlitchButton),
        matching: find.byType(InkWell),
      ),
    );
    expect(
      ink.overlayColor?.resolve(const {WidgetState.hovered}),
      Colors.transparent,
    );
    expect(
      ink.overlayColor?.resolve(const {WidgetState.pressed}),
      Colors.transparent,
    );
  });

  group('the toggle', () {
    // The pointer and focus changes of the glyph's colour fade, which needs
    // live tickers to land.
    Future<void> pumpToggle(
      WidgetTester tester, {
      required bool on,
      bool lit = false,
      VoidCallback? onPressed,
    }) => pump(
      tester,
      GlitchButton.toggle(
        on: on,
        onIcon: icons.favourite,
        offIcon: icons.favouriteOutline,
        lit: lit,
        dense: true,
        semanticLabel: 'Favourite',
        onPressed: onPressed ?? () {},
      ),
      animated: true,
    );

    Color glyphColor(WidgetTester tester, IconData icon) =>
        tester.widget<Icon>(find.byIcon(icon)).color!;

    testWidgets('draws the position as the glyph: outline off, filled on', (
      tester,
    ) async {
      await pumpToggle(tester, on: false);
      expect(find.byIcon(icons.favouriteOutline), findsOneWidget);
      expect(find.byIcon(icons.favourite), findsNothing);

      await pumpToggle(tester, on: true);
      expect(find.byIcon(icons.favourite), findsOneWidget);
      expect(find.byIcon(icons.favouriteOutline), findsNothing);
    });

    testWidgets('rests in muted-fg when off and in fg when on', (tester) async {
      await pumpToggle(tester, on: false);
      expect(glyphColor(tester, icons.favouriteOutline), colors.mutedFg);

      await pumpToggle(tester, on: true);
      expect(glyphColor(tester, icons.favourite), colors.fg);
    });

    testWidgets('steps up to fg when off and its row is lit', (tester) async {
      await pumpToggle(tester, on: false, lit: true);

      expect(glyphColor(tester, icons.favouriteOutline), colors.fg);
    });

    testWidgets('steps up to fg under the pointer on the button', (
      tester,
    ) async {
      await pumpToggle(tester, on: false);
      await hoverOver(tester, find.byType(GlitchButton));

      expect(glyphColor(tester, icons.favouriteOutline), colors.fg);
    });

    testWidgets('steps up to fg in the keyboard focus of the button', (
      tester,
    ) async {
      await pumpToggle(tester, on: false);
      expect(glyphColor(tester, icons.favouriteOutline), colors.mutedFg);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();

      expect(glyphColor(tester, icons.favouriteOutline), colors.fg);
    });

    testWidgets('calls back on a press', (tester) async {
      var presses = 0;
      await pumpToggle(tester, on: false, onPressed: () => presses++);

      await tester.tap(find.byType(GlitchButton));
      await tester.pump();

      expect(presses, 1);
    });
  });
}
