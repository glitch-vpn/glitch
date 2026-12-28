// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/notice_repository.dart';
import '../application/notice_centre.dart';
import '../../../core/theme/glitch_tokens.dart';
import 'notice_card.dart';
import 'notice_toast.dart';

/// Raises K46's push toast for the notices a sweep recorded as pushed without a
/// post, which it does while the app is on screen: one toast for one notice,
/// one for several. A press is told to [onTapped], with the newest of them.
class NoticeToastListener extends ConsumerStatefulWidget {
  const NoticeToastListener({
    required this.onTapped,
    required this.child,
    this.refusalTold,
    super.key,
  });

  final ValueChanged<int> onTapped;

  /// Whether what is open on the screen says itself that a provider refused,
  /// which leaves the notice to the centre.
  final Future<bool> Function(int providerId)? refusalTold;
  final Widget child;

  @override
  ConsumerState<NoticeToastListener> createState() =>
      _NoticeToastListenerState();
}

class _NoticeToastListenerState extends ConsumerState<NoticeToastListener> {
  late final StreamSubscription<List<NoticeItem>> _arrivals;

  @override
  void initState() {
    super.initState();
    _arrivals = ref.read(noticeArrivalsProvider).stream.listen(_raise);
  }

  @override
  void dispose() {
    _arrivals.cancel();
    super.dispose();
  }

  Future<void> _raise(List<NoticeItem> allArrived) async {
    // A new version is told by its own window while the app is on screen.
    final arrived = [
      for (final notice in allArrived)
        if (notice.kind != NoticeKind.newVersion && !await _isTold(notice))
          notice,
    ];
    if (!mounted ||
        arrived.isEmpty ||
        ref.read(noticeCentreOpenProvider) ||
        ref.read(tvNoticeHistoryPresenceProvider).isShown) {
      return;
    }
    if (!arrived.any(_hasUpdate)) {
      _describe(arrived).show(context);
      return;
    }
    String? topicOf(NoticeItem notice) =>
        _hasUpdate(notice) ? updateFailureTopic(notice.providerId!) : null;
    GlitchToastMessenger.maybeOf(
      context,
    )?.showReport(arrived, topicOf: topicOf, describe: _describe);
  }

  Future<bool> _isTold(NoticeItem notice) async =>
      mounted &&
      _hasUpdate(notice) &&
      (await widget.refusalTold?.call(notice.providerId!) ?? false);

  bool _hasUpdate(NoticeItem notice) =>
      notice.kind == NoticeKind.updateRefused && notice.providerId != null;

  ToastContent _describe(List<NoticeItem> arrived) {
    void openCentre() => widget.onTapped(arrived.first.id);

    final refused = arrived.every(_hasUpdate);
    if (arrived.length > 1 ||
        refused &&
            !fitsRefusalTitle(context, arrived.single.providerName ?? '')) {
      return severalNoticesToast(
        context,
        refused: refused,
        reason: arrived.length == 1 ? arrived.single.refusalReason : null,
        providerNames: [
          for (final notice in arrived)
            if (notice.providerName case final name?) name,
        ],
        count: arrived.length,
        openCentre: openCentre,
      );
    }

    final notice = arrived.single;
    final texts = ref.read(noticePushTextsProvider).of(notice);
    final (icon, iconColor) = noticeEmblem(
      notice.kind,
      notice.security,
      context.tokens,
    );

    return noticeToast(
      type:
          notice.kind == NoticeKind.updateRefused
              ? GlitchToastType.error
              : GlitchToastType.info,
      title: texts.title,
      text: texts.body,
      icon: icon,
      iconColor: iconColor,
      openCentre: openCentre,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
