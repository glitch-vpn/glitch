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
import '../../../core/ui/link_warning.dart';
import '../../../core/ui/notice_text.dart';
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
    this.remote = false,
    super.key,
  });

  final NoticeEntry entry;
  final VoidCallback? onUpdate;
  final bool remote;

  /// Whether an unread dot pulses as the card first appears.
  final bool pulses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final translations = context.t;
    final centre = translations.notificationCentre;
    final (icon, iconColor) = noticeEmblem(entry.kind, entry.security, tokens);

    final now = ref.watch(noticeMomentProvider).toLocal();
    final renewUrl = entry.renewUrl;
    final renew =
        remote || renewUrl == null
            ? null
            : InboxAction(
              label: centre.action.renew,
              onPressed: () => openExternalUrl(renewUrl),
            );

    final version = entry.version ?? '';
    final card = switch (entry.kind) {
      NoticeKind.announcement => (
        title: entry.providerName,
        body: NoticeText(
          entry.text ?? '',
          onOpenLink: (address) => showLinkWarning(context, address),
        ),
        detail: null,
        action: null,
      ),
      NoticeKind.newVersion => (
        title:
            entry.security
                ? centre.kind.security.title
                : centre.kind.version.title,
        body: Text(
          entry.security
              ? centre.kind.security.text(version: version)
              : centre.kind.version.text(version: version),
        ),
        detail: null,
        action:
            entry.canUpdate
                ? InboxAction(
                  label: translations.appUpdate.update,
                  onPressed: onUpdate,
                )
                : null,
      ),
      NoticeKind.subscriptionEnding => (
        title: entry.providerName,
        body: Text(_endingText(translations)),
        detail: null,
        action: renew,
      ),
      NoticeKind.subscriptionEnded => (
        title: entry.providerName,
        body: Text(translations.subscription.ended),
        detail: null,
        action: renew,
      ),
      NoticeKind.updateRefused => (
        title: entry.providerName,
        body: Text(centre.kind.refused.text),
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
      icon: icon,
      iconColor: iconColor,
      warning: entry.kind == NoticeKind.newVersion && entry.security,
      detail: card.detail,
      action: card.action,
      time: noticeAge(entry.arrivedAt.toLocal(), now, translations),
      unread: entry.unread,
      dismissLabel: centre.dismiss,
      unreadLabel: centre.unread,
      pulses: pulses,
      remote: remote,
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

/// The app's own notice kinds carry the same glyph and tone in cards and toasts.
(IconData?, Color?) noticeEmblem(
  NoticeKind kind,
  bool security,
  GlitchTokens tokens,
) => switch (kind) {
  NoticeKind.announcement => (null, null),
  NoticeKind.newVersion when security => (
    tokens.icons.shieldLock,
    tokens.colors.warningMark,
  ),
  NoticeKind.newVersion => (tokens.icons.download, tokens.colors.strongMuted),
  NoticeKind.subscriptionEnding => (
    tokens.icons.noticeEnding,
    tokens.colors.dangerFg,
  ),
  NoticeKind.subscriptionEnded => (
    tokens.icons.noticeEnded,
    tokens.colors.dangerFg,
  ),
  NoticeKind.updateRefused => (
    tokens.icons.noticeRefused,
    tokens.colors.dangerFg,
  ),
};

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
