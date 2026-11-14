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

    // The desktop's icon-btn is 28; the toolbar holds every control to 32.
    Widget box(Widget child) => SizedBox.square(
      dimension: 32 * metrics.scale,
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

/// Every control of a toolbar line stands in a box this high, in design pixels.
const _controlHeight = 32.0;

/// K24's outcome tabs: K14's segmented control in the picked green, at the
/// toolbar's control height. The outcome words are the engine's own and stay
/// as it writes them; only All is the product's word.
class _OutcomeTabs extends ConsumerWidget {
  const _OutcomeTabs({required this.fill});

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
        onSelected: ref.read(inspectorControllerProvider.notifier).filter,
        itemWidth: _itemWidth,
        height: _controlHeight,
        fill: fill,
      );
}

/// What a list with nothing to show says: a tab no record falls under, a list
/// just cleared, no connection yet.
class _NoConnections extends StatelessWidget {
  const _NoConnections({required this.height, required this.inset});

  /// The line's height and its own side padding, in design pixels.
  final double height;
  final double inset;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final scale = tokens.metrics.scale;
    return SizedBox(
      height: height * scale,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: inset * scale),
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
    final records = state.visible;

    return Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 48 * metrics.scale,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: tokens.colors.border,
                    width: metrics.scale,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: metrics.spacingLg),
                child: Row(
                  spacing: metrics.spacingSm,
                  children: const [
                    _OutcomeTabs(fill: false),
                    Expanded(child: _HostSearch()),
                    _StreamActions(phone: false),
                  ],
                ),
              ),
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
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = InspectorColumns.within(
                    (constraints.maxWidth - 2 * metrics.spacingMd) /
                        metrics.scale,
                    hasRule: state.reportsRule,
                  );
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: metrics.spacingXs,
                    children: [
                      InspectorTableHead(columns: columns),
                      if (records.isEmpty)
                        const _NoConnections(height: 32, inset: 16)
                      else
                        Expanded(
                          child: ListView.builder(
                            itemCount: records.length,
                            itemExtent: InspectorRow.height * metrics.scale,
                            itemBuilder:
                                (context, index) => InspectorRow(
                                  record: records[index],
                                  columns: columns,
                                  selected: identical(
                                    records[index].event,
                                    selected,
                                  ),
                                  onTap: () => onSelect(records[index].event),
                                ),
                          ),
                        ),
                    ],
                  );
                },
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
                  SizedBox(
                    height: _controlHeight * metrics.scale,
                    child: const _OutcomeTabs(fill: true),
                  ),
                  SizedBox(
                    height: _controlHeight * metrics.scale,
                    child: const _HostSearch(),
                  ),
                ],
              ),
            ),
          ),
          if (records.isEmpty)
            Padding(
              padding: EdgeInsets.fromLTRB(
                // A row's own 12 puts its text on the toolbar's 16.
                metrics.spacing2xs,
                metrics.spacingXs,
                metrics.spacing2xs,
                0,
              ),
              child: const _NoConnections(height: 48, inset: 12),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: EdgeInsets.fromLTRB(
                  // A row's own 12 puts its text on the toolbar's 16.
                  metrics.spacing2xs,
                  metrics.spacingXs,
                  metrics.spacing2xs,
                  // The floating navigation's container.
                  120 * metrics.scale,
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
