// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_field.dart';

/// A field row of K19 and K15: the label in a 240 column and the control beside
/// it on the desktop, the label over the control on the phone.
class SettingsFieldRow extends StatelessWidget {
  const SettingsFieldRow({required this.label, required this.child, super.key});

  static const labelColumn = 240.0;

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = Text(
      label,
      style: tokens.typography.rowTitle.copyWith(color: tokens.colors.fg),
    );

    if (!context.shellMode.isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: tokens.metrics.spacingXs,
        children: [text, child],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: labelColumn * tokens.metrics.scale,
          height: GlitchField.regularHeight * tokens.metrics.scale,
          child: Align(alignment: Alignment.centerLeft, child: text),
        ),
        Expanded(child: child),
      ],
    );
  }
}
