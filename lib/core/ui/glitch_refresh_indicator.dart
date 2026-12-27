// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';

/// Pull-to-refresh over a scrollable [child], in the app's colours.
class GlitchRefreshIndicator extends StatelessWidget {
  const GlitchRefreshIndicator({
    required this.onRefresh,
    required this.child,
    this.edge = 0,
    super.key,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  /// How far under the scrollable's top the indicator comes out: under what
  /// stays there.
  final double edge;

  @override
  Widget build(BuildContext context) {
    final colors = context.tokens.colors;

    return RefreshIndicator(
      color: colors.fg,
      backgroundColor: colors.surface2,
      edgeOffset: edge,
      onRefresh: onRefresh,
      child: child,
    );
  }
}
