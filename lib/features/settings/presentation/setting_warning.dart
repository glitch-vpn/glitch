// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glyph_slot.dart';

/// A warning beside a setting: the mark, then the words.
class SettingWarning extends StatelessWidget {
  const SettingWarning({required this.text, super.key});

  final String text;

  static const markSize = 12.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Row(
      children: [
        GlyphSlot(
          icon: tokens.icons.warning,
          size: markSize,
          color: tokens.colors.warningMark,
        ),
        SizedBox(width: tokens.metrics.spacing2xs),
        Flexible(
          child: Text(
            text,
            style: tokens.typography.bodyS.copyWith(
              color: tokens.colors.warningFg,
            ),
          ),
        ),
      ],
    );
  }
}
