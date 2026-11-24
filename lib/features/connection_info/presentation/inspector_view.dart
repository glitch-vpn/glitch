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
import '../../../i18n/translations.g.dart';
import '../application/inspector_controller.dart';
import 'info_toolbar.dart';
import 'inspector_rows.dart';
import 'record_share.dart';

/// Pause, Clear and Share: the toolbar's on the desktop, the screen header's on
/// the phone.
class _StreamActions extends ConsumerWidget {
  const _StreamActions({required this.phone});

  final bool phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final translations = context.t;
    final paused = ref.watch(
      inspectorControllerProvider.select((state) => state.paused),
    );
    final controller = ref.read(inspectorControllerProvider.notifier);

    // The desktop's icon-btn is 28.
    Widget box(Widget child) => SizedBox.square(
      dimension: InfoToolbar.controlHeight * metrics.scale,
      child: Center(child: child),
    );

    final pause = GlitchButton.icon(
      icon: paused ? tokens.icons.resumeStream : tokens.icons.pauseStream,
      semanticLabel:
          paused ? translations.stream.resume : translations.stream.pause,
      onPressed: controller.togglePause,
    );
    final share = GlitchButton.icon(
      icon: tokens.icons.share,
      semanticLabel: translations.accessibility.share,
      onPressed:
          () => showRecordShare(context, textFor: controller.textToShare),
    );

    if (phone) {
      return Row(
        spacing: metrics.spacingMd,
        children: [
          pause,
          GlitchButton.icon(
            icon: tokens.icons.delete,
            semanticLabel: translations.stream.clear,
            onPressed: controller.clear,
          ),
          share,
        ],
      );
    }
    return Row(
      spacing: metrics.spacingSm,
      children: [
        box(pause),
        GlitchButton.secondary(
          label: translations.stream.clear,
          icon: tokens.icons.delete,
          onPressed: controller.clear,
        ),
        box(share),
      ],
    );
  }
}

/// A toolbar strip's search: the F2 compact search across the line.
class _HostSearch extends ConsumerWidget {
  const _HostSearch();

  @override
  Widget build(BuildContext context, WidgetRef ref) => GlitchSearchField(
    compact: true,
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

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      GlitchSegmented<InspectorFilter>(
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
        selected: ref.watch(
          inspectorControllerProvider.select((state) => state.filter),
        ),
        onSelected: ref.read(inspectorControllerProvider.notifier).setFilter,
        itemWidth: _itemWidth,
        height: InfoToolbar.controlHeight,
        fill: fill,
      );
}

/// What a list with nothing to show says: a tab no record falls under, a list
/// just cleared, no connection yet.
class InspectorNoConnections extends StatelessWidget {
  const InspectorNoConnections({
    required this.height,
    required this.inset,
    super.key,
  });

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
            context.t.inspector.noConnections,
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
/// the connections lazily, or the line a list with nothing to show says. Each
/// shell draws its own row through [rowBuilder].
class InspectorTable extends StatelessWidget {
  const InspectorTable({
    required this.state,
    required this.rowBuilder,
    this.bottomInset = 0,
    super.key,
  });

  final InspectorState state;

  final Widget Function(
    BuildContext context,
    int index,
    InspectorRecord record,
    InspectorColumns columns,
  )
  rowBuilder;

  /// Room under the last row, in pixels, so it can scroll clear of a fade.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final metrics = context.tokens.metrics;
    final records = state.visible;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = InspectorColumns.within(
          (constraints.maxWidth - 2 * metrics.spacingMd) / metrics.scale,
          hasRule: state.reportsRule,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: metrics.spacingXs,
          children: [
            InspectorTableHead(columns: columns),
            if (records.isEmpty)
              InspectorNoConnections(
                height: InspectorRow.height,
                inset: metrics.spacingMd,
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: records.length,
                  itemExtent: InspectorRow.height * metrics.scale,
                  padding: EdgeInsets.only(bottom: bottomInset),
                  itemBuilder:
                      (context, index) =>
                          rowBuilder(context, index, records[index], columns),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// K24's table on the advanced Info tab (IP3): the toolbar, then the head and the
/// connections lazily, scrolling under the head. The core's inspector runs while
/// this is built. [onSelect] hears a tap on a row; [selected] is the one the
/// details column shows.
class InspectorView extends ConsumerWidget {
  const InspectorView({required this.onSelect, this.selected, super.key});

  final ValueChanged<VpnConnEvent> onSelect;
  final VpnConnEvent? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final state = ref.watch(inspectorControllerProvider);

    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
            child: const InfoToolbar(
              children: [
                InspectorOutcomeTabs(fill: false),
                Expanded(child: _HostSearch()),
                _StreamActions(phone: false),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                metrics.spacingXs,
                metrics.spacingXs,
                metrics.spacingXs,
                0,
              ),
              child: InspectorTable(
                state: state,
                rowBuilder:
                    (context, _, record, columns) => InspectorRow(
                      record: record,
                      columns: columns,
                      selected: identical(record.event, selected),
                      onTap: () => onSelect(record.event),
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// IM4 and IM5: the phone's own Routing Inspector screen under the ← header,
/// with the stream actions in the header, and the outcome tabs and the search
/// as the toolbar's two lines.
class PhoneInspectorScreen extends ConsumerWidget {
  const PhoneInspectorScreen({
    required this.onBack,
    required this.onSelect,
    this.selected,
    super.key,
  });

  final VoidCallback onBack;
  final ValueChanged<VpnConnEvent> onSelect;
  final VpnConnEvent? selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final records = ref.watch(
      inspectorControllerProvider.select((state) => state.visible),
    );
    // A row's own spacingSm puts its text on the toolbar's spacingMd.
    final listInsets = EdgeInsets.fromLTRB(
      metrics.spacing2xs,
      metrics.spacingXs,
      metrics.spacing2xs,
      0,
    );

    return GlitchPushedScreen(
      title: context.t.inspector.title,
      onBack: onBack,
      actions: const [_StreamActions(phone: true)],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: metrics.spacingMd,
                vertical: metrics.spacingSm,
              ),
              child: Column(
                spacing: metrics.spacingSm,
                children: [
                  const InspectorOutcomeTabs(fill: true),
                  SizedBox(
                    height: InfoToolbar.controlHeight * metrics.scale,
                    child: const _HostSearch(),
                  ),
                ],
              ),
            ),
          ),
          if (records.isEmpty)
            Padding(
              padding: listInsets,
              child: InspectorNoConnections(
                height: PhoneInspectorRow.height,
                inset: metrics.spacingSm,
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: listInsets.copyWith(
                  // The floating navigation's container.
                  bottom: 120 * metrics.scale,
                ),
                itemCount: records.length,
                itemExtent: PhoneInspectorRow.height * metrics.scale,
                itemBuilder:
                    (context, index) => PhoneInspectorRow(
                      record: records[index],
                      selected: identical(records[index].event, selected),
                      onTap: () => onSelect(records[index].event),
                    ),
              ),
            ),
        ],
      ),
    );
  }
}
