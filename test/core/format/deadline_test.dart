// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/format/subscription_usage.dart';
import 'package:glitch/core/l10n/subscription_text.dart';
import 'package:glitch/i18n/translations.g.dart';

/// Local, so the output does not depend on the machine's zone. The UTC group
/// below is the one that crosses zones on purpose.
final _now = DateTime(2026, 8, 1, 10, 30);

final _refill = DateTime(2026, 8, 12, 22, 30);

const _halfSpent = SubscriptionUsage(used: 10, total: 20);
const _spent = SubscriptionUsage(used: 20, total: 20);
const _unmetered = SubscriptionUsage(used: 10);

Matcher _onDate(String date, DeadlineKind kind, DeadlineTone tone) =>
    isA<DeadlineOnDate>()
        .having((deadline) => deadline.dateLabel, 'dateLabel', date)
        .having((deadline) => deadline.kind, 'kind', kind)
        .having((deadline) => deadline.tone, 'tone', tone);

Matcher _atTime(String time, DeadlineKind kind, DeadlineTone tone) =>
    isA<DeadlineAtTime>()
        .having((deadline) => deadline.timeLabel, 'timeLabel', time)
        .having((deadline) => deadline.kind, 'kind', kind)
        .having((deadline) => deadline.tone, 'tone', tone);

Matcher _inDays(int days, DeadlineTone tone) =>
    _counted(CountdownUnit.days, days, tone);

Matcher _counted(CountdownUnit unit, int count, DeadlineTone tone) =>
    isA<DeadlineCountdown>()
        .having((deadline) => deadline.unit, 'unit', unit)
        .having((deadline) => deadline.count, 'count', count)
        .having((deadline) => deadline.kind, 'kind', DeadlineKind.expiry)
        .having((deadline) => deadline.tone, 'tone', tone);

SubscriptionDeadline? _note({
  DateTime? expiresAt,
  DateTime? resetsAt,
  SubscriptionUsage usage = _halfSpent,
}) => noteDeadline(
  expiresAt: expiresAt,
  resetsAt: resetsAt,
  now: _now,
  usage: usage,
);

SubscriptionDeadline? _bar({
  DateTime? expiresAt,
  DateTime? resetsAt,
  SubscriptionUsage usage = _halfSpent,
}) => barDeadline(
  expiresAt: expiresAt,
  resetsAt: resetsAt,
  now: _now,
  usage: usage,
);

ProviderFact _fact({
  DateTime? expiresAt,
  SubscriptionUsage usage = _halfSpent,
}) => providerFact(state: null, expiresAt: expiresAt, now: _now, usage: usage);

/// The end's moment and what is said of it in Russian, the language of three
/// plural forms. [left] is what is left of the plan.
final _moments = <({String name, Duration left, String words})>[
  (
    name: 'a week and more is dated',
    left: const Duration(days: 7),
    words: 'Истекает: 08.08.2026',
  ),
  (
    name: 'just under a week counts six days',
    left: const Duration(days: 7) - const Duration(milliseconds: 1),
    words: 'Истекает через 6\u00a0дней',
  ),
  (
    name: 'whole days are rounded down',
    left: const Duration(days: 2, hours: 23),
    words: 'Истекает через 2\u00a0дня',
  ),
  (
    name: 'a day is a day from 24 hours up',
    left: const Duration(hours: 24),
    words: 'Истекает через 1\u00a0день',
  ),
  (
    name: 'under 24 hours counts hours',
    left: const Duration(hours: 24) - const Duration(milliseconds: 1),
    words: 'Истекает через 23\u00a0часа',
  ),
  (
    name: 'twenty-one hours take the singular',
    left: const Duration(hours: 21, minutes: 59),
    words: 'Истекает через 21\u00a0час',
  ),
  (
    name: 'five hours take the genitive plural',
    left: const Duration(hours: 5),
    words: 'Истекает через 5\u00a0часов',
  ),
  (
    name: 'the last hour and a bit is one hour',
    left: const Duration(minutes: 60),
    words: 'Истекает через 1\u00a0час',
  ),
  (
    name: 'minutes rounded up to sixty are one hour',
    left: const Duration(minutes: 59, milliseconds: 1),
    words: 'Истекает через 1\u00a0час',
  ),
  (
    name: 'under an hour counts minutes',
    left: const Duration(minutes: 59),
    words: 'Истекает через 59\u00a0минут',
  ),
  (
    name: 'twenty-two minutes take the few form',
    left: const Duration(minutes: 22),
    words: 'Истекает через 22\u00a0минуты',
  ),
  (
    name: 'minutes are rounded up',
    left: const Duration(minutes: 20, seconds: 1),
    words: 'Истекает через 21\u00a0минуту',
  ),
  (
    name: 'the last moment is one minute',
    left: const Duration(milliseconds: 1),
    words: 'Истекает через 1\u00a0минуту',
  ),
  (
    name: 'the moment of the end is past',
    left: Duration.zero,
    words: 'Истекла',
  ),
  (
    name: 'a moment after the end is past',
    left: const Duration(milliseconds: -1),
    words: 'Истекла',
  ),
];

final _refillTones = <({String name, int used, DeadlineTone tone})>[
  (
    name: 'just under seven tenths spent stays calm',
    used: 69,
    tone: DeadlineTone.calm,
  ),
  (name: 'seven tenths spent warns', used: 70, tone: DeadlineTone.warning),
  (
    name: 'the whole allowance spent warns',
    used: 100,
    tone: DeadlineTone.warning,
  ),
];

/// A moment kept since the device stood in another zone, whose day and hour it
/// still tells: a local [DateTime] works its fields out once.
class _KeptFromAnotherZone implements DateTime {
  _KeptFromAnotherZone(this.at, {required Duration behind})
    : _told = at.subtract(behind);

  final DateTime at;
  final DateTime _told;

  @override
  bool get isUtc => false;
  @override
  DateTime toLocal() => this;
  @override
  int get microsecondsSinceEpoch => at.microsecondsSinceEpoch;
  @override
  int get millisecondsSinceEpoch => at.millisecondsSinceEpoch;
  @override
  bool isAfter(DateTime other) => at.isAfter(other);
  @override
  Duration difference(DateTime other) => at.difference(other);
  @override
  int get year => _told.year;
  @override
  int get month => _told.month;
  @override
  int get day => _told.day;
  @override
  int get hour => _told.hour;
  @override
  int get minute => _told.minute;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Translations russian;

  setUpAll(() async => russian = await AppLocale.ru.build());

  String words(DateTime expiresAt, DateTime now) => expiryDeadline(
    expiresAt: expiresAt,
    now: now,
  )!.localized(russian.subscription, DeadlineSlot.note);

  group('what is said of an end', () {
    for (final row in _moments) {
      test(row.name, () {
        expect(words(_now.add(row.left), _now), row.words);
      });
    }

    test('is told by the instant, whatever zone either moment is in', () {
      // The night the clocks of Europe go back, and an end named from fourteen
      // hours east of Greenwich.
      final now = DateTime.utc(2026, 10, 24, 23, 30);
      final end = DateTime.parse('2026-10-26T13:30:00+14:00');

      expect(words(end, now), 'Истекает через 1\u00a0день');
      expect(words(end, now.toLocal()), 'Истекает через 1\u00a0день');
      expect(words(end.toLocal(), now), 'Истекает через 1\u00a0день');
    });

    test('is dated in the zone the device is in now', () {
      // 24 August 23:30 where the row was first drawn, two hours behind.
      final kept = _KeptFromAnotherZone(
        DateTime(2026, 8, 25, 1, 30),
        behind: const Duration(hours: 2),
      );

      expect(
        _note(expiresAt: kept),
        _onDate('25.08.2026', DeadlineKind.expiry, DeadlineTone.calm),
      );
      expect(
        _note(expiresAt: null, resetsAt: kept),
        _onDate('25.08', DeadlineKind.refill, DeadlineTone.calm),
      );
      expect(
        _bar(expiresAt: null, resetsAt: kept),
        _onDate('25.08.2026 01:30', DeadlineKind.refill, DeadlineTone.calm),
      );
      expect(
        summaryRefill(resetsAt: kept, now: _now, usage: _spent),
        _onDate('25.08', DeadlineKind.refill, DeadlineTone.warning),
      );
    });

    test('is nothing without an end', () {
      expect(expiryDeadline(expiresAt: null, now: _now), isNull);
    });
  });

  group('the note with no refill', () {
    test('counts an end inside four days in danger', () {
      expect(
        _note(expiresAt: DateTime(2026, 8, 4, 22)),
        _inDays(3, DeadlineTone.danger),
      );
    });

    test('counts one further off as a warning', () {
      expect(
        _note(expiresAt: DateTime(2026, 8, 7, 12)),
        _inDays(6, DeadlineTone.warning),
      );
    });

    test('counts an end today in hours, in danger', () {
      expect(
        _note(expiresAt: DateTime(2026, 8, 1, 22, 30)),
        _counted(CountdownUnit.hours, 12, DeadlineTone.danger),
      );
    });

    test('says an end earlier today has gone by', () {
      expect(_note(expiresAt: DateTime(2026, 8, 1, 10)), isA<DeadlineLapsed>());
    });
  });

  group('the note, choosing between refill and expiry', () {
    test('leaves the line to the refill while the end is a week away', () {
      expect(
        _note(expiresAt: DateTime(2026, 8, 8, 12), resetsAt: _refill),
        _onDate('12.08', DeadlineKind.refill, DeadlineTone.calm),
      );
    });

    test('gives the refill\'s place up once the end is inside a week', () {
      expect(
        _note(expiresAt: DateTime(2026, 8, 4, 12), resetsAt: _refill),
        _inDays(3, DeadlineTone.danger),
      );
    });

    test('dates a refill that is a day away rather than counting it', () {
      expect(
        _note(
          expiresAt: DateTime(2026, 9, 20),
          resetsAt: DateTime(2026, 8, 2, 22, 30),
          usage: _spent,
        ),
        _onDate('02.08', DeadlineKind.refill, DeadlineTone.warning),
      );
    });

    test('brings the end back when no refill is dated', () {
      expect(
        _note(expiresAt: DateTime(2026, 8, 20)),
        _onDate('20.08.2026', DeadlineKind.expiry, DeadlineTone.calm),
      );
    });

    test('dates only the end on an unmetered plan', () {
      expect(
        _note(
          expiresAt: DateTime(2026, 8, 20),
          resetsAt: _refill,
          usage: _unmetered,
        ),
        _onDate('20.08.2026', DeadlineKind.expiry, DeadlineTone.calm),
      );
    });

    test('draws nothing on an unmetered plan that never ends', () {
      expect(_note(resetsAt: _refill, usage: _unmetered), isNull);
    });

    test('draws nothing when neither moment is known', () {
      expect(_note(), isNull);
    });

    test('says an end that has gone by lapsed, whatever refill is ahead', () {
      expect(
        _note(expiresAt: DateTime(2026, 7, 31, 23, 59), resetsAt: _refill),
        isA<DeadlineLapsed>(),
      );
    });

    test('says an unmetered plan past its end lapsed', () {
      expect(
        _note(expiresAt: DateTime(2026, 7, 31, 23, 59), usage: _unmetered),
        isA<DeadlineLapsed>(),
      );
    });
  });

  group('the note\'s short date', () {
    test('a refill today is a time', () {
      expect(
        _note(resetsAt: DateTime(2026, 8, 1, 22, 30)),
        _atTime('22:30', DeadlineKind.refill, DeadlineTone.calm),
      );
    });

    test('a refill later this year is a day and a month', () {
      expect(
        _note(resetsAt: _refill),
        _onDate('12.08', DeadlineKind.refill, DeadlineTone.calm),
      );
    });

    test('a refill in the next year is a month and a year', () {
      expect(
        _note(resetsAt: DateTime(2027, 2, 3, 9, 15)),
        _onDate('02.2027', DeadlineKind.refill, DeadlineTone.calm),
      );
    });
  });

  group('the refill tone', () {
    for (final row in _refillTones) {
      test(row.name, () {
        expect(
          _note(
            resetsAt: _refill,
            usage: SubscriptionUsage(used: row.used, total: 100),
          ),
          _onDate('12.08', DeadlineKind.refill, row.tone),
        );
      });
    }
  });

  group('the desktop bar', () {
    test('dates a refill in full', () {
      expect(
        _bar(expiresAt: DateTime(2026, 8, 20), resetsAt: _refill),
        _onDate('12.08.2026 22:30', DeadlineKind.refill, DeadlineTone.calm),
      );
    });

    test('dates the end with no time when no refill is known', () {
      expect(
        _bar(expiresAt: DateTime(2026, 8, 20, 9, 5)),
        _onDate('20.08.2026', DeadlineKind.expiry, DeadlineTone.calm),
      );
    });

    test('counts a near end over the refill', () {
      expect(
        _bar(expiresAt: DateTime(2026, 8, 4, 12), resetsAt: _refill),
        _inDays(3, DeadlineTone.danger),
      );
    });

    test('warns on a refill the allowance has caught up with', () {
      expect(
        _bar(resetsAt: _refill, usage: _spent),
        _onDate('12.08.2026 22:30', DeadlineKind.refill, DeadlineTone.warning),
      );
    });

    test('says an end that has gone by lapsed, whatever refill is ahead', () {
      expect(
        _bar(expiresAt: DateTime(2026, 7, 31, 23, 59), resetsAt: _refill),
        isA<DeadlineLapsed>(),
      );
    });

    test('draws nothing when neither moment is known', () {
      expect(_bar(), isNull);
    });
  });

  group('the server list summary', () {
    test('dates the end in full, with no time', () {
      expect(
        summaryExpiry(expiresAt: DateTime(2026, 9, 1, 9, 5), now: _now),
        _onDate('01.09.2026', DeadlineKind.expiry, DeadlineTone.calm),
      );
    });

    test('keeps a near end calm', () {
      expect(
        summaryExpiry(expiresAt: DateTime(2026, 8, 2, 12), now: _now),
        _inDays(1, DeadlineTone.calm),
      );
    });

    test('says an end that has gone by lapsed, in danger', () {
      expect(
        summaryExpiry(expiresAt: DateTime(2026, 7, 31), now: _now),
        isA<DeadlineLapsed>()
            .having((deadline) => deadline.kind, 'kind', DeadlineKind.expiry)
            .having((deadline) => deadline.tone, 'tone', DeadlineTone.danger),
      );
    });

    test('draws nothing when no end is known', () {
      expect(summaryExpiry(expiresAt: null, now: _now), isNull);
    });

    test('dates the refill by day and month once the limit is reached', () {
      expect(
        summaryRefill(resetsAt: _refill, now: _now, usage: _spent),
        _onDate('12.08', DeadlineKind.refill, DeadlineTone.warning),
      );
    });

    test('draws no refill while traffic is left', () {
      expect(
        summaryRefill(resetsAt: _refill, now: _now, usage: _halfSpent),
        isNull,
      );
    });
  });

  group('the provider meta', () {
    test('puts spent traffic before a countdown', () {
      expect(
        _fact(expiresAt: DateTime(2026, 8, 2), usage: _spent),
        isA<ProviderTrafficEnded>(),
      );
    });

    test('counts an end under four days in danger', () {
      expect(
        _fact(expiresAt: DateTime(2026, 8, 4, 12)),
        isA<ProviderExpiry>().having(
          (fact) => fact.deadline,
          'deadline',
          _inDays(3, DeadlineTone.danger),
        ),
      );
    });

    test('counts an end under a week as a warning', () {
      expect(
        _fact(expiresAt: DateTime(2026, 8, 7, 12)),
        isA<ProviderExpiry>().having(
          (fact) => fact.deadline,
          'deadline',
          _inDays(6, DeadlineTone.warning),
        ),
      );
    });

    test('gives the traffic once the end is a week or more away', () {
      expect(
        _fact(
          expiresAt: DateTime(2026, 8, 8, 12),
          usage: const SubscriptionUsage(used: 17, total: 20),
        ),
        isA<ProviderTraffic>().having(
          (fact) => fact.tone,
          'tone',
          UsageTone.nearlySpent,
        ),
      );
    });

    test('gives calm traffic below seven tenths', () {
      expect(
        _fact(usage: const SubscriptionUsage(used: 5, total: 20)),
        isA<ProviderTraffic>().having(
          (fact) => fact.tone,
          'tone',
          UsageTone.calm,
        ),
      );
    });

    test('falls back to the server count with no subscription data', () {
      expect(_fact(usage: _unmetered), isA<ProviderServerCount>());
    });

    test('says an end that has gone by before the traffic that ended', () {
      expect(
        _fact(expiresAt: DateTime(2026, 7, 31), usage: _spent),
        isA<ProviderExpiry>().having(
          (fact) => fact.deadline,
          'deadline',
          isA<DeadlineLapsed>(),
        ),
      );
    });
  });
}
