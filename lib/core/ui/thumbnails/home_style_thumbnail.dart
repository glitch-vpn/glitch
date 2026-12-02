// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../data/db/tables.dart';
import '../../theme/glitch_colors.dart';
import '../../theme/glitch_tokens.dart';
import '../glitch_surface.dart';

/// A Home in miniature (K43): the screen as `bg` in a `border` ring, and in it
/// only what tells one Home from another, in blocks of `surface3`. The
/// phone's screen is 44 by 88, about its 390 by 844, and the desktop's window
/// 80 by 56 with the rail's strip at its left. The phone has no Table, and its
/// screen draws Button's.
class HomeStyleThumbnail extends StatelessWidget {
  const HomeStyleThumbnail({
    required this.style,
    required this.desktop,
    super.key,
  });

  final HomeStyle style;

  /// Whether the desktop's window is drawn rather than the phone's screen.
  final bool desktop;

  static const _phoneSize = Size(44, 88);
  static const _windowSize = Size(80, 56);

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    final radius = BorderRadius.circular(
      desktop ? tokens.metrics.roundXs : tokens.metrics.roundControl,
    );
    final art = _HomeArt(colors: tokens.colors, scale: scale);
    final shapes =
        desktop
            ? switch (style) {
              HomeStyle.button => art.desktopButton(),
              HomeStyle.list => art.desktopList(),
              HomeStyle.table => art.desktopTable(),
            }
            : switch (style) {
              HomeStyle.button || HomeStyle.table => art.phoneButton(),
              HomeStyle.list => art.phoneList(),
            };

    return ExcludeSemantics(
      child: SizedBox.fromSize(
        size: (desktop ? _windowSize : _phoneSize) * scale,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.colors.bg,
            borderRadius: radius,
          ),
          position: DecorationPosition.background,
          child: DecoratedBox(
            decoration: surfaceRing(tokens.colors.border, radius, scale),
            position: DecorationPosition.foreground,
            child: ClipRRect(
              borderRadius: radius,
              child: Stack(children: shapes),
            ),
          ),
        ),
      ),
    );
  }
}

/// The shapes of each Home, written in the design's pixels and drawn at the
/// interface scale.
class _HomeArt {
  const _HomeArt({required this.colors, required this.scale});

  final GlitchColors colors;
  final double scale;

  Widget _block(
    double left,
    double top,
    double width,
    double height, {
    Color? color,
    double radius = 1,
  }) => Positioned(
    left: left * scale,
    top: top * scale,
    width: width * scale,
    height: height * scale,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: color ?? colors.surface3,
        borderRadius: BorderRadius.circular(radius * scale),
      ),
    ),
  );

  Widget _connectDot(double left, double top, double size) => Positioned(
    left: left * scale,
    top: top * scale,
    width: size * scale,
    height: size * scale,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.accentBgBlue,
        border: Border.all(color: colors.accentBlueFg, width: scale),
      ),
    ),
  );

  Widget _playDot(double left, double top, double size) => Positioned(
    left: left * scale,
    top: top * scale,
    width: size * scale,
    height: size * scale,
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.accentBlueFg,
      ),
    ),
  );

  List<Widget> _rows(
    double left,
    double top,
    double width,
    int count, {
    double height = 4,
  }) {
    const gap = 3.0;
    return [
      for (var i = 0; i < count; i++)
        _block(left, top + i * (height + gap), width, height),
    ];
  }

  Widget _rail() => _block(0, 0, 6, 56, color: colors.surface, radius: 0);

  /// The large Connect, its status and the server's button, the navigation at
  /// the bottom.
  List<Widget> phoneButton() => [
    _connectDot(10, 16, 24),
    _block(14, 46, 16, 2, color: colors.mutedFg),
    _block(6, 56, 32, 8, radius: 2),
    _block(12, 76, 20, 6, radius: 3),
  ];

  /// The status line, the servers on the page, the navigation with Play beside
  /// it.
  List<Widget> phoneList() => [
    _block(6, 8, 20, 2, color: colors.mutedFg),
    ..._rows(6, 16, 32, 7),
    _block(8, 76, 18, 6, radius: 3),
    _playDot(29, 75, 8),
  ];

  List<Widget> desktopButton() => [
    _rail(),
    _connectDot(35, 9, 18),
    _block(36, 32, 16, 2, color: colors.mutedFg),
    _block(28, 39, 32, 6, radius: 2),
    _block(6, 50, 74, 6, color: colors.surface, radius: 0),
  ];

  List<Widget> desktopList() => [
    _rail(),
    ..._rows(10, 6, 12, 5, height: 3),
    ..._rows(26, 6, 48, 6),
    _playDot(46, 46, 8),
  ];

  List<Widget> desktopTable() => [
    _rail(),
    _block(10, 5, 42, 2, color: colors.mutedFg),
    ..._rows(10, 10, 42, 7, height: 3),
    _block(56, 0, 1, 56, color: colors.border, radius: 0),
    _connectDot(62, 6, 12),
    ..._rows(60, 23, 16, 3, height: 2),
  ];
}
