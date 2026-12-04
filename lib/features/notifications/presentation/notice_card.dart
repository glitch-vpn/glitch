// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/notice_age.dart';
import '../../../core/format/day_and_month_name.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/failure_reporter.dart';
import '../../../core/ui/glitch_inbox_card.dart';
import '../../../core/utils/open_url.dart';
import '../../../data/data_providers.dart';
import '../../../data/db/tables.dart';
import '../../../i18n/translations.g.dart';
import '../application/notices.dart';

/// One item of the history on F8's inbox card (K46). A provider's announcement
/// carries the provider's name and no glyph; a notice the app writes itself
/// carries its kind's glyph in the tone of the fact. Update is [onUpdate], which
/// the app's update window supplies; without it the button stands disabled.
class NoticeCard extends ConsumerWidget {
  const NoticeCard({
    required this.entry,
    this.onUpdate,
    this.pulses = true,
    super.key,
  });

  final NoticeEntry entry;
  final VoidCallback? onUpdate;

  /// Whether an unread dot pulses as the card first appears.
  final bool pulses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final colors = tokens.colors;
    final translations = context.t;
    final centre = translations.notificationCentre;
    final icons = tokens.icons;

    final now = ref.watch(noticeMomentProvider).toLocal();
    final renewUrl = entry.renewUrl;
    final renew =
        renewUrl == null
            ? null
            : InboxAction(
              label: centre.action.renew,
              onPressed: () => openExternalUrl(renewUrl),
            );

    final version = entry.version ?? '';
    final card = switch (entry.kind) {
      NoticeKind.announcement => (
        icon: null,
        color: null,
        title: entry.providerName,
        body: announcementBody(entry),
        detail: null,
        action: null,
      ),
      NoticeKind.newVersion => (
        icon: entry.security ? icons.shieldLock : icons.download,
        color: entry.security ? colors.warningMark : colors.strongMuted,
        title:
            entry.security
                ? centre.kind.security.title
                : centre.kind.version.title,
        body: [
          InboxTextPart(
            entry.security
                ? centre.kind.security.text(version: version)
                : centre.kind.version.text(version: version),
          ),
        ],
        detail: null,
        action: InboxAction(
          label: translations.appUpdate.update,
          onPressed: onUpdate,
        ),
      ),
      NoticeKind.subscriptionEnding => (
        icon: icons.noticeEnding,
        color: colors.dangerFg,
        title: entry.providerName,
        body: [InboxTextPart(_endingText(translations))],
        detail: null,
        action: renew,
      ),
      NoticeKind.subscriptionEnded => (
        icon: icons.noticeEnded,
        color: colors.dangerFg,
        title: entry.providerName,
        body: [InboxTextPart(translations.subscription.ended)],
        detail: null,
        action: renew,
      ),
      NoticeKind.updateRefused => (
        icon: icons.noticeRefused,
        color: colors.dangerFg,
        title: entry.providerName,
        body: [InboxTextPart(centre.kind.refused.text)],
        detail: _Refusal(
          code: centre.kind.refused.code(code: entry.statusCode ?? 0),
          answer: entry.text,
        ),
        action: null,
      ),
    };

    return GlitchInboxCard(
      title: card.title,
      body: card.body,
      icon: card.icon,
      iconColor: card.color,
      warning: entry.kind == NoticeKind.newVersion && entry.security,
      detail: card.detail,
      action: card.action,
      time: noticeAge(entry.arrivedAt.toLocal(), now, translations),
      unread: entry.unread,
      dismissLabel: centre.dismiss,
      unreadLabel: centre.unread,
      pulses: pulses,
      onDismiss: () async {
        final report = repositoryFailureReporter(context);
        report(
          await ref.read(noticeRepositoryProvider).dismiss([entry.noticeId]),
        );
      },
    );
  }

  /// The ending's text names the date, so it stays true as the notice ages.
  String _endingText(Translations translations) {
    final endsAt = entry.endsAt?.toLocal() ?? entry.arrivedAt.toLocal();
    return translations.notificationCentre.kind.ending.text(
      n: entry.endingDays,
      date: formatDayAndMonthName(endsAt, translations),
    );
  }
}

/// An announcement's text as the inbox card draws it: plain runs, and the links
/// its subscription lets open as live runs. This is where the text is turned
/// into what the card draws.
List<InboxTextPart> announcementBody(NoticeEntry entry) => [
  for (final run in entry.runs)
    InboxTextPart(
      run.text,
      onOpen: run.link == null ? null : () => openExternalUrl(run.link!),
    ),
];

/// A refusal's detail under its text: the status code in `code-s`, then the
/// answer as plain text, if the server gave one.
class _Refusal extends StatelessWidget {
  const _Refusal({required this.code, this.answer});

  final String code;
  final String? answer;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: tokens.metrics.spacing2xs,
      children: [
        Text(
          code,
          style: tokens.typography.codeS.copyWith(color: tokens.colors.mutedFg),
        ),
        if (answer case final answer? when answer.isNotEmpty) Text(answer),
      ],
    );
  }
}
