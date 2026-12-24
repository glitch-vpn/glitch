// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/app_icon.dart';
import '../../../core/ui/country_flag.dart';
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
    this.wraps = false,
    this.grouped = false,
    this.endsAtBlockInset = false,
    this.onTap,
    super.key,
  });

  final Widget? lead;
  final List<Widget> content;
  final Widget? trailing;
  final bool tall;

  /// The second line may take several, so the row keeps the room a two-line one
  /// has above and below as it grows.
  final bool wraps;
  final bool grouped;
  final bool endsAtBlockInset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    // At the ordinary text size the row's least height holds its lines; larger
    // ones grow it and need room of their own.
    final room =
        wraps
            ? (metrics.control - 24 * metrics.scale) / 2
            : isTextEnlarged(context, tokens.typography.bodyS)
            ? metrics.spacingXs
            : metrics.spacing2xs;

    return GlitchSurface(
      calm: Colors.transparent,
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
            top: room,
            bottom: room,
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

/// × in the 32 trailing slot: removes. The slot reaches into the F19 row's
/// padding, so the glyph ends on the padding like the group's other trailing
/// glyphs.
class RemoveSlot extends StatelessWidget {
  const RemoveSlot({required this.onRemove, super.key});

  static const slotSize = 32.0;
  static const glyphSize = 12.0;

  /// The glyph's own inset in its slot, which reaches into the row's padding.
  static const overhang = (slotSize - glyphSize) / 2;

  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;

    return Transform.translate(
      offset: Offset(overhang * scale, 0),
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

/// The second line of a Standard row that says what stands in the way of it.
class StandardStatusText extends StatelessWidget {
  const StandardStatusText(this.text, {this.warning = false, super.key});

  final String text;
  final bool warning;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: tokens.typography.bodyS.copyWith(
        color: warning ? tokens.colors.warningFg : tokens.colors.mutedFg,
      ),
    );
  }
}
