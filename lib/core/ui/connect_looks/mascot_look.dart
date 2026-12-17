// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../data/live_session.dart' show ConnectionPhase;
import '../../../i18n/translations.g.dart';
import '../../theme/glitch_colors.dart';
import '../../theme/glitch_metrics.dart';
import '../../theme/glitch_motion.dart';
import '../../theme/glitch_tokens.dart';
import '../baked_svg.dart';
import '../connect_look.dart';
import '../glitch/glitch_animator.dart';
import '../glitch/glitch_effect_state.dart';
import '../glitch_loader.dart';
import '../visor_focus_ring.dart';

/// The word on the mascot's visor.
String _visorLabel(Translations translations, ConnectionPhase phase) =>
    switch (phase) {
      ConnectionPhase.connected => translations.connect.disconnect,
      ConnectionPhase.error => translations.connect.error,
      _ => translations.connect.connect,
    };

/// The dog in its VR headset (F4, K32, K33); draws, and behaviour is
/// `ConnectButton`'s. The idle mascot is a flat silhouette; the connected one
/// is the glitch animator over slightly larger artwork, which is why the two
/// states have different heights in the design. The visor's focus ring is the
/// look's own mark.
class MascotLook extends ConnectLook {
  const MascotLook();

  static const mascotAsset = 'assets/images/dog.svg';
  static const headsetOutlineAsset = 'assets/images/vr_headset_outline.svg';
  static const headsetCoverAsset = 'assets/images/vr_headset_inner.svg';

  /// F4's D on the simple and mobile shells, the width the visor's label and
  /// the padding step are drawn for.
  static const defaultWidth = 217.0;

  /// The proportions of every size: one box for every phase. The disconnected
  /// variant in Figma carries a smaller box while holding the same 182x87
  /// headset, which makes it the broken one.
  static const aspect = 217 / 246;

  static const headsetWidthRatio = 182 / 217;
  static const headsetHeightRatio = 87 / 246;
  static const headsetLeftRatio = 17 / 217;
  static const headsetTopRatio = 64 / 246;

  /// F4's padding: 24 at the default width, 16 below it.
  static const verticalPadding = 24.0;
  static const compactVerticalPadding = 16.0;

  static const hoverOverlay = 0.10;
  static const pressedOverlay = 0.18;

  static const fadeDuration = Duration(milliseconds: 300);

  /// F4's hover: the frame cycles brand-blue, gold, pink and green over
  /// [frameCycle], entering the cycle [frameCycleStart] of the way round (the
  /// design's -0.6 s delay), and the label's glitch shadow runs for
  /// [labelGlitch], three steps of a third each.
  static const frameCycle = Duration(seconds: 3);
  static const frameCycleStart = 0.2;
  static const labelGlitch = Duration(milliseconds: 300);

  /// The frame the connected dog holds when still (F4's `MASCOT_STILL`, seed 3,
  /// step 595): the three channels a halo apart, no slice, no split. A second
  /// copy of that constant, whose numbers these are: offsets in logical px at
  /// every width, which the painter grows with the interface scale.
  static final stillFrame =
      GlitchEffectState(config: GlitchEffectConfig.mascot, seed: 3)
        ..aberrationX = -1.37
        ..aberrationY = -0.5
        ..danceX = 1.05
        ..danceY = -1.67
        ..glitchOffsetX = 0.39
        ..glitchOffsetY = 0.14;

  /// The hairline the visor's focus ring clears.
  static const outlineWidth = 1.0;

  @override
  ConnectLookLayout layout({required double slotWidth, required double scale}) {
    final width = slotWidth * scale;
    return ConnectLookLayout(
      art: Size(width, width / aspect),
      verticalPadding:
          (slotWidth >= defaultWidth
              ? verticalPadding
              : compactVerticalPadding) *
          scale,
    );
  }

  @override
  Widget build(BuildContext context, ConnectLookState state) =>
      _Mascot(state: state);
}

class _Mascot extends StatefulWidget {
  const _Mascot({required this.state});

  final ConnectLookState state;

  @override
  State<_Mascot> createState() => _MascotState();
}

class _MascotState extends State<_Mascot> with TickerProviderStateMixin {
  static const _heldLabelGlitch = AlwaysStoppedAnimation(0.0);

  bool _playingHover = false;
  bool _syncedStill = false;

  late final AnimationController _frameCycle;
  late final AnimationController _labelGlitch;

  @override
  void initState() {
    super.initState();
    // Preserved: the system's disabled animations must not cut F4's hover
    // down to a flicker when the person's own Reduce motion is off.
    _frameCycle = AnimationController(
      vsync: this,
      duration: MascotLook.frameCycle,
      animationBehavior: AnimationBehavior.preserve,
    );
    _labelGlitch = AnimationController(
      vsync: this,
      duration: MascotLook.labelGlitch,
      animationBehavior: AnimationBehavior.preserve,
    );
  }

  @override
  void didUpdateWidget(_Mascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncHover();
  }

  @override
  void dispose() {
    _frameCycle.dispose();
    _labelGlitch.dispose();
    super.dispose();
  }

  // F4's hover plays under a pointer, and on the television under the remote's
  // focus, which has no pointer, over the loader as over any state. Still, it
  // plays nothing: the frame keeps its state's colour and the label holds
  // the glitch's first frame.
  void _syncHover() {
    final state = widget.state;
    final remoteFocused =
        state.focus == ConnectFocus.remote &&
        state.phase != ConnectionPhase.disconnecting &&
        context.tokens.metrics.density == GlitchDensity.television;
    final playing = state.hovered || remoteFocused;
    if (playing == _playingHover && state.still == _syncedStill) return;
    _playingHover = playing;
    _syncedStill = state.still;
    if (playing && !state.still) {
      _frameCycle.value = MascotLook.frameCycleStart;
      _frameCycle.repeat();
      _labelGlitch.forward(from: 0);
    } else {
      _frameCycle.stop();
      _labelGlitch.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final state = widget.state;
    final mascot = state.layout.art;
    final palette = _MascotPalette.of(tokens, state.drawnPhase);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: _MascotBody(state: state, palette: palette, size: mascot),
        ),
        Positioned(
          left: mascot.width * MascotLook.headsetLeftRatio,
          top: mascot.height * MascotLook.headsetTopRatio,
          width: mascot.width * MascotLook.headsetWidthRatio,
          height: mascot.height * MascotLook.headsetHeightRatio,
          child: _HeadsetRing(
            state: state,
            child: _Headset(
              palette: palette,
              label: _visorLabel(context.t, state.drawnPhase),
              labelScale:
                  mascot.width /
                  (MascotLook.defaultWidth * tokens.metrics.scale),
              busy: state.drawnPhase.busy,
              still: state.still,
              frameCycle: _playingHover && !state.still ? _frameCycle : null,
              labelGlitch:
                  !_playingHover
                      ? null
                      : state.still
                      ? _heldLabelGlitch
                      : _labelGlitch,
              hovered: state.hovered,
              pressed: state.pressed,
            ),
          ),
        ),
      ],
    );
  }
}

/// F4's visor-shaped ring over [child], for a keyboard and for a remote.
class _HeadsetRing extends StatelessWidget {
  const _HeadsetRing({required this.state, required this.child});

  final ConnectLookState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final visorRing = IgnorePointer(
      child: VisorFocusRing(
        frameAsset: MascotLook.headsetOutlineAsset,
        lensAsset: MascotLook.headsetCoverAsset,
        color: tokens.colors.focus,
        haloColor: tokens.colors.bg,
        hairline: MascotLook.outlineWidth * scale,
        clear:
            MascotLook.outlineWidth * scale + tokens.metrics.focusOffsetRound,
        thickness: tokens.metrics.focusWidth,
        halo: VisorFocusRing.defaultHalo * scale,
      ),
    );
    if (!state.hasRemote) {
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(child: child),
          // Mounted only while the keyboard stands on it: most desktops
          // never Tab here, so nothing is baked for them.
          if (state.focus == ConnectFocus.keyboard &&
              state.phase != ConnectionPhase.disconnecting)
            Positioned.fill(child: visorRing),
        ],
      );
    }
    // The ring stays mounted and only its visibility follows the focus, so it
    // is baked once and not again on every arrival.
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(child: child),
        Positioned.fill(
          child: Offstage(
            offstage: state.focus != ConnectFocus.remote,
            child: visorRing,
          ),
        ),
      ],
    );
  }
}

/// The dog: flat when idle, the glitch animator when connected, fading from one
/// to the other.
class _MascotBody extends StatelessWidget {
  const _MascotBody({
    required this.state,
    required this.palette,
    required this.size,
  });

  final ConnectLookState state;
  final _MascotPalette palette;
  final Size size;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
    duration: MascotLook.fadeDuration,
    switchInCurve: Curves.easeOut,
    switchOutCurve: Curves.easeOut,
    child:
        state.drawnPhase == ConnectionPhase.connected ||
                state.drawnPhase == ConnectionPhase.switching
            ? _LiveMascot(state: state, palette: palette, size: size)
            : _IdleMascot(palette: palette),
  );
}

class _IdleMascot extends StatelessWidget {
  const _IdleMascot({required this.palette});

  final _MascotPalette palette;

  @override
  Widget build(BuildContext context) => KeyedSubtree(
    key: const ValueKey('mascot-idle'),
    child: _Dog(fill: palette.mascot),
  );
}

class _LiveMascot extends StatelessWidget {
  const _LiveMascot({
    required this.state,
    required this.palette,
    required this.size,
  });

  final ConnectLookState state;
  final _MascotPalette palette;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final live = GlitchAnimator(
      assetPath: MascotLook.mascotAsset,
      height: size.height,
      config: GlitchEffectConfig.mascot,
      seed: state.seed,
      animate: state.animate,
      heldFrame: state.still ? MascotLook.stillFrame : null,
      onDarkSurface: context.tokens.variant.isDark,
      baseColor: palette.mascot,
    );
    final fill = palette.mascotFill;
    return Stack(
      key: const ValueKey('mascot-live'),
      alignment: Alignment.center,
      children: [if (fill != null) _Dog(fill: fill), live],
    );
  }
}

/// The dog's silhouette in [fill].
class _Dog extends StatelessWidget {
  const _Dog({required this.fill});

  final Color fill;

  @override
  Widget build(BuildContext context) {
    return BakedSvg(
      assetPath: MascotLook.mascotAsset,
      color: fill,
      fit: BoxFit.fitHeight,
    );
  }
}

class _MascotPalette {
  const _MascotPalette({
    required this.mascot,
    required this.lens,
    required this.frame,
    this.mascotFill,
  });

  factory _MascotPalette.of(GlitchTokens tokens, ConnectionPhase phase) {
    final colors = tokens.colors;
    return switch (phase) {
      ConnectionPhase.connected || ConnectionPhase.switching => _MascotPalette(
        mascot: tokens.variant.isDark ? colors.fg : colors.accentBgGreen,
        mascotFill: tokens.variant.isDark ? null : colors.accentBgGreen,
        lens: colors.accentBgGreen,
        frame: GlitchColors.brandGreen,
      ),
      ConnectionPhase.error => _MascotPalette(
        mascot: colors.accentBgPink,
        lens: colors.accentBgPink,
        frame: colors.danger,
      ),
      ConnectionPhase.connecting ||
      ConnectionPhase.disconnecting => _MascotPalette(
        mascot: colors.accentBgYellow,
        lens: colors.accentBgYellow,
        frame: GlitchColors.brandGold,
      ),
      ConnectionPhase.disconnected => _MascotPalette(
        mascot: colors.accentBgBlue,
        lens: colors.accentBgBlue,
        frame: GlitchColors.brandBlue,
      ),
    };
  }

  final Color mascot;

  /// The dog under the live layer; null where the live layer stands alone.
  final Color? mascotFill;
  final Color lens;
  final Color frame;
}

class _Headset extends StatelessWidget {
  const _Headset({
    required this.palette,
    required this.label,
    required this.labelScale,
    required this.busy,
    required this.still,
    required this.frameCycle,
    required this.labelGlitch,
    required this.hovered,
    required this.pressed,
  });

  final _MascotPalette palette;
  final String label;

  /// The visor label is F4's 24 at the default width and scales with the dog.
  final double labelScale;
  final bool busy;

  /// The loader's bars stand at full height.
  final bool still;

  /// F4's hover, played under a pointer and under a remote's focus: the frame's
  /// colour cycle and the label's glitch shadow, null while the mascot is not
  /// playing it.
  final Animation<double>? frameCycle;
  final Animation<double>? labelGlitch;
  final bool hovered;
  final bool pressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final labelStyle = tokens.typography.connectLabel;

    final overlay = switch ((pressed, hovered)) {
      (true, _) => MascotLook.pressedOverlay,
      (_, true) => MascotLook.hoverOverlay,
      _ => 0.0,
    };

    return Stack(
      fit: StackFit.expand,
      clipBehavior: Clip.none,
      children: [
        BakedSvg(assetPath: MascotLook.headsetCoverAsset, color: palette.lens),
        AnimatedOpacity(
          duration: GlitchMotion.stateDuration,
          curve: GlitchMotion.stateCurve,
          opacity: overlay,
          child: BakedSvg(
            assetPath: MascotLook.headsetCoverAsset,
            color: tokens.colors.fg,
          ),
        ),
        if (frameCycle case final cycle?)
          _CyclingFrame(cycle: cycle)
        else
          BakedSvg(
            assetPath: MascotLook.headsetOutlineAsset,
            color: palette.frame,
          ),
        Center(
          child:
              busy
                  ? GlitchLoader(still: still)
                  : FittedBox(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.metrics.spacingSm,
                      ),
                      child: AnimatedBuilder(
                        animation: labelGlitch ?? kAlwaysDismissedAnimation,
                        builder:
                            (context, _) => Text(
                              label,
                              textAlign: TextAlign.center,
                              style: labelStyle.copyWith(
                                fontSize: labelStyle.fontSize! * labelScale,
                                color: tokens.colors.strongMuted,
                                shadows: _glitchShadows(
                                  labelGlitch?.value ?? 1,
                                  tokens.metrics.scale,
                                ),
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

/// F4's label glitch: the three shadow sets of `gl-visor-label`, held a third
/// of the animation each, then none.
List<Shadow>? _glitchShadows(double progress, double scale) {
  Shadow shadow(double dx, double dy, Color color) =>
      Shadow(color: color, offset: Offset(dx, dy) * scale);
  const pink = GlitchColors.brandPink;
  const blue = GlitchColors.brandBlue;
  const green = GlitchColors.brandGreen;

  if (progress >= 1) return null;
  return switch ((progress * 3).floor()) {
    0 => [shadow(1, 0, pink), shadow(-1, -1, blue), shadow(-1, 1, green)],
    1 => [shadow(-1, 0, pink), shadow(1, 1, blue), shadow(1, -1, green)],
    _ => [shadow(2, 0, pink), shadow(-2, 0, green)],
  };
}

/// F4's frame in the hover cycle: brand-blue, gold, pink, green and round to
/// blue, each fading into the next. Each colour is a layer baked once, with
/// the next one's opacity carrying the fade over the opaque one below it.
class _CyclingFrame extends StatelessWidget {
  const _CyclingFrame({required this.cycle});

  final Animation<double> cycle;

  static const _stops = [
    GlitchColors.brandBlue,
    GlitchColors.brandGold,
    GlitchColors.brandPink,
    GlitchColors.brandGreen,
    GlitchColors.brandBlue,
  ];

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: cycle,
    builder: (context, _) {
      final position = cycle.value * (_stops.length - 1);

      return Stack(
        fit: StackFit.expand,
        children: [
          for (var layer = 0; layer < _stops.length; layer++)
            Opacity(
              opacity:
                  layer == 0 ? 1 : (position - (layer - 1)).clamp(0.0, 1.0),
              child: BakedSvg(
                assetPath: MascotLook.headsetOutlineAsset,
                color: _stops[layer],
              ),
            ),
        ],
      );
    },
  );
}
