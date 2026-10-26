// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/db/tables.dart';
import '../../i18n/translations.g.dart';
import '../format/deadline.dart';

/// The slot a deadline is written for; each takes its own words.
enum DeadlineSlot {
  /// K11's summary: `refill 12.08`, `Expires: 01.08.2026`.
  summary,

  /// K4's phone bar: `refill 12.08`, `expires on 24.08`, `expires in 3 days`.
  note,

  /// K4's desktop bar: `resets on: 12.08.2026 22:30`, `Expires: 24.08.2026`.
  bar,
}

extension DeadlineText on SubscriptionDeadline {
  String localized(Translations$subscription$en labels, DeadlineSlot slot) =>
      switch (this) {
        DeadlineLapsed() => labels.expired,
        DeadlineInDays(:final days) => labels.expiresIn(n: days),
        DeadlineOnDate(:final dateLabel, :final kind) => _dated(
          labels,
          slot,
          kind,
          dateLabel,
        ),
        DeadlineAtTime(:final timeLabel, :final kind) => _dated(
          labels,
          slot,
          kind,
          timeLabel,
        ),
      };

  static String _dated(
    Translations$subscription$en labels,
    DeadlineSlot slot,
    DeadlineKind kind,
    String date,
  ) => switch ((kind, slot)) {
    (DeadlineKind.refill, DeadlineSlot.bar) => labels.resetsOn(date: date),
    (DeadlineKind.refill, _) => labels.refill(date: date),
    (DeadlineKind.expiry, DeadlineSlot.note) => labels.expiresOn(date: date),
    (DeadlineKind.expiry, _) => labels.expires(date: date),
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
