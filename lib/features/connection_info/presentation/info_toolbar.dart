// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/theme/glitch_metrics.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_focus_group.dart';
import '../../../core/ui/search_fits_beside.dart';

/// The room between the edge of a record row of a table (Logs, the Routing
/// Inspector) and its text: 8 on the desktop, where the row's fill stands under
/// the toolbar's controls (K23), and 16 on the television.
double recordRowPadding(GlitchMetrics metrics) =>
    metrics.density == GlitchDensity.desktop
        ? metrics.spacingXs
        : metrics.spacingMd;

/// The desktop's toolbar line of an Info tab, the logs' and the inspector's:
/// [children] in a row at least [height] high. A border under the line is
/// the caller's.
class InfoToolbar extends StatelessWidget {
  const InfoToolbar({required this.children, super.key});

  /// The line's height, in design pixels.
  static const height = 48.0;

  /// Every control of the toolbar, desktop and phone, stands in a box this
  /// high, in design pixels.
  static const controlHeight = 32.0;

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return ConstrainedBox(
      constraints: BoxConstraints(minHeight: height * metrics.scale),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
        child: Row(spacing: metrics.spacingSm, children: children),
      ),
    );
  }
}

/// The touch toolbar line of an Info tab on the tablet: [children] in a row the
/// height of one control. The padding is the caller's.
class TabletInfoToolbar extends StatelessWidget {
  const TabletInfoToolbar({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: InfoToolbar.controlHeight * metrics.scale,
      ),
      child: Row(spacing: metrics.spacingSm, children: children),
    );
  }
}

/// A toolbar's line of a [lead] (a switch and its label), the [search] and
/// the [trailing] controls. Where the search would get less than
/// [minimumSearch] (in design pixels) beside the lead, the lead takes a line of
/// its own, across the width, and the search and the trailing controls the
/// next. [leadWidth] is the lead's width on one line, [trailingWidth] that of
/// [trailing] and the gaps between its controls.
class InfoToolbarLine extends StatelessWidget {
  const InfoToolbarLine({
    required this.lead,
    required this.leadWidth,
    required this.search,
    required this.minimumSearch,
    this.trailing = const [],
    this.trailingWidth = 0,
    super.key,
  });

  final Widget lead;
  final double leadWidth;
  final Widget search;
  final double minimumSearch;
  final List<Widget> trailing;
  final double trailingWidth;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final gap = metrics.spacingSm;

    return LayoutBuilder(
      builder: (context, constraints) {
        final oneLine = searchFitsBeside(
          context,
          maxWidth: constraints.maxWidth,
          leadWidth: leadWidth,
          minimumSearch: minimumSearch,
          trailingWidth: trailing.isEmpty ? null : trailingWidth,
        );
        if (oneLine) {
          return Row(
            spacing: gap,
            children: [lead, Expanded(child: search), ...trailing],
          );
        }
        return Padding(
          padding: EdgeInsets.symmetric(vertical: metrics.spacingXs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: metrics.spacingXs,
            children: [
              lead,
              Row(
                spacing: gap,
                children: [Expanded(child: search), ...trailing],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// An advanced Info tab's body: the [toolbar] across the whole width with its
/// border under it, then the [table] and, beside it, the record's [details]
/// column (K25) while one is open. Opening the column narrows only the table.
class InfoTabBody extends StatelessWidget {
  const InfoTabBody({
    required this.toolbar,
    required this.table,
    this.details,
    super.key,
  });

  final Widget toolbar;
  final Widget table;
  final Widget? details;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: tokens.colors.border,
                width: tokens.metrics.scale,
              ),
            ),
          ),
          child: toolbar,
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(child: GlitchFocusGroup(child: table)),
              if (details case final column?) GlitchFocusGroup(child: column),
            ],
          ),
        ),
      ],
    );
  }
}
