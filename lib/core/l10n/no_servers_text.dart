// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/net/no_servers.dart';
import '../../data/net/response_policy.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/server_choice.dart';
import '../../i18n/translations.g.dart';
import '../utils/timestamp_format.dart';
import 'failure_text.dart';

/// Why a subscription has no servers: [title] is the fact, and [detail] another
/// fact beside it, null where there is none.
typedef NoServersWords = ({String title, String? detail});

/// The words of [noServers] for [subscription], which is null until its row has
/// been read. [now] tells a plan that has ended from one whose traffic is spent.
NoServersWords noServersWords(
  Translations t,
  NoServers noServers, {
  required SubscriptionWithProvider? subscription,
  required DateTime now,
}) {
  final words = t.subscription.noServers;
  final failure = noServers.failure;
  return switch (noServers.reason) {
    NoServersReason.offline => (title: t.common.noInternet, detail: null),
    NoServersReason.unreachable => (
      title: words.unreachable,
      detail: _unreachableHost(t, subscription?.subscriptionHost, failure),
    ),
    NoServersReason.providerDown => (
      title: switch (failure) {
        FetchFailure(kind: FetchFailureKind.rejected, :final status?) => t
            .addConfig
            .failure
            .serverUnavailable(status: status),
        final failure? => failure.localized(t),
        null => t.addConfig.failure.other,
      },
      detail: null,
    ),
    NoServersReason.deviceLimit => (title: words.deviceLimit, detail: null),
    NoServersReason.ended => _ended(t, subscription, now),
    NoServersReason.refused => (
      title: failure?.localized(t) ?? t.addConfig.failure.other,
      detail: null,
    ),
    NoServersReason.unreadable => (
      title: words.unsupportedFormat,
      detail: null,
    ),
    NoServersReason.empty => (title: t.home.empty.title, detail: null),
  };
}

/// The host, and what the connection to it came to where the app can name it.
/// When a subscription with no servers was last tried and when the app tries
/// next; null before the first try.
String? subscriptionTriedText(
  Translations t,
  SubscriptionWithProvider subscription,
) {
  final triedAt = subscription.lastTryAt;
  if (triedAt == null) return null;
  final time = formatTime(triedAt.toLocal());
  final nextTryAt = subscription.noServers?.nextTryAt;
  return nextTryAt == null
      ? t.subscription.triedAt(time: time)
      : t.subscription.triedAtNext(
        time: time,
        next: formatTime(nextTryAt.toLocal()),
      );
}

String? _unreachableHost(Translations t, String? host, FetchFailure? failure) =>
    switch ((host, failure?.kind)) {
      (null, FetchFailureKind.timeout || FetchFailureKind.tls) => failure!
          .localized(t),
      (null, _) => null,
      (final host?, FetchFailureKind.timeout) => t.subscription.noServers
          .hostTimedOut(host: host),
      (final host?, FetchFailureKind.tls) => '$host · ${failure!.localized(t)}',
      (final host?, _) => host,
    };

NoServersWords _ended(
  Translations t,
  SubscriptionWithProvider? subscription,
  DateTime now,
) {
  final words = t.subscription.noServers;
  final expiresAt = subscription?.expiresAt;
  final expired = expiresAt != null && !expiresAt.isAfter(now);
  if (subscription == null || expired || !usageOf(subscription).exhausted) {
    return (title: words.expired, detail: null);
  }
  final resetsAt = subscription.refillAt;
  return (
    title: words.trafficUsed,
    detail:
        resetsAt != null && resetsAt.isAfter(now)
            ? words.resets(date: formatDayAndMonth(resetsAt.toLocal()))
            : null,
  );
}
