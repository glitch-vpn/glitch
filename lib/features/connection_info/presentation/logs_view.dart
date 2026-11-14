// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_colors.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_pushed_screen.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/glitch_surface.dart';
import '../../../core/utils/timestamp_format.dart';
import '../../../data/vpn/session_records.dart';
import '../../../i18n/translations.g.dart';
import '../application/logs_controller.dart';
import 'record_share.dart';

/// The core's level word, as it writes it, in its colour (K23).
Color logLevelColor(GlitchColors colors, VpnLogLevel level) => switch (level) {
  VpnLogLevel.fatal || VpnLogLevel.error => colors.danger,
  VpnLogLevel.warn => colors.accentYellow,
  VpnLogLevel.info => colors.accentBlue,
  VpnLogLevel.debug => colors.strongMuted,
};

/// K23, IP1 and IM2 under the screen's header: the toolbar and the list of the
/// core's lines. The desktop's toolbar carries the stream actions; the phone's
/// are in [LogsScreen]'s header. A tap on a line calls [onSelected], which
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
    final phone = !context.shellMode.isDesktop;
    final state = ref.watch(logsControllerProvider);
    final lines = state.visible;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _LogsToolbar(state: state, phone: phone),
        Expanded(
          child:
              phone
                  ? _LogList(
                    lines: lines,
                    selected: selected,
                    onSelected: onSelected,
                    phone: true,
                    bottomInset: bottomInset,
                  )
                  : _LogsTable(
                    lines: lines,
                    selected: selected,
                    onSelected: onSelected,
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

/// The one toolbar line (48) on the desktop, the two lines of the phone (12 / 16
/// padding): «Log level» and the level, then the search.
class _LogsToolbar extends ConsumerWidget {
  const _LogsToolbar({required this.state, required this.phone});

  final LogsState state;
  final bool phone;

  /// Every control of the line stands in a box this high (K23), on both
  /// platforms.
  static const controlHeight = 32.0;
  static const levelItemWidth = 64.0;
  static const desktopHeight = 48.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    final controller = ref.read(logsControllerProvider.notifier);
    final box = controlHeight * metrics.scale;

    Widget level({required bool fill}) {
      final levels = translations.logs.levels;
      return GlitchSegmented<LogLevelChoice>(
        options: [
          GlitchSegment(value: LogLevelChoice.off, label: levels.off),
          GlitchSegment(value: LogLevelChoice.errors, label: levels.errors),
          GlitchSegment(value: LogLevelChoice.info, label: levels.info),
          GlitchSegment(value: LogLevelChoice.debug, label: levels.debug),
        ],
        selected: state.level,
        onSelected: controller.setLevel,
        itemWidth: levelItemWidth,
        height: controlHeight,
        fill: fill,
      );
    }

    final levelLabel = Text(
      translations.logs.level,
      maxLines: 1,
      style: tokens.typography.label.copyWith(color: tokens.colors.mutedFg),
    );
    final search = GlitchSearchField(
      placeholder: translations.logs.search,
      onChanged: controller.setQuery,
      compact: true,
    );

    Widget line(List<Widget> children) => SizedBox(
      height: box,
      child: Row(spacing: metrics.spacingSm, children: children),
    );

    final content =
        phone
            ? Padding(
              padding: EdgeInsets.symmetric(
                horizontal: metrics.spacingMd,
                vertical: metrics.spacingSm,
              ),
              child: Column(
                spacing: metrics.spacingSm,
                children: [
                  line([levelLabel, Expanded(child: level(fill: true))]),
                  line([Expanded(child: search)]),
                ],
              ),
            )
            : SizedBox(
              height: desktopHeight * metrics.scale,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: metrics.spacingLg),
                child: Row(
                  spacing: metrics.spacingSm,
                  children: [
                    levelLabel,
                    level(fill: false),
                    Expanded(child: search),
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
                              () => showRecordShare(
                                context,
                                textFor: controller.textToShare,
                              ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: tokens.colors.border, width: metrics.scale),
        ),
      ),
      child: content,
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

  static const timeWidth = 88.0;
  static const levelWidth = 56.0;
  static const componentWidth = 136.0;
  static const headHeight = 24.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    final head = tokens.typography.overline.copyWith(
      color: tokens.colors.mutedFg,
    );

    Widget heading(String text) => Text(
      text.toUpperCase(),
      maxLines: 1,
      overflow: TextOverflow.clip,
      style: head,
    );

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
          DecoratedBox(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: tokens.colors.border,
                  width: metrics.scale,
                ),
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
                    SizedBox(
                      width: componentWidth * metrics.scale,
                      child: heading(translations.record.component),
                    ),
                    Expanded(child: heading(translations.record.message)),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _LogList(
              lines: lines,
              selected: selected,
              onSelected: onSelected,
              phone: false,
              bottomInset: 0,
            ),
          ),
        ],
      ),
    );
  }
}

/// The lines, built lazily; it follows the newest line while the user is at the
/// end and stays where they scrolled to otherwise.
class _LogList extends StatefulWidget {
  const _LogList({
    required this.lines,
    required this.selected,
    required this.onSelected,
    required this.phone,
    required this.bottomInset,
  });

  final List<VpnLog> lines;
  final VpnLog? selected;
  final ValueChanged<VpnLog>? onSelected;
  final bool phone;
  final double bottomInset;

  @override
  State<_LogList> createState() => _LogListState();
}

class _LogListState extends State<_LogList> {
  final _scroll = ScrollController();
  bool _following = true;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_trackFollowing);
    WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToNewest());
  }

  void _jumpToNewest() {
    if (_scroll.hasClients) {
      _scroll.jumpTo(_scroll.position.maxScrollExtent);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _trackFollowing() {
    final position = _scroll.position;
    _following = position.pixels >= position.maxScrollExtent - 1;
  }

  @override
  void didUpdateWidget(_LogList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_following && widget.lines.length != oldWidget.lines.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpToNewest());
    }
  }

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final extent = (widget.phone ? 48 : 32) * metrics.scale;
    final lines = widget.lines;

    return ListView.builder(
      controller: _scroll,
      itemExtent: extent,
      itemCount: lines.length,
      padding: EdgeInsets.only(bottom: widget.bottomInset),
      itemBuilder: (context, index) {
        final line = lines[index];
        final chosen = identical(line, widget.selected);
        final onTap =
            widget.onSelected == null ? null : () => widget.onSelected!(line);
        return widget.phone
            ? _PhoneLogRow(line: line, selected: chosen, onTap: onTap)
            : _LogRow(line: line, selected: chosen, onTap: onTap);
      },
    );
  }
}

BoxDecoration _rowFill(BuildContext context, Color fill) => BoxDecoration(
  color: fill,
  borderRadius: BorderRadius.circular(context.tokens.metrics.roundCard),
);

/// A table line: 32, padding 0 16, code-s on one line each with an ellipsis.
class _LogRow extends StatelessWidget {
  const _LogRow({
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

    Widget cell(String text, Color color) => Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: code.copyWith(color: color),
    );

    return GlitchSurface(
      calm: colors.bg,
      selected: selected,
      onTap: onTap,
      decoration: (fill, _) => _rowFill(context, fill),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: metrics.spacingMd),
        child: Row(
          spacing: metrics.spacingLg,
          children: [
            SizedBox(
              width: _LogsTable.timeWidth * metrics.scale,
              child: cell(
                formatTimeWithMilliseconds(line.at.toLocal()),
                colors.mutedFg,
              ),
            ),
            SizedBox(
              width: _LogsTable.levelWidth * metrics.scale,
              child: cell(line.level.name, logLevelColor(colors, line.level)),
            ),
            SizedBox(
              width: _LogsTable.componentWidth * metrics.scale,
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
