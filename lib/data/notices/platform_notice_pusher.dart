// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';

import '../../core/utils/platform_channels.dart';
import '../db/tables.dart';
import '../repositories/notice_pusher.dart';
import '../repositories/notice_repository.dart';
import 'notice_push_texts.dart';

/// Posts notices to Android's shade through `MainActivity`'s channel
/// `io.github.glitchvpn/notices` (`Notices.kt`), which draws them and refuses
/// while the launcher is disguised. Every notice is decided once: posted, or
/// recorded as pushed without a post while the app is [appOnScreen] — the
/// interface shows it itself — and while the system shows none.
class PlatformNoticePusher implements NoticePusher {
  PlatformNoticePusher({
    required NoticeRepository notices,
    required NoticePushTexts texts,
    required bool Function() appOnScreen,
    MethodChannel channel = noticesChannel,
  }) : _notices = notices,
       _texts = texts,
       _appOnScreen = appOnScreen,
       _channel = channel;

  final NoticeRepository _notices;
  final NoticePushTexts _texts;
  final bool Function() _appOnScreen;
  final MethodChannel _channel;
  Future<void> _running = Future.value();

  @override
  Future<void> syncChannels() {
    final names = _texts.channelNames;
    return _channel.invokeMethod<void>('createChannels', {
      'announcements': names.announcements,
      'ending': names.subscriptionEnding,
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
    await _cancelStale();
    final pending = await _notices.unpushed();
    if (pending.isEmpty) return;
    if (_appOnScreen()) {
      await _notices.markPushed([for (final notice in pending) notice.id]);
      return;
    }
    await syncChannels();
    var shown = (await _activeIds()).length;
    for (final notice in pending) {
      final texts = _texts.of(notice);
      final answer = await _channel.invokeMethod<String>('post', {
        'id': notice.id,
        'channel': _channelOf(notice.kind),
        'title': texts.title,
        'text': plainNoticeText(texts.body),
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

  @override
  Future<void> cancel(Iterable<int> noticeIds) =>
      _channel.invokeMethod<void>('cancel', {'ids': noticeIds.toList()});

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
    NoticeKind.announcement => 'announcements',
    NoticeKind.subscriptionEnding ||
    NoticeKind.subscriptionEnded ||
    NoticeKind.updateRefused => 'ending',
    NoticeKind.newVersion => 'updates',
  };
}

final _link = RegExp(r'\[([^\]]*)\]\([^)]*\)');
final _emphasis = RegExp(r'(\*\*|__|\*|_)(?=\S)(.+?)(?<=\S)\1');

/// A notice's text as the shade shows it: a link as its text, emphasis without
/// its marks.
String plainNoticeText(String markdown) => markdown
    .replaceAllMapped(_link, (match) => match[1]!)
    .replaceAllMapped(_emphasis, (match) => match[2]!);
