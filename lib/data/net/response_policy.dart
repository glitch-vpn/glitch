// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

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
  const TransportFailed(this.failure);

  final TransportFailure failure;

  @override
  String toString() => 'TransportFailed(${failure.name})';
}

/// Named apart because the transport can tell them apart, not because the
/// decision differs: all four are transient.
enum TransportFailure { unreachable, dns, tls, timeout }

/// What a successful body carried, as the caller's parse read it. The three
/// ways of carrying no servers are not one case — two of them empty the list
/// and the third leaves it standing.
enum ResponseBody { servers, empty, metadataOnly, unsupportedOnly }

sealed class FetchOutcome {
  const FetchOutcome();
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
/// provider stating it is over; the rest keep retrying until
/// [retriesExhausted].
final class Rejected extends FetchOutcome {
  const Rejected({required this.stopsImmediately});

  final bool stopsImmediately;
}

const maximumRetryAfter = Duration(days: 1);

/// How long `401`, `403` and `404` keep being retried before automatic
/// refreshes stop. Manual refresh is unaffected.
const rejectedRetryWindow = Duration(days: 3);

FetchOutcome outcomeFor({
  required FetchStatus status,
  required ResponseBody body,
  Duration? retryAfter,
}) => switch (status) {
  TransportFailed() => const Transient(),
  StatusCode(:final value) => switch (value) {
    200 => _bodyOutcome(body, paymentRequired: false),
    402 => _bodyOutcome(body, paymentRequired: true),
    204 => const ClearServers(paymentRequired: false),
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
  other,
}

/// A failed fetch's kind, with the status code for the kinds that have one.
class FetchFailure {
  const FetchFailure(this.kind, {this.status});

  final FetchFailureKind kind;
  final int? status;

  @override
  String toString() => 'FetchFailure(${kind.name}, $status)';
}

FetchFailure fetchFailureOf(FetchStatus status) => switch (status) {
  TransportFailed(:final failure) => FetchFailure(switch (failure) {
    TransportFailure.timeout => FetchFailureKind.timeout,
    TransportFailure.tls => FetchFailureKind.tls,
    TransportFailure.unreachable ||
    TransportFailure.dns => FetchFailureKind.other,
  }),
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
/// failure is not worth another try under the loader. Only a server error and
/// a `429` are transient in that sense: a timeout already spent its own
/// budget, and TLS, `404` and the other `4xx` answer the same way again.
Duration? firstFetchRetryDelay(FetchFailure failure, {Duration? retryAfter}) {
  switch (failure.kind) {
    case FetchFailureKind.serverUnavailable || FetchFailureKind.tooManyRequests:
      if (retryAfter == null) return firstFetchDefaultWait;
      return retryAfter > firstFetchLongestWait ? null : retryAfter;
    case FetchFailureKind.timeout ||
        FetchFailureKind.tls ||
        FetchFailureKind.notFound ||
        FetchFailureKind.rejected ||
        FetchFailureKind.other:
      return null;
  }
}

/// The fallback address is tried on every failed fetch and on nothing else:
/// `200`, `304` and `402` are answers, and a status code is only a statement by
/// whichever host replied.
bool shouldTryFallback({
  required FetchOutcome outcome,
  required bool triedFallback,
}) =>
    !triedFallback &&
    switch (outcome) {
      Transient() || Rejected() => true,
      ApplyBody() || ClearServers() || NotModified() => false,
    };

/// A null [rejectedSince] is a window that never opened, not one that expired.
bool retriesExhausted(DateTime? rejectedSince, DateTime now) =>
    rejectedSince != null &&
    now.difference(rejectedSince) >= rejectedRetryWindow;

FetchOutcome _bodyOutcome(ResponseBody body, {required bool paymentRequired}) =>
    switch (body) {
      ResponseBody.servers || ResponseBody.unsupportedOnly => ApplyBody(
        paymentRequired: paymentRequired,
      ),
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
