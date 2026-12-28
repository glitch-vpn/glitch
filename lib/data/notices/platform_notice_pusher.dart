// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';

import '../../core/format/notice_markup.dart';
import '../../core/utils/platform_channels.dart';
import '../db/tables.dart';
import '../repositories/notice_pusher.dart';
import '../repositories/notice_repository.dart';
import 'notice_push_texts.dart';

/// Posts notices to Android's shade through `MainActivity`'s channel
/// `io.github.glitchvpn/notices` (`Notices.kt`), which draws them and refuses
/// while the launcher is disguised. Every notice is decided once: posted, or
/// recorded as pushed without a post while the app is [appOnScreen] — the
/// interface shows it itself, which [onArrivedOnScreen] hands it — and while
/// the system shows none.
class PlatformNoticePusher implements NoticePusher {
  PlatformNoticePusher({
    required NoticeRepository notices,
    required NoticePushTexts texts,
    required bool Function() appOnScreen,
    this.postsToSystem = true,
    Future<bool> Function(int providerId)? refusalTold,
    void Function(List<NoticeItem> arrived)? onArrivedOnScreen,
    MethodChannel channel = noticesChannel,
  }) : _notices = notices,
       _texts = texts,
       _appOnScreen = appOnScreen,
       _refusalTold = refusalTold,
       _onArrivedOnScreen = onArrivedOnScreen,
       _channel = channel;

  final NoticeRepository _notices;
  final NoticePushTexts _texts;
  final bool Function() _appOnScreen;

  /// Whether what is open on the screen says itself that a provider refused.
  final Future<bool> Function(int providerId)? _refusalTold;
  final void Function(List<NoticeItem> arrived)? _onArrivedOnScreen;
  final MethodChannel _channel;

  /// Whether this platform has a system shade to post to. Without one the
  /// pusher only hands the interface what arrives while it is on screen.
  final bool postsToSystem;
  Future<void> _running = Future.value();

  @override
  Future<void> syncChannels() {
    if (!postsToSystem) return Future.value();
    final names = _texts.channelNames;
    return _channel.invokeMethod<void>('createChannels', {
      'announcements': names.announcements,
      'updates': names.appUpdates,
    });
  }

  /// One push at a time: two that overlapped would post the same notices twice
  /// under a summary counted from the wrong total.
  @override
  Future<void> push() {
    final next = _running.then((_) => _push());
    _running = next.then((_) {}, onError: (_) {});
    return next;
  }

  Future<void> _push() async {
    if (postsToSystem) await _cancelStale();
    if (_appOnScreen()) await _dismissTold();
    final pending = await _notices.unpushed();
    if (pending.isEmpty) return;
    if (_appOnScreen()) {
      await _notices.markPushed([for (final notice in pending) notice.id]);
      _onArrivedOnScreen?.call(pending);
      return;
    }
    // Left undecided: the interface shows it when it is next on screen.
    if (!postsToSystem) return;
    await syncChannels();
    var shown = (await _activeIds()).length;
    for (final notice in pending) {
      final texts = _texts.of(notice);
      final body = styledPlainNoticeText(texts.body);
      final answer = await _channel.invokeMethod<String>('post', {
        'id': notice.id,
        'channel': _channelOf(notice.kind),
        'title': texts.title,
        'text': body.text,
        'spans': [for (final range in body.ranges) range.toMap()],
        'publicTitle': _texts.lockScreenTitle,
        'summary': _texts.summary(shown + 1),
        'sound': notice.security,
      });
      // A channel that is missing leaves the notice undecided for the next push.
      if (answer == 'noChannel') continue;
      if (answer == 'posted') shown++;
      await _notices.markPushed([notice.id]);
    }
  }

  /// A dismissed refusal still stands, so the next tries of the same provider
  /// make no notice either.
  Future<void> _dismissTold() async {
    final refusalTold = _refusalTold;
    if (refusalTold == null) return;
    final told = <int>[];
    for (final notice in await _notices.unpushed()) {
      final providerId = notice.providerId;
      if (notice.kind == NoticeKind.updateRefused &&
          providerId != null &&
          await refusalTold(providerId)) {
        told.add(notice.id);
      }
    }
    if (told.isNotEmpty) await _notices.dismiss(told);
  }

  @override
  Future<void> cancel(Iterable<int> noticeIds) =>
      postsToSystem
          ? _channel.invokeMethod<void>('cancel', {'ids': noticeIds.toList()})
          : Future.value();

  /// Takes down what the user read, dismissed or the provider withdrew since it
  /// was posted, whoever did it.
  Future<void> _cancelStale() async {
    final posted = await _activeIds();
    if (posted.isEmpty) return;
    final standing = {
      for (final notice in await _notices.watchVisible().first)
        if (notice.unread && notice.withdrawnAt == null) notice.id,
    };
    final stale = posted.where((id) => !standing.contains(id)).toList();
    if (stale.isNotEmpty) await cancel(stale);
  }

  Future<List<int>> _activeIds() async {
    final ids = await _channel.invokeListMethod<int>('activeIds');
    return ids ?? const [];
  }

  static String _channelOf(NoticeKind kind) => switch (kind) {
    NoticeKind.announcement || NoticeKind.updateRefused => 'announcements',
    NoticeKind.newVersion => 'updates',
  };
}
