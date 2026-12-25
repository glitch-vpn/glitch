// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/glitch_motion.dart';
import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button_loader.dart';
import 'glitch_button_look.dart';
import 'glitch_hit_area.dart';
import 'glitch_interaction.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';
import 'keyboard_focus.dart';
import 'measure_line_width.dart';

export 'glitch_button_look.dart'
    show GlitchButtonSize, GlitchButtonState, GlitchButtonType;

/// F1, the app's one button. It paints its own fills because its label and
/// glyph change colour with the state, which [GlitchSurface] hands to the box
/// and not to a child.
class GlitchButton extends StatefulWidget {
  const GlitchButton._({
    required this.type,
    required this.onPressed,
    this.label,
    this.icon,
    this.iconChild,
    this.reserveLabel,
    this.semanticLabel,
    this.size = GlitchButtonSize.regular,
    this.block = false,
    this.wraps = false,
    this.loading = false,
    this.external = false,
    this.code = false,
    this.shrinkWrap = false,
    this.confirmsCopy = false,
    this.confirmed = false,
    this.tonal = false,
    this.picked = false,
    this.dense = false,
    this.dangerGlyph = false,
    this.glyphSize = iconSize,
    this.dismisses = false,
    this.mutedGlyph = false,
    this.on,
    this.lit = false,
    this.inWindowHeader = false,
    this.forcedState,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  const GlitchButton.primary({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    GlitchButtonSize size = GlitchButtonSize.regular,
    bool block = false,
    bool loading = false,
    GlitchButtonState? forcedState,
    FocusNode? focusNode,
    bool autofocus = false,
    Key? key,
  }) : this._(
         type: GlitchButtonType.primary,
         label: label,
         icon: icon,
         onPressed: onPressed,
         size: size,
         block: block,
         loading: loading,
         forcedState: forcedState,
         focusNode: focusNode,
         autofocus: autofocus,
         key: key,
       );

  /// With [confirmsCopy] the icon turns into a check for [copiedDuration] after
  /// a tap, and the label stays. [picked] marks the chosen one of a set in the
  /// picked green, unchanged under the pointer.
  const GlitchButton.secondary({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    Widget? iconChild,
    String? reserveLabel,
    String? semanticLabel,
    GlitchButtonSize size = GlitchButtonSize.regular,
    bool block = false,
    bool wraps = false,
    bool loading = false,
    bool confirmsCopy = false,
    bool picked = false,
    GlitchButtonState? forcedState,
    FocusNode? focusNode,
    bool autofocus = false,
    Key? key,
  }) : this._(
         type: GlitchButtonType.secondary,
         label: label,
         icon: icon,
         iconChild: iconChild,
         reserveLabel: reserveLabel,
         semanticLabel: semanticLabel,
         onPressed: onPressed,
         size: size,
         block: block,
         wraps: wraps,
         loading: loading,
         confirmsCopy: confirmsCopy,
         picked: picked,
         forcedState: forcedState,
         focusNode: focusNode,
         autofocus: autofocus,
         key: key,
       );

  const GlitchButton.secondaryIcon({
    required IconData icon,
    required String semanticLabel,
    required VoidCallback? onPressed,
    bool loading = false,
    bool confirmsCopy = false,
    GlitchButtonState? forcedState,
    FocusNode? focusNode,
    bool autofocus = false,
    Key? key,
  }) : this._(
         type: GlitchButtonType.secondaryIcon,
         icon: icon,
         semanticLabel: semanticLabel,
         onPressed: onPressed,
         loading: loading,
         confirmsCopy: confirmsCopy,
         forcedState: forcedState,
         focusNode: focusNode,
         autofocus: autofocus,
         key: key,
       );

  const GlitchButton.danger({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    GlitchButtonSize size = GlitchButtonSize.regular,
    bool block = false,
    bool loading = false,
    GlitchButtonState? forcedState,
    FocusNode? focusNode,
    bool autofocus = false,
    Key? key,
  }) : this._(
         type: GlitchButtonType.danger,
         label: label,
         icon: icon,
         onPressed: onPressed,
         size: size,
         block: block,
         loading: loading,
         forcedState: forcedState,
         focusNode: focusNode,
         autofocus: autofocus,
         key: key,
       );

  /// Ghost by default: no fill until the pointer is on it, and no ring. [tonal]
  /// is the plate for a control over content or one standing alone; [dense]
  /// fits a table row or a field, with a smaller [glyphSize] where the page
  /// draws one. [danger] draws the glyph in `danger`, for a control that removes.
  /// [mutedGlyph] draws it in `muted-fg` in every state, for a column of buttons
  /// that stands beside names (a touch row's ping). [confirmed] shows the check
  /// that [confirmsCopy] shows, for an action whose outcome comes after the tap;
  /// the caller holds it for [copiedDuration].
  const GlitchButton.icon({
    required IconData icon,
    required String semanticLabel,
    required VoidCallback? onPressed,
    Widget? iconChild,
    bool tonal = false,
    bool dense = false,
    bool danger = false,
    bool mutedGlyph = false,
    double glyphSize = iconSize,
    bool loading = false,
    bool confirmsCopy = false,
    bool confirmed = false,
    GlitchButtonState? forcedState,
    FocusNode? focusNode,
    bool autofocus = false,
    Key? key,
  }) : this._(
         type: GlitchButtonType.iconButton,
         icon: icon,
         iconChild: iconChild,
         semanticLabel: semanticLabel,
         onPressed: onPressed,
         tonal: tonal,
         dense: dense,
         dangerGlyph: danger,
         mutedGlyph: mutedGlyph,
         glyphSize: glyphSize,
         loading: loading,
         confirmsCopy: confirmsCopy,
         confirmed: confirmed,
         forcedState: forcedState,
         focusNode: focusNode,
         autofocus: autofocus,
         key: key,
       );

  /// F1's icon-btn · window header, for the desktop's header alone: the glyph
  /// rests `strongMuted` and the pointer and a press fill one rung above the
  /// ghost's, which cannot be told from the header's `surface`.
  const GlitchButton.windowHeader({
    required IconData icon,
    required String semanticLabel,
    required VoidCallback? onPressed,
    Key? key,
  }) : this._(
         type: GlitchButtonType.iconButton,
         icon: icon,
         semanticLabel: semanticLabel,
         onPressed: onPressed,
         inWindowHeader: true,
         key: key,
       );

  /// F1's icon-btn · toggle: an action with two positions, a server's favourite.
  /// The glyph is the position, [offIcon] the outline and [onIcon] the filled
  /// one, so colour carries nothing. On is `fg`; off is `muted-fg`, which
  /// steps up to `fg` while the row it stands in is [lit], under the pointer on
  /// the button and in its own keyboard focus.
  const GlitchButton.toggle({
    required bool on,
    required IconData onIcon,
    required IconData offIcon,
    required String semanticLabel,
    required VoidCallback? onPressed,
    bool lit = false,
    bool dense = false,
    bool loading = false,
    GlitchButtonState? forcedState,
    FocusNode? focusNode,
    bool autofocus = false,
    Key? key,
  }) : this._(
         type: GlitchButtonType.iconButton,
         icon: on ? onIcon : offIcon,
         semanticLabel: semanticLabel,
         onPressed: onPressed,
         dense: dense,
         loading: loading,
         on: on,
         lit: lit,
         forcedState: forcedState,
         focusNode: focusNode,
         autofocus: autofocus,
         key: key,
       );

  /// The dense icon-btn that only dismisses or removes (the toast's ×, a phone
  /// list's Edit mode ×): a 24 control with a 12 glyph in `muted-fg`, centred in
  /// the layout slot of a regular icon-btn so a row that holds one keeps the
  /// width the design reserves for it.
  const GlitchButton.dismiss({
    required IconData icon,
    required String semanticLabel,
    required VoidCallback? onPressed,
    Key? key,
  }) : this._(
         type: GlitchButtonType.iconButton,
         icon: icon,
         semanticLabel: semanticLabel,
         onPressed: onPressed,
         dense: true,
         glyphSize: denseGlyphSize,
         dismisses: true,
         mutedGlyph: true,
         key: key,
       );

  /// [external] ends the link in the arrow that says it opens the browser.
  /// [code] sets the label in code-s: an address, the rest of the link unchanged.
  /// [shrinkWrap] keeps the label as wide as its text, including where the line
  /// offers no maximum width.
  const GlitchButton.link({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    bool external = false,
    bool code = false,
    bool shrinkWrap = false,
    bool loading = false,
    GlitchButtonState? forcedState,
    FocusNode? focusNode,
    bool autofocus = false,
    Key? key,
  }) : this._(
         type: GlitchButtonType.link,
         label: label,
         icon: icon,
         onPressed: onPressed,
         external: external,
         code: code,
         shrinkWrap: shrinkWrap,
         loading: loading,
         forcedState: forcedState,
         focusNode: focusNode,
         autofocus: autofocus,
         key: key,
       );

  static const linkHeight = 24.0;

  /// The glyph the page draws in a [dense] icon button.
  static const denseGlyphSize = 12.0;

  static const iconSize = 16.0;
  static const linkIconSize = 12.0;

  static const ringWidth = 1.0;
  static const insetRingWidth = 2.0;

  static const copiedDuration = Duration(seconds: 1);

  /// What a link shows in place of its text while it loads; the width stays.
  static const loadingLinkMark = '—';

  final GlitchButtonType type;
  final String? label;
  final IconData? icon;

  /// Drawn in the icon's slot in place of [icon]. The stop gauge uses it.
  final Widget? iconChild;

  /// Laid out with [label] and not shown, so the button keeps the wider
  /// face's width. Ping all holds «Stop» this way.
  final String? reserveLabel;

  /// What a screen reader says for an icon-only button, which has no label.
  final String? semanticLabel;
  final VoidCallback? onPressed;
  final GlitchButtonSize size;

  final bool block;

  /// The label takes the lines it needs where the button is bounded narrower
  /// than it, as a [block] button's does.
  final bool wraps;
  final bool loading;
  final bool external;

  /// The link's label is code-s, for a value such as an address.
  final bool code;

  /// The link is as wide as its label, so a line that does not bound it can
  /// still lay it out.
  final bool shrinkWrap;
  final bool confirmsCopy;
  final bool confirmed;
  final bool tonal;
  final bool picked;
  final bool dense;
  final bool dangerGlyph;
  final double glyphSize;

  /// Dense, with a regular icon-btn's slot around it; its glyph is muted too.
  final bool dismisses;

  /// The glyph is `muted-fg` in every state, where a button's own look would
  /// lift it under a pointer or a press.
  final bool mutedGlyph;

  /// A toggle's position, null for every other button.
  final bool? on;

  /// The toggle's row is lit, which lifts an off toggle's glyph to `fg`.
  final bool lit;

  /// The icon button wears the window header's look.
  final bool inWindowHeader;

  /// Draws this state whatever the pointer does: for the card of states in the
  /// gallery and for the goldens, which cannot hold a pointer on ten buttons at
  /// once.
  final GlitchButtonState? forcedState;

  /// The node a remote's D-pad moves the focus to, and whether the button takes
  /// the focus when it first appears.
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<GlitchButton> createState() => _GlitchButtonState();
}

class _GlitchButtonState extends State<GlitchButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _copied = false;
  Timer? _copiedTimer;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  GlitchButtonState get _state {
    final forced = widget.forcedState;
    if (forced != null) return forced;
    if (widget.loading) return GlitchButtonState.loading;
    if (widget.onPressed == null) return GlitchButtonState.disabled;
    if (_copied || widget.confirmed) return GlitchButtonState.copied;
    if (_pressed) return GlitchButtonState.pressed;
    if (_hovered) return GlitchButtonState.hover;
    return GlitchButtonState.calm;
  }

  void _tap() {
    // A loading button stays focusable, so the tap is dropped here rather than
    // by taking the handler away.
    if (widget.loading) return;
    widget.onPressed!();
    if (!widget.confirmsCopy) return;

    _copiedTimer?.cancel();
    setState(() => _copied = true);
    _copiedTimer = Timer(GlitchButton.copiedDuration, () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final state = _state;
    final isLink = widget.type == GlitchButtonType.link;
    final radius = isLink ? 0.0 : tokens.metrics.roundControl;

    Widget target(bool focused) => Material(
      type: MaterialType.transparency,
      child: InkWell(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        onTap: widget.onPressed == null ? null : _tap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        // A loading button still has a tap handler, so it is blocked by hand.
        mouseCursor:
            widget.loading ? SystemMouseCursors.basic : glitchClickCursor,
        // Each state has its own fill in the design, so Material's overlay would
        // tint an already-correct colour a second time.
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        onHighlightChanged: (value) => setState(() => _pressed = value),
        onHover: (value) => setState(() => _hovered = value),
        child:
            isLink
                ? _LinkBody(
                  label: widget.label!,
                  icon: widget.icon,
                  external: widget.external,
                  code: widget.code,
                  shrinkWrap: widget.shrinkWrap,
                  state: state,
                )
                : _ButtonBody(
                  type: widget.type,
                  label: widget.label,
                  reserveLabel: widget.reserveLabel,
                  labelNamedBySemanticLabel: widget.semanticLabel != null,
                  icon: widget.icon,
                  iconChild: widget.iconChild,
                  tonal: widget.tonal,
                  inWindowHeader: widget.inWindowHeader,
                  picked: widget.picked,
                  dense: widget.dense,
                  glyphSize: widget.glyphSize,
                  muted:
                      widget.mutedGlyph ||
                      (widget.on == false &&
                          !widget.lit &&
                          !focused &&
                          state != GlitchButtonState.hover &&
                          state != GlitchButtonState.pressed),
                  dangerGlyph: widget.dangerGlyph,
                  size: widget.size,
                  block: widget.block,
                  wraps: widget.block || widget.wraps,
                  state: state,
                ),
      ),
    );

    final ringed = GlitchKeyboardFocus(
      builder:
          (context, focused) => GlitchFocusRing.around(
            child: target(focused),
            visible:
                widget.forcedState == null
                    ? focused
                    : widget.forcedState == GlitchButtonState.focus,
            radius: radius,
          ),
    );

    final button = Semantics(
      button: true,
      label: widget.semanticLabel,
      enabled: widget.onPressed != null,
      child:
          state == GlitchButtonState.disabled
              ? Opacity(opacity: GlitchMetrics.disabledOpacity, child: ringed)
              : ringed,
    );

    final placed =
        widget.dismisses
            ? SizedBox.square(
              dimension: tokens.metrics.iconButton,
              child: Center(child: button),
            )
            : button;
    // An icon-btn's visual is smaller than a finger: the phone's has a 48 hit
    // area, and one that is 24 (dense) or in a 32 slot reaches it too.
    return widget.type == GlitchButtonType.iconButton
        ? GlitchHitArea(minimum: tokens.metrics.iconButtonHit, child: placed)
        : placed;
  }
}

class _ContentOrLoader extends StatelessWidget {
  const _ContentOrLoader({
    required this.content,
    required this.loader,
    required this.loading,
  });

  final Widget content;
  final Widget loader;
  final bool loading;

  @override
  Widget build(BuildContext context) =>
      loading
          ? Stack(
            alignment: Alignment.center,
            children: [Opacity(opacity: 0, child: content), loader],
          )
          : content;
}

/// Label and glyph colours move with the fill, at the same duration and curve.
class _ContentColor extends StatelessWidget {
  const _ContentColor({required this.color, required this.builder});

  final Color color;
  final Widget Function(Color color) builder;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<Color?>(
    tween: ColorTween(end: color),
    duration: GlitchMotion.stateDuration,
    curve: GlitchMotion.stateCurve,
    builder: (context, animated, _) => builder(animated ?? color),
  );
}

class _ButtonBody extends StatelessWidget {
  const _ButtonBody({
    required this.type,
    required this.label,
    required this.reserveLabel,
    required this.labelNamedBySemanticLabel,
    required this.icon,
    required this.iconChild,
    required this.tonal,
    required this.inWindowHeader,
    required this.picked,
    required this.dense,
    required this.glyphSize,
    required this.muted,
    required this.dangerGlyph,
    required this.size,
    required this.block,
    required this.wraps,
    required this.state,
  });

  final GlitchButtonType type;
  final String? label;
  final String? reserveLabel;

  /// The button's semantic label names it, so the visible word stays out of
  /// the accessibility tree.
  final bool labelNamedBySemanticLabel;
  final IconData? icon;
  final Widget? iconChild;
  final bool tonal;
  final bool inWindowHeader;
  final bool picked;
  final bool dense;
  final double glyphSize;

  /// The glyph is `muted-fg` in every state.
  final bool muted;

  final bool dangerGlyph;
  final GlitchButtonSize size;
  final bool block;
  final bool wraps;
  final GlitchButtonState state;

  bool get _square =>
      type == GlitchButtonType.secondaryIcon ||
      type == GlitchButtonType.iconButton;

  bool get _compact => size == GlitchButtonSize.compact;

  double _height(GlitchMetrics metrics) => switch (type) {
    GlitchButtonType.iconButton =>
      tonal
          ? metrics.iconButtonTonal
          : dense
          ? metrics.iconButtonDense
          : metrics.iconButton,
    GlitchButtonType.secondaryIcon => metrics.control,
    _ => _compact ? metrics.controlCompact : metrics.control,
  };

  bool get _drawsRing =>
      type == GlitchButtonType.secondary ||
      type == GlitchButtonType.secondaryIcon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final scale = metrics.scale;
    final look = GlitchButtonLook.of(
      type,
      state,
      colors: colors,
      effects: tokens.effects,
      tonal: tonal,
      inWindowHeader: inWindowHeader,
      picked: picked,
    );
    final copied = state == GlitchButtonState.copied;
    final ringWidth = GlitchButton.ringWidth * scale;
    final glyph = copied ? tokens.icons.check : icon;
    final labelStyle =
        _compact ? tokens.typography.labelS : tokens.typography.label;
    final padding = _compact ? metrics.controlPadCompact : metrics.controlPad;
    final labelRoom = metrics.spacing2xs;
    // The square stands beside a button whose label has grown, at its height.
    final height =
        type == GlitchButtonType.secondaryIcon
            ? heightHoldingLine(
              context,
              labelStyle,
              minimum: _height(metrics),
              clearance: labelRoom,
            )
            : _height(metrics);

    return _OutlineBehind(
      outline: look.outline,
      radius: metrics.roundControl,
      child: SizedBox(
        width:
            _square
                ? height
                : block
                ? double.infinity
                : null,
        child: AnimatedContainer(
          constraints: BoxConstraints(minHeight: height),
          duration: GlitchMotion.stateDuration,
          curve: GlitchMotion.stateCurve,
          padding:
              _square
                  ? EdgeInsets.zero
                  : EdgeInsets.symmetric(
                    horizontal: padding - (_drawsRing ? ringWidth : 0),
                    vertical: labelRoom - (_drawsRing ? ringWidth : 0),
                  ),
          foregroundDecoration:
              look.insetRing == null
                  ? null
                  : BoxDecoration(
                    borderRadius: BorderRadius.circular(metrics.roundControl),
                    border: Border.all(
                      color: look.insetRing!,
                      width: GlitchButton.insetRingWidth * scale,
                    ),
                  ),
          decoration: BoxDecoration(
            color: look.fill,
            borderRadius: BorderRadius.circular(metrics.roundControl),
            boxShadow: look.shadows,
            // The ring is always laid out, transparent where a state draws none,
            // so the content does not move when one appears.
            border:
                _drawsRing
                    ? Border.all(
                      color: look.ring ?? colors.border.withAlpha(0),
                      width: ringWidth,
                    )
                    : null,
          ),
          child: Align(
            widthFactor: block || _square ? null : 1,
            heightFactor: 1,
            child: _ContentColor(
              color:
                  muted
                      ? colors.mutedFg
                      : dangerGlyph
                      ? colors.dangerFg
                      : look.content,
              builder:
                  (contentColor) => _ContentOrLoader(
                    loading: state == GlitchButtonState.loading,
                    loader: GlitchButtonLoader(
                      bars:
                          _square
                              ? GlitchButtonLoader.squareBarCount
                              : GlitchButtonLoader.fullBarCount,
                    ),
                    content: Row(
                      mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: metrics.spacingXs,
                      children: [
                        if (iconChild != null)
                          SizedBox.square(
                            dimension:
                                (type == GlitchButtonType.iconButton
                                    ? glyphSize
                                    : GlitchButton.iconSize) *
                                scale,
                            child: IconTheme(
                              data: IconThemeData(
                                color:
                                    copied
                                        ? colors.accentGreenFg
                                        : contentColor,
                              ),
                              child: iconChild!,
                            ),
                          )
                        else if (glyph != null)
                          GlyphSlot(
                            icon: glyph,
                            size:
                                type == GlitchButtonType.iconButton
                                    ? glyphSize
                                    : GlitchButton.iconSize,
                            color: copied ? colors.accentGreenFg : contentColor,
                          ),
                        if (label case final label?)
                          Flexible(
                            child: ExcludeSemantics(
                              excluding: labelNamedBySemanticLabel,
                              child: _heldLabel(
                                label,
                                labelStyle,
                                contentColor,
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
    );
  }

  /// A label that [wraps] takes the lines it needs; another keeps to one. [label] stands over an unshown
  /// [reserveLabel], so the slot is the wider of the two and the other face does
  /// not move the neighbours when it appears.
  Widget _heldLabel(String label, TextStyle style, Color color) {
    final shown = Text(
      label,
      maxLines: wraps ? null : 1,
      softWrap: wraps,
      overflow: wraps ? null : TextOverflow.ellipsis,
      textAlign: wraps ? TextAlign.center : null,
      // The glyph stands at the label's left, not at its box's.
      textWidthBasis: TextWidthBasis.longestLine,
      style: style.copyWith(color: color),
    );
    final reserve = reserveLabel;
    if (reserve == null) return shown;
    return Stack(
      alignment: Alignment.center,
      children: [
        ExcludeSemantics(
          child: Visibility(
            visible: false,
            maintainSize: true,
            maintainState: true,
            maintainAnimation: true,
            child: Text(reserve, maxLines: 1, softWrap: false, style: style),
          ),
        ),
        shown,
      ],
    );
  }
}

/// Paints [outline] under [child], and only past its edge, fading with the
/// state change. A shadow behind a translucent fill would show through it
/// while the fill animates in.
class _OutlineBehind extends StatefulWidget {
  const _OutlineBehind({
    required this.outline,
    required this.radius,
    required this.child,
  });

  final List<BoxShadow> outline;
  final double radius;
  final Widget child;

  @override
  State<_OutlineBehind> createState() => _OutlineBehindState();
}

class _OutlineBehindState extends State<_OutlineBehind> {
  // What keeps painting while the outline fades out.
  List<BoxShadow> _fading = const [];

  @override
  Widget build(BuildContext context) {
    if (widget.outline.isNotEmpty) _fading = widget.outline;

    return TweenAnimationBuilder<double>(
      tween: Tween(end: widget.outline.isEmpty ? 0 : 1),
      duration: GlitchMotion.stateDuration,
      curve: GlitchMotion.stateCurve,
      builder:
          (context, visibility, child) => CustomPaint(
            painter: _OutlinePainter(
              shadows: _fading,
              radius: widget.radius,
              visibility: visibility,
            ),
            child: child,
          ),
      child: widget.child,
    );
  }
}

class _OutlinePainter extends CustomPainter {
  _OutlinePainter({
    required this.shadows,
    required this.radius,
    required this.visibility,
  });

  final List<BoxShadow> shadows;
  final double radius;
  final double visibility;

  @override
  void paint(Canvas canvas, Size size) {
    if (visibility <= 0) return;
    final box = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final boxPath = Path()..addRRect(box);
    for (final shadow in shadows) {
      final shifted = Path()..addRRect(box.shift(shadow.offset));
      canvas.drawPath(
        Path.combine(PathOperation.difference, shifted, boxPath),
        Paint()
          ..color = shadow.color.withValues(alpha: shadow.color.a * visibility),
      );
    }
  }

  @override
  bool shouldRepaint(_OutlinePainter old) =>
      old.shadows != shadows ||
      old.radius != radius ||
      old.visibility != visibility;
}

class _LinkBody extends StatelessWidget {
  const _LinkBody({
    required this.label,
    required this.icon,
    required this.external,
    required this.code,
    required this.shrinkWrap,
    required this.state,
  });

  final String label;
  final IconData? icon;
  final bool external;
  final bool code;
  final bool shrinkWrap;
  final GlitchButtonState state;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: GlitchButton.linkHeight * metrics.scale,
      ),
      child: Align(
        widthFactor: 1,
        heightFactor: 1,
        child: _ContentColor(
          color: GlitchButtonLook.linkContent(state, tokens.colors),
          builder:
              (color) => _ContentOrLoader(
                loading: state == GlitchButtonState.loading,
                loader: _LinkLabel(
                  label: GlitchButton.loadingLinkMark,
                  color: color,
                ),
                content: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: metrics.spacing2xs,
                  children: [
                    if (icon case final icon?)
                      GlyphSlot(
                        icon: icon,
                        size: GlitchButton.linkIconSize,
                        color: color,
                      ),
                    if (shrinkWrap)
                      _LinkLabel(label: label, color: color, code: code)
                    else
                      Flexible(
                        child: _LinkLabel(
                          label: label,
                          color: color,
                          code: code,
                        ),
                      ),
                    if (external)
                      GlyphSlot(
                        icon: tokens.icons.externalLink,
                        size: GlitchButton.linkIconSize,
                        color: color,
                      ),
                  ],
                ),
              ),
        ),
      ),
    );
  }
}

/// The link's text with its rule. Flutter cannot offset an underline, so the
/// 1px rule is the bottom edge of the 16 line box, 3px under the baseline as
/// the page draws it, and so passes under the glyphs beside the text and not
/// through them.
class _LinkLabel extends StatelessWidget {
  const _LinkLabel({
    required this.label,
    required this.color,
    this.code = false,
  });

  final String label;
  final Color color;
  final bool code;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: color,
            width: GlitchButton.ringWidth * tokens.metrics.scale,
          ),
        ),
      ),
      child: Text(
        label,
        maxLines: 1,
        softWrap: false,
        overflow: TextOverflow.ellipsis,
        style: (code ? tokens.typography.codeS : tokens.typography.bodyS)
            .copyWith(color: color),
      ),
    );
  }
}
