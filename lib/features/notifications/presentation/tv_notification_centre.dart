// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/shell/tv_shell.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/tv_choice_level.dart';
import '../../../core/ui/tv_focus.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/notice_repository.dart';
import '../../../data/repositories/repository_failure.dart';
import '../../../i18n/translations.g.dart';
import '../application/notice_centre.dart';
import '../application/notices.dart';
import 'notice_actions.dart';
import 'tv_notice_history.dart';

enum _NoticeLevel { history, provider, settings, announcements }

typedef TvNoticeSettingsBuilder =
    Widget Function({
      required FocusNode updates,
      required FocusNode announcements,
      required ScrollController scroll,
      required VoidCallback onAnnouncements,
      required VoidCallback? onClear,
    });

/// The TV's Notifications section and the levels it opens in place (K46).
class TvNotificationCentre extends ConsumerStatefulWidget {
  const TvNotificationCentre({
    required this.buildSettings,
    required this.announcements,
    this.onUpdate,
    super.key,
  });

  final TvNoticeSettingsBuilder buildSettings;
  final Widget announcements;
  final void Function(BuildContext context, WidgetRef ref, NoticeEntry entry)?
  onUpdate;

  @override
  ConsumerState<TvNotificationCentre> createState() =>
      _TvNotificationCentreState();
}

class _TvNotificationCentreState extends ConsumerState<TvNotificationCentre> {
  final _region = FocusNode(canRequestFocus: false, skipTraversal: true);
  final _history = GlobalKey<TvNoticeHistoryState>();
  final _updates = FocusNode(debugLabel: 'tv notification updates');
  final _announcements = FocusNode(debugLabel: 'tv notification announcements');
  final _settingsScroll = ScrollController(keepScrollOffset: false);
  final _seen = <int>{};
  Set<int> _unread = {};
  late final NoticeRepository _repository;
  late final TvNoticeHistoryPresence _historyPresence;
  late TvPageScope _page;
  ModalRoute<Object?>? _route;
  _NoticeLevel _level = _NoticeLevel.history;
  TvNoticeControl? _returnTo;

  @override
  void initState() {
    super.initState();
    _repository = ref.read(noticeRepositoryProvider);
    _historyPresence = ref.read(tvNoticeHistoryPresenceProvider)
      ..attach(_isHistoryShown);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _page = TvPageScope.of(context);
    _route = ModalRoute.of(context);
  }

  bool _isHistoryShown() =>
      mounted && _level == _NoticeLevel.history && (_route?.isCurrent ?? false);

  @override
  void dispose() {
    _historyPresence.detach(_isHistoryShown);
    if (_page.bodyBack.value == _back) _page.bodyBack.value = null;
    final unreadSeen = _seen.intersection(_unread);
    if (unreadSeen.isNotEmpty) unawaited(_readSeen(unreadSeen));
    _region.dispose();
    _updates.dispose();
    _announcements.dispose();
    _settingsScroll.dispose();
    super.dispose();
  }

  Future<void> _readSeen(Set<int> ids) async =>
      _report(await _repository.readMany(ids));

  late FailureReport<RepositoryFailure> _report;

  void _back() {
    switch (_level) {
      case _NoticeLevel.history:
        if (_history.currentState?.back() != true) {
          _page.leadEntry.value?.requestFocus();
        }
      case _NoticeLevel.provider:
        _showHistory(TvNoticeControl.provider);
      case _NoticeLevel.settings:
        _showHistory(TvNoticeControl.settings);
      case _NoticeLevel.announcements:
        _showSettings(_announcements);
    }
  }

  void _showHistory(TvNoticeControl target) {
    setState(() {
      _returnTo = target;
      _level = _NoticeLevel.history;
    });
  }

  /// Goes to a tapped notice once the notices are read, from any level.
  void _goToRequested(int noticeId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          ref.read(requestedNoticeProvider) != noticeId ||
          !ref.read(noticeItemsProvider).hasValue) {
        return;
      }
      if (_level != _NoticeLevel.history) {
        setState(() {
          _returnTo = null;
          _level = _NoticeLevel.history;
        });
        return;
      }
      _history.currentState?.goTo(noticeId);
      ref.read(requestedNoticeProvider.notifier).clear();
    });
  }

  void _showSettings(FocusNode target) {
    setState(() => _level = _NoticeLevel.settings);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _level == _NoticeLevel.settings) {
        (target.context == null ? _updates : target).requestFocus();
      }
    });
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    final direction = tvDirectionOf(event);
    if (direction == null) return KeyEventResult.ignored;
    final rows = _region.traversalDescendants.toList();
    final index = rows.indexOf(FocusManager.instance.primaryFocus!);
    switch (direction) {
      case TvDirection.up when index > 0:
        rows[index - 1].requestFocus();
      case TvDirection.down when index >= 0 && index < rows.length - 1:
        rows[index + 1].requestFocus();
      case TvDirection.left:
        _back();
      case TvDirection.up || TvDirection.down || TvDirection.right:
        break;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    _report = repositoryFailureReporter(context);
    final all = ref.watch(noticesProvider);
    final shown = ref.watch(shownNoticesProvider);
    final now = ref.watch(noticeMomentProvider).toLocal();
    final filter = ref.watch(activeNoticeFilterProvider);
    final providers = ref.watch(noticeProviderChoicesProvider);
    final options = [
      (id: null, label: t.serverSelection.auto.allProviders),
      for (final provider in providers)
        (id: provider.providerId, label: provider.name),
    ];
    final unread = {
      for (final entry in shown)
        if (entry.unread) entry.noticeId,
    };
    if (ref.watch(requestedNoticeProvider) case final requested?) {
      _goToRequested(requested);
    }
    _unread = {
      for (final entry in all)
        if (entry.unread) entry.noticeId,
    };
    if (_level == _NoticeLevel.history && _region.hasFocus) {
      _seen.addAll(unread);
    }

    return Focus(
      focusNode: _region,
      onFocusChange: (focused) {
        if (focused) {
          if (_level == _NoticeLevel.history) _seen.addAll(unread);
          _page.bodyBack.value = _back;
        } else if (_page.bodyBack.value == _back) {
          _page.bodyBack.value = null;
        }
      },
      onKeyEvent: _onKeyEvent,
      child: switch (_level) {
        _NoticeLevel.history => TvNoticeHistory(
          key: _history,
          groups: groupNotices(shown, now),
          now: now,
          filterLabel:
              options.firstWhere((option) => option.id == filter).label,
          onFilter: () => setState(() => _level = _NoticeLevel.provider),
          onRead:
              unread.isEmpty
                  ? null
                  : () => readShownNotices(context, ref, unread),
          onSettings: () => _showSettings(_updates),
          onLeave: () => _page.leadEntry.value?.requestFocus(),
          onNavigation: _page.focusNavigation,
          onUpdate:
              widget.onUpdate == null
                  ? null
                  : (entry) => widget.onUpdate!(context, ref, entry),
          returnTo: _returnTo,
        ),
        _NoticeLevel.provider => TvChoiceLevel(
          above: t.notificationCentre.title,
          title: t.connectionInfo.provider,
          options: [
            for (final option in options)
              TvChoiceOption(
                label: option.label,
                selected: option.id == filter,
                onSelect: () {
                  ref.read(noticeFilterProvider.notifier).to(option.id);
                  _showHistory(TvNoticeControl.provider);
                },
              ),
          ],
        ),
        _NoticeLevel.settings => widget.buildSettings(
          updates: _updates,
          announcements: _announcements,
          scroll: _settingsScroll,
          onAnnouncements:
              () => setState(() => _level = _NoticeLevel.announcements),
          onClear:
              all.isEmpty
                  ? null
                  : () => clearNotices(
                    context,
                    ref,
                    {for (final entry in all) entry.noticeId},
                    onCleared: () {
                      if (!mounted ||
                          _level != _NoticeLevel.settings ||
                          !_region.hasFocus) {
                        return;
                      }
                      (_announcements.context == null
                              ? _updates
                              : _announcements)
                          .requestFocus();
                    },
                  ),
        ),
        _NoticeLevel.announcements => widget.announcements,
      },
    );
  }
}
