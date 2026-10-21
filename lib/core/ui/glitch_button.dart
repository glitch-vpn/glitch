// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';

import '../theme/glitch_motion.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_button_loader.dart';
import 'glitch_button_look.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';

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
    this.size = GlitchButtonSize.regular,
    this.block = false,
    this.loading = false,
    this.external = false,
    this.confirmsCopy = false,
    this.forcedState,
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
         key: key,
       );

  /// With [confirmsCopy] the icon turns into a check for [copiedDuration] after
  /// a tap, and the label stays.
  const GlitchButton.secondary({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    GlitchButtonSize size = GlitchButtonSize.regular,
    bool block = false,
    bool loading = false,
    bool confirmsCopy = false,
    GlitchButtonState? forcedState,
    Key? key,
  }) : this._(
         type: GlitchButtonType.secondary,
         label: label,
         icon: icon,
         onPressed: onPressed,
         size: size,
         block: block,
         loading: loading,
         confirmsCopy: confirmsCopy,
         forcedState: forcedState,
         key: key,
       );

  const GlitchButton.secondaryIcon({
    required IconData icon,
    required VoidCallback? onPressed,
    bool loading = false,
    bool confirmsCopy = false,
    GlitchButtonState? forcedState,
    Key? key,
  }) : this._(
         type: GlitchButtonType.secondaryIcon,
         icon: icon,
         onPressed: onPressed,
         loading: loading,
         confirmsCopy: confirmsCopy,
         forcedState: forcedState,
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
         key: key,
       );

  const GlitchButton.icon({
    required IconData icon,
    required VoidCallback? onPressed,
    bool loading = false,
    bool confirmsCopy = false,
    GlitchButtonState? forcedState,
    Key? key,
  }) : this._(
         type: GlitchButtonType.iconButton,
         icon: icon,
         onPressed: onPressed,
         loading: loading,
         confirmsCopy: confirmsCopy,
         forcedState: forcedState,
         key: key,
       );

  /// [external] ends the link in the arrow that says it opens the browser.
  const GlitchButton.link({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    bool external = false,
    bool loading = false,
    GlitchButtonState? forcedState,
    Key? key,
  }) : this._(
         type: GlitchButtonType.link,
         label: label,
         icon: icon,
         onPressed: onPressed,
         external: external,
         loading: loading,
         forcedState: forcedState,
         key: key,
       );

  static const regularHeight = 40.0;
  static const compactHeight = 32.0;
  static const iconButtonSize = 32.0;
  static const linkHeight = 24.0;

  static const iconSize = 16.0;
  static const externalIconSize = 12.0;

  static const ringWidth = 1.0;
  static const focusRingWidth = 2.0;
  static const focusRingOffset = 2.0;

  static const disabledOpacity = 0.4;

  static const copiedDuration = Duration(seconds: 1);

  /// What a link shows in place of its text while it loads; the width stays.
  static const loadingLinkMark = '—';

  final GlitchButtonType type;
  final String? label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final GlitchButtonSize size;

  final bool block;
  final bool loading;
  final bool external;
  final bool confirmsCopy;

  /// Draws this state whatever the pointer does: for the card of states in the
  /// gallery and for the goldens, which cannot hold a pointer on ten buttons at
  /// once.
  final GlitchButtonState? forcedState;

  @override
  State<GlitchButton> createState() => _GlitchButtonState();
}

class _GlitchButtonState extends State<GlitchButton> {
  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;
  bool _copied = false;
  Timer? _copiedTimer;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightMode);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightMode);
    _copiedTimer?.cancel();
    super.dispose();
  }

  void _onHighlightMode(FocusHighlightMode _) => setState(() {});

  bool get _focusVisible =>
      _focused &&
      FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

  bool get _showsFocusRing =>
      widget.forcedState == null
          ? _focusVisible
          : widget.forcedState == GlitchButtonState.focus;

  bool get _blocked => widget.onPressed == null || widget.loading;

  GlitchButtonState get _state {
    final forced = widget.forcedState;
    if (forced != null) return forced;
    if (widget.loading) return GlitchButtonState.loading;
    if (widget.onPressed == null) return GlitchButtonState.disabled;
    if (_copied) return GlitchButtonState.copied;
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
    final scale = tokens.metrics.scale;
    final state = _state;
    final isLink = widget.type == GlitchButtonType.link;
    final radius = isLink ? 0.0 : tokens.metrics.roundControl;
    final reach =
        (GlitchButton.focusRingOffset + GlitchButton.focusRingWidth) * scale;

    final target = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: widget.onPressed == null ? null : _tap,
        customBorder: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        mouseCursor:
            widget.onPressed == null
                ? SystemMouseCursors.forbidden
                : _blocked
                ? SystemMouseCursors.basic
                : SystemMouseCursors.click,
        // Each state has its own fill in the design, so Material's overlay would
        // tint an already-correct colour a second time.
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        onHighlightChanged: (value) => setState(() => _pressed = value),
        onHover: (value) => setState(() => _hovered = value),
        onFocusChange: (value) => setState(() => _focused = value),
        child:
            isLink
                ? _LinkBody(
                  label: widget.label!,
                  icon: widget.icon,
                  external: widget.external,
                  state: state,
                )
                : _ButtonBody(
                  type: widget.type,
                  label: widget.label,
                  icon: widget.icon,
                  size: widget.size,
                  block: widget.block,
                  state: state,
                ),
      ),
    );

    final ringed = Stack(
      clipBehavior: Clip.none,
      children: [
        target,
        if (_showsFocusRing)
          Positioned(
            left: -reach,
            top: -reach,
            right: -reach,
            bottom: -reach,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(
                    radius == 0 ? 0 : radius + reach,
                  ),
                  border: Border.all(
                    color: tokens.colors.accentBlue,
                    width: GlitchButton.focusRingWidth * scale,
                  ),
                ),
              ),
            ),
          ),
      ],
    );

    return Semantics(
      button: true,
      enabled: widget.onPressed != null,
      child:
          state == GlitchButtonState.disabled
              ? Opacity(opacity: GlitchButton.disabledOpacity, child: ringed)
              : ringed,
    );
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
    duration: GlitchMotion.buttonStateDuration,
    curve: GlitchMotion.buttonStateCurve,
    builder: (context, animated, _) => builder(animated ?? color),
  );
}

class _ButtonBody extends StatelessWidget {
  const _ButtonBody({
    required this.type,
    required this.label,
    required this.icon,
    required this.size,
    required this.block,
    required this.state,
  });

  final GlitchButtonType type;
  final String? label;
  final IconData? icon;
  final GlitchButtonSize size;
  final bool block;
  final GlitchButtonState state;

  bool get _square =>
      type == GlitchButtonType.secondaryIcon ||
      type == GlitchButtonType.iconButton;

  bool get _compact => size == GlitchButtonSize.compact;

  double get _height => switch (type) {
    GlitchButtonType.iconButton => GlitchButton.iconButtonSize,
    GlitchButtonType.secondaryIcon => GlitchButton.regularHeight,
    _ => _compact ? GlitchButton.compactHeight : GlitchButton.regularHeight,
  };

  bool get _drawsRing =>
      type == GlitchButtonType.secondary ||
      type == GlitchButtonType.secondaryIcon ||
      type == GlitchButtonType.iconButton;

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
    );
    final copied = state == GlitchButtonState.copied;
    final ringWidth = GlitchButton.ringWidth * scale;
    final glyph = copied ? tokens.icons.check : icon;
    final labelStyle =
        _compact ? tokens.typography.labelS : tokens.typography.label;
    final padding = _compact ? metrics.spacingSm : metrics.spacingMd;

    return SizedBox(
      width:
          _square
              ? _height * scale
              : block
              ? double.infinity
              : null,
      height: _height * scale,
      child: AnimatedContainer(
        duration: GlitchMotion.buttonStateDuration,
        curve: GlitchMotion.buttonStateCurve,
        padding: EdgeInsets.symmetric(
          horizontal: _square ? 0 : padding - (_drawsRing ? ringWidth : 0),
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
          child: _ContentColor(
            color: look.content,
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
                      if (glyph != null)
                        GlyphSlot(
                          icon: glyph,
                          size: GlitchButton.iconSize,
                          color: copied ? colors.accentGreen : contentColor,
                        ),
                      if (label case final label?)
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.ellipsis,
                            style: labelStyle.copyWith(color: contentColor),
                          ),
                        ),
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

class _LinkBody extends StatelessWidget {
  const _LinkBody({
    required this.label,
    required this.icon,
    required this.external,
    required this.state,
  });

  final String label;
  final IconData? icon;
  final bool external;
  final GlitchButtonState state;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return SizedBox(
      height: GlitchButton.linkHeight * metrics.scale,
      child: Align(
        widthFactor: 1,
        child: _ContentColor(
          color: GlitchButtonLook.linkContent(state, tokens.colors),
          builder:
              (color) => _ContentOrLoader(
                loading: state == GlitchButtonState.loading,
                loader: Text(
                  GlitchButton.loadingLinkMark,
                  style: tokens.typography.bodyS.copyWith(
                    color: color,
                    decoration: TextDecoration.underline,
                    decorationColor: color,
                  ),
                ),
                content: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: metrics.spacing2xs,
                  children: [
                    if (icon case final icon?)
                      GlyphSlot(
                        icon: icon,
                        size: GlitchButton.iconSize,
                        color: color,
                      ),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.ellipsis,
                        // Flutter cannot offset an underline, so the design's 3px
                        // is the font's own distance.
                        style: tokens.typography.bodyS.copyWith(
                          color: color,
                          decoration: TextDecoration.underline,
                          decorationColor: color,
                        ),
                      ),
                    ),
                    if (external)
                      GlyphSlot(
                        icon: tokens.icons.externalLink,
                        size: GlitchButton.externalIconSize,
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
