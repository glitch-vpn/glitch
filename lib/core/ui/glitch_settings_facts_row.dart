// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_tokens.dart';
import 'glitch_settings_group.dart';
import 'glitch_surface.dart';
import 'glyph_slot.dart';

/// One fact of a [GlitchSettingsFactsRow]: a [label] and its [value], set in
/// `code` when the value is read off the screen and typed somewhere else.
class GlitchFact {
  const GlitchFact({
    required this.label,
    required this.value,
    this.code = false,
  });

  final String label;
  final String value;
  final bool code;
}

/// F19's facts row: several facts of one thing that change together in one
/// panel, under one entry. A line per fact, the label in a column as wide as
/// the longest, 16 to the value, which wraps in its own column and is never
/// cut; one › ends the row on its centre line. The whole row is the one
/// target. It has no title of its own: the facts' labels name it, and
/// [semanticLabel] names the panel it opens for a screen reader.
class GlitchSettingsFactsRow extends StatelessWidget {
  const GlitchSettingsFactsRow({
    required this.facts,
    required this.semanticLabel,
    this.onTap,
    super.key,
  });

  final List<GlitchFact> facts;
  final String semanticLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    final table = Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth()},
      children: [
        for (final (index, fact) in facts.indexed)
          TableRow(
            children: [
              Padding(
                padding: EdgeInsets.only(
                  right: metrics.spacingMd,
                  top: index == 0 ? 0 : metrics.spacing2xs,
                ),
                child: Text(
                  fact.label,
                  maxLines: 1,
                  style: tokens.typography.labelS.copyWith(
                    color: colors.mutedFg,
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(
                  top: index == 0 ? 0 : metrics.spacing2xs,
                ),
                child: Text(
                  fact.value,
                  style: (fact.code
                          ? tokens.typography.code
                          : tokens.typography.body)
                      .copyWith(color: colors.fg),
                ),
              ),
            ],
          ),
      ],
    );

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      onTap: onTap,
      child: GlitchSurface(
        calm: colors.surface,
        onTap: onTap,
        decoration: (fill, _) => BoxDecoration(color: fill),
        child: Padding(
          padding: EdgeInsets.all(metrics.spacingSm),
          child: Row(
            spacing: metrics.spacingSm,
            children: [
              Expanded(child: table),
              GlyphSlot(
                icon: tokens.icons.expand,
                size: GlitchSettingsRow.trailSize,
                color: colors.mutedFg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
