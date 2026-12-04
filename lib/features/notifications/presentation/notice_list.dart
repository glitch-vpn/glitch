// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/format/notice_dates.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_section.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../i18n/translations.g.dart';
import '../application/notice_centre.dart';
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
    super.key,
  });

  final List<NoticeGroup> groups;

  /// The moment the heads are counted from.
  final DateTime now;
  final double reach;
  final VoidCallback? onUpdate;

  @override
  State<NoticeList> createState() => _NoticeListState();
}

class _NoticeListState extends State<NoticeList> {
  final _scroll = ScrollController();

  /// The cards built so far: a card pulses its dot as it first appears, not
  /// again when scrolling builds it anew.
  final _built = <int>{};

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
                            for (final (index, group) in widget.groups.indexed)
                              SliverMainAxisGroup(
                                slivers: [
                                  SliverPersistentHeader(
                                    pinned: true,
                                    delegate: _DateHead(
                                      label: _label(
                                        group,
                                        translations,
                                        widget.now,
                                      ),
                                      fill: tokens.colors.surface,
                                      extent:
                                          (tokens.typography.overline.height! *
                                              tokens
                                                  .typography
                                                  .overline
                                                  .fontSize!) +
                                          metrics.spacingSm,
                                    ),
                                  ),
                                  SliverList.separated(
                                    itemCount: group.entries.length,
                                    separatorBuilder:
                                        (_, _) =>
                                            SizedBox(height: metrics.spacingSm),
                                    itemBuilder:
                                        // Without its own boundary the card's × merges
                                        // into the card's one label and loses its action.
                                        (_, i) => Semantics(
                                          explicitChildNodes: true,
                                          child: NoticeCard(
                                            key: ValueKey(
                                              group.entries[i].noticeId,
                                            ),
                                            entry: group.entries[i],
                                            onUpdate: widget.onUpdate,
                                            pulses: _built.add(
                                              group.entries[i].noticeId,
                                            ),
                                          ),
                                        ),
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
    );
  }

  String _label(NoticeGroup group, Translations translations, DateTime now) =>
      switch (group.day) {
        NoticeDay.today => translations.notificationCentre.group.today,
        NoticeDay.thisWeek => translations.notificationCentre.group.thisWeek,
        NoticeDay.month => noticeMonthHead(group.month!, now, translations),
      };
}

/// A date head: the overline of its group on a band of the container's own
/// fill, so what scrolls under it is hidden, not seen through.
class _DateHead extends SliverPersistentHeaderDelegate {
  const _DateHead({
    required this.label,
    required this.fill,
    required this.extent,
  });

  final String label;
  final Color fill;
  final double extent;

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
    child: Align(
      alignment: AlignmentDirectional.topStart,
      child: ExcludeFocus(child: GlitchSectionTitle(label)),
    ),
  );

  @override
  bool shouldRebuild(_DateHead oldDelegate) =>
      label != oldDelegate.label ||
      fill != oldDelegate.fill ||
      extent != oldDelegate.extent;
}
