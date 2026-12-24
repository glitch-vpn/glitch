// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/format/deadline.dart';
import 'package:glitch/core/format/subscription_usage.dart';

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

Matcher _inDays(int days, DeadlineTone tone) => isA<DeadlineInDays>()
    .having((deadline) => deadline.days, 'days', days)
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
}) => providerFact(expiresAt: expiresAt, now: _now, usage: usage);

typedef _Case = ({String name, DateTime at, Matcher form});

final _expiryBands = <_Case>[
  (
    name: 'a fortnight out is a date, calm',
    at: DateTime(2026, 8, 15),
    form: _onDate('15.08', DeadlineKind.expiry, DeadlineTone.calm),
  ),
  (
    name: 'exactly a week out is still a date, calm',
    at: DateTime(2026, 8, 8),
    form: _onDate('08.08', DeadlineKind.expiry, DeadlineTone.calm),
  ),
  (
    name: 'six days out counts down and warns',
    at: DateTime(2026, 8, 7),
    form: _inDays(6, DeadlineTone.warning),
  ),
  (
    name: 'four days out counts down and warns',
    at: DateTime(2026, 8, 5),
    form: _inDays(4, DeadlineTone.warning),
  ),
  (
    name: 'three days out counts down in danger',
    at: DateTime(2026, 8, 4),
    form: _inDays(3, DeadlineTone.danger),
  ),
  (
    name: 'ending today is a time, in danger',
    at: DateTime(2026, 8, 1, 22, 30),
    form: _atTime('22:30', DeadlineKind.expiry, DeadlineTone.danger),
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

void main() {
  group('the note, with no refill to fall back on', () {
    for (final row in _expiryBands) {
      test(row.name, () => expect(_note(expiresAt: row.at), row.form));
    }
  });

  group('the note, choosing between refill and expiry', () {
    test('leaves the line to the refill while the end is a week away', () {
      expect(
        _note(expiresAt: DateTime(2026, 8, 8), resetsAt: _refill),
        _onDate('12.08', DeadlineKind.refill, DeadlineTone.calm),
      );
    });

    test('gives the refill\'s place up once the end is inside a week', () {
      expect(
        _note(expiresAt: DateTime(2026, 8, 4), resetsAt: _refill),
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
        _onDate('20.08', DeadlineKind.expiry, DeadlineTone.calm),
      );
    });

    test('dates only the end on an unmetered plan', () {
      expect(
        _note(
          expiresAt: DateTime(2026, 8, 20),
          resetsAt: _refill,
          usage: _unmetered,
        ),
        _onDate('20.08', DeadlineKind.expiry, DeadlineTone.calm),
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

    test('an end in the next year is a month and a year', () {
      expect(
        _note(expiresAt: DateTime(2027, 2, 3, 9, 15)),
        _onDate('02.2027', DeadlineKind.expiry, DeadlineTone.calm),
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

  group('a UTC instant', () {
    test('is compared in the caller\'s own zone', () {
      final local = DateTime(2026, 8, 4, 12);
      final expected = _inDays(3, DeadlineTone.danger);

      expect(_note(expiresAt: local), expected);
      expect(_note(expiresAt: local.toUtc()), expected);
    });

    test('lands on the local calendar day, not the UTC one', () {
      final local = DateTime(2026, 8, 1, 22, 30);

      expect(
        _note(expiresAt: local.toUtc()),
        _atTime('22:30', DeadlineKind.expiry, DeadlineTone.danger),
      );
    });
  });

  group('the desktop bar', () {
    test('dates a refill in full', () {
      expect(
        _bar(expiresAt: DateTime(2026, 8, 20), resetsAt: _refill),
        _onDate('12.08.2026 22:30', DeadlineKind.refill, DeadlineTone.calm),
      );
    });

    test('dates the end in full when no refill is known', () {
      expect(
        _bar(expiresAt: DateTime(2026, 8, 20, 9, 5)),
        _onDate('20.08.2026 09:05', DeadlineKind.expiry, DeadlineTone.calm),
      );
    });

    test('keeps the expiry bands rather than counting down', () {
      expect(
        _bar(expiresAt: DateTime(2026, 8, 4, 9, 5)),
        _onDate('04.08.2026 09:05', DeadlineKind.expiry, DeadlineTone.danger),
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
        summaryExpiry(expiresAt: DateTime(2026, 8, 2), now: _now),
        _onDate('02.08.2026', DeadlineKind.expiry, DeadlineTone.calm),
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
    test('says the traffic ended before anything else', () {
      expect(
        _fact(expiresAt: DateTime(2026, 8, 2), usage: _spent),
        isA<ProviderTrafficEnded>(),
      );
    });

    test('counts an end under four days in danger', () {
      expect(
        _fact(expiresAt: DateTime(2026, 8, 4)),
        isA<ProviderExpiry>().having(
          (fact) => fact.deadline,
          'deadline',
          _inDays(3, DeadlineTone.danger),
        ),
      );
    });

    test('counts an end under a week as a warning', () {
      expect(
        _fact(expiresAt: DateTime(2026, 8, 7)),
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
          expiresAt: DateTime(2026, 8, 8),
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

    test('ignores an end that has already gone by', () {
      expect(
        _fact(expiresAt: DateTime(2026, 7, 31), usage: _unmetered),
        isA<ProviderServerCount>(),
      );
    });
  });
}
