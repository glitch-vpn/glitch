// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/tables.dart' show UpdateRouteChoice;

/// What a fetch came back with. A request that never reached a status is not a
/// status code, and the published contract gives it a row of its own.
sealed class FetchStatus {
  const FetchStatus();
}

final class StatusCode extends FetchStatus {
  const StatusCode(this.value);

  final int value;

  @override
  String toString() => 'StatusCode($value)';
}

final class TransportFailed extends FetchStatus {
  const TransportFailed(this.failure, {this.chosenRoute});

  final UpdateRouteChoice? chosenRoute;

  final TransportFailure failure;

  @override
  String toString() => 'TransportFailed(${failure.name})';
}

/// The address answered with a redirect from `https` to plain `http`, which is
/// never followed: the same link leads there again however often it is asked.
final class InsecureRedirect extends FetchStatus {
  const InsecureRedirect();
}

/// The answer came and holds more than the app takes, `maximumPayloadBytes` or
/// `maximumAnsweredServers`. The address gives the same again, so the app waits
/// [rejectedRetryInterval] before it asks by itself.
final class AnswerTooLarge extends FetchStatus {
  const AnswerTooLarge();
}

/// Named apart because the transport can tell them apart, not because the
/// decision differs: all four are transient.
enum TransportFailure { unreachable, dns, tls, timeout }

/// What a successful body carried, as the caller's parse read it. Carrying no
/// servers is not one case: [empty] and [metadataOnly] are the provider's own
/// empty list and clear it, [unreadable] is a list this app cannot read
/// and leaves it standing, and the two unsigned ones are an answer no provider
/// signed — no subscription header, no metadata line — so the list stands.
/// They are apart because a `402` and a `204` treat them differently:
/// [unsignedEmpty] has no body at all, [unsignedUnreadable] has lines nothing
/// here can read, such as a captive portal's page. A web page is the latter
/// whatever headers came with it.
enum ResponseBody {
  servers,
  empty,
  metadataOnly,
  unreadable,
  unsignedEmpty,
  unsignedUnreadable,
}

sealed class FetchOutcome {
  const FetchOutcome();

  bool get accepted => switch (this) {
    ApplyBody() || ClearServers() || NotModified() => true,
    Transient() || Rejected() => false,
  };
}

/// Store what the body parsed to. A body that parses to no servers keeps the
/// previous list: only [ClearServers] empties one.
final class ApplyBody extends FetchOutcome {
  const ApplyBody({required this.paymentRequired});

  final bool paymentRequired;
}

/// The subscription answered and has no servers right now. Its address, name
/// and history stay — nothing but the user removes a subscription.
final class ClearServers extends FetchOutcome {
  const ClearServers({required this.paymentRequired});

  final bool paymentRequired;
}

final class NotModified extends FetchOutcome {
  const NotModified();
}

/// Retried on the subscription's own schedule, indefinitely.
final class Transient extends FetchOutcome {
  const Transient({this.retryAfter});

  final Duration? retryAfter;
}

/// The host refused the subscription. [stopsImmediately] is `410` — the
/// provider stating it is over; the rest keep being retried, once a day.
final class Rejected extends FetchOutcome {
  const Rejected({required this.stopsImmediately});

  final bool stopsImmediately;
}

const maximumRetryAfter = Duration(days: 1);

/// How often `401`, `403` and `404` are retried automatically. A `403` is often
/// a middlebox, and a block outlasts any window: only `410` stops the refresh.
const rejectedRetryInterval = Duration(days: 1);

FetchOutcome outcomeFor({
  required FetchStatus status,
  required ResponseBody body,
  Duration? retryAfter,
}) => switch (status) {
  TransportFailed() ||
  InsecureRedirect() ||
  AnswerTooLarge() => const Transient(),
  StatusCode(:final value) => switch (value) {
    200 => _bodyOutcome(body, paymentRequired: false),
    402 => _bodyOutcome(body, paymentRequired: true),
    // A `204` has no body, so only a subscription header says a provider sent
    // it: a sinkhole's `204` must not wipe a list.
    204 =>
      body == ResponseBody.unsignedEmpty
          ? const Transient()
          : const ClearServers(paymentRequired: false),
    304 => const NotModified(),
    401 || 403 || 404 => const Rejected(stopsImmediately: false),
    410 => const Rejected(stopsImmediately: true),
    _ => Transient(retryAfter: _capped(retryAfter)),
  },
};

/// What a failed fetch came to, in the kinds the add stepper names to the user.
enum FetchFailureKind {
  serverUnavailable,
  tooManyRequests,
  timeout,
  tls,
  notFound,
  rejected,
  insecureRedirect,
  tooLarge,
  other,
}

/// A failed fetch's kind, with the status code for the kinds that have one.
class FetchFailure {
  const FetchFailure(this.kind, {this.status, this.chosenRoute});

  final UpdateRouteChoice? chosenRoute;

  final FetchFailureKind kind;
  final int? status;

  @override
  String toString() => 'FetchFailure(${kind.name}, $status)';
}

FetchFailure fetchFailureOf(FetchStatus status) => switch (status) {
  TransportFailed(:final failure, :final chosenRoute) => FetchFailure(
    switch (failure) {
      TransportFailure.timeout => FetchFailureKind.timeout,
      TransportFailure.tls => FetchFailureKind.tls,
      TransportFailure.unreachable ||
      TransportFailure.dns => FetchFailureKind.other,
    },
    chosenRoute: chosenRoute,
  ),
  InsecureRedirect() => const FetchFailure(FetchFailureKind.insecureRedirect),
  AnswerTooLarge() => const FetchFailure(FetchFailureKind.tooLarge),
  StatusCode(:final value) => FetchFailure(switch (value) {
    404 => FetchFailureKind.notFound,
    429 => FetchFailureKind.tooManyRequests,
    >= 500 && < 600 => FetchFailureKind.serverUnavailable,
    >= 400 && < 500 => FetchFailureKind.rejected,
    _ => FetchFailureKind.other,
  }, status: value),
};

/// How many times the add stepper dials again after a transient failure.
const firstFetchRetries = 2;

/// The longest the add stepper waits before one retry, and the wait when the
/// response names none. A `Retry-After` above the longest is not waited out.
const firstFetchLongestWait = Duration(seconds: 5);
const firstFetchDefaultWait = Duration(seconds: 2);

/// How long the add stepper waits before dialling again, or null when the
/// failure is certain: `404`, the other `4xx`, an insecure redirect, an answer
/// too large and an unexpected status answer the same way again. A connection
/// that broke or an address that did not answer is a weak network as often as a
/// closed one. [retries] is how many tries were
/// repeated already: a timeout spends its own long budget each time, so it is
/// repeated once.
Duration? firstFetchRetryDelay(
  FetchFailure failure, {
  Duration? retryAfter,
  int retries = 0,
}) {
  switch (failure.kind) {
    case FetchFailureKind.serverUnavailable || FetchFailureKind.tooManyRequests:
      if (retryAfter == null) return firstFetchDefaultWait;
      return retryAfter > firstFetchLongestWait ? null : retryAfter;
    case FetchFailureKind.timeout:
      return retries == 0 ? firstFetchDefaultWait : null;
    case FetchFailureKind.tls:
      return firstFetchDefaultWait;
    case FetchFailureKind.other:
      return failure.status == null ? firstFetchDefaultWait : null;
    case FetchFailureKind.notFound ||
        FetchFailureKind.rejected ||
        FetchFailureKind.insecureRedirect ||
        FetchFailureKind.tooLarge:
      return null;
  }
}

/// The fallback address is tried on every failed fetch and on nothing else: a
/// `200` no provider signed counts as failed, and so does a web page, since a
/// primary's domain may answer a stub, while any other signed `200`, `304` and `402` are answers. A
/// status code is only a statement by whichever host replied.
bool shouldTryFallback({
  required FetchOutcome outcome,
  required bool triedFallback,
}) => !triedFallback && !outcome.accepted;

FetchOutcome _bodyOutcome(ResponseBody body, {required bool paymentRequired}) =>
    switch (body) {
      ResponseBody.servers ||
      ResponseBody.unreadable => ApplyBody(paymentRequired: paymentRequired),
      // A `200` with no server and no word from a provider is a broken deploy,
      // a stranger's host or a network's stub: the list stands and the fetch is
      // retried. A `402` is the provider's own statement, headers or not, so an
      // empty one clears the list and an unreadable one leaves it.
      ResponseBody.unsignedEmpty || ResponseBody.unsignedUnreadable
          when !paymentRequired =>
        const Transient(),
      ResponseBody.unsignedEmpty => const ClearServers(paymentRequired: true),
      ResponseBody.unsignedUnreadable => const ApplyBody(paymentRequired: true),
      ResponseBody.empty || ResponseBody.metadataOnly => ClearServers(
        paymentRequired: paymentRequired,
      ),
    };

Duration? _capped(Duration? retryAfter) => switch (retryAfter) {
  null => null,
  final hint when hint <= Duration.zero => null,
  final hint when hint > maximumRetryAfter => maximumRetryAfter,
  final hint => hint,
};
