// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/db/tables.dart';
import '../../data/net/no_servers.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/server_choice.dart';
import '../../i18n/translations.g.dart';
import '../format/deadline.dart';
import 'no_servers_text.dart';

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

/// The moments that can change what is said of [subscription].
List<DateTime?> deadlineMoments(SubscriptionWithProvider? subscription) => [
  subscription?.expiresAt,
  subscription?.refillAt,
  subscription?.noServers?.expiresAt,
  subscription?.noServers?.refillAt,
];

extension SubscriptionStateText on SubscriptionWithProvider {
  bool isRefilledAt(DateTime now) =>
      noServers?.isRefilledAt(now) ?? hasRefilled(refillAt, now);

  /// A specific answer explains why a list still stands where the refresh
  /// state alone would say only that the update was refused. An oversized
  /// answer and an insecure redirect explain an empty list too.
  NoServersWords? answerWords(
    Translations$subscription$en labels,
    DateTime now,
  ) {
    final answer = noServers;
    if (answer == null ||
        !answer.keepsServers &&
            answer.reason != NoServersReason.insecureRedirect &&
            answer.reason != NoServersReason.tooLarge) {
      return null;
    }
    return switch (answer.reason) {
      NoServersReason.tooLarge => (
        title: labels.noServers.tooLarge,
        detail: null,
      ),
      NoServersReason.deviceLimit => (
        title: labels.noServers.deviceLimit,
        detail: null,
      ),
      NoServersReason.insecureRedirect => (
        title: labels.noServers.insecureRedirect,
        detail: null,
      ),
      NoServersReason.trafficUsed
          when state != SubscriptionState.ok && !answer.isRefilledAt(now) =>
        spentTrafficWords(labels, answer, now),
      _ => null,
    };
  }

  String? line(Translations$subscription$en labels, DateTime now) =>
      answerWords(labels, now)?.title ??
      switch (state) {
        SubscriptionState.ok => null,
        SubscriptionState.paymentRequired => switch (providerFact(
          state: state,
          expiresAt: expiresAt,
          now: now,
          usage: usageOf(this),
          isRefilled: isRefilledAt(now),
        )) {
          ProviderExpiry(deadline: DeadlineLapsed()) => labels.expired,
          ProviderTrafficEnded() => labels.noServers.trafficUsed,
          _ => labels.paymentRequired,
        },
        SubscriptionState.transient => labels.updateFailed,
        SubscriptionState.rejected || SubscriptionState.ended =>
          expiresAt != null && hasEnded(expiresAt!, now)
              ? labels.expired
              : labels.updateRejected,
      };
}
