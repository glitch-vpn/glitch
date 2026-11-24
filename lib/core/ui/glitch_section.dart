// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_focus_group.dart';

/// A section's caption: the overline role, upper-cased here because the role
/// leaves the case to its writer.
class GlitchSectionTitle extends StatelessWidget {
  const GlitchSectionTitle(this.title, {this.color, super.key});

  final String title;

  /// `muted-fg` unless a bar's own tone is asked for.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      title.toUpperCase(),
      style: tokens.typography.overline.copyWith(
        color: color ?? tokens.colors.mutedFg,
      ),
    );
  }
}

/// [GlitchSectionTitle] as a sliver, `spacing-sm` above the content that
/// follows it and [top] below whatever precedes it.
class GlitchSectionTitleSliver extends StatelessWidget {
  const GlitchSectionTitleSliver(this.title, {this.top = 0, super.key});

  final String title;
  final double top;

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: EdgeInsets.only(
          top: top,
          bottom: context.tokens.metrics.spacingSm,
        ),
        child: GlitchSectionTitle(title),
      ),
    );
  }
}

/// A section of a page: its [GlitchSectionTitle], then its [children], each
/// [spacing] apart (`spacing-sm` unless given). The title's line and that gap
/// are `TvLayout.overlineLine`'s other copy.
class GlitchSection extends StatelessWidget {
  const GlitchSection({
    required this.title,
    required this.children,
    this.spacing,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final double? spacing;

  @override
  Widget build(BuildContext context) {
    return GlitchFocusGroup(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing ?? context.tokens.metrics.spacingSm,
        children: [GlitchSectionTitle(title), ...children],
      ),
    );
  }
}
