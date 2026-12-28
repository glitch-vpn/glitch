// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:math' as math;

import '../../data/db/tables.dart' show SubscriptionState;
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

  /// All that is drawn of it: two deadlines that read the same are equal.
  Object get _drawn;

  @override
  bool operator ==(Object other) =>
      other is SubscriptionDeadline && other._drawn == _drawn;

  @override
  int get hashCode => _drawn.hashCode;
}

final class DeadlineOnDate extends SubscriptionDeadline {
  const DeadlineOnDate({
    required this.dateLabel,
    required super.kind,
    required super.tone,
  });

  final String dateLabel;

  @override
  Object get _drawn => (kind, tone, dateLabel);
}

final class DeadlineAtTime extends SubscriptionDeadline {
  const DeadlineAtTime({required this.timeLabel, required super.tone})
    : super(kind: DeadlineKind.refill);

  final String timeLabel;

  @override
  Object get _drawn => (tone, timeLabel);
}

/// A plan whose end has gone by: `Expired`.
final class DeadlineLapsed extends SubscriptionDeadline {
  const DeadlineLapsed()
    : super(kind: DeadlineKind.expiry, tone: DeadlineTone.danger);

  @override
  Object get _drawn => DeadlineLapsed;
}

enum CountdownUnit { days, hours, minutes }

/// How long a plan near its end still has: `Expires in 5 hours`. Only an expiry
/// is counted; a refill is always dated.
final class DeadlineCountdown extends SubscriptionDeadline {
  const DeadlineCountdown({
    required this.unit,
    required this.count,
    required super.tone,
  }) : super(kind: DeadlineKind.expiry);

  final CountdownUnit unit;
  final int count;

  @override
  Object get _drawn => (tone, unit, count);
}

/// An end nearer than this is counted; further off it is dated.
const _countedWithin = Duration(days: 7);
const _expiryDangerDays = 4;
const _minutesWithin = Duration(minutes: 59);

bool hasEnded(DateTime expiresAt, DateTime now) => !expiresAt.isAfter(now);

bool hasRefilled(DateTime? refillAt, DateTime now) =>
    refillAt != null && !refillAt.isAfter(now);

/// What is said of a plan's end at [now], the one rule every place reads:
/// «Expired» from the moment of the end, counted within [_countedWithin] of it
/// (whole days, then whole hours, then minutes rounded up), and dated further
/// off. Null without an end.
SubscriptionDeadline? expiryDeadline({
  required DateTime? expiresAt,
  required DateTime now,
}) {
  if (expiresAt == null) return null;
  if (hasEnded(expiresAt, now)) return const DeadlineLapsed();
  final left = expiresAt.difference(now);
  if (left >= _countedWithin) {
    return DeadlineOnDate(
      dateLabel: formatDate(inDeviceZone(expiresAt)),
      kind: DeadlineKind.expiry,
      tone: DeadlineTone.calm,
    );
  }
  final (unit, count) = switch (left) {
    _ when left <= _minutesWithin => (CountdownUnit.minutes, _minutesUp(left)),
    _ when left.inHours < Duration.hoursPerDay => (
      CountdownUnit.hours,
      math.max(1, left.inHours),
    ),
    _ => (CountdownUnit.days, left.inDays),
  };
  return DeadlineCountdown(
    unit: unit,
    count: count,
    tone:
        left.inDays < _expiryDangerDays
            ? DeadlineTone.danger
            : DeadlineTone.warning,
  );
}

int _minutesUp(Duration left) =>
    (left.inMicroseconds / Duration.microsecondsPerMinute).ceil();

/// K5's desktop bar, its refill dated to the minute: `resets on: 12.08.2026
/// 22:30`.
SubscriptionDeadline? barDeadline({
  required DateTime? expiresAt,
  required DateTime? resetsAt,
  required DateTime now,
  required SubscriptionUsage usage,
}) => _statusDeadline(
  expiresAt: expiresAt,
  refill: switch (resetsAt) {
    final refill? when usage.metered => DeadlineOnDate(
      dateLabel: formatTimestamp(inDeviceZone(refill)),
      kind: DeadlineKind.refill,
      tone: _refillTone(usage),
    ),
    _ => null,
  },
  now: now,
);

/// The note of K5's phone bar and of the advanced subscription rows, its refill
/// dated short: `refill 12.08`.
SubscriptionDeadline? noteDeadline({
  required DateTime? expiresAt,
  required DateTime? resetsAt,
  required DateTime now,
  required SubscriptionUsage usage,
}) => _statusDeadline(
  expiresAt: expiresAt,
  refill: switch (resetsAt) {
    final refill? when usage.metered => _shortDate(
      refill,
      now,
      _refillTone(usage),
    ),
    _ => null,
  },
  now: now,
);

/// The status bar's one fact: an end that is counted or past goes before the
/// [refill] of a metered plan, and the refill before a dated end.
SubscriptionDeadline? _statusDeadline({
  required DateTime? expiresAt,
  required SubscriptionDeadline? refill,
  required DateTime now,
}) => switch (expiryDeadline(expiresAt: expiresAt, now: now)) {
  final expiry? && (DeadlineLapsed() || DeadlineCountdown()) => expiry,
  final expiry => refill ?? expiry,
};

/// K11's summary expiry: the end in calm however near, or lapsed once it has
/// come. K10 carries the urgency.
SubscriptionDeadline? summaryExpiry({
  required DateTime? expiresAt,
  required DateTime now,
}) => switch (expiryDeadline(expiresAt: expiresAt, now: now)) {
  DeadlineCountdown(:final unit, :final count) => DeadlineCountdown(
    unit: unit,
    count: count,
    tone: DeadlineTone.calm,
  ),
  final expiry => expiry,
};

/// K11's summary refill: `refill 12.08`, drawn only once the limit is reached.
SubscriptionDeadline? summaryRefill({
  required DateTime? resetsAt,
  required DateTime now,
  required SubscriptionUsage usage,
}) {
  if (!usage.exhausted || resetsAt == null) return null;
  return _shortDate(resetsAt, now, _refillTone(usage));
}

/// K10's provider meta: the one most urgent fact about a provider.
sealed class ProviderFact {
  const ProviderFact();
}

final class ProviderPaymentRequired extends ProviderFact {
  const ProviderPaymentRequired();
}

/// The provider ended the updates (`410`) of a plan that still runs.
final class ProviderUpdateRejected extends ProviderFact {
  const ProviderUpdateRejected();
}

/// `traffic ended`.
final class ProviderTrafficEnded extends ProviderFact {
  const ProviderTrafficEnded();
}

/// The end of the plan, counted or past: `Expires in 3 days`, `Expired`.
final class ProviderExpiry extends ProviderFact {
  const ProviderExpiry(this.deadline);

  final SubscriptionDeadline deadline;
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

/// [isRefilled] once the reset that the last answer named has come, which leaves
/// [usage] a figure of the time before it.
ProviderFact providerFact({
  required SubscriptionState? state,
  required DateTime? expiresAt,
  required DateTime now,
  required SubscriptionUsage usage,
  bool isRefilled = false,
}) {
  final expiry = expiryDeadline(expiresAt: expiresAt, now: now);
  return switch (expiry) {
    DeadlineLapsed() => ProviderExpiry(expiry),
    _ when state == SubscriptionState.ended => const ProviderUpdateRejected(),
    _ when usage.exhausted && !isRefilled => const ProviderTrafficEnded(),
    _ when state == SubscriptionState.paymentRequired =>
      const ProviderPaymentRequired(),
    DeadlineCountdown() => ProviderExpiry(expiry),
    _ when usage.metered => ProviderTraffic(
      usage: usage,
      tone: usageToneOf(usage),
    ),
    DeadlineOnDate() || DeadlineAtTime() || null => const ProviderServerCount(),
  };
}

/// A refill as `HH:MM` today, `DD.MM` this year, `MM.YYYY` beyond.
SubscriptionDeadline _shortDate(
  DateTime moment,
  DateTime now,
  DeadlineTone tone,
) {
  final at = inDeviceZone(moment);
  final localNow = now.toLocal();
  if (at.year == localNow.year &&
      at.month == localNow.month &&
      at.day == localNow.day) {
    return DeadlineAtTime(timeLabel: formatTime(at), tone: tone);
  }
  return DeadlineOnDate(
    dateLabel:
        at.year == localNow.year
            ? formatDayAndMonth(at)
            : formatMonthAndYear(at),
    kind: DeadlineKind.refill,
    tone: tone,
  );
}

DeadlineTone _refillTone(SubscriptionUsage usage) =>
    usage.nearlySpent ? DeadlineTone.warning : DeadlineTone.calm;
