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
import '../../../core/ui/glitch_surface.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/vpn/session_records.dart';
import '../../../i18n/translations.g.dart';
import '../application/logs_controller.dart';
import 'following_list.dart';
import 'info_toolbar.dart';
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
    super.key,
  });

  /// The line the details show, drawn with the selected fill.
  final VpnLog? selected;
  final ValueChanged<VpnLog>? onSelected;

  /// Room under the list for the floating navigation.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final touch = !context.shellMode.isDesktopScope;
    final state = ref.watch(logsControllerProvider);
    final lines = state.visible;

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
        _PhoneLogsToolbar(state: state),
        Expanded(
          child: FollowingList(
            items: lines,
            rowHeight: _PhoneLogRow.height,
            bottomInset: bottomInset,
            rowBuilder:
                (context, _, line) => _PhoneLogRow(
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
    final translations = context.t;
    final icons = context.tokens.icons;
    final paused = ref.watch(logsControllerProvider.select((s) => s.paused));
    final controller = ref.read(logsControllerProvider.notifier);

    return GlitchPushedScreen(
      title: translations.logs.title,
      onBack: onBack,
      actions: [
        GlitchButton.icon(
          icon: paused ? icons.resumeStream : icons.pauseStream,
          semanticLabel:
              paused ? translations.stream.resume : translations.stream.pause,
          onPressed: controller.togglePause,
        ),
        GlitchButton.icon(
          icon: icons.delete,
          semanticLabel: translations.stream.clear,
          onPressed: controller.clear,
        ),
        GlitchButton.icon(
          icon: icons.share,
          semanticLabel: translations.accessibility.share,
          onPressed:
              () => showRecordShare(context, textFor: controller.textToShare),
        ),
      ],
      body: LogsView(
        selected: selected,
        onSelected: onSelected,
        bottomInset: bottomInset,
      ),
    );
  }
}

/// K23's level choice.
class LogLevelSegmented extends StatelessWidget {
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
  Widget build(BuildContext context) {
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
}

/// The Logs tab's toolbar on the advanced desktop (IP2), one 48 line across the
/// whole Info body: «Log level» and the level, the search, pause, Clear and
/// Share. It keeps its one line at every body: at 749 the search is 145 in
/// Russian, under F2's 248, and fits without overflow.
class LogsToolbar extends ConsumerWidget {
  const LogsToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final state = ref.watch(logsControllerProvider);
    final controller = ref.read(logsControllerProvider.notifier);
    final box = InfoToolbar.controlHeight * tokens.metrics.scale;

    return InfoToolbar(
      children: [
        _LevelLabel(),
        LogLevelSegmented(
          selected: state.level,
          onSelected: controller.setLevel,
        ),
        Expanded(
          child: GlitchSearchField(
            placeholder: translations.logs.search,
            onChanged: controller.setQuery,
            compact: true,
          ),
        ),
        SizedBox.square(
          dimension: box,
          child: Center(
            child: GlitchButton.icon(
              icon:
                  state.paused
                      ? tokens.icons.resumeStream
                      : tokens.icons.pauseStream,
              semanticLabel:
                  state.paused
                      ? translations.stream.resume
                      : translations.stream.pause,
              onPressed: controller.togglePause,
            ),
          ),
        ),
        GlitchButton.secondary(
          label: translations.stream.clear,
          icon: tokens.icons.delete,
          onPressed: controller.clear,
        ),
        SizedBox.square(
          dimension: box,
          child: Center(
            child: GlitchButton.icon(
              icon: tokens.icons.share,
              semanticLabel: translations.accessibility.share,
              onPressed:
                  () =>
                      showRecordShare(context, textFor: controller.textToShare),
            ),
          ),
        ),
      ],
    );
  }
}

class _LevelLabel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Text(
      context.t.logs.level,
      maxLines: 1,
      style: tokens.typography.label.copyWith(color: tokens.colors.mutedFg),
    );
  }
}

/// The phone's two toolbar lines (12 / 16 padding): «Log level» and the level,
/// then the search.
class _PhoneLogsToolbar extends ConsumerWidget {
  const _PhoneLogsToolbar({required this.state});

  final LogsState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final controller = ref.read(logsControllerProvider.notifier);
    final box = InfoToolbar.controlHeight * metrics.scale;

    Widget line(List<Widget> children) => SizedBox(
      height: box,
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
            line([
              _LevelLabel(),
              Expanded(
                child: LogLevelSegmented(
                  selected: state.level,
                  onSelected: controller.setLevel,
                  fill: true,
                ),
              ),
            ]),
            line([
              Expanded(
                child: GlitchSearchField(
                  placeholder: context.t.logs.search,
                  onChanged: controller.setQuery,
                  compact: true,
                ),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}

/// The desktop's table: the head, 8, then the rows, the whole inset 8 so a
/// row's 16 padding lands on the toolbar's 24.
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
        metrics.spacingXs,
        metrics.spacingXs,
        metrics.spacingXs,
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
        height: headHeight * metrics.scale,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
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

/// A table line: 32, padding 0 16, code-s on one line each with an ellipsis.
/// [lifted] is the remote's focus, which takes the `surface2` fill.
class LogRow extends StatelessWidget {
  static const height = 32.0;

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
    final code = tokens.typography.codeS;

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
        padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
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
class _PhoneLogRow extends StatelessWidget {
  static const height = 48.0;

  const _PhoneLogRow({
    required this.line,
    required this.selected,
    required this.onTap,
  });

  final VpnLog line;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final metrics = tokens.metrics;
    final code = tokens.typography.codeS;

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
