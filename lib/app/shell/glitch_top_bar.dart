// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../core/layout/shell_mode.dart';
import '../../core/theme/glitch_metrics.dart';
import '../../core/theme/glitch_tokens.dart';
import '../../core/ui/glitch/glitch_animator.dart';
import '../../core/ui/glitch/glitch_effect_state.dart';
import '../../core/ui/glitch_button.dart';
import '../../core/ui/glitch_inbox_card.dart';
import '../../core/ui/glitch_interaction.dart';
import '../../core/ui/glyph_slot.dart';
import '../../core/ui/keyboard_focus.dart';
import '../../i18n/translations.g.dart';

/// On the desktop shells this is the window's header (K1, win-header): the
/// window has no system frame, so the bar carries the window's own controls and
/// moves the window from its empty part.
class GlitchTopBar extends StatelessWidget {
  const GlitchTopBar({
    required this.mode,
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

  static const windowButtonGlyph = 16.0;

  /// K1's window controls: as tall as the header.
  static const windowControlWidth = 48.0;

  /// What K1 leaves between the bar's own controls and the window's.
  static const windowButtonGap = 48.0;

  static const logoAsset = 'assets/images/logo_static.svg';

  /// K1's Logo Text: the wordmark 16.4 high, in a box as tall as the bar with
  /// 4 around it.
  static const logoHeight = 16.4;
  static const logoInset = 4.0;
  static const logoSeed = 3;

  final ShellMode mode;
  final VoidCallback? onAdd;
  final VoidCallback? onScanQr;
  final VoidCallback? onNotifications;

  final bool unreadNotifications;
  final VoidCallback? onDragWindow;
  final VoidCallback? onMinimize;
  final VoidCallback? onClose;

  /// The bar's height, already scaled: `--win-header` on the desktop.
  static double heightFor(ShellMode mode, GlitchMetrics metrics) =>
      mode.isDesktop ? metrics.windowHeader : mobileHeight * metrics.scale;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final desktop = mode.isDesktop;

    final actions = [
      GlitchButton.icon(
        icon: tokens.icons.add,
        semanticLabel: context.t.accessibility.add,
        onPressed: onAdd,
      ),
      // The scanner exists on the phone alone.
      if (!desktop)
        GlitchButton.icon(
          icon: tokens.icons.scanQr,
          semanticLabel: context.t.accessibility.scanQr,
          onPressed: onScanQr,
        ),
      _Bell(unread: unreadNotifications, onPressed: onNotifications),
    ];

    // A `DecoratedBox` paints the rule without insetting the row: the window's
    // controls are as tall as the bar and sit over its rule (K1), where the
    // phone's row stops above it.
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.colors.surface,
        border: Border(
          bottom: BorderSide(color: tokens.colors.border, width: scale),
        ),
      ),
      child: Container(
        height: heightFor(mode, metrics),
        padding: EdgeInsets.only(bottom: desktop ? 0 : scale),
        child: Row(
          children: [
            Expanded(
              child: _DragArea(
                onDrag: onDragWindow,
                child: Container(
                  alignment: Alignment.centerLeft,
                  padding: EdgeInsets.only(
                    left: metrics.spacingMd + logoInset * scale,
                  ),
                  // The wordmark ships as a single white shape, so on a light
                  // surface it needs the foreground colour and a subtractive
                  // aberration to exist at all. The seed only fixes where the
                  // loop starts, so a still frame taken under a disabled
                  // TickerMode is the same one every time.
                  child: GlitchAnimator(
                    assetPath: logoAsset,
                    height: logoHeight * scale,
                    config: GlitchEffectConfig.logo,
                    seed: logoSeed,
                    onDarkSurface: tokens.variant.isDark,
                    baseColor: tokens.colors.fg,
                  ),
                ),
              ),
            ),
            for (final (index, action) in actions.indexed) ...[
              if (index > 0)
                SizedBox(
                  width: desktop ? metrics.spacingXs : metrics.spacingMd,
                ),
              action,
            ],
            if (desktop) ...[
              _DragArea(
                onDrag: onDragWindow,
                child: SizedBox(
                  width: metrics.spacingMd + windowButtonGap * scale,
                ),
              ),
              for (final (icon, onPressed) in [
                (tokens.icons.minimize, onMinimize),
                (tokens.icons.close, onClose),
              ])
                _WindowControl(icon: icon, onPressed: onPressed),
            ] else
              SizedBox(width: metrics.spacingMd),
          ],
        ),
      ),
    );
  }
}

/// K1's bell: a ghost icon button, with an 8 `accent-pink` dot ringed 2 in the
/// header's `surface` at the glyph's top right corner while something is unread.
class _Bell extends StatelessWidget {
  const _Bell({required this.unread, required this.onPressed});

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
                    color: tokens.colors.surface,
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

/// The empty part of the bar. A double click is left alone: it would maximise
/// the window.
class _DragArea extends StatelessWidget {
  const _DragArea({required this.onDrag, required this.child});

  final VoidCallback? onDrag;
  final Widget child;

  @override
  Widget build(BuildContext context) => switch (onDrag) {
    null => child,
    final drag => GestureDetector(
      behavior: HitTestBehavior.translucent,
      onPanStart: (_) => drag(),
      child: SizedBox(height: double.infinity, child: child),
    ),
  };
}

/// One of the window's own controls (K1): a bare cell that is not an F1
/// button, so it has no fill and answers with a ripple.
class _WindowControl extends StatelessWidget {
  const _WindowControl({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return SizedBox(
      width: GlitchTopBar.windowControlWidth * metrics.scale,
      height: metrics.windowHeader,
      child: Material(
        type: MaterialType.transparency,
        child: GlitchKeyboardFocus(
          builder:
              (context, focused) => InkWell(
                onTap: onPressed,
                mouseCursor: glitchClickCursor,
                child: GlitchFocusRing.inside(
                  visible: focused,
                  colors: tokens.colors,
                  scale: metrics.scale,
                  child: Center(
                    child: GlyphSlot(
                      icon: icon,
                      size: GlitchTopBar.windowButtonGlyph,
                      color: tokens.colors.fg,
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }
}
