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
import '../../../core/ui/glitch_toast.dart';
import '../../../data/data_providers.dart';
import '../../../i18n/translations.g.dart';
import '../application/notice_centre.dart';
import '../application/notice_clearing.dart';
import '../application/notices.dart';
import 'centre_head.dart';
import 'notice_list.dart';

/// Opens K46's centre from the header's bell: under the top bar on the phone,
/// in the F12 right drawer on the desktop and the tablet. The bell stays live,
/// so pressing it while the centre is open closes it. What the centre showed is
/// read once it closes, so the dots stay on the cards for as long as it is
/// open. [onSettings] opens Settings › Notifications and [onUpdate] the app's
/// update; a centre given neither draws no such menu item and Update disabled.
Future<void> showNotificationCentre(
  BuildContext context,
  WidgetRef ref, {
  VoidCallback? onSettings,
  VoidCallback? onUpdate,
}) async {
  final open = ref.read(noticeCentreOpenProvider.notifier);
  if (ref.read(noticeCentreOpenProvider)) {
    await Navigator.of(context).maybePop();
    return;
  }

  final report = repositoryFailureReporter(context);
  final mode = context.shellMode;
  final title = context.t.notificationCentre.title;
  final repository = ref.read(noticeRepositoryProvider);

  // The filter and what the centre showed live for as long as it is open.
  final holds = [
    ref.listenManual(noticeFilterProvider, (_, _) {}),
    ref.listenManual(noticesSeenProvider, (_, _) {}),
  ];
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
  final VoidCallback? onUpdate;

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
            onClearAll: () => _clearAll(context, ref, shown),
          ),
        ),
        Expanded(
          child:
              shown.isEmpty
                  ? Text(
                    context.t.notificationCentre.empty,
                    style: tokens.typography.body.copyWith(
                      color: tokens.colors.mutedFg,
                    ),
                  )
                  : NoticeList(
                    groups: groupNotices(shown, now),
                    now: now,
                    reach: reach,
                    onUpdate: onUpdate,
                  ),
        ),
      ],
    );
  }

  Future<void> _clearAll(
    BuildContext context,
    WidgetRef ref,
    List<NoticeEntry> shown,
  ) async {
    final report = repositoryFailureReporter(context);
    final toasts = GlitchToastMessenger.maybeOf(context);
    final translations = context.t;
    final repository = ref.read(noticeRepositoryProvider);
    final clearing = ref.read(noticeClearingProvider.notifier);
    final all = ref.read(activeNoticeFilterProvider) == null;
    final ids = {for (final entry in shown) entry.noticeId};

    await clearing.hide(ids, () async {
      if (all) {
        report(await repository.dismissAll());
      } else {
        for (final id in ids) {
          report(await repository.dismiss(id));
        }
      }
    });
    toasts?.show(
      type: GlitchToastType.success,
      message: translations.notificationCentre.cleared,
      actionLabel: translations.common.undo,
      onAction: clearing.undo,
      duration: NoticeClearing.undoWindow,
    );
  }
}
