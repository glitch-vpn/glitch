// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';

/// F13's card: the surface, a border ring, the dialog radius and `spacing-lg`
/// of padding, with no shadow. [GlitchDialog] and the television's typing
/// panel stand in it.
class GlitchDialogCard extends StatelessWidget {
  const GlitchDialogCard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return Material(
      color: tokens.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(metrics.roundDialog),
        side: BorderSide(color: tokens.colors.border, width: metrics.scale),
      ),
      child: Padding(padding: EdgeInsets.all(metrics.spacingLg), child: child),
    );
  }
}
