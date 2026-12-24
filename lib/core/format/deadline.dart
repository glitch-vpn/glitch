// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../utils/timestamp_format.dart';
import 'subscription_usage.dart';

enum DeadlineTone { calm, warning, danger }

/// Whether the dated moment is the allowance coming back or the plan itself
/// ending. The two take different words.
enum DeadlineKind { refill, expiry }

/// One moment a subscription is measured against, in the form its slot draws
/// and the tone it draws it in. Carries no words, which the widget picks, and
/// no clock, so a golden of it never expires.
sealed class SubscriptionDeadline {
  const SubscriptionDeadline({required this.kind, required this.tone});

  final DeadlineKind kind;
  final DeadlineTone tone;
}

final class DeadlineOnDate extends SubscriptionDeadline {
  const DeadlineOnDate({
    required this.dateLabel,
    required super.kind,
    required super.tone,
  });

  final String dateLabel;
}

final class DeadlineAtTime extends SubscriptionDeadline {
  const DeadlineAtTime({
    required this.timeLabel,
    required super.kind,
    required super.tone,
  });

  final String timeLabel;
}

/// A plan whose end has gone by: `Expired`.
final class DeadlineLapsed extends SubscriptionDeadline {
  const DeadlineLapsed()
    : super(kind: DeadlineKind.expiry, tone: DeadlineTone.danger);
}

/// Only an expiry is counted in days; a refill is always dated.
final class DeadlineInDays extends SubscriptionDeadline {
  const DeadlineInDays({required this.days, required super.tone})
    : super(kind: DeadlineKind.expiry);

  final int days;
}

const _expiryWarningDays = 7;
const _expiryDangerDays = 4;

/// K5's desktop bar: `resets on: 12.08.2026 22:30`. «Expired» once the plan's
/// end has gone by, otherwise the refill while the plan is metered and the
/// expiry if not.
SubscriptionDeadline? barDeadline({
  required DateTime? expiresAt,
  required DateTime? resetsAt,
  required DateTime now,
  required SubscriptionUsage usage,
}) {
  final localNow = now.toLocal();
  final refill = resetsAt?.toLocal();

  if (_hasLapsed(expiresAt, localNow)) return const DeadlineLapsed();
  if (usage.metered && refill != null) {
    return DeadlineOnDate(
      dateLabel: formatTimestamp(refill),
      kind: DeadlineKind.refill,
      tone: _refillTone(usage),
    );
  }
  if (_pendingExpiry(expiresAt, localNow) case (final at, final days)) {
    return DeadlineOnDate(
      dateLabel: formatTimestamp(at),
      kind: DeadlineKind.expiry,
      tone: _expiryTone(days),
    );
  }
  return null;
}

/// The note of K5's phone bar and of the advanced subscription rows: one fact
/// where the desktop bar has room for more. An expiry under a week is counted
/// in the refill's place, the refill is dated the rest of the time, and the
/// expiry is dated when there is no refill to name. An unmetered plan has no
/// allowance to refill and dates only its end. An end gone by says «Expired»
/// over every other fact.
SubscriptionDeadline? noteDeadline({
  required DateTime? expiresAt,
  required DateTime? resetsAt,
  required DateTime now,
  required SubscriptionUsage usage,
}) {
  final localNow = now.toLocal();
  final refill = resetsAt?.toLocal();
  final pending = _pendingExpiry(expiresAt, localNow);

  if (_hasLapsed(expiresAt, localNow)) return const DeadlineLapsed();
  if (pending case (final at, final days) when days < _expiryWarningDays) {
    return days == 0
        ? DeadlineAtTime(
          timeLabel: formatTime(at),
          kind: DeadlineKind.expiry,
          tone: _expiryTone(days),
        )
        : DeadlineInDays(days: days, tone: _expiryTone(days));
  }
  if (usage.metered && refill != null) {
    return _shortDate(
      refill,
      localNow,
      DeadlineKind.refill,
      _refillTone(usage),
    );
  }
  if (pending case (final at, final days)) {
    return _shortDate(at, localNow, DeadlineKind.expiry, _expiryTone(days));
  }
  return null;
}

/// K11's summary expiry: `Expires: 01.08.2026`, the full date with no time and
/// calm however near, or lapsed once it has gone by. K10 carries the urgency.
SubscriptionDeadline? summaryExpiry({
  required DateTime? expiresAt,
  required DateTime now,
}) {
  final expiry = expiresAt?.toLocal();
  if (expiry == null) return null;
  if (_hasLapsed(expiry, now.toLocal())) return const DeadlineLapsed();
  return DeadlineOnDate(
    dateLabel: formatDate(expiry),
    kind: DeadlineKind.expiry,
    tone: DeadlineTone.calm,
  );
}

/// K11's summary refill: `refill 12.08`, drawn only once the limit is reached.
SubscriptionDeadline? summaryRefill({
  required DateTime? resetsAt,
  required DateTime now,
  required SubscriptionUsage usage,
}) {
  final refill = resetsAt?.toLocal();
  if (!usage.exhausted || refill == null) return null;
  return _shortDate(
    refill,
    now.toLocal(),
    DeadlineKind.refill,
    _refillTone(usage),
  );
}

/// K10's provider meta: the one most urgent fact about a provider.
sealed class ProviderFact {
  const ProviderFact();
}

/// `traffic ended`.
final class ProviderTrafficEnded extends ProviderFact {
  const ProviderTrafficEnded();
}

/// `expires in 3 days`.
final class ProviderExpiry extends ProviderFact {
  const ProviderExpiry(this.deadline);

  final DeadlineInDays deadline;
}

/// `5 of 20 GB`.
final class ProviderTraffic extends ProviderFact {
  const ProviderTraffic({required this.usage, required this.tone});

  final SubscriptionUsage usage;
  final UsageTone tone;
}

/// The provider's server count, when nothing about its subscription is known.
final class ProviderServerCount extends ProviderFact {
  const ProviderServerCount();
}

ProviderFact providerFact({
  required DateTime? expiresAt,
  required DateTime now,
  required SubscriptionUsage usage,
}) {
  if (usage.exhausted) return const ProviderTrafficEnded();
  if (_pendingExpiry(expiresAt, now.toLocal()) case (
    _,
    final days,
  ) when days < _expiryWarningDays) {
    return ProviderExpiry(DeadlineInDays(days: days, tone: _expiryTone(days)));
  }
  if (usage.metered) {
    return ProviderTraffic(usage: usage, tone: usageToneOf(usage));
  }
  return const ProviderServerCount();
}

/// Whether the day of the plan's end is behind, which is when it reads
/// «Expired» rather than a date.
bool _hasLapsed(DateTime? expiresAt, DateTime localNow) =>
    expiresAt != null && _daysUntil(localNow, expiresAt.toLocal()) < 0;

/// The expiry and its distance in days, or null when there is none or it has
/// already gone by — a lapsed plan is named as expired rather than dated.
(DateTime, int)? _pendingExpiry(DateTime? expiresAt, DateTime localNow) {
  final expiry = expiresAt?.toLocal();
  if (expiry == null) return null;
  final days = _daysUntil(localNow, expiry);
  return days < 0 ? null : (expiry, days);
}

/// `HH:MM` today, `DD.MM` this year, `MM.YYYY` beyond.
SubscriptionDeadline _shortDate(
  DateTime at,
  DateTime localNow,
  DeadlineKind kind,
  DeadlineTone tone,
) {
  if (_daysUntil(localNow, at) == 0) {
    return DeadlineAtTime(timeLabel: formatTime(at), kind: kind, tone: tone);
  }
  return DeadlineOnDate(
    dateLabel:
        at.year == localNow.year
            ? formatDayAndMonth(at)
            : formatMonthAndYear(at),
    kind: kind,
    tone: tone,
  );
}

int _daysUntil(DateTime localNow, DateTime at) =>
    _midnight(at).difference(_midnight(localNow)).inDays;

/// UTC midnight of a local calendar day: a difference taken in local time
/// crosses a daylight-saving change 23 or 25 hours wide, which truncates to the
/// wrong number of days.
DateTime _midnight(DateTime local) =>
    DateTime.utc(local.year, local.month, local.day);

DeadlineTone _expiryTone(int days) {
  if (days < _expiryDangerDays) return DeadlineTone.danger;
  if (days < _expiryWarningDays) return DeadlineTone.warning;
  return DeadlineTone.calm;
}

DeadlineTone _refillTone(SubscriptionUsage usage) =>
    usage.nearlySpent ? DeadlineTone.warning : DeadlineTone.calm;
