// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/glitch_colors.dart';
import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'country_flag.dart';
import 'glitch/glitch_animator.dart';
import 'glitch/glitch_effect_state.dart';
import 'glitch_loader.dart';
import 'glyph_slot.dart';

enum ConnectionPhase {
  disconnected,
  connecting,
  connected,
  disconnecting,
  error,
}

/// The balancer has no country of its own, so the design swaps the flag for a
/// globe rather than leaving a hole in the row.
class SelectedServerLabel {
  const SelectedServerLabel({
    required this.name,
    this.countryCode,
    this.balancer = false,
  });

  final String name;
  final String? countryCode;
  final bool balancer;
}

/// The idle mascot is a flat silhouette; the connected one is the glitch
/// animator over slightly larger artwork, which is why the two states have
/// different heights in the design.
class ConnectButton extends StatefulWidget {
  const ConnectButton({
    required this.phase,
    required this.label,
    this.selectedServer,
    this.onPressed,
    this.mascotSeed,
    this.animate = true,
    this.dimmed = false,
    super.key,
  });

  /// F4's `dimmed`, drawn on the no-servers home.
  static const dimmedOpacity = 0.6;

  static const mascotAsset = 'assets/images/dog.svg';
  static const headsetOutlineAsset = 'assets/images/vr_headset_outline.svg';
  static const headsetCoverAsset = 'assets/images/vr_headset_inner.svg';

  /// One size for every phase. The disconnected variant in Figma carries a
  /// smaller box while holding the same 182x87 headset, which makes it the
  /// broken one.
  static const mascotSize = Size(217, 246);

  static const headsetWidthRatio = 182 / 217;
  static const headsetHeightRatio = 87 / 246;
  static const headsetLeftRatio = 17 / 217;
  static const headsetTopRatio = 64 / 246;

  static const serverLabelHeight = 35.0;

  static const serverLabelPadding = 16.0;
  static const contentGap = 10.0;
  static const verticalPadding = 24.0;
  static const balancerIconSize = 18.0;

  static const hoverOverlay = 0.10;
  static const pressedOverlay = 0.18;

  static const mascotFadeDuration = Duration(milliseconds: 300);

  /// The visor frame carries a one pixel outside stroke.
  static const outlineWidth = 1.0;

  final ConnectionPhase phase;
  final String label;
  final SelectedServerLabel? selectedServer;
  final VoidCallback? onPressed;
  final int? mascotSeed;
  final bool animate;
  final bool dimmed;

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
        mascot: colors.fg,
        lens: colors.accentBgGreen,
        frame: GlitchColors.brandGreen,
        frameStroke: colors.accentGreen,
      ),
      ConnectionPhase.error => _ConnectPalette(
        mascot: colors.border,
        lens: colors.accentBgPink,
        frame: colors.danger,
        frameStroke: colors.accentPink,
      ),
      ConnectionPhase.connecting ||
      ConnectionPhase.disconnecting => _ConnectPalette(
        mascot: colors.border,
        lens: colors.accentBgYellow,
        frame: GlitchColors.brandGold,
        frameStroke: colors.accentYellow,
      ),
      ConnectionPhase.disconnected => _ConnectPalette(
        mascot: colors.border,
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
    final mascot = ConnectButton.mascotSize * scale;
    final palette = _palette(tokens);

    return Opacity(
      opacity: widget.dimmed ? ConnectButton.dimmedOpacity : 1,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: _busy ? null : widget.onPressed,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              onHighlightChanged: (value) => setState(() => _pressed = value),
              onHover: (value) => setState(() => _hovered = value),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  vertical: ConnectButton.verticalPadding * scale,
                ),
                child: SizedBox(
                  width: mascot.width,
                  height: mascot.height,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(child: _mascot(tokens, mascot, palette)),
                      Positioned(
                        left: mascot.width * ConnectButton.headsetLeftRatio,
                        top: mascot.height * ConnectButton.headsetTopRatio,
                        width: mascot.width * ConnectButton.headsetWidthRatio,
                        height:
                            mascot.height * ConnectButton.headsetHeightRatio,
                        child: _Headset(
                          palette: palette,
                          label: widget.label,
                          busy: _busy,
                          hovered: _hovered,
                          pressed: _pressed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: ConnectButton.contentGap * scale),
            // The label spans the button, not the mascot: the design lets a long
            // server name run wider than the artwork above it.
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: ConnectButton.serverLabelPadding * scale,
              ),
              child: SizedBox(
                width: double.infinity,
                child: _ServerLabel(server: widget.selectedServer),
              ),
            ),
          ],
        ),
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
              ? GlitchAnimator(
                key: const ValueKey('mascot-live'),
                assetPath: ConnectButton.mascotAsset,
                height: size.height,
                config: GlitchEffectConfig.mascot,
                seed: widget.mascotSeed,
                animate: widget.animate,
                onDarkSurface: tokens.variant.isDark,
                baseColor: palette.mascot,
              )
              : SvgPicture.asset(
                key: const ValueKey('mascot-idle'),
                ConnectButton.mascotAsset,
                height: size.height,
                colorFilter: ColorFilter.mode(palette.mascot, BlendMode.srcIn),
              ),
    );
  }
}

/// Figma draws the stroke outside the shape, which a dilated copy of the same
/// silhouette reproduces without a second exported asset.
Widget _dilated(double radius, Widget child) => ImageFiltered(
  imageFilter: ui.ImageFilter.dilate(radiusX: radius, radiusY: radius),
  child: child,
);

class _ConnectPalette {
  const _ConnectPalette({
    required this.mascot,
    required this.lens,
    required this.frame,
    required this.frameStroke,
  });

  final Color mascot;
  final Color lens;
  final Color frame;
  final Color frameStroke;
}

class _Headset extends StatelessWidget {
  const _Headset({
    required this.palette,
    required this.label,
    required this.busy,
    required this.hovered,
    required this.pressed,
  });

  final _ConnectPalette palette;
  final String label;
  final bool busy;
  final bool hovered;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final outline = ConnectButton.outlineWidth * tokens.metrics.scale;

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
        _dilated(
          outline,
          SvgPicture.asset(
            ConnectButton.headsetOutlineAsset,
            fit: BoxFit.fill,
            colorFilter: ColorFilter.mode(palette.frameStroke, BlendMode.srcIn),
          ),
        ),
        SvgPicture.asset(
          ConnectButton.headsetCoverAsset,
          fit: BoxFit.fill,
          colorFilter: ColorFilter.mode(palette.lens, BlendMode.srcIn),
        ),
        AnimatedOpacity(
          duration: GlitchMotion.stateDuration,
          curve: GlitchMotion.stateCurve,
          opacity: overlay,
          child: SvgPicture.asset(
            ConnectButton.headsetCoverAsset,
            fit: BoxFit.fill,
            colorFilter: ColorFilter.mode(tokens.colors.fg, BlendMode.srcIn),
          ),
        ),
        SvgPicture.asset(
          ConnectButton.headsetOutlineAsset,
          fit: BoxFit.fill,
          colorFilter: ColorFilter.mode(palette.frame, BlendMode.srcIn),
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
                        style: tokens.typography.connectLabel.copyWith(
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

class _ServerLabel extends StatelessWidget {
  const _ServerLabel({required this.server});

  final SelectedServerLabel? server;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final height = ConnectButton.serverLabelHeight * scale;

    final selected = server;
    if (selected == null) return SizedBox(height: height);

    return SizedBox(
      height: height,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (selected.balancer)
            GlyphSlot(
              icon: tokens.icons.globe,
              size: ConnectButton.balancerIconSize,
              color: tokens.colors.mutedFg,
            )
          else
            CountryFlag(countryCode: selected.countryCode),
          SizedBox(width: tokens.metrics.spacingSm),
          Flexible(
            child: Text(
              selected.name,
              overflow: TextOverflow.ellipsis,
              style: tokens.typography.headline.copyWith(
                color: tokens.colors.fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
