// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';

/// A labelled setting of a panel, K19: the label over the control, across the
/// panel's body on the sheet and on the drawer alike.
class SettingsFieldRow extends StatelessWidget {
  const SettingsFieldRow({required this.label, required this.child, super.key});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: tokens.metrics.spacingXs,
      children: [
        Text(
          label,
          style: tokens.typography.rowTitle.copyWith(color: tokens.colors.fg),
        ),
        child,
      ],
    );
  }
}
