// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_button.dart';
import '../../../core/ui/glitch_pushed_screen.dart';
import '../../../core/ui/glitch_search_field.dart';
import '../../../core/ui/glitch_segmented.dart';
import '../../../core/ui/resizable_table.dart';
import '../../../data/repositories/table_column_widths.dart';
import '../../../i18n/translations.g.dart';
import '../application/inspector_controller.dart';
import '../application/inspector_recording.dart';
import 'following_list.dart';
import 'info_toolbar.dart';
import 'inspector_rows.dart';
import '../application/record_share_file.dart';
import 'record_share.dart';
import 'recording_status.dart';

/// The Share button of a Routing Inspector's toolbar: the share sheet over what
/// the list holds, disabled while nothing was recorded.
class InspectorShareButton extends ConsumerWidget {
  const InspectorShareButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(inspectorControllerProvider.notifier);
    final idle = ref.watch(
      inspectorControllerProvider.select((state) => state.isIdle),
    );
    return GlitchButton.icon(
      icon: context.tokens.icons.share,
      semanticLabel: context.t.accessibility.share,
      onPressed:
          idle
              ? null
              : () => showRecordShare(
                context,
                linesFor: controller.shareLinesLoader(),
                filePrefix: routesShareFilePrefix,
              ),
    );
  }
}

/// Clear and Share as icon buttons: in the pushed screen's header, and at the
/// end of the tablet's tab line.
class InspectorStreamActions extends ConsumerWidget {
  const InspectorStreamActions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final recording = ref.read(inspectorRecordingProvider.notifier);
    final idle = ref.watch(
      inspectorControllerProvider.select((state) => state.isIdle),
    );

    return Row(
      spacing: tokens.metrics.spacingMd,
      children: [
        GlitchButton.icon(
          icon: tokens.icons.delete,
          semanticLabel: context.t.stream.clear,
          onPressed: idle ? null : recording.clear,
        ),
        const InspectorShareButton(),
      ],
    );
  }
}

/// A toolbar's search: the F2 compact search across the line.
class InspectorSearch extends ConsumerWidget {
  const InspectorSearch({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => GlitchSearchField(
    compact: true,
    enabled:
        !ref.watch(inspectorControllerProvider.select((state) => state.isIdle)),
    placeholder: context.t.inspector.search,
    onChanged: ref.read(inspectorControllerProvider.notifier).search,
  );
}

/// K24's outcome tabs: K14's segmented control in the picked green, at the
/// toolbar's control height. The outcome words are the engine's own and stay
/// as it writes them; only All is the product's word.
class InspectorOutcomeTabs extends ConsumerWidget {
  const InspectorOutcomeTabs({required this.fill, super.key});

  static const _itemWidth = 72.0;

  /// The phone's tabs fill their line; the desktop's keep their width.
  final bool fill;

  static GlitchSegmented<InspectorFilter> _switch(
    BuildContext context, {
    required bool fill,
    required InspectorFilter selected,
    required ValueChanged<InspectorFilter> onSelected,
    bool enabled = true,
  }) => GlitchSegmented<InspectorFilter>(
    options: [
      GlitchSegment(
        value: InspectorFilter.all,
        label: context.t.settings.routing.filter.all,
      ),
      for (final outcome in const [
        (InspectorFilter.direct, 'direct'),
        (InspectorFilter.proxy, 'proxy'),
        (InspectorFilter.reject, 'reject'),
      ])
        GlitchSegment(value: outcome.$1, label: outcome.$2),
    ],
    selected: selected,
    onSelected: onSelected,
    enabled: enabled,
    itemWidth: _itemWidth,
    height: InfoToolbar.controlHeight,
    fill: fill,
  );

  /// The width of the tabs in their one row.
  static double rowWidth(BuildContext context) => _switch(
    context,
    fill: false,
    selected: InspectorFilter.all,
    onSelected: (_) {},
  ).rowWidth(context);

  @override
  Widget build(BuildContext context, WidgetRef ref) => _switch(
    context,
    fill: fill,
    selected: ref.watch(
      inspectorControllerProvider.select((state) => state.filter),
    ),
    onSelected: ref.read(inspectorControllerProvider.notifier).setFilter,
    enabled:
        !ref.watch(inspectorControllerProvider.select((state) => state.isIdle)),
  );
}

/// What a list with nothing to show says: one line for an empty buffer (no
/// route yet, a list just cleared), another for a tab or a search that leaves
/// no route of a buffer that has some.
class InspectorNoRoutes extends StatelessWidget {
  const InspectorNoRoutes({
    required this.height,
    required this.inset,
    required this.bufferIsEmpty,
    super.key,
  });

  final bool bufferIsEmpty;

  /// The row height it stands in for, in design pixels, and the side padding
  /// that row gives its text, already resolved.
  final double height;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return SizedBox(
      height: height * tokens.metrics.scale,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(
            bufferIsEmpty
                ? context.t.inspector.nothingRecorded
                : context.t.inspector.noRoutes,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens.typography.body.copyWith(
              color: tokens.colors.mutedFg,
            ),
          ),
        ),
      ),
    );
  }
}

/// K24's table under a toolbar: the head on the columns [state] calls for, then
/// the routes lazily, oldest first, or the line a list with nothing to show
/// says. The user's column widths are kept under `StoredTable.inspector`. Each
/// shell draws its own row through [rowBuilder]; [compact] is the simple
/// window's table, which leaves source and inbound to the details.
class InspectorTable extends StatelessWidget {
  const InspectorTable({
    required this.state,
    required this.rowBuilder,
    this.compact = false,
    this.resizable = true,
    this.bottomInset = 0,
    super.key,
  });

  final InspectorState state;

  final Widget Function(BuildContext context, int index, InspectorRecord record)
  rowBuilder;

  final bool compact;

  /// Whether the head draws the columns' edges; the television's does not.
  final bool resizable;

  /// Room under the last row, in pixels, so it can scroll clear of a fade.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final records = state.visible;
    final columns = InspectorColumns.of(
      compact: compact,
      hasRule: state.reportsRule,
    );

    return ResizableTable(
      table: StoredTable.inspector,
      columns: columns,
      reservedWidth: InspectorColumns.reservedWidth(metrics, columns.length),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: metrics.spacingXs,
        children: [
          InspectorTableHead(resizable: resizable),
          if (records.isEmpty)
            InspectorNoRoutes(
              height: InspectorRow.height,
              inset: recordRowPadding(metrics),
              bufferIsEmpty: state.count == 0,
            )
          else
            Expanded(
              child: FollowingList<InspectorRecord>(
                items: records,
                rowHeight: InspectorRow.height,
                rowText: InspectorRow.rowText(context),
                bottomInset: bottomInset,
                rowBuilder: rowBuilder,
              ),
            ),
        ],
      ),
    );
  }
}

/// K24's table on the advanced Info tab (IP3): the head and the routes lazily,
/// scrolling under the head. [InfoTabBody] puts [InspectorToolbar] over it.
/// [onSelect] hears a tap on a row; [selected] is the one the details column
/// shows.
class InspectorView extends ConsumerWidget {
  const InspectorView({
    required this.onSelect,
    this.selected,
    this.compact = false,
    super.key,
  });

  /// The simple window's table: see [InspectorTable.compact].
  final bool compact;

  final ValueChanged<VpnConnEvent> onSelect;
  final VpnConnEvent? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final state = ref.watch(inspectorControllerProvider);

    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          metrics.spacingMd,
          metrics.spacingXs,
          metrics.spacingMd,
          0,
        ),
        child: InspectorTable(
          state: state,
          compact: compact,
          rowBuilder:
              (context, _, record) => InspectorRow(
                record: record,
                selected: identical(record.event, selected),
                onTap: () => onSelect(record.event),
              ),
        ),
      ),
    );
  }
}

/// K24's recording line, the phone toolbar's first: the status at the left
/// and the compact button at the right edge, on one centre line while both fit
/// whole; otherwise the status stands above the button.
class _PhoneRecordingLine extends ConsumerWidget {
  const _PhoneRecordingLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metrics = context.tokens.metrics;
    final recording = ref.watch(inspectorRecordingProvider);
    final notifier = ref.read(inspectorRecordingProvider.notifier);

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: InfoToolbar.controlHeight * metrics.scale,
      ),
      child: Center(
        heightFactor: 1,
        child: OverflowBar(
          alignment: MainAxisAlignment.spaceBetween,
          spacing: metrics.spacingSm,
          overflowSpacing: metrics.spacingXs,
          children: [
            RecordingStatus(recording: recording),
            RecordingButton(
              recording: recording.isRecording,
              size: GlitchButtonSize.compact,
              onPressed: recording.isRecording ? notifier.stop : notifier.start,
            ),
          ],
        ),
      ),
    );
  }
}

/// IM10 to IM13: the phone's own Routing Inspector screen under the ← header,
/// with Clear and Share in the header, and the recording, the outcome tabs and
/// the search as the toolbar's three lines.
class PhoneInspectorScreen extends ConsumerWidget {
  const PhoneInspectorScreen({
    required this.onBack,
    required this.onSelect,
    this.selected,
    this.bottomInset = 0,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<VpnConnEvent> onSelect;
  final VpnConnEvent? selected;

  /// Room under the list for the floating navigation.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GlitchPushedScreen(
      title: context.t.inspector.title,
      onBack: onBack,
      actions: const [InspectorStreamActions()],
      body: TouchInspectorBody(
        selected: selected,
        onSelect: onSelect,
        bottomInset: bottomInset,
      ),
    );
  }
}

/// The phone's three toolbar lines (12 / 16 padding): the recording, the outcome
/// tabs and the search.
class _PhoneInspectorToolbar extends StatelessWidget {
  const _PhoneInspectorToolbar();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;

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
            const _PhoneRecordingLine(),
            const InspectorOutcomeTabs(fill: true),
            const InspectorSearch(),
          ],
        ),
      ),
    );
  }
}

/// The tablet's Inspector toolbar on one line: the outcome tabs, then the search
/// across the rest of it. The recording stands on the tab line with the stream's
/// actions.
class TabletInspectorToolbar extends StatelessWidget {
  const TabletInspectorToolbar({super.key});

  /// F2's compact search needs 200 for its text and 48 for the field (K24).
  static const minimumSearch = 248.0;

  @override
  Widget build(BuildContext context) {
    return TabletInfoToolbar(
      children: [
        Expanded(
          child: InfoToolbarLine(
            lead: const InspectorOutcomeTabs(fill: false),
            leadWidth: InspectorOutcomeTabs.rowWidth(context),
            search: const InspectorSearch(),
            minimumSearch: minimumSearch,
          ),
        ),
      ],
    );
  }
}

/// The Routing Inspector on a touch screen: a toolbar over the list of two-line
/// rows. The phone's pushed screen draws the toolbar in three lines, the
/// tablet's Info passes its one.
class TouchInspectorBody extends ConsumerWidget {
  const TouchInspectorBody({
    required this.onSelect,
    this.toolbar,
    this.selected,
    this.bottomInset = 0,
    super.key,
  });

  final ValueChanged<VpnConnEvent> onSelect;

  /// What stands over the list in place of the phone's three toolbar lines.
  final Widget? toolbar;
  final VpnConnEvent? selected;

  /// Room under the list for the floating navigation.
  final double bottomInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final state = ref.watch(inspectorControllerProvider);
    final records = state.visible;
    // A row's own spacingSm puts its text on the toolbar's spacingMd.
    final listInsets = EdgeInsets.fromLTRB(
      metrics.spacing2xs,
      metrics.spacingXs,
      metrics.spacing2xs,
      0,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        toolbar ?? const _PhoneInspectorToolbar(),
        if (records.isEmpty)
          Padding(
            padding: listInsets,
            child: InspectorNoRoutes(
              height: TouchInspectorRow.height,
              inset: metrics.spacingSm,
              bufferIsEmpty: state.count == 0,
            ),
          )
        else
          Expanded(
            child: FollowingList<InspectorRecord>(
              items: records,
              rowHeight: TouchInspectorRow.height,
              rowText: TouchInspectorRow.rowText(context),
              padding: listInsets,
              bottomInset: bottomInset,
              rowBuilder:
                  (context, _, record) => TouchInspectorRow(
                    record: record,
                    selected: identical(record.event, selected),
                    onTap: () => onSelect(record.event),
                  ),
            ),
          ),
      ],
    );
  }
}
