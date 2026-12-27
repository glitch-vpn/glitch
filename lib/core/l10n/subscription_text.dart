// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/db/tables.dart';
import '../../i18n/translations.g.dart';
import '../format/deadline.dart';

/// The slot a deadline is written for, which words a refill its own way.
enum DeadlineSlot {
  /// K4's phone bar, the advanced rows and K11's summary: `refill 12.08`.
  note,

  /// K4's desktop bar: `resets on: 12.08.2026 22:30`.
  bar,
}

extension DeadlineText on SubscriptionDeadline {
  String localized(Translations$subscription$en labels, DeadlineSlot slot) =>
      switch (this) {
        DeadlineLapsed() => labels.expired,
        DeadlineCountdown(:final unit, :final count) => switch (unit) {
          CountdownUnit.days => labels.expiresIn.days(n: count),
          CountdownUnit.hours => labels.expiresIn.hours(n: count),
          CountdownUnit.minutes => labels.expiresIn.minutes(n: count),
        },
        DeadlineOnDate(:final dateLabel, :final kind) => switch (kind) {
          DeadlineKind.expiry => labels.expires(date: dateLabel),
          DeadlineKind.refill => _refill(labels, slot, dateLabel),
        },
        DeadlineAtTime(:final timeLabel) => _refill(labels, slot, timeLabel),
      };

  static String _refill(
    Translations$subscription$en labels,
    DeadlineSlot slot,
    String date,
  ) => switch (slot) {
    DeadlineSlot.bar => labels.resetsOn(date: date),
    DeadlineSlot.note => labels.refill(date: date),
  };
}

/// The one danger line a subscription that did not answer well draws in place
/// of its figures, or null while it is fine.
extension SubscriptionStateText on SubscriptionState {
  String? line(Translations$subscription$en labels) => switch (this) {
    SubscriptionState.ok => null,
    SubscriptionState.paymentRequired => labels.paymentRequired,
    SubscriptionState.transient => labels.updateFailed,
    SubscriptionState.rejected => labels.updateRejected,
    SubscriptionState.ended => labels.ended,
  };
}
