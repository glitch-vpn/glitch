// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_colors.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_table_head_label.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_pushed_screen.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_segmented_form.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/ui/measure_line_width.dart';
import '../../../core/ui/text_row_extent.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/vpn/session_records.dart';
import '../../../i18n/translations.g.dart';
import '../application/logs_controller.dart';
import 'following_list.dart';
import 'info_toolbar.dart';
import '../application/record_share_file.dart';
import 'record_share.dart';

/// The core's level word, as it writes it, in its colour (K23).
Color logLevelColor(GlitchColors colors, VpnLogLevel level) => switch (level) {
  VpnLogLevel.fatal || VpnLogLevel.error => colors.dangerFg,
  VpnLogLevel.warn => colors.warningFg,
  VpnLogLevel.info => colors.accentBlueFg,
  VpnLogLevel.debug => colors.strongMuted,
};

/// K23, IP1 and IM2: the list of the core's lines. On the desktop it is the
/// table alone, under [LogsToolbar]; on the phone it is the toolbar and the
/// list, with the stream actions in [LogsScreen]'s header. A tap on a line calls [onSelected], which
/// opens K25 (the caller's, since the details are not this widget's).
class LogsView extends ConsumerWidget {
  const LogsView({
    this.selected,
    this.onSelected,
    this.bottomInset = 0,
    this.toolbar,
    super.key,
  });

  /// What stands over the list in place of the phone's two toolbar lines: the
  /// tablet's one.
  final Widget? toolbar;

  /// The line the details show, drawn with the selected fill.
  final VpnLog? selected;
  final ValueChanged<VpnLog>? onSelected;

  /// Room under the list for the floating navigation.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final touch = !context.shellMode.isDesktopScope;
    final lines = ref.watch(
      logsControllerProvider.select((state) => state.visible),
    );

    if (!touch) {
      return _LogsTable(
        lines: lines,
        selected: selected,
        onSelected: onSelected,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toolbar ?? const _PhoneLogsToolbar(),
        Expanded(
          child: FollowingList(
            items: lines,
            rowHeight: PhoneLogRow.height,
            rowText: PhoneLogRow.rowText(context),
            bottomInset: bottomInset,
            rowBuilder:
                (context, _, line) => PhoneLogRow(
                  line: line,
                  selected: identical(line, selected),
                  onTap: onSelected == null ? null : () => onSelected!(line),
                ),
          ),
        ),
      ],
    );
  }
}

/// IM2's pushed Logs screen: the ← header with pause, Clear and Share, over
/// [LogsView].
class LogsScreen extends ConsumerWidget {
  const LogsScreen({
    required this.onBack,
    this.selected,
    this.onSelected,
    this.bottomInset = 0,
    super.key,
  });

  final VoidCallback onBack;
  final VpnLog? selected;
  final ValueChanged<VpnLog>? onSelected;
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlitchPushedScreen(
      title: context.t.logs.title,
      onBack: onBack,
      actions: const [LogsStreamActions()],
      body: LogsView(
        selected: selected,
        onSelected: onSelected,
        bottomInset: bottomInset,
      ),
    );
  }
}

/// Pause, Clear and Share as the phone's icon buttons: in the pushed screen's
/// header, and at the end of the tablet's tab line.
class LogsStreamActions extends ConsumerWidget {
  const LogsStreamActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final paused = ref.watch(logsControllerProvider.select((s) => s.paused));
    final controller = ref.read(logsControllerProvider.notifier);

    return Row(
      spacing: tokens.metrics.spacingMd,
      children: [
        GlitchButton.icon(
          icon: paused ? tokens.icons.resumeStream : tokens.icons.pauseStream,
          semanticLabel:
              paused ? translations.stream.resume : translations.stream.pause,
          onPressed: controller.togglePause,
        ),
        GlitchButton.icon(
          icon: tokens.icons.delete,
          semanticLabel: translations.stream.clear,
          onPressed: controller.clear,
        ),
        GlitchButton.icon(
          icon: tokens.icons.share,
          semanticLabel: translations.accessibility.share,
          onPressed:
              () => showRecordShare(
                context,
                linesFor: controller.shareLinesLoader(),
                filePrefix: logsShareFilePrefix,
              ),
        ),
      ],
    );
  }
}

/// K23's level choice.
class LogLevelSegmented extends SegmentedSwitch {
  const LogLevelSegmented({
    required this.selected,
    required this.onSelected,
    this.fill = false,
    super.key,
  });

  static const itemWidth = 64.0;

  final LogLevelChoice selected;
  final ValueChanged<LogLevelChoice> onSelected;
  final bool fill;

  @override
  bool get fills => fill;

  @override
  List<double> naturalWidths(BuildContext context) =>
      _switch(context).naturalWidths(context);

  GlitchSegmented<LogLevelChoice> _switch(BuildContext context) {
    final levels = context.t.logs.levels;
    return GlitchSegmented<LogLevelChoice>(
      options: [
        GlitchSegment(value: LogLevelChoice.off, label: levels.off),
        GlitchSegment(value: LogLevelChoice.errors, label: levels.errors),
        GlitchSegment(value: LogLevelChoice.info, label: levels.info),
        GlitchSegment(value: LogLevelChoice.debug, label: levels.debug),
      ],
      selected: selected,
      onSelected: onSelected,
      itemWidth: itemWidth,
      height: InfoToolbar.controlHeight,
      fill: fill,
    );
  }

  @override
  Widget build(BuildContext context) => _switch(context);
}

/// The desktop Logs tab's toolbar (IP2), one line at least 48 high across the
/// whole Info body: «Log level» and the level, the search, pause, Clear and
/// Share.
class LogsToolbar extends ConsumerWidget {
  const LogsToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final paused = ref.watch(
      logsControllerProvider.select((state) => state.paused),
    );
    final controller = ref.read(logsControllerProvider.notifier);
    final box = InfoToolbar.controlHeight * tokens.metrics.scale;
    final clear = GlitchButton.secondary(
      label: translations.stream.clear,
      icon: tokens.icons.delete,
      onPressed: controller.clear,
    );

    return InfoToolbar(
      children: [
        Expanded(
          child: _WrappingLogsToolbar(
            search: const _LogsSearch(),
            trailingWidth:
                2 * box +
                _clearWidth(context, translations.stream.clear) +
                2 * tokens.metrics.spacingSm,
            trailing: [
              SizedBox.square(
                dimension: box,
                child: Center(
                  child: GlitchButton.icon(
                    icon:
                        paused
                            ? tokens.icons.resumeStream
                            : tokens.icons.pauseStream,
                    semanticLabel:
                        paused
                            ? translations.stream.resume
                            : translations.stream.pause,
                    onPressed: controller.togglePause,
                  ),
                ),
              ),
              clear,
              SizedBox.square(
                dimension: box,
                child: Center(
                  child: GlitchButton.icon(
                    icon: tokens.icons.share,
                    semanticLabel: translations.accessibility.share,
                    onPressed:
                        () => showRecordShare(
                          context,
                          linesFor: controller.shareLinesLoader(),
                          filePrefix: logsShareFilePrefix,
                        ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// The width of Clear's secondary button: its padding, glyph, gap and word.
double _clearWidth(BuildContext context, String word) {
  final tokens = context.tokens;
  final metrics = tokens.metrics;
  return 2 * metrics.controlPad +
      GlitchButton.iconSize * metrics.scale +
      metrics.spacingXs +
      measureLineWidth(context, word, tokens.typography.label);
}

/// The Logs toolbar's line: the level and the search, then [trailing].
class _WrappingLogsToolbar extends ConsumerWidget {
  const _WrappingLogsToolbar({
    required this.search,
    this.trailing = const [],
    this.trailingWidth = 0,
  });

  /// The least search the Logs toolbar lives with (IP2): 144, which is what
  /// the Russian level and the search leave in a body of 749 at the ordinary
  /// text size, where the toolbar keeps its one line.
  static const minimumSearch = 144.0;

  final Widget search;
  final List<Widget> trailing;
  final double trailingWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lead = _levelLine(context, ref);
    return InfoToolbarLine(
      lead: lead,
      leadWidth: lead.besideWidth(context),
      search: search,
      minimumSearch: minimumSearch,
      trailing: trailing,
      trailingWidth: trailingWidth,
    );
  }
}

/// «Log level» and its switch wired to the logs, in every toolbar: the label
/// above the switch once the two do not fit a line.
GlitchLabelledSegmented _levelLine(
  BuildContext context,
  WidgetRef ref, {
  bool fill = false,
}) {
  final tokens = context.tokens;
  return GlitchLabelledSegmented(
    label: context.t.logs.level,
    labelStyle: tokens.typography.label.copyWith(color: tokens.colors.mutedFg),
    segmented: LogLevelSegmented(
      selected: ref.watch(logsControllerProvider.select((s) => s.level)),
      onSelected: ref.read(logsControllerProvider.notifier).setLevel,
      fill: fill,
    ),
  );
}

/// The search over the logs, in every toolbar.
class _LogsSearch extends ConsumerWidget {
  const _LogsSearch();

  @override
  Widget build(BuildContext context, WidgetRef ref) => GlitchSearchField(
    placeholder: context.t.logs.search,
    onChanged: ref.read(logsControllerProvider.notifier).setQuery,
    compact: true,
  );
}

/// The phone's two toolbar lines (12 / 16 padding): «Log level» and the level,
/// then the search.
class _PhoneLogsToolbar extends ConsumerWidget {
  const _PhoneLogsToolbar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final box = InfoToolbar.controlHeight * metrics.scale;

    Widget line(List<Widget> children) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: box),
      child: Row(spacing: metrics.spacingSm, children: children),
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: tokens.colors.border, width: metrics.scale),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: metrics.spacingMd,
          vertical: metrics.spacingSm,
        ),
        child: Column(
          spacing: metrics.spacingSm,
          children: [
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: box),
              child: _levelLine(context, ref, fill: true),
            ),
            line([const Expanded(child: _LogsSearch())]),
          ],
        ),
      ),
    );
  }
}

/// The tablet's Logs toolbar on one line: «Log level» and the level, then the
/// search across the rest of it.
class TabletLogsToolbar extends StatelessWidget {
  const TabletLogsToolbar({super.key});

  @override
  Widget build(BuildContext context) {
    return const TabletInfoToolbar(
      children: [Expanded(child: _WrappingLogsToolbar(search: _LogsSearch()))],
    );
  }
}

/// The desktop's table: the head, 8, then the rows, the whole inset the page's
/// 16, so a row's fill stands under the toolbar's controls, edge to edge.
class _LogsTable extends StatelessWidget {
  const _LogsTable({
    required this.lines,
    required this.selected,
    required this.onSelected,
  });

  final List<VpnLog> lines;
  final VpnLog? selected;
  final ValueChanged<VpnLog>? onSelected;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        metrics.spacingMd,
        metrics.spacingXs,
        metrics.spacingMd,
        0,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.spacingXs,
        children: [
          const LogsTableHead(),
          Expanded(
            child: FollowingList(
              items: lines,
              rowHeight: LogRow.height,
              rowText: LogRow.rowText(context),
              rowBuilder:
                  (context, _, line) => LogRow(
                    line: line,
                    selected: identical(line, selected),
                    onTap: onSelected == null ? null : () => onSelected!(line),
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// K23's table head: TIME, LEVEL, COMPONENT, MESSAGE over the rows, on the
/// columns [LogRow] keeps. The television's table leaves the component out
/// ([withComponent] false): its width goes to the message.
class LogsTableHead extends StatelessWidget {
  const LogsTableHead({this.withComponent = true, super.key});

  final bool withComponent;

  static const timeWidth = 88.0;
  static const levelWidth = 56.0;
  static const componentWidth = 136.0;
  static const headHeight = 24.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    Widget heading(String text) =>
        GlitchTableHeadLabel(text, overflow: TextOverflow.clip);

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: tokens.colors.border, width: metrics.scale),
        ),
      ),
      child: SizedBox(
        height: textRowExtent(
          context: context,
          designHeight: headHeight * metrics.scale,
          style: tokens.typography.overline,
          lines: 1,
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: recordRowPadding(metrics)),
          child: Row(
            spacing: metrics.spacingLg,
            children: [
              SizedBox(
                width: timeWidth * metrics.scale,
                child: heading(translations.record.time),
              ),
              SizedBox(
                width: levelWidth * metrics.scale,
                child: heading(translations.logs.levelHead),
              ),
              if (withComponent)
                SizedBox(
                  width: componentWidth * metrics.scale,
                  child: heading(translations.record.component),
                ),
              Expanded(child: heading(translations.record.message)),
            ],
          ),
        ),
      ),
    );
  }
}

BoxDecoration _rowFill(BuildContext context, Color fill) => BoxDecoration(
  color: fill,
  borderRadius: BorderRadius.circular(context.tokens.metrics.roundCard),
);

/// A table line: 32, [recordRowPadding], code-s on one line each with an
/// ellipsis.
/// [lifted] is the remote's focus, which takes the `surface2` fill.
class LogRow extends StatelessWidget {
  static const height = 32.0;

  static const textLines = 1;

  static RowText rowText(BuildContext context) => (
    lines: textLines,
    style: context.tokens.typography.codeS,
  );

  const LogRow({
    required this.line,
    this.selected = false,
    this.lifted = false,
    this.withComponent = true,
    this.onTap,
    super.key,
  });

  final VpnLog line;
  final bool selected;
  final bool lifted;

  /// False on the television, whose table has no Component column.
  final bool withComponent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final code = LogRow.rowText(context).style;

    Widget cell(String text, Color color) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: code.copyWith(color: color),
    );

    return GlitchSurface(
      calm: lifted ? colors.surface2 : colors.bg,
      selected: selected,
      onTap: onTap,
      decoration: (fill, _) => _rowFill(context, fill),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: recordRowPadding(metrics)),
        child: Row(
          spacing: metrics.spacingLg,
          children: [
            SizedBox(
              width: LogsTableHead.timeWidth * metrics.scale,
              child: cell(
                formatTimeWithMilliseconds(line.at.toLocal()),
                colors.mutedFg,
              ),
            ),
            SizedBox(
              width: LogsTableHead.levelWidth * metrics.scale,
              child: cell(line.level.name, logLevelColor(colors, line.level)),
            ),
            if (withComponent)
              SizedBox(
                width: LogsTableHead.componentWidth * metrics.scale,
                child: cell(line.component, colors.strongMuted),
              ),
            Expanded(child: cell(line.message, colors.fg)),
          ],
        ),
      ),
    );
  }
}

/// The phone's line: 48, padding 8 12, the time and the level over the message.
class PhoneLogRow extends StatelessWidget {
  static const height = 48.0;

  static const textLines = 2;

  static RowText rowText(BuildContext context) => (
    lines: textLines,
    style: context.tokens.typography.codeS,
  );

  const PhoneLogRow({
    required this.line,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final VpnLog line;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final code = PhoneLogRow.rowText(context).style;

    return GlitchSurface(
      calm: colors.bg,
      selected: selected,
      onTap: onTap,
      decoration: (fill, _) => _rowFill(context, fill),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: metrics.spacingSm,
          vertical: metrics.spacingXs,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: metrics.spacingXs,
              children: [
                Text(
                  formatTimeWithMilliseconds(line.at.toLocal()),
                  maxLines: 1,
                  style: code.copyWith(color: colors.mutedFg),
                ),
                Text(
                  line.level.name,
                  maxLines: 1,
                  style: code.copyWith(
                    color: logLevelColor(colors, line.level),
                  ),
                ),
              ],
            ),
            Text(
              line.message,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: code.copyWith(color: colors.fg),
            ),
          ],
        ),
      ),
    );
  }
}
