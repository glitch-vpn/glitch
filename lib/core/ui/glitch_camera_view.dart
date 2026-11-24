// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_button.dart';
import 'glyph_slot.dart';
import 'glitch_surface.dart';

/// What F20's square shows.
enum GlitchCameraState {
  /// The feed under the framing square.
  scanning,

  /// No feed: the access is off, and [GlitchCameraView.onAllow] asks again.
  denied,

  /// No feed: there is no camera, or another app holds it.
  unavailable,
}

/// F20, the camera view of the QR scanner: a square across the column on the
/// page's `bg` with the `border` ring. The caller supplies the [feed] widget;
/// a state without feed shows its notice in the middle.
class GlitchCameraView extends StatelessWidget {
  const GlitchCameraView({
    required this.state,
    required this.deniedLabel,
    required this.unavailableLabel,
    required this.allowLabel,
    this.feed,
    this.onAllow,
    this.content,
    super.key,
  });

  /// The framing square's side; it never takes more than two thirds of the
  /// view's own.
  static const framingSide = 240.0;
  static const framingMaxShare = 2 / 3;

  /// The glyph over the notice.
  static const noticeIconSize = 32.0;

  final GlitchCameraState state;
  final String deniedLabel;
  final String unavailableLabel;
  final String allowLabel;
  final Widget? feed;
  final VoidCallback? onAllow;

  /// What a read led to, in the camera's place: the square keeps its size and
  /// stands without the framing square.
  final Widget? content;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final radius = BorderRadius.circular(metrics.roundCard);

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(color: colors.bg, borderRadius: radius),
        foregroundDecoration: surfaceRing(colors.border, radius, metrics.scale),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (state == GlitchCameraState.scanning &&
                feed != null &&
                content == null)
              ClipRRect(borderRadius: radius, child: feed),
            Center(
              child: switch (state) {
                _ when content != null => content!,
                GlitchCameraState.scanning => const _FramingSquare(),
                GlitchCameraState.denied => _Notice(
                  label: deniedLabel,
                  action: GlitchButton.secondary(
                    label: allowLabel,
                    onPressed: onAllow,
                  ),
                ),
                GlitchCameraState.unavailable => _Notice(
                  label: unavailableLabel,
                ),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _FramingSquare extends StatelessWidget {
  const _FramingSquare();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return LayoutBuilder(
      builder: (context, constraints) {
        final drawn = (GlitchCameraView.framingSide * metrics.scale).clamp(
          0.0,
          constraints.maxWidth * GlitchCameraView.framingMaxShare,
        );
        return SizedBox.square(
          dimension: drawn,
          child: DecoratedBox(
            decoration: surfaceRing(
              tokens.colors.accentBlue,
              BorderRadius.circular(metrics.roundCard),
              metrics.scale,
            ),
          ),
        );
      },
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.label, this.action});

  final String label;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: metrics.spacingLg,
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          spacing: metrics.spacingSm,
          children: [
            GlyphSlot(
              icon: tokens.icons.scanQr,
              size: GlitchCameraView.noticeIconSize,
              color: tokens.colors.mutedFg,
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: tokens.typography.body.copyWith(
                color: tokens.colors.strongMuted,
              ),
            ),
          ],
        ),
        if (action case final action?) action,
      ],
    );
  }
}
