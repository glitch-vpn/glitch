// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/db/tables.dart' show RefusalReason;
import '../../data/net/no_servers.dart';
import '../../data/net/response_policy.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../i18n/translations.g.dart';
import '../format/deadline.dart';
import '../utils/timestamp_format.dart';
import 'failure_text.dart';
import 'update_route_text.dart';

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
  return switch (noServers.reasonAt(now)) {
    NoServersReason.offline => (title: t.common.noInternet, detail: null),
    NoServersReason.tooLarge => (title: words.tooLarge, detail: null),
    NoServersReason.unreachable => (
      title: words.unreachable,
      detail: _joined([
        _unreachableHost(t, subscription?.subscriptionHost, failure),
        chosenUpdateRouteLabel(t, failure?.chosenRoute),
      ]),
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
    NoServersReason.ended => (title: words.expired, detail: null),
    NoServersReason.paymentRequired => (
      title:
          noServers.expiresAt != null && hasEnded(noServers.expiresAt!, now)
              ? words.expired
              : t.serverSelection.meta.paymentRequired,
      detail: null,
    ),
    NoServersReason.trafficUsed => spentTrafficWords(
      t.subscription,
      noServers,
      now,
    ),
    NoServersReason.noSubscription => (
      title: words.noSubscription,
      detail: null,
    ),
    NoServersReason.refused => (
      title: failure?.localized(t) ?? t.addConfig.failure.other,
      detail: null,
    ),
    NoServersReason.insecureRedirect => (
      title: words.insecureRedirect,
      detail: null,
    ),
    NoServersReason.unreadable => (
      title: words.unsupportedFormat,
      detail: null,
    ),
    NoServersReason.empty => (title: t.home.empty.title, detail: null),
  };
}

/// [NoServersWords.title] where a provider's servers are counted: an answer that
/// lists none, or no reason at all, is the count like any other.
String noServersInCountPlace(
  Translations t,
  NoServers? noServers, {
  required SubscriptionWithProvider? subscription,
  required DateTime now,
}) => switch (noServers) {
  final noServers? when noServers.reasonAt(now) != NoServersReason.empty =>
    noServersWords(t, noServers, subscription: subscription, now: now).title,
  _ => t.serverSelection.serverCount(n: 0),
};

String? _joined(List<String?> facts) {
  final known = facts.nonNulls;
  return known.isEmpty ? null : known.join(' · ');
}

/// The host, and what the connection to it came to where the app can name it.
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

/// What a notice or a toast says of a refused update: why, where it is known.
String refusedUpdateText(Translations t, RefusalReason? reason) {
  final words = t.subscription.noServers;
  return switch (reason) {
    RefusalReason.tooLarge => words.tooLarge,
    RefusalReason.deviceLimit => words.deviceLimit,
    RefusalReason.trafficUsed => words.trafficUsed,
    RefusalReason.ended => words.expired,
    RefusalReason.insecureRedirect => words.insecureRedirect,
    null => t.notificationCentre.kind.refused.text,
  };
}

NoServersWords spentTrafficWords(
  Translations$subscription$en labels,
  NoServers answer,
  DateTime now,
) {
  final words = labels.noServers;
  final expiresAt = answer.expiresAt;
  if (expiresAt != null && hasEnded(expiresAt, now)) {
    return (title: words.expired, detail: null);
  }
  final resetsAt = answer.refillAt;
  return (
    title: words.trafficUsed,
    detail:
        resetsAt != null && resetsAt.isAfter(now)
            ? words.resets(date: formatDayAndMonth(inDeviceZone(resetsAt)))
            : null,
  );
}
