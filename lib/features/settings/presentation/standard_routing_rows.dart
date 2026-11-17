// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_colors.dart';
import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/app_icon.dart';
import '../../../core/ui/country_flag.dart';
import '../../../core/ui/glitch_checkbox.dart';
import '../../../core/ui/glitch_radio.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glitch_tap_target.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';
import '../application/standard_routing.dart';

/// A page of Standard's sections, 24 apart.
class StandardSection extends StatelessWidget {
  const StandardSection({
    required this.title,
    required this.children,
    this.spacing,
    super.key,
  });

  final String title;
  final List<Widget> children;
  final double? spacing;

  @override
  Widget build(BuildContext context) => GlitchSection(
    title: title,
    spacing: spacing ?? context.tokens.metrics.spacingXs,
    children: children,
  );
}

/// The row every Standard list is made of (K16, `ListRow`): a list row, 8
/// taller with a second line, no fill at rest, `surface2` under the pointer and
/// `surface3` pressed. A 24 lead column, the content, the trailing control.
/// [grouped] is a row of an F19 block: square, with the block's own padding.
/// [endsAtBlockInset] gives a rounded row on a surface of its own the end
/// padding of a grouped one, so its control ends where the column's others do.
class StandardRow extends StatelessWidget {
  const StandardRow({
    required this.content,
    this.lead,
    this.trailing,
    this.tall = false,
    this.grouped = false,
    this.endsAtBlockInset = false,
    this.onTap,
    super.key,
  });

  final Widget? lead;
  final List<Widget> content;
  final Widget? trailing;
  final bool tall;
  final bool grouped;
  final bool endsAtBlockInset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

    return GlitchSurface(
      calm: _restingFill(tokens.colors, grouped: grouped),
      hovered: tokens.colors.surface2,
      pressed: tokens.colors.surface3,
      onTap: onTap,
      decoration:
          (fill, _) => BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(
              grouped ? 0 : metrics.roundControl,
            ),
          ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: tall ? metrics.listRowTall : metrics.listRow,
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            top: metrics.spacing2xs,
            bottom: metrics.spacing2xs,
            start: metrics.spacingSm,
            end:
                grouped || endsAtBlockInset
                    ? metrics.spacingSm
                    : metrics.spacingXs,
          ),
          child: Row(
            spacing: metrics.spacingSm,
            children: [
              if (lead != null)
                SizedBox.square(
                  dimension: 24 * metrics.scale,
                  child: Center(child: lead),
                ),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: metrics.spacing2xs,
                  children: content,
                ),
              ),
              if (trailing != null) trailing!,
            ],
          ),
        ),
      ),
    );
  }
}

/// The value in `code-s` (or the label role for a [name]) and its tag in
/// `body-s` muted, on one line while both fit whole and the tag under the value
/// when they do not.
class StandardValueLine extends StatelessWidget {
  const StandardValueLine({
    required this.value,
    this.tag,
    this.name = false,
    this.dimmed = false,
    super.key,
  });

  final String value;
  final String? tag;
  final bool name;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final valueStyle = (name
            ? tokens.typography.rowTitle
            : tokens.typography.codeS)
        .copyWith(color: colors.fg);
    final tagStyle = tokens.typography.bodyS.copyWith(color: colors.mutedFg);
    final gap = tokens.metrics.spacingXs;

    final valueText = Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: valueStyle,
    );
    final tagText =
        tag == null
            ? null
            : Text(tag!, maxLines: 1, softWrap: false, style: tagStyle);

    return Opacity(
      opacity: dimmed ? 0.4 : 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final wrapped =
              tag != null &&
              measureLineWidth(context, value, valueStyle) +
                      gap +
                      measureLineWidth(context, tag!, tagStyle) >
                  constraints.maxWidth;
          if (wrapped) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [valueText, tagText!],
            );
          }
          return Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            spacing: gap,
            children: [
              Flexible(child: valueText),
              if (tagText != null) tagText,
            ],
          );
        },
      ),
    );
  }
}

/// The 24 mark of an entry kind. A country is its flag, or its ISO code in
/// `micro` on a `surface3` plate of the flag's size when there is no flag. An
/// app is its [icon] in a 24 disc, the plain disc until the artwork arrives.
class EntryMark extends StatelessWidget {
  const EntryMark({required this.kind, this.code, this.icon, super.key});

  final StandardEntryKind kind;
  final String? code;
  final Uint8List? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return switch (kind) {
      StandardEntryKind.country => CountryMark(code: code ?? ''),
      StandardEntryKind.app => AppIcon(size: 24, artwork: icon),
      StandardEntryKind.site => GlyphSlot(
        icon: tokens.icons.globe,
        size: 16,
        color: tokens.colors.fg,
      ),
      StandardEntryKind.address => GlyphSlot(
        icon: tokens.icons.ipAddress,
        size: 16,
        color: tokens.colors.fg,
      ),
    };
  }
}

/// A country's mark, 24 × 16.
class CountryMark extends StatelessWidget {
  const CountryMark({required this.code, super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return SizedBox(
      width: 24 * scale,
      height: 16 * scale,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(tokens.metrics.roundXs),
        child: Image.asset(
          '${CountryFlag.assetDirectory}/${code.toLowerCase()}.png',
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          errorBuilder:
              (context, _, _) => ColoredBox(
                color: tokens.colors.surface3,
                child: Center(
                  child: Text(
                    code.toUpperCase(),
                    style: tokens.typography.micro.copyWith(
                      color: tokens.colors.fg,
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }
}

/// The word under a Standard entry kind.
String entryKindLabel(Translations t, StandardEntryKind kind) {
  final labels = t.settings.routing.entryKind;
  return switch (kind) {
    StandardEntryKind.site => labels.site,
    StandardEntryKind.app => labels.app,
    StandardEntryKind.country => labels.country,
    StandardEntryKind.address => labels.ip,
  };
}

/// One choice of a set (K16, `ChoiceRow`): the F3 radio (the F3 checkbox when
/// [checkbox] says several are ticked together), an optional 24 lead,
/// the label, an optional wrapping [description] under it, and a hint at the end. The radio alone says which is picked. A
/// choice that cannot be taken drops to 0.4 and says why in [hint].
class StandardChoiceRow extends StatelessWidget {
  const StandardChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.lead,
    this.hint,
    this.description,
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

    return Semantics(
      inMutuallyExclusiveGroup: !checkbox,
      checked: selected,
      enabled: enabled,
      label: label,
      child: ExcludeSemantics(
        child: GlitchSurface(
          calm:
              lifted ? colors.surface2 : _restingFill(colors, grouped: grouped),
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
              minHeight:
                  description == null ? metrics.listRow : metrics.listRowTall,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: metrics.spacingSm,
                vertical: description == null ? 0 : metrics.spacingXs,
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
                        dimension: 24 * metrics.scale,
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

/// × in the 32 trailing slot: removes. The slot reaches into the F19 row's
/// padding, so the glyph ends on the padding like the group's other trailing
/// glyphs.
class RemoveSlot extends StatelessWidget {
  const RemoveSlot({required this.onRemove, super.key});

  static const slotSize = 32.0;
  static const glyphSize = 12.0;

  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return Transform.translate(
      // The glyph's own inset in its slot is what reaches into the padding.
      offset: Offset((slotSize - glyphSize) / 2 * scale, 0),
      child: Semantics(
        button: true,
        label: context.t.settings.routing.group.delete,
        child: GlitchTapTarget(
          onTap: onRemove,
          radius: tokens.metrics.roundControl,
          child: SizedBox.square(
            dimension: slotSize * scale,
            child: Center(
              child: GlyphSlot(
                icon: tokens.icons.close,
                size: glyphSize,
                color: tokens.colors.mutedFg,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The word an outcome carries in the provider's read-only lines.
String outcomeWord(Translations t, RuleOutcome outcome) {
  final words = t.settings.routing.outcome;
  return switch (outcome) {
    RuleOutcome.proxy || RuleOutcome.route => words.proxy,
    RuleOutcome.direct => words.direct,
    RuleOutcome.reject => words.block,
  };
}

/// What a row of a choice list paints at rest: nothing, in the block's own
/// colour when a block holds it, so the fade to a hover fill starts from the
/// block's hue and not from black, which on the light palettes shows as grey.
Color _restingFill(GlitchColors colors, {required bool grouped}) =>
    grouped ? colors.surface.withValues(alpha: 0) : Colors.transparent;
