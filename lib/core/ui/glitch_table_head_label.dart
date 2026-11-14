// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';

/// A table column's caption: the overline role in `muted-fg`, upper-cased here
/// because the role leaves the case to its writer, on one line.
class GlitchTableHeadLabel extends StatelessWidget {
  const GlitchTableHeadLabel(
    this.text, {
    this.textAlign,
    this.overflow = TextOverflow.ellipsis,
    this.softWrap,
    super.key,
  });

  final String text;
  final TextAlign? textAlign;
  final TextOverflow overflow;
  final bool? softWrap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      text.toUpperCase(),
      maxLines: 1,
      softWrap: softWrap,
      overflow: overflow,
      textAlign: textAlign,
      style: tokens.typography.overline.copyWith(color: tokens.colors.mutedFg),
    );
  }
}
