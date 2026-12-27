// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_container_route.dart';
import '../../../core/ui/keyboard_focus.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../application/notice_centre.dart';
import '../application/notices.dart';
import 'centre_head.dart';
import 'notice_actions.dart';
import 'notice_list.dart';

/// Opens K46's centre from the header's bell: under the top bar on the phone,
/// in the F12 right drawer on the desktop and the tablet. The bell stays live,
/// so pressing it while the centre is open closes it. What the centre showed is
/// read once it closes, so the dots stay on the cards for as long as it is
/// open. [onSettings] opens Settings › Notifications and [onUpdate] the app's
/// update; a centre given neither draws no such menu item and Update disabled.
/// A panel that does not close, such as one holding input, keeps it from opening.
Future<void> showNotificationCentre(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onSettings,
  ValueChanged<NoticeEntry>? onUpdate,
}) async {
  final open = ref.read(noticeCentreOpenProvider.notifier);
  if (ref.read(noticeCentreOpenProvider)) {
    await Navigator.of(context).maybePop();
    return;
  }
  open.takeTurn();
  ref.read(requestedNoticeProvider.notifier).clear();
  if (!await closeOpenPanel(context) || !context.mounted) return;
  await _openCentre(context, ref, onSettings: onSettings, onUpdate: onUpdate);
}

/// How long a tapped notice waits for what stands over the page: past it the
/// person is on to something else, and the bell's mark tells of the notice.
const tappedNoticeWait = Duration(minutes: 1);

/// Opens the centre at a notice tapped in Android's shade or on a toast; one
/// already open goes to it. What stands over the page is left as it is where it
/// asks, runs or holds input ([isInUse] for what a panel does not show), and the
/// notice opens once it is gone, within [tappedNoticeWait]; the last of several
/// taps counts. On a television it opens in Settings › Notifications, which
/// [onSettings] opens.
Future<void> openTappedNotice(
  BuildContext context,
  WidgetRef ref,
  int noticeId, {
  required bool Function() isInUse,
  required VoidCallback onSettings,
  ValueChanged<NoticeEntry>? onUpdate,
}) async {
  final open = ref.read(noticeCentreOpenProvider.notifier);
  final requested = ref.read(requestedNoticeProvider.notifier)
    ..request(noticeId);
  if (ref.read(noticeCentreOpenProvider)) return;

  final turn = open.takeTurn();
  final isPageSeen = await waitForFirstPage(
    context,
    isInUse: isInUse,
    limit: tappedNoticeWait,
  );
  if (!open.isLastTurn(turn)) return;
  if (!isPageSeen || !context.mounted) {
    requested.clear();
    return;
  }
  if (context.shellMode.isTelevision) {
    onSettings();
    return;
  }
  await _openCentre(context, ref, onSettings: onSettings, onUpdate: onUpdate);
}

Future<void> _openCentre(
  BuildContext context,
  WidgetRef ref, {
  required VoidCallback? onSettings,
  required ValueChanged<NoticeEntry>? onUpdate,
}) async {
  final open = ref.read(noticeCentreOpenProvider.notifier);
  final report = repositoryFailureReporter(context);
  final mode = context.shellMode;
  final title = context.t.notificationCentre.title;
  final repository = ref.read(noticeRepositoryProvider);

  // The filter, what the centre showed and the moment its dates count from
  // live for as long as it is open, so each opening reads the clock afresh.
  final holds = [
    ref.listenManual(noticeFilterProvider, (_, _) {}),
    ref.listenManual(noticesSeenProvider, (_, _) {}),
    ref.listenManual(noticeMomentProvider, (_, _) {}),
  ];
  // The last opening's filter lives until its drawer has gone.
  ref.read(noticeFilterProvider.notifier).to(null);
  open.opened();

  await showGlitchDrawer<void>(
    context,
    fullWidth: !mode.isWide,
    builder:
        (_) => GlitchPanelContent.slivers(
          title: title,
          focusesField: false,
          slivers: [
            SliverFillRemaining(
              hasScrollBody: true,
              child: NotificationCentreBody(
                onSettings:
                    onSettings == null
                        ? null
                        : () async {
                          await Navigator.of(context).maybePop();
                          onSettings();
                        },
                onUpdate: onUpdate,
              ),
            ),
          ],
        ),
  );

  open.closed();
  ref.read(requestedNoticeProvider.notifier).clear();
  final unread = {
    for (final entry in ref.read(noticesProvider))
      if (entry.unread) entry.noticeId,
  };
  final seen = ref.read(noticesSeenProvider).intersection(unread);
  if (seen.length == unread.length) {
    report(await repository.readAll());
  } else {
    for (final id in seen) {
      report(await repository.read(id));
    }
  }
  for (final hold in holds) {
    hold.close();
  }
}

/// The centre's body: the head with the filter, Mark all as read and the menu,
/// then the history newest first under its date heads. With no notice at all,
/// one line in `body` `muted-fg`.
class NotificationCentreBody extends ConsumerWidget {
  const NotificationCentreBody({this.onSettings, this.onUpdate, super.key});

  final VoidCallback? onSettings;
  final ValueChanged<NoticeEntry>? onUpdate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    if (ref.watch(noticesProvider).isEmpty) {
      return Text(
        context.t.notificationCentre.empty,
        style: tokens.typography.body.copyWith(color: tokens.colors.mutedFg),
      );
    }

    final shown = ref.watch(shownNoticesProvider);
    final reach = GlitchFocusRing.reach(tokens.metrics);
    final now = ref.watch(noticeMomentProvider).toLocal();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: tokens.metrics.spacingSm),
          child: CentreHead(
            shown: shown,
            onSettings: onSettings,
            onClearAll:
                () => clearNotices(context, ref, {
                  for (final entry in shown) entry.noticeId,
                }),
          ),
        ),
        Expanded(
          child: NoticeList(
            groups: groupNotices(shown, now),
            now: now,
            reach: reach,
            onUpdate: onUpdate,
            requested: ref.watch(requestedNoticeProvider),
            onReached: ref.read(requestedNoticeProvider.notifier).clear,
          ),
        ),
      ],
    );
  }
}
