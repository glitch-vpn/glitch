// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/layout/tv_layout.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_settings_group.dart';
import '../../../core/ui/tv_focus.dart';
import '../../../core/ui/tv_lazy_list.dart';
import '../../../core/ui/tv_settings_rows.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';
import '../application/notice_centre.dart';
import '../application/notices.dart';
import 'notice_card.dart';
import 'notice_list.dart';

enum TvNoticeControl { provider, read, settings }

/// The TV centre's header and history share one lazy walk (TV130, TV134).
class TvNoticeHistory extends StatefulWidget {
  const TvNoticeHistory({
    required this.groups,
    required this.now,
    required this.filterLabel,
    required this.onFilter,
    required this.onRead,
    required this.onSettings,
    required this.onLeave,
    required this.onNavigation,
    this.onUpdate,
    this.returnTo,
    super.key,
  });

  final List<NoticeGroup> groups;
  final DateTime now;
  final String filterLabel;
  final VoidCallback onFilter;
  final VoidCallback? onRead;
  final VoidCallback onSettings;
  final VoidCallback onLeave;
  final VoidCallback onNavigation;
  final ValueChanged<NoticeEntry>? onUpdate;
  final TvNoticeControl? returnTo;

  @override
  State<TvNoticeHistory> createState() => TvNoticeHistoryState();
}

class TvNoticeHistoryState extends State<TvNoticeHistory> {
  final _scroll = ScrollController(keepScrollOffset: false);
  final _walk = TvLazyWalk();
  final _region = FocusNode(canRequestFocus: false, skipTraversal: true);
  final _built = <int>{};

  @override
  void initState() {
    super.initState();
    if (widget.returnTo case final target?) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _walk.focusBuilt(target);
      });
    }
  }

  @override
  void dispose() {
    _region.dispose();
    _walk.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Puts the focus on a notice, or on the head where it is not listed.
  void goTo(int noticeId) {
    if (_region.hasFocus) {
      _walk.goTo(noticeId);
      return;
    }
    // The walk moves only a focus that stands on the list, so it enters at the head.
    _scroll.jumpTo(0);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (!mounted) return;
        _walk.focusBuilt(TvNoticeControl.provider);
        WidgetsBinding.instance
          ..addPostFrameCallback((_) {
            if (mounted) _walk.goTo(noticeId);
          })
          ..scheduleFrame();
      })
      ..scheduleFrame();
  }

  /// Back from a card reaches the header before Back leaves the column.
  bool back() {
    if (!_region.hasFocus) return false;
    if (_walk.isOnFirstRow) return false;
    _walk.goToStart(_scroll.position);
    return true;
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    switch (tvDirectionOf(event)) {
      case TvDirection.left:
        _scroll.jumpTo(0);
        widget.onLeave();
        return KeyEventResult.handled;
      case TvDirection.up:
        widget.onNavigation();
        return KeyEventResult.handled;
      case TvDirection.down || TvDirection.right:
        return KeyEventResult.handled;
      case null:
        break;
    }
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.channelUp || LogicalKeyboardKey.mediaFastForward => 1,
      LogicalKeyboardKey.channelDown || LogicalKeyboardKey.mediaRewind => -1,
      _ => 0,
    };
    if (step == 0) return KeyEventResult.ignored;
    final current = widget.groups.indexWhere(
      (group) =>
          group.entries.any((entry) => entry.noticeId == _walk.currentKey),
    );
    final target =
        (step < 0 &&
                current >= 0 &&
                widget.groups[current].entries.first.noticeId !=
                    _walk.currentKey)
            ? current
            : current + step;
    if (target >= 0 && target < widget.groups.length) {
      _walk.goTo(widget.groups[target].entries.first.noticeId);
    } else if (step < 0) {
      back();
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final metrics = tokens.metrics;
    final labels = context.t.notificationCentre;
    final room = TvLayout.focusRoom * metrics.scale;
    final fade = TvLayout.lazyClearBelow * metrics.scale;
    final headExtent = noticeDateHeadExtent(tokens) + room;
    final canRead = widget.onRead != null;
    _walk.update([
      TvNoticeControl.provider,
      if (canRead) TvNoticeControl.read,
      TvNoticeControl.settings,
      for (final group in widget.groups)
        for (final entry in group.entries) entry.noticeId,
    ]);

    return Focus(
      focusNode: _region,
      onKeyEvent: _onKeyEvent,
      child: TvFocusRoom.fading(
        scroll: _scroll,
        child: TvLazyAnchor(
          walk: _walk,
          child: ScrollbarTheme(
            data: ScrollbarThemeData(
              thumbColor: WidgetStatePropertyAll(tokens.colors.divider),
              thickness: WidgetStatePropertyAll(
                TvLayout.thumbHeight * metrics.scale,
              ),
            ),
            child: Scrollbar(
              controller: _scroll,
              thumbVisibility: true,
              interactive: false,
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(
                  context,
                ).copyWith(scrollbars: false),
                child: CustomScrollView(
                  controller: _scroll,
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(
                        room,
                        room,
                        room,
                        metrics.spacingLg - room,
                      ),
                      sliver: SliverToBoxAdapter(
                        child: TvList(
                          children: [
                            TvSettingsRow.lazy(
                              walk: _walk,
                              itemKey: TvNoticeControl.provider,
                              icon: tokens.icons.noticeProviderFilter,
                              label: context.t.connectionInfo.provider,
                              value: widget.filterLabel,
                              trail: GlitchRowTrail.link,
                              onSelect: widget.onFilter,
                            ),
                            if (canRead)
                              TvSettingsRow.lazy(
                                walk: _walk,
                                itemKey: TvNoticeControl.read,
                                icon: tokens.icons.markAllAsRead,
                                label: labels.markAllRead,
                                onSelect: widget.onRead,
                              )
                            else
                              TvSettingsRow(
                                icon: tokens.icons.markAllAsRead,
                                label: labels.markAllRead,
                                enabled: false,
                              ),
                            TvSettingsRow.lazy(
                              walk: _walk,
                              itemKey: TvNoticeControl.settings,
                              icon: tokens.icons.notificationSettings,
                              label: labels.settings,
                              trail: GlitchRowTrail.link,
                              onSelect: widget.onSettings,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (widget.groups.isEmpty)
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: room),
                        sliver: SliverToBoxAdapter(
                          child: Text(
                            labels.empty,
                            style: tokens.typography.body.copyWith(
                              color: tokens.colors.mutedFg,
                            ),
                          ),
                        ),
                      ),
                    for (final (groupIndex, group) in widget.groups.indexed)
                      SliverMainAxisGroup(
                        slivers: [
                          SliverPersistentHeader(
                            pinned: true,
                            delegate: NoticeDateHead(
                              label: noticeGroupLabel(
                                group,
                                context.t,
                                widget.now,
                              ),
                              extent: headExtent,
                              inset: room,
                              fill: tokens.colors.bg,
                            ),
                          ),
                          SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: room),
                            sliver: SliverList.separated(
                              itemCount: group.entries.length,
                              findItemIndexCallback: (key) {
                                final index = group.entries.indexWhere(
                                  (entry) =>
                                      ValueKey<Object>(entry.noticeId) == key,
                                );
                                return index < 0 ? null : index;
                              },
                              separatorBuilder:
                                  (_, _) => SizedBox(height: metrics.spacingSm),
                              itemBuilder: (_, index) {
                                final entry = group.entries[index];
                                final update =
                                    entry.kind == NoticeKind.newVersion &&
                                            entry.canUpdate &&
                                            entry.version != null &&
                                            widget.onUpdate != null
                                        ? () => widget.onUpdate!(entry)
                                        : null;
                                final pulses = _built.add(entry.noticeId);
                                return TvLazyRow(
                                  walk: _walk,
                                  itemKey: entry.noticeId,
                                  debugLabel: 'notice ${entry.noticeId}',
                                  radius: metrics.roundCard,
                                  clearAbove: headExtent,
                                  clearBelow: fade,
                                  keepChildSemantics: true,
                                  allowsChildFocus:
                                      entry.kind == NoticeKind.announcement,
                                  onSelect: update,
                                  builder:
                                      (_, _) => NoticeCard(
                                        entry: entry,
                                        remote: true,
                                        pulses: pulses,
                                        onUpdate: update,
                                      ),
                                );
                              },
                            ),
                          ),
                          if (groupIndex < widget.groups.length - 1)
                            SliverToBoxAdapter(
                              child: SizedBox(height: metrics.spacingLg - room),
                            ),
                        ],
                      ),
                    SliverToBoxAdapter(child: SizedBox(height: fade)),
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
