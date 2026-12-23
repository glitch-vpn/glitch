// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/layout/container_regions.dart';
import '../../core/layout/shell_mode.dart';
import '../../core/theme/glitch_metrics.dart';
import '../../core/theme/glitch_motion.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch_button.dart';
import '../../core/ui/glitch_inbox_card.dart';
import '../../core/ui/glitch_interaction.dart';
import '../../core/ui/glitch_surface.dart';
import '../../i18n/translations.g.dart';
import '../window_seen.dart';
import 'glitch_wordmark.dart';

/// K1's header. On the desktop shells it is the window's own: the window has no
/// system frame, so the bar carries its controls and moves the window from
/// everywhere else. A dialog leaves the desktop's bar outside its scrim: the
/// app's actions are held while it is open and the window's own stay live.
class GlitchTopBar extends StatelessWidget {
  const GlitchTopBar({
    required this.mode,
    this.hasRail = true,
    this.onAdd,
    this.onScanQr,
    this.onNotifications,
    this.unreadNotifications = false,
    this.onDragWindow,
    this.onMinimize,
    this.onClose,
    super.key,
  });

  /// K1's phone header below the status bar: 32 icon buttons with 4 above and
  /// below.
  static const mobileHeight = 56.0;

  /// The desktop's minimise and close, Windows' own in form: as tall as the
  /// header and flush with the window's corner.
  static const windowControlWidth = 46.0;

  /// The phone's Logo Text sits in a box as tall as the bar with 4 around it.
  static const logoInset = 4.0;

  final ShellMode mode;

  /// The desktop's rail stands under the bar, which moves the middle of the
  /// page right by half of it. The first run has none (K44).
  final bool hasRail;
  final VoidCallback? onAdd;
  final VoidCallback? onScanQr;
  final VoidCallback? onNotifications;

  final bool unreadNotifications;
  final VoidCallback? onDragWindow;
  final VoidCallback? onMinimize;
  final VoidCallback? onClose;

  /// The bar's height, already scaled: `--win-header` on the desktop.
  static double heightFor(ShellMode mode, GlitchMetrics metrics) =>
      mode.isDesktopScope ? metrics.windowHeader : mobileHeight * metrics.scale;

  @override
  Widget build(BuildContext context) => ContainerOpenBuilder(
    kind: ContainerKind.dialog,
    builder:
        (context, held) =>
            mode.isDesktopScope
                ? _WindowHeader(this, held: held)
                : _PhoneHeader(this, held: held),
  );
}

class _PhoneHeader extends StatelessWidget {
  const _PhoneHeader(this.bar, {required this.held});

  final GlitchTopBar bar;

  /// A dialog is open over the window.
  final bool held;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;

    final actions = [
      GlitchButton.icon(
        icon: tokens.icons.add,
        semanticLabel: context.t.accessibility.add,
        onPressed: held ? null : bar.onAdd,
      ),
      GlitchButton.icon(
        icon: tokens.icons.scanQr,
        semanticLabel: context.t.accessibility.scanQr,
        onPressed: held ? null : bar.onScanQr,
      ),
      HeaderBell(
        unread: bar.unreadNotifications,
        onPressed: held ? null : bar.onNotifications,
      ),
    ];

    // The phone's row stops above its rule, which a `DecoratedBox` paints
    // without insetting it.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.surface,
        border: Border(
          bottom: BorderSide(color: tokens.colors.border, width: scale),
        ),
      ),
      child: Container(
        height: GlitchTopBar.heightFor(bar.mode, metrics),
        padding: EdgeInsets.only(bottom: scale),
        child: Row(
          children: [
            Expanded(
              child: Container(
                alignment: Alignment.centerLeft,
                padding: EdgeInsets.only(
                  left: metrics.spacingMd + GlitchTopBar.logoInset * scale,
                ),
                child: const GlitchWordmark(),
              ),
            ),
            for (final (index, action) in actions.indexed) ...[
              if (index > 0) SizedBox(width: metrics.spacingMd),
              action,
            ],
            SizedBox(width: metrics.spacingMd),
          ],
        ),
      ),
    );
  }
}

/// The wordmark over the middle of the page, and at the end, from the corner,
/// close and minimise, then the app's notifications and add. The desktop's
/// header is one surface with the rail and the content's panel stands off it
/// (K2), so no line runs under it.
class _WindowHeader extends ConsumerWidget {
  const _WindowHeader(this.bar, {required this.held});

  final GlitchTopBar bar;

  /// A dialog is open over the window.
  final bool held;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final behind = !ref.watch(windowInFrontProvider);
    final seen = ref.watch(windowSeenProvider);
    Widget fading(Widget Function(bool pointerOn) button) =>
        _WindowHeaderButton(behind: behind, seen: seen, builder: button);

    final buttons =
        2 * GlitchTopBar.windowControlWidth * metrics.scale +
        metrics.spacingLg +
        2 * metrics.iconButton +
        metrics.spacingXs;

    return ColoredBox(
      color: tokens.colors.surface,
      child: SizedBox(
        height: metrics.windowHeader,
        child: Stack(
          children: [
            Positioned.fill(child: _DragArea(onDrag: bar.onDragWindow)),
            Positioned.fill(
              // The word drags the window with the bar under it.
              child: IgnorePointer(
                child: CustomSingleChildLayout(
                  delegate: _OverThePage(
                    rail: bar.hasRail ? metrics.rail : 0,
                    clearOfRight: buttons + metrics.spacingLg,
                  ),
                  child: Opacity(
                    opacity: behind ? GlitchMetrics.inactiveWindowOpacity : 1,
                    child: const GlitchWordmark(),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  fading(
                    (_) => GlitchButton.windowHeader(
                      icon: tokens.icons.add,
                      semanticLabel: context.t.accessibility.add,
                      onPressed: held ? null : bar.onAdd,
                    ),
                  ),
                  SizedBox(width: metrics.spacingXs),
                  fading(
                    (_) => HeaderBell(
                      inWindowHeader: true,
                      unread: bar.unreadNotifications,
                      onPressed: held ? null : bar.onNotifications,
                    ),
                  ),
                  SizedBox(width: metrics.spacingLg),
                  fading(
                    (pointerOn) => _WindowControl(
                      sign: _WindowSign.minimize,
                      label: context.t.accessibility.minimize,
                      pointerOn: pointerOn,
                      onPressed: bar.onMinimize,
                    ),
                  ),
                  fading(
                    (pointerOn) => _WindowControl(
                      sign: _WindowSign.close,
                      label: context.t.accessibility.close,
                      pointerOn: pointerOn,
                      onPressed: bar.onClose,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Puts the wordmark over the middle of the page, right of the [rail], but never
/// nearer to the window's right edge than [clearOfRight], which keeps it off
/// add in a narrow window at a large interface scale.
class _OverThePage extends SingleChildLayoutDelegate {
  const _OverThePage({required this.rail, required this.clearOfRight});

  final double rail;
  final double clearOfRight;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    math.min(
      (size.width + rail - childSize.width) / 2,
      size.width - clearOfRight - childSize.width,
    ),
    (size.height - childSize.height) / 2,
  );

  @override
  bool shouldRelayout(_OverThePage oldDelegate) =>
      oldDelegate.rail != rail || oldDelegate.clearOfRight != clearOfRight;
}

/// A button of the window's header, which a window behind another draws faded,
/// as Windows does, and whole while the pointer is on it.
///
/// The pointer is off it once the window loses the focus or leaves the screen,
/// until it moves again: a window hidden to the tray may never be told that the
/// pointer left.
class _WindowHeaderButton extends StatefulWidget {
  const _WindowHeaderButton({
    required this.behind,
    required this.seen,
    required this.builder,
  });

  final bool behind;
  final bool seen;
  final Widget Function(bool pointerOn) builder;

  @override
  State<_WindowHeaderButton> createState() => _WindowHeaderButtonState();
}

class _WindowHeaderButtonState extends State<_WindowHeaderButton> {
  bool _pointerOn = false;

  @override
  void didUpdateWidget(_WindowHeaderButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if ((widget.behind && !oldWidget.behind) ||
        (!widget.seen && oldWidget.seen)) {
      _pointerOn = false;
    }
  }

  void _setPointerOn(bool value) {
    if (_pointerOn != value) setState(() => _pointerOn = value);
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
    onEnter: (_) => _setPointerOn(true),
    onHover: (_) => _setPointerOn(true),
    onExit: (_) => _setPointerOn(false),
    child: Opacity(
      opacity:
          widget.behind && !_pointerOn
              ? GlitchMetrics.inactiveWindowOpacity
              : 1,
      child: widget.builder(_pointerOn),
    ),
  );
}

/// K1's bell: a ghost icon button, or the window header's where [inWindowHeader]
/// says, with an 8 `accent-pink` dot ringed 2 in the header's `surface` at the
/// glyph's top right corner while something is unread. [ground] is the fill
/// behind the bell that the dot's ring takes: the header's `surface`, or the
/// tablet band's `bg`.
class HeaderBell extends StatelessWidget {
  const HeaderBell({
    required this.unread,
    required this.onPressed,
    this.ground,
    this.inWindowHeader = false,
    super.key,
  });

  final Color? ground;
  final bool inWindowHeader;

  static const _ringWidth = 2.0;

  final bool unread;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final inset =
        (metrics.iconButton - GlitchButton.iconSize * scale) / 2 -
        2 * _ringWidth * scale;

    return Stack(
      children: [
        if (inWindowHeader)
          GlitchButton.windowHeader(
            icon: tokens.icons.notifications,
            semanticLabel: context.t.accessibility.notifications,
            onPressed: onPressed,
          )
        else
          GlitchButton.icon(
            icon: tokens.icons.notifications,
            semanticLabel: context.t.accessibility.notifications,
            onPressed: onPressed,
          ),
        if (unread)
          Positioned(
            top: inset,
            right: inset,
            child: IgnorePointer(
              child: Opacity(
                opacity: onPressed == null ? GlitchMetrics.disabledOpacity : 1,
                child: Container(
                  padding: EdgeInsets.all(_ringWidth * scale),
                  decoration: BoxDecoration(
                    color: ground ?? tokens.colors.surface,
                    shape: BoxShape.circle,
                  ),
                  child: Container(
                    width: GlitchInboxCard.dotSize * scale,
                    height: GlitchInboxCard.dotSize * scale,
                    decoration: BoxDecoration(
                      color: tokens.colors.accentPink,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The empty part of the window's header. A double click is left alone: it would
/// maximise the window.
class _DragArea extends StatelessWidget {
  const _DragArea({required this.onDrag});

  final VoidCallback? onDrag;

  @override
  Widget build(BuildContext context) => switch (onDrag) {
    null => const SizedBox.shrink(),
    final drag => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanStart: (_) => drag(),
    ),
  };
}

enum _WindowSign { minimize, close }

/// Minimise or close (K1): a bare cell of the window's own shape, flush with the
/// header, with the system's sign and no ripple. The pointer turns close to
/// `danger`, as every Windows program does.
class _WindowControl extends StatelessWidget {
  const _WindowControl({
    required this.sign,
    required this.label,
    required this.pointerOn,
    required this.onPressed,
  });

  /// How much of `danger` over `surface` a pressed close keeps.
  static const _pressedDanger = 0.8;

  final _WindowSign sign;
  final String label;
  final bool pointerOn;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final (hovered, pressed, litGlyph) = switch (sign) {
      _WindowSign.minimize => (colors.surface3, colors.border, colors.fg),
      _WindowSign.close => (
        colors.danger,
        Color.lerp(colors.surface, colors.danger, _pressedDanger)!,
        colors.onDanger,
      ),
    };

    final rest = hovered.withValues(alpha: 0);

    return Semantics(
      button: true,
      label: label,
      enabled: onPressed != null,
      child: SizedBox(
        width: GlitchTopBar.windowControlWidth * metrics.scale,
        height: metrics.windowHeader,
        child: GlitchSurface(
          calm: rest,
          // The surface keeps its own hover, which the window's leaving does
          // not end.
          hovered: pointerOn ? hovered : rest,
          pressed: pressed,
          onTap: onPressed,
          decoration: (fill, _) => BoxDecoration(color: fill),
          child: Builder(
            builder: (context) {
              final interaction = GlitchInteraction.of(context);
              final lit =
                  (pointerOn && interaction.hovered) || interaction.pressed;
              return Center(
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: lit ? litGlyph : colors.fg),
                  duration: GlitchMotion.stateDuration,
                  curve: GlitchMotion.stateCurve,
                  builder:
                      (context, color, _) =>
                          _WindowGlyph(sign: sign, color: color ?? colors.fg),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// The system's minimise or close, painted rather than an icon of the app's: a
/// box of 10 and a line of 1, both whole physical pixels at every scale.
class _WindowGlyph extends StatelessWidget {
  const _WindowGlyph({required this.sign, required this.color});

  static const _box = 10.0;

  final _WindowSign sign;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.devicePixelRatioOf(context);
    // Physical pixels per logical pixel of the design.
    final scaledPixelRatio = pixelRatio * context.tokens.metrics.scale;
    final box = (_box * scaledPixelRatio).roundToDouble();
    final line = math.max(1.0, scaledPixelRatio.roundToDouble());

    return SizedBox.square(
      dimension: box / pixelRatio,
      child: Builder(
        builder:
            (context) => CustomPaint(
              key: const ValueKey('window-sign'),
              painter: _WindowGlyphPainter(
                sign: sign,
                color: color,
                box: box,
                line: line,
                pixelRatio: pixelRatio,
                context: context,
              ),
            ),
      ),
    );
  }
}

class _WindowGlyphPainter extends CustomPainter {
  _WindowGlyphPainter({
    required this.sign,
    required this.color,
    required this.box,
    required this.line,
    required this.pixelRatio,
    required this.context,
  });

  final _WindowSign sign;
  final Color color;

  /// The box's side and the line's width, in physical pixels.
  final double box;
  final double line;
  final double pixelRatio;

  /// Read at paint time for where the box stands in the window.
  final BuildContext context;

  @override
  void paint(Canvas canvas, Size size) {
    // Put the box on a whole physical pixel, so its line stays sharp.
    final origin =
        (context.findRenderObject()! as RenderBox).localToGlobal(Offset.zero) *
        pixelRatio;
    canvas.translate(
      (origin.dx.roundToDouble() - origin.dx) / pixelRatio,
      (origin.dy.roundToDouble() - origin.dy) / pixelRatio,
    );
    canvas.scale(1 / pixelRatio);

    final paint = Paint()..color = color;
    switch (sign) {
      case _WindowSign.minimize:
        final top = ((box - line) / 2).floorToDouble();
        canvas.drawRect(
          Rect.fromLTWH(0, top, box, line),
          paint..isAntiAlias = false,
        );
      case _WindowSign.close:
        final near = line / 2;
        final far = box - line / 2;
        paint
          ..strokeWidth = line
          ..strokeCap = StrokeCap.square;
        canvas
          ..drawLine(Offset(near, near), Offset(far, far), paint)
          ..drawLine(Offset(far, near), Offset(near, far), paint);
    }
  }

  @override
  bool shouldRepaint(_WindowGlyphPainter oldDelegate) =>
      oldDelegate.sign != sign ||
      oldDelegate.color != color ||
      oldDelegate.box != box ||
      oldDelegate.line != line ||
      oldDelegate.pixelRatio != pixelRatio;
}
