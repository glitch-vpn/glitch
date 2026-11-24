// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glyph_slot.dart';

/// A state of K38's body laid out as K3's empty state is: centred in what the
/// body leaves, a [leading] mark over its [content] (Send to TV's sent, Receive
/// from TV's receiving, AM27 and AM28).
class LinkStateLayout extends StatelessWidget {
  const LinkStateLayout({
    required this.leading,
    required this.content,
    super.key,
  });

  /// The state's glyph, drawn at K3's size in [color].
  LinkStateLayout.glyph({
    required IconData icon,
    required Color color,
    required this.content,
    super.key,
  }) : leading = GlyphSlot(icon: icon, size: _glyphSize, color: color);

  static const _glyphSize = 32.0;

  final Widget leading;
  final Widget content;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: metrics.spacing2xl,
        horizontal: metrics.spacingMd,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: metrics.spacingSm,
        children: [leading, content],
      ),
    );
  }
}
