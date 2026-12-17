// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/glyph_slot.dart';
import '../../../i18n/translations.g.dart';
import '../application/process_picker_controller.dart';

/// K18's search line on Windows: the F2 search across the rest, at least 200,
/// and the K14 segmented «Installed | Running» raised to the line's control
/// height.
class ProcessSearchLine extends StatelessWidget {
  const ProcessSearchLine({
    required this.source,
    required this.onQuery,
    required this.onSource,
    this.controller,
    super.key,
  });

  static const searchMinimumWidth = 200.0;

  final ProcessSource source;
  final ValueChanged<String> onQuery;
  final ValueChanged<ProcessSource> onSource;

  /// Empties the search after a pick. Absent where a pick leaves the panel.
  final GlitchSearchController? controller;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final labels = context.t.settings.routing.appPicker;

    final search = GlitchSearchField(
      controller: controller,
      placeholder: context.t.common.search,
      onChanged: onQuery,
    );
    final sources = GlitchSegmented<ProcessSource>(
      height: metrics.control / metrics.scale,
      selected: source,
      onSelected: onSource,
      options: [
        GlitchSegment(value: ProcessSource.installed, label: labels.installed),
        GlitchSegment(value: ProcessSource.running, label: labels.running),
      ],
    );
    final searchMinimum = searchMinimumWidth * metrics.scale;
    final sourcesWidth = sources.rowWidth(context);

    // The sources stand beside the search while it keeps its least width, and
    // under it, across the width, when they do not.
    return LayoutBuilder(
      builder: (context, constraints) {
        if (searchMinimum + metrics.spacingSm + sourcesWidth <=
            constraints.maxWidth) {
          return Row(
            spacing: metrics.spacingSm,
            children: [Expanded(child: search), sources],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.spacingXs,
          children: [search, sources],
        );
      },
    );
  }
}

/// The search's offer of what was typed, the last row of the list: one line,
/// an add glyph in the icon's column so the label lines up with the names, and
/// no checkbox.
class UseNameRow extends StatelessWidget {
  const UseNameRow({required this.name, required this.onTap, super.key});

  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;

    return Semantics(
      button: true,
      label: context.t.settings.routing.appPicker.useName(name: name),
      child: ExcludeSemantics(
        child: GlitchSurface(
          calm: Colors.transparent,
          hovered: colors.surface2,
          pressed: colors.surface3,
          onTap: onTap,
          decoration:
              (fill, _) => BoxDecoration(
                color: fill,
                borderRadius: BorderRadius.circular(metrics.roundControl),
              ),
          child: SizedBox(
            height: metrics.listRow,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: metrics.spacingSm),
              child: Row(
                spacing: metrics.spacingSm,
                children: [
                  GlyphSlot(icon: tokens.icons.add, size: 16, box: 32),
                  Expanded(
                    child: Text(
                      context.t.settings.routing.appPicker.useName(name: name),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: tokens.typography.rowTitle.copyWith(
                        color: colors.fg,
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
}
