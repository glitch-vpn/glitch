// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';

/// Dismissal differs by form factor rather than by dialog: a phone has a back
/// gesture and expects a tap outside, a desktop window has neither, so the
/// design notches a cross into the card instead of putting one inside it.
///
/// The surface, the stroke and the corners belong here rather than to the
/// content: the card's top-right corner is square only for as long as the cross
/// fills that step, which is a fact about the pairing and not about whatever the
/// card holds.
class GlitchModal extends StatelessWidget {
  const GlitchModal({
    required this.child,
    required this.onDismiss,
    required this.maxWidth,
    required this.notched,
    this.maxHeight,
    super.key,
  });

  static const closeSize = 48.0;

  /// The scrim's background blur radius, which Figma states in pixels and the
  /// token set has no scalar for.
  static const scrimBlur = 6.0;

  final Widget child;
  final VoidCallback onDismiss;
  final double maxWidth;
  final double? maxHeight;

  /// The desktop's form, with the cross notched beside the card.
  final bool notched;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final corner = Radius.circular(tokens.metrics.roundDialog);
    final stroke = BorderSide(color: colors.border, width: scale);

    final card = ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth * scale,
        maxHeight: maxHeight == null ? double.infinity : maxHeight! * scale,
      ),
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape:
            notched
                ? _OpenSideBorder(
                  openSide: _OpenSide.right,
                  side: stroke,
                  borderRadius: BorderRadius.only(
                    topLeft: corner,
                    bottomRight: corner,
                    bottomLeft: corner,
                  ),
                )
                : RoundedRectangleBorder(
                  side: stroke,
                  borderRadius: BorderRadius.all(corner),
                ),
        child: child,
      ),
    );

    final content =
        notched
            ? Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Flexible(child: card),
                _ModalClose(onPressed: onDismiss),
              ],
            )
            : card;

    return GestureDetector(
      onTap: onDismiss,
      child: BackdropFilter(
        filter: ImageFilter.blur(
          sigmaX: GlitchModal.scrimBlur * scale,
          sigmaY: GlitchModal.scrimBlur * scale,
        ),
        child: ColoredBox(
          color: colors.overlayInverse,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(tokens.metrics.spacingMd),
              child: GestureDetector(onTap: () {}, child: content),
            ),
          ),
        ),
      ),
    );
  }
}

class _ModalClose extends StatelessWidget {
  const _ModalClose({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final scale = tokens.metrics.scale;
    final corner = Radius.circular(tokens.metrics.roundCard);
    final size = GlitchModal.closeSize * scale;

    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: colors.surface,
        clipBehavior: Clip.antiAlias,
        shape: _OpenSideBorder(
          openSide: _OpenSide.left,
          side: BorderSide(color: colors.border, width: scale),
          borderRadius: BorderRadius.only(
            topRight: corner,
            bottomRight: corner,
          ),
        ),
        child: InkWell(
          onTap: onPressed,
          child: Icon(
            tokens.icons.close,
            size: tokens.metrics.iconMd,
            color: colors.fg,
          ),
        ),
      ),
    );
  }
}

enum _OpenSide { left, right }

/// The card and the cross meet with neither of them stroking the shared edge,
/// so the pair carries one outline instead of a doubled seam. Flutter refuses a
/// per-side [Border] together with a border radius, so the perimeter is walked
/// by hand and the open edge is simply left out of the path.
class _OpenSideBorder extends RoundedRectangleBorder {
  const _OpenSideBorder({
    required this.openSide,
    required super.side,
    required super.borderRadius,
  });

  final _OpenSide openSide;

  @override
  _OpenSideBorder copyWith({
    BorderSide? side,
    BorderRadiusGeometry? borderRadius,
  }) => _OpenSideBorder(
    openSide: openSide,
    side: side ?? this.side,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  ShapeBorder scale(double t) => _OpenSideBorder(
    openSide: openSide,
    side: side.scale(t),
    borderRadius: borderRadius * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) =>
      a is _OpenSideBorder && a.openSide == openSide
          ? _lerp(a, this, t)
          : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is _OpenSideBorder && b.openSide == openSide
          ? _lerp(this, b, t)
          : super.lerpTo(b, t);

  static _OpenSideBorder _lerp(
    _OpenSideBorder a,
    _OpenSideBorder b,
    double t,
  ) => _OpenSideBorder(
    openSide: a.openSide,
    side: BorderSide.lerp(a.side, b.side, t),
    borderRadius: BorderRadiusGeometry.lerp(a.borderRadius, b.borderRadius, t)!,
  );

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    if (side.style == BorderStyle.none || side.width == 0) return;

    final centre = borderRadius
        .resolve(textDirection)
        .toRRect(rect)
        .deflate(side.width / 2);

    // Butt caps would stop the run half a stroke short of the open edge, which
    // is the one place the two shapes have to meet without a gap.
    canvas.drawPath(
      _perimeter(centre),
      side.toPaint()..strokeCap = StrokeCap.square,
    );
  }

  Path _perimeter(RRect r) {
    final path = Path();

    if (openSide == _OpenSide.right) {
      path.moveTo(r.right, r.top + r.trRadiusY);
      _corner(path, Offset(r.right - r.trRadiusX, r.top), r.trRadius, false);
      path.lineTo(r.left + r.tlRadiusX, r.top);
      _corner(path, Offset(r.left, r.top + r.tlRadiusY), r.tlRadius, false);
      path.lineTo(r.left, r.bottom - r.blRadiusY);
      _corner(path, Offset(r.left + r.blRadiusX, r.bottom), r.blRadius, false);
      path.lineTo(r.right - r.brRadiusX, r.bottom);
      _corner(path, Offset(r.right, r.bottom - r.brRadiusY), r.brRadius, false);
      return path;
    }

    path.moveTo(r.left, r.top + r.tlRadiusY);
    _corner(path, Offset(r.left + r.tlRadiusX, r.top), r.tlRadius, true);
    path.lineTo(r.right - r.trRadiusX, r.top);
    _corner(path, Offset(r.right, r.top + r.trRadiusY), r.trRadius, true);
    path.lineTo(r.right, r.bottom - r.brRadiusY);
    _corner(path, Offset(r.right - r.brRadiusX, r.bottom), r.brRadius, true);
    path.lineTo(r.left + r.blRadiusX, r.bottom);
    _corner(path, Offset(r.left, r.bottom - r.blRadiusY), r.blRadius, true);
    return path;
  }

  static void _corner(Path path, Offset to, Radius radius, bool clockwise) {
    if (radius.x <= 0 || radius.y <= 0) {
      path.lineTo(to.dx, to.dy);
      return;
    }
    path.arcToPoint(to, radius: radius, clockwise: clockwise);
  }

  @override
  bool operator ==(Object other) =>
      super == other && other is _OpenSideBorder && other.openSide == openSide;

  @override
  int get hashCode => Object.hash(super.hashCode, openSide);
}
