// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../data/live_session.dart' show ConnectionPhase;
import '../theme/glitch_colors.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'baked_svg.dart';
import 'glitch/glitch_animator.dart';
import 'glitch/glitch_effect_state.dart';
import 'glitch_interaction.dart';
import 'glitch_loader.dart';
import 'keyboard_focus.dart';
import 'tv_focus.dart';
import 'visor_focus_ring.dart';

/// The idle mascot is a flat silhouette; the connected one is the glitch
/// animator over slightly larger artwork, which is why the two states have
/// different heights in the design.
class ConnectButton extends StatefulWidget {
  const ConnectButton({
    required this.phase,
    required this.label,
    this.onPressed,
    this.mascotSeed,
    this.animate = true,
    this.dimmed = false,
    this.mascotWidth = defaultMascotWidth,
    this.remoteFocus,
    super.key,
  });

  /// F4's `dimmed`, drawn on the no-servers home.
  static const dimmedOpacity = 0.6;

  static const mascotAsset = 'assets/images/dog.svg';
  static const headsetOutlineAsset = 'assets/images/vr_headset_outline.svg';
  static const headsetCoverAsset = 'assets/images/vr_headset_inner.svg';

  /// The dog's width on the simple and mobile shells, and the proportions of
  /// every size: one box for every phase. The disconnected variant in Figma
  /// carries a smaller box while holding the same 182x87 headset, which makes
  /// it the broken one.
  static const defaultMascotWidth = 217.0;
  static const mascotAspect = 217 / 246;

  static const headsetWidthRatio = 182 / 217;
  static const headsetHeightRatio = 87 / 246;
  static const headsetLeftRatio = 17 / 217;
  static const headsetTopRatio = 64 / 246;

  /// F4's padding: 24 at the default width, 16 below it.
  static const verticalPadding = 24.0;
  static const compactVerticalPadding = 16.0;

  static const hoverOverlay = 0.10;
  static const pressedOverlay = 0.18;

  static const mascotFadeDuration = Duration(milliseconds: 300);

  /// The visor frame carries a one pixel outside stroke.
  static const outlineWidth = 1.0;

  final ConnectionPhase phase;
  final String label;
  final VoidCallback? onPressed;
  final int? mascotSeed;
  final bool animate;
  final bool dimmed;

  /// F4's D, the dog's width in the slot the button stands in; the visor and
  /// its label scale from it.
  final double mascotWidth;

  /// A remote's focus (K32): the node the D-pad holds, and with it the visor's
  /// ring drawn whenever the node has focus, key or not.
  final FocusNode? remoteFocus;

  @override
  State<ConnectButton> createState() => _ConnectButtonState();
}

class _ConnectButtonState extends State<ConnectButton> {
  bool _hovered = false;
  bool _pressed = false;

  bool get _busy =>
      widget.phase == ConnectionPhase.connecting ||
      widget.phase == ConnectionPhase.disconnecting;

  bool get _live => widget.phase == ConnectionPhase.connected;

  _ConnectPalette _palette(GlitchTokens tokens) {
    final colors = tokens.colors;
    return switch (widget.phase) {
      ConnectionPhase.connected => _ConnectPalette(
        mascot: tokens.variant.isDark ? colors.fg : colors.accentBgGreen,
        mascotFill: tokens.variant.isDark ? null : colors.accentBgGreen,
        mascotRing: tokens.variant.isDark ? null : colors.accentGreen,
        lens: colors.accentBgGreen,
        frame: GlitchColors.brandGreen,
        frameStroke: colors.accentGreen,
      ),
      ConnectionPhase.error => _ConnectPalette(
        mascot: colors.accentBgPink,
        mascotRing: colors.border,
        lens: colors.accentBgPink,
        frame: colors.danger,
        frameStroke: colors.accentPink,
      ),
      ConnectionPhase.connecting ||
      ConnectionPhase.disconnecting => _ConnectPalette(
        mascot: colors.accentBgYellow,
        mascotRing: colors.border,
        lens: colors.accentBgYellow,
        frame: GlitchColors.brandGold,
        frameStroke: colors.accentYellow,
      ),
      ConnectionPhase.disconnected => _ConnectPalette(
        mascot: colors.accentBgBlue,
        mascotRing: colors.border,
        lens: colors.accentBgBlue,
        frame: GlitchColors.brandBlue,
        frameStroke: colors.accentBlue,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final width = widget.mascotWidth * scale;
    final mascot = Size(width, width / ConnectButton.mascotAspect);
    final verticalPadding =
        widget.mascotWidth >= ConnectButton.defaultMascotWidth
            ? ConnectButton.verticalPadding
            : ConnectButton.compactVerticalPadding;
    final palette = _palette(tokens);

    return Opacity(
      opacity: widget.dimmed ? ConnectButton.dimmedOpacity : 1,
      child: Material(
        type: MaterialType.transparency,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: GlitchKeyboardFocus(
            builder:
                (context, keyboardFocused) => InkWell(
                  focusNode: widget.remoteFocus,
                  // A remote keeps the mascot focused while the tunnel is
                  // coming up or down (K32: OK is blocked, Back cancels): a
                  // control with no handler would drop the focus.
                  onTap:
                      _busy
                          ? (widget.remoteFocus == null ? null : () {})
                          : widget.onPressed,
                  mouseCursor: glitchClickCursor,
                  overlayColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                  onHighlightChanged:
                      (value) => setState(() => _pressed = value),
                  onHover: (value) => setState(() => _hovered = value),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      vertical: verticalPadding * scale,
                    ),
                    child: SizedBox(
                      width: mascot.width,
                      height: mascot.height,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned.fill(
                            child: _mascot(tokens, mascot, palette),
                          ),
                          Positioned(
                            left: mascot.width * ConnectButton.headsetLeftRatio,
                            top: mascot.height * ConnectButton.headsetTopRatio,
                            width:
                                mascot.width * ConnectButton.headsetWidthRatio,
                            height:
                                mascot.height *
                                ConnectButton.headsetHeightRatio,
                            child: _headsetRing(
                              tokens,
                              keyboardFocused: keyboardFocused,
                              child: _Headset(
                                palette: palette,
                                label: widget.label,
                                labelScale:
                                    widget.mascotWidth /
                                    ConnectButton.defaultMascotWidth,
                                busy: _busy,
                                hovered: _hovered,
                                pressed: _pressed,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
          ),
        ),
      ),
    );
  }

  /// F1's ring round the visor for a keyboard, F4's visor-shaped ring for a
  /// remote.
  Widget _headsetRing(
    GlitchTokens tokens, {
    required bool keyboardFocused,
    required Widget child,
  }) {
    final remote = widget.remoteFocus;
    if (remote == null) {
      return GlitchFocusRing.around(
        visible: keyboardFocused && !_busy,
        radius: tokens.metrics.roundControl,
        scale: tokens.metrics.scale,
        child: child,
      );
    }
    return ListenableBuilder(
      listenable: remote,
      builder:
          (context, _) => Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(child: child),
              if (remote.hasPrimaryFocus)
                Positioned.fill(
                  child: IgnorePointer(
                    child: VisorFocusRing(
                      frameAsset: ConnectButton.headsetOutlineAsset,
                      lensAsset: ConnectButton.headsetCoverAsset,
                      color: tokens.colors.accentBlueFg,
                      // The hairline stands one outside the frame, then the
                      // ring's own clear of 2.
                      clear:
                          (ConnectButton.outlineWidth + TvFocusRing.clear) *
                          tokens.metrics.scale,
                      thickness: tokens.metrics.focusWidth,
                    ),
                  ),
                ),
            ],
          ),
    );
  }

  Widget _mascot(GlitchTokens tokens, Size size, _ConnectPalette palette) {
    return AnimatedSwitcher(
      duration: ConnectButton.mascotFadeDuration,
      switchInCurve: Curves.easeOut,
      switchOutCurve: Curves.easeOut,
      child:
          _live
              ? _liveMascot(tokens, size, palette)
              : _idleMascot(tokens, size, palette),
    );
  }

  Widget _idleMascot(GlitchTokens tokens, Size size, _ConnectPalette palette) {
    return KeyedSubtree(
      key: const ValueKey('mascot-idle'),
      child: _OutlinedDog(
        fill: palette.mascot,
        ring: palette.mascotRing,
        ringWidth: ConnectButton.outlineWidth * tokens.metrics.scale,
      ),
    );
  }

  Widget _liveMascot(GlitchTokens tokens, Size size, _ConnectPalette palette) {
    final live = GlitchAnimator(
      assetPath: ConnectButton.mascotAsset,
      height: size.height,
      config: GlitchEffectConfig.mascot,
      seed: widget.mascotSeed,
      animate: widget.animate,
      onDarkSurface: tokens.variant.isDark,
      baseColor: palette.mascot,
    );
    final fill = palette.mascotFill;
    final ring = palette.mascotRing;
    return Stack(
      key: const ValueKey('mascot-live'),
      alignment: Alignment.center,
      children: [
        if (fill != null && ring != null)
          _OutlinedDog(
            fill: fill,
            ring: ring,
            ringWidth: ConnectButton.outlineWidth * tokens.metrics.scale,
          ),
        live,
      ],
    );
  }
}

/// The dog in [fill] with a ring outside its silhouette; no ring draws it
/// plain.
class _OutlinedDog extends StatelessWidget {
  const _OutlinedDog({
    required this.fill,
    required this.ring,
    required this.ringWidth,
  });

  final Color fill;
  final Color? ring;
  final double ringWidth;

  @override
  Widget build(BuildContext context) {
    final ring = this.ring;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (ring != null)
          BakedSvg(
            assetPath: ConnectButton.mascotAsset,
            color: ring,
            grow: ringWidth,
            fit: BoxFit.fitHeight,
          ),
        BakedSvg(
          assetPath: ConnectButton.mascotAsset,
          color: fill,
          fit: BoxFit.fitHeight,
        ),
      ],
    );
  }
}

class _ConnectPalette {
  const _ConnectPalette({
    required this.mascot,
    required this.lens,
    required this.frame,
    required this.frameStroke,
    this.mascotFill,
    this.mascotRing,
  });

  final Color mascot;

  /// The dog under the live layer, and its outline; null where the live layer
  /// stands alone.
  final Color? mascotFill;
  final Color? mascotRing;
  final Color lens;
  final Color frame;
  final Color frameStroke;
}

class _Headset extends StatelessWidget {
  const _Headset({
    required this.palette,
    required this.label,
    required this.labelScale,
    required this.busy,
    required this.hovered,
    required this.pressed,
  });

  final _ConnectPalette palette;
  final String label;

  /// The visor label is F4's 24 at the default width and scales with the dog.
  final double labelScale;
  final bool busy;
  final bool hovered;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final outline = ConnectButton.outlineWidth * tokens.metrics.scale;
    final labelStyle = tokens.typography.connectLabel;

    final overlay = switch ((pressed, hovered)) {
      (true, _) => ConnectButton.pressedOverlay,
      (_, true) => ConnectButton.hoverOverlay,
      _ => 0.0,
    };

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        // The lens covers the part of the dilated frame that falls inside the
        // frame's opening, leaving the stroke only where Figma draws it.
        BakedSvg(
          assetPath: ConnectButton.headsetOutlineAsset,
          color: palette.frameStroke,
          grow: outline,
        ),
        BakedSvg(
          assetPath: ConnectButton.headsetCoverAsset,
          color: palette.lens,
        ),
        AnimatedOpacity(
          duration: GlitchMotion.stateDuration,
          curve: GlitchMotion.stateCurve,
          opacity: overlay,
          child: BakedSvg(
            assetPath: ConnectButton.headsetCoverAsset,
            color: tokens.colors.fg,
          ),
        ),
        BakedSvg(
          assetPath: ConnectButton.headsetOutlineAsset,
          color: palette.frame,
        ),
        Center(
          child:
              busy
                  ? const GlitchLoader()
                  : FittedBox(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.metrics.spacingSm,
                      ),
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: labelStyle.copyWith(
                          fontSize: labelStyle.fontSize! * labelScale,
                          color: tokens.colors.strongMuted,
                        ),
                      ),
                    ),
                  ),
        ),
      ],
    );
  }
}
