// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../core/format/notice_dates.dart';

import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../core/ui/sliver_held_heads.dart';
import '../../../i18n/translations.g.dart';
import '../application/notice_centre.dart';
import '../application/notices.dart';
import 'notice_card.dart';

/// The history's lazy list under its date heads: groups 24 apart, items 12
/// apart, each head pinned at the top while its items scroll under it until the
/// next head takes its place. The scroll box is [reach] wider on each side than
/// the cards, so a card's focus ring is not cut.
class NoticeList extends StatefulWidget {
  const NoticeList({
    required this.groups,
    required this.now,
    required this.reach,
    this.onUpdate,
    this.requested,
    this.onReached,
    super.key,
  });

  final List<NoticeGroup> groups;

  /// The notice to scroll to; [onReached] tells that it is on screen.
  final int? requested;
  final VoidCallback? onReached;

  /// The moment the heads are counted from.
  final DateTime now;
  final double reach;
  final ValueChanged<NoticeEntry>? onUpdate;

  @override
  State<NoticeList> createState() => _NoticeListState();
}

String noticeGroupLabel(
  NoticeGroup group,
  Translations translations,
  DateTime now,
) => switch (group.day) {
  NoticeDay.today => translations.notificationCentre.group.today,
  NoticeDay.thisWeek => translations.notificationCentre.group.thisWeek,
  NoticeDay.month => noticeMonthHead(group.month!, now, translations),
};

double noticeDateHeadExtent(GlitchTokens tokens) {
  final overline = tokens.typography.overline;
  return overline.height! * overline.fontSize! + tokens.metrics.spacingSm;
}

/// The date head masks the cards that scroll beneath it.
class NoticeDateHead extends SliverPersistentHeaderDelegate {
  const NoticeDateHead({
    required this.label,
    required this.fill,
    required this.extent,
    this.inset = 0,
  });

  final String label;
  final Color fill;
  final double extent;
  final double inset;

  @override
  double get minExtent => extent;

  @override
  double get maxExtent => extent;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => ColoredBox(
    color: fill,
    child: Padding(
      padding: EdgeInsets.all(inset),
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: ExcludeFocus(child: GlitchSectionTitle(label)),
      ),
    ),
  );

  @override
  bool shouldRebuild(NoticeDateHead oldDelegate) =>
      label != oldDelegate.label ||
      fill != oldDelegate.fill ||
      extent != oldDelegate.extent ||
      inset != oldDelegate.inset;
}

class _NoticeListState extends State<NoticeList> {
  final _scroll = ScrollController();

  /// The cards built so far: a card pulses its dot as it first appears, not
  /// again when scrolling builds it anew.
  final _built = <int>{};

  final _cardKeys = <int, GlobalKey>{};

  @override
  void initState() {
    super.initState();
    _goToRequested();
  }

  @override
  void didUpdateWidget(NoticeList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _goToRequested();
  }

  /// The search starts from the top, since only the cards near the viewport are
  /// laid out and the others' places are not known.
  void _goToRequested() {
    final requested = widget.requested;
    if (requested == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.requested != requested) return;
      final isListed = widget.groups.any(
        (group) => group.entries.any((entry) => entry.noticeId == requested),
      );
      if (!isListed) return;
      _scroll.jumpTo(0);
      _searchDownFor(requested);
    });
  }

  void _searchDownFor(int noticeId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.requested != noticeId) return;
      final card = _cardKeys[noticeId]?.currentContext;
      final position = _scroll.position;
      if (card == null && position.extentAfter > 0) {
        _scroll.jumpTo(
          math.min(
            position.pixels + position.viewportDimension,
            position.maxScrollExtent,
          ),
        );
        _searchDownFor(noticeId);
        return;
      }
      if (card != null) {
        unawaited(
          Scrollable.ensureVisible(
            card,
            alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
          ),
        );
      }
      widget.onReached?.call();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final translations = context.t;
    final metrics = tokens.metrics;
    final reach = widget.reach;

    return LayoutBuilder(
      builder:
          (context, area) => OverflowBox(
            minWidth: area.maxWidth + 2 * reach,
            maxWidth: area.maxWidth + 2 * reach,
            child: GlitchRevealKeyboardFocus(
              child: Scrollbar(
                controller: _scroll,
                child: StillAtListEnds(
                  child: ScrollConfiguration(
                    behavior: ScrollConfiguration.of(
                      context,
                    ).copyWith(scrollbars: false),
                    child: CustomScrollView(
                      controller: _scroll,
                      slivers: [
                        SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: reach),
                          sliver: SliverMainAxisGroup(
                            slivers: [
                              for (final (index, group)
                                  in widget.groups.indexed)
                                SliverMainAxisGroup(
                                  slivers: [
                                    SliverPersistentHeader(
                                      pinned: true,
                                      delegate: NoticeDateHead(
                                        label: noticeGroupLabel(
                                          group,
                                          translations,
                                          widget.now,
                                        ),
                                        fill: tokens.colors.surface,
                                        extent: noticeDateHeadExtent(tokens),
                                      ),
                                    ),
                                    SliverList.separated(
                                      itemCount: group.entries.length,
                                      separatorBuilder:
                                          (_, _) => SizedBox(
                                            height: metrics.spacingSm,
                                          ),
                                      itemBuilder: (_, i) {
                                        final entry = group.entries[i];
                                        return KeyedSubtree(
                                          key: _cardKeys.putIfAbsent(
                                            entry.noticeId,
                                            GlobalKey.new,
                                          ),
                                          child: NoticeCard(
                                            key: ValueKey(entry.noticeId),
                                            entry: entry,
                                            onUpdate:
                                                entry.canUpdate &&
                                                        widget.onUpdate != null
                                                    ? () =>
                                                        widget.onUpdate!(entry)
                                                    : null,
                                            pulses: _built.add(entry.noticeId),
                                          ),
                                        );
                                      },
                                    ),
                                    if (index < widget.groups.length - 1)
                                      SliverToBoxAdapter(
                                        child: SizedBox(
                                          height: metrics.spacingLg,
                                        ),
                                      ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        SliverToBoxAdapter(child: SizedBox(height: reach)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
    );
  }
}
