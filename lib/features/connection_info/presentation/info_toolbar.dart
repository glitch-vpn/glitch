// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';

/// The desktop's toolbar line of an Info tab, the logs' and the inspector's:
/// [children] in a row across a [height]-high box. A border under the line is
/// the caller's.
class InfoToolbar extends StatelessWidget {
  const InfoToolbar({required this.children, super.key});

  /// The line's height, in design pixels.
  static const height = 48.0;

  /// Every control of the toolbar, desktop and phone, stands in a box this
  /// high, in design pixels.
  static const controlHeight = 32.0;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return SizedBox(
      height: height * metrics.scale,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: metrics.spacingLg),
        child: Row(spacing: metrics.spacingSm, children: children),
      ),
    );
  }
}
