// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../i18n/translations.g.dart';
import '../../../core/utils/open_url.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../data/repositories/notice_repository.dart';
import '../application/notice_centre.dart';
import '../application/notices.dart';
import '../../../core/theme/glitch_tokens.dart';
import 'notice_card.dart';
import 'notice_toast.dart';
import 'notification_centre.dart';

/// Raises K46's push toast for the notices a sweep recorded as pushed without a
/// post, which it does while the app is on screen: one toast for one notice,
/// one for several. A press opens the centre.
class NoticeToastListener extends ConsumerStatefulWidget {
  const NoticeToastListener({
    required this.child,
    this.centreShown = false,
    super.key,
  });

  final bool centreShown;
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

  void _raise(List<NoticeItem> allArrived) {
    // A new version is told by its own window while the app is on screen.
    final arrived = [
      for (final notice in allArrived)
        if (notice.kind != NoticeKind.newVersion) notice,
    ];
    if (!mounted ||
        arrived.isEmpty ||
        widget.centreShown ||
        ref.read(noticeCentreOpenProvider)) {
      return;
    }
    void openCentre() => showNotificationCentre(context, ref);

    if (arrived.length > 1) {
      showSeveralNoticesToast(
        context,
        providerNames: [
          for (final notice in arrived)
            if (notice.providerName case final name?) name,
        ],
        count: arrived.length,
        openCentre: openCentre,
      );
      return;
    }

    final notice = arrived.single;
    final texts = ref.read(noticePushTextsProvider).of(notice);
    final (icon, iconColor) = noticeEmblem(
      notice.kind,
      notice.security,
      context.tokens,
    );

    // Renew goes where the centre's card sends it: the provider's page, else its
    // support address, else there is no action.
    final renewUrl = switch (notice.kind) {
      NoticeKind.subscriptionEnding ||
      NoticeKind.subscriptionEnded => renewAddress(
        (ref.read(subscriptionsProvider).value ?? const {})[notice.providerId],
      ),
      _ => null,
    };
    showNoticeToast(
      context,
      title: texts.title,
      text: texts.body,
      icon: icon,
      iconColor: iconColor,
      actionLabel:
          renewUrl == null ? null : context.t.notificationCentre.action.renew,
      onAction: renewUrl == null ? null : () => openExternalUrl(renewUrl),
      openCentre: openCentre,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
