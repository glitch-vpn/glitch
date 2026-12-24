// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../theme/glitch_metrics.dart';
import '../theme/glitch_tokens.dart';
import 'glitch_checkbox.dart';
import 'glitch_radio.dart';
import 'glitch_surface.dart';
import 'control_semantics.dart';

/// One choice of a set (K16, `ChoiceRow`): the F3 radio (the F3 checkbox when
/// [checkbox] says several are ticked together), an optional 24 lead,
/// the label, an optional wrapping [description] under it, and a hint at the end.
/// The radio alone says which is picked. A choice that cannot be taken drops to
/// 0.4 and says why in [hint].
class StandardChoiceRow extends StatelessWidget {
  const StandardChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.lead,
    this.hint,
    this.description,
    this.warning,
    this.address = false,
    this.enabled = true,
    this.checkbox = false,
    this.grouped = false,
    this.lifted = false,
    super.key,
  });

  /// The padding of what stands under the row's label: the row's padding, the
  /// radio and the gap, so it lines up with the label.
  static EdgeInsets underLabel(GlitchMetrics metrics) => EdgeInsets.only(
    left:
        metrics.spacingSm +
        GlitchRadio.size * metrics.scale +
        metrics.spacingSm,
    right: metrics.spacingSm,
  );

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget? lead;

  /// One of several choices ticked together: the checkbox leads instead of the
  /// radio.
  final bool checkbox;
  final String? hint;

  /// A body-s `muted-fg` second line under the label that wraps and is never
  /// cut; it makes the row the tall one, 56 on the phone and 48 on the desktop.
  final String? description;

  /// A one-line body-s `warning-fg` line under the label, which makes the row
  /// the tall one.
  final String? warning;

  /// The [description] is an address: `code-s`, wrapping at its tokens' reach
  /// and never cut.
  final bool address;
  final bool enabled;

  /// A row of an F19 block: square, the block draws the fill and the lines.
  final bool grouped;

  /// The row holds the television's D-pad: the fill the pointer gives it.
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final hasSecondLine = description != null || warning != null;
    final titleSize = tokens.typography.rowTitle.fontSize!;
    final leadSize =
        24 *
        metrics.scale *
        MediaQuery.textScalerOf(context).scale(titleSize) /
        titleSize;

    return ControlSemantics(
      oneOfGroup: !checkbox,
      checked: selected,
      label: label,
      onTap: enabled ? onTap : null,
      child: GlitchSurface(
        calm: lifted ? colors.surface2 : Colors.transparent,
        hovered: colors.surface2,
        pressed: colors.surface3,
        enabled: enabled,
        onTap: enabled ? onTap : null,
        decoration:
            (fill, _) => BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(
                grouped ? 0 : metrics.roundCard,
              ),
            ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: hasSecondLine ? metrics.listRowTall : metrics.listRow,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: metrics.spacingSm,
              vertical: hasSecondLine ? metrics.spacingXs : 0,
            ),
            child: Row(
              spacing: metrics.spacingSm,
              children: [
                if (checkbox)
                  GlitchCheckbox(value: selected, enabled: enabled)
                else
                  GlitchRadio(value: selected, enabled: enabled),
                if (lead != null)
                  Opacity(
                    opacity: enabled ? 1 : 0.4,
                    child: SizedBox.square(
                      dimension: leadSize,
                      child: Center(child: lead),
                    ),
                  ),
                _labelSlot(
                  child: Opacity(
                    opacity: enabled ? 1 : 0.4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: metrics.spacing2xs,
                      children: [
                        Text(
                          label,
                          maxLines: description == null ? 1 : null,
                          overflow:
                              description == null
                                  ? TextOverflow.ellipsis
                                  : null,
                          style: tokens.typography.rowTitle.copyWith(
                            color: colors.fg,
                          ),
                        ),
                        if (description case final note?)
                          Text(
                            note,
                            style: (address
                                    ? tokens.typography.codeS
                                    : tokens.typography.bodyS)
                                .copyWith(color: colors.mutedFg),
                          ),
                        if (warning case final warning?)
                          Text(
                            warning,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: tokens.typography.bodyS.copyWith(
                              color: colors.warningFg,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                if (hint != null)
                  Expanded(
                    child: Text(
                      hint!,
                      maxLines: 1,
                      softWrap: false,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: tokens.typography.bodyS.copyWith(
                        color: colors.mutedFg,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The label keeps its whole text beside a [hint]: the label is laid out at
  /// its own width first and the hint, an address that may be cut, takes what
  /// is left. Without a hint, or with a wrapping [description], the label
  /// fills the row.
  Widget _labelSlot({required Widget child}) =>
      hint != null && description == null ? child : Expanded(child: child);
}
