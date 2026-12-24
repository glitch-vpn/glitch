// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../sources/payload_limit.dart';
import 'address_policy.dart';
import 'response_policy.dart';
import 'routed_http_client.dart';
import 'update_route.dart';
import 'update_routes.dart';

/// One fetch, as far as the transport can describe it.
///
/// The body stays bytes because the charset is the parser's problem, and it
/// stays out of [toString] because a subscription body is a list of config
/// links and `debugPrint` survives a release build. The address the fetch ended
/// on is not here either: a redirect applies to that fetch only and never
/// replaces the stored subscription URL. What the hops were is here: whether
/// every one was on the user's own network, and whether any was `https`, so the
/// addresses the response names are judged against the strictest of the origin
/// and the hops. [headers] ride along lower-cased for the metadata reader and
/// stay out of [toString] for the same reason the body
/// does: a `Set-Cookie` or an auth header must never reach a log.
class FetchResponse {
  FetchResponse({
    required this.status,
    required this.everyHopOnUsersNetwork,
    required this.anyHopHttps,
    this.etag,
    this.lastModified,
    this.retryAfter,
    Map<String, String>? headers,
    Uint8List? body,
  }) : headers = headers ?? const {},
       body = body ?? _noBody;

  /// A fetch that ended without an answer names nothing, and what it would have
  /// named is judged as strictly as possible.
  FetchResponse.failed(this.status)
    : everyHopOnUsersNetwork = false,
      anyHopHttps = true,
      etag = null,
      lastModified = null,
      retryAfter = null,
      headers = const {},
      body = _noBody;

  static final _noBody = Uint8List(0);

  final FetchStatus status;
  final bool everyHopOnUsersNetwork;
  final bool anyHopHttps;
  final String? etag;
  final String? lastModified;
  final Duration? retryAfter;
  final Map<String, String> headers;
  final Uint8List body;

  @override
  String toString() => 'FetchResponse($status, ${body.length} bytes)';
}

abstract interface class SubscriptionTransport {
  /// [owner] is whose servers may carry the download if the route the user chose
  /// does not connect.
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
  });
}

/// The published contract fixes the request: a user agent, `Accept`, and the
/// device identifier when the user has left it on. Nothing else — no model, no
/// OS version, no locale.
class HttpSubscriptionTransport implements SubscriptionTransport {
  HttpSubscriptionTransport({
    required String version,
    String? platform,
    UpdateRoutes? routes,
    Duration stallTimeout = const Duration(seconds: 10),
    Duration totalTimeout = const Duration(minutes: 5),
    int maximumBodyBytes = maximumPayloadBytes,
  }) : _routes = routes ?? const FixedUpdateRoute(DirectUpdates()),
       _stallTimeout = stallTimeout,
       _totalTimeout = totalTimeout,
       _maximumBodyBytes = maximumBodyBytes,
       _clients = RoutedHttpClient(
         userAgent: clientUserAgent(version, platform: platform),
         connectionTimeout: stallTimeout,
       );

  static const maximumRedirects = 5;

  final UpdateRoutes _routes;
  final RoutedHttpClient _clients;

  /// A fetch that has produced nothing for this long is abandoned.
  final Duration _stallTimeout;

  /// A body dripping one byte either side of [_stallTimeout] never stalls, so
  /// the whole read is bounded as well. The contract states only the first.
  final Duration _totalTimeout;

  final int _maximumBodyBytes;

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
  }) => attemptAcross(
    _routes.attempts(owner, url),
    (route) =>
        _getVia(route, url, etag: etag, lastModified: lastModified, hwid: hwid),
  );

  Future<RouteAttempt<FetchResponse>> _getVia(
    UpdateRoute route,
    Uri url, {
    String? etag,
    String? lastModified,
    String? hwid,
  }) async {
    var current = url;
    var responded = false;
    final trail = HopTrail();
    for (var hop = 0; ; hop++) {
      HttpClientRequest? request;
      if (!routeMayCarry(route, current)) {
        return (
          outcome: FetchResponse.failed(
            const TransportFailed(TransportFailure.unreachable),
          ),
          routeFailed: false,
        );
      }
      trail.add(current);
      try {
        request = await _clients
            .obtain(route)
            .getUrl(current)
            .timeout(_stallTimeout);
        request
          ..followRedirects = false
          ..headers.set(HttpHeaders.acceptHeader, '*/*');
        // A redirect points at a different address, and the stored validators
        // belong to the first: a 304 to headers it never set reads as an answer.
        if (hop == 0 && etag != null) {
          request.headers.set(HttpHeaders.ifNoneMatchHeader, etag);
        }
        if (hop == 0 && lastModified != null) {
          request.headers.set(HttpHeaders.ifModifiedSinceHeader, lastModified);
        }
        if (hwid != null) request.headers.set(_hwidHeader, hwid);

        final response = await request.close().timeout(_stallTimeout);
        responded = true;

        if (isFollowedRedirect(response.statusCode)) {
          final next = redirectTarget(
            origin: url,
            from: current,
            location: response.headers.value(HttpHeaders.locationHeader),
          );
          await response.drain<void>().timeout(_stallTimeout);
          // A refused downgrade, an absent Location and an exhausted budget are
          // all transient: the caller keeps its list and retries, never a
          // silent follow of a link we would not have dialled ourselves.
          if (next == null || hop >= maximumRedirects) {
            return (
              outcome: FetchResponse.failed(
                const TransportFailed(TransportFailure.unreachable),
              ),
              routeFailed: false,
            );
          }
          current = next;
          continue;
        }

        final body = await _collect(response);

        final headers = <String, String>{};
        response.headers.forEach((name, values) {
          final key = name.toLowerCase();
          final read =
              _opaqueHeaders.contains(key) ? values : values.map(_headerText);
          headers[key] = read.join(', ');
        });

        return (
          outcome: FetchResponse(
            status: StatusCode(response.statusCode),
            everyHopOnUsersNetwork:
                routeAnswersFromUsersNetwork(route) &&
                trail.everyHopOnUsersNetwork,
            anyHopHttps: trail.anyHopHttps,
            etag: response.headers.value(HttpHeaders.etagHeader),
            lastModified: response.headers.value(
              HttpHeaders.lastModifiedHeader,
            ),
            retryAfter: _retryAfter(
              response.headers.value(HttpHeaders.retryAfterHeader),
            ),
            headers: headers,
            body: body,
          ),
          routeFailed: false,
        );
      } on Object catch (error) {
        request?.abort();
        return (
          outcome: FetchResponse.failed(
            TransportFailed(_transportFailure(error)),
          ),
          routeFailed: !responded,
        );
      }
    }
  }

  void close() => _clients.close();

  Future<Uint8List> _collect(Stream<List<int>> body) {
    final bytes = BytesBuilder(copy: false);
    final collected = Completer<Uint8List>();
    late final StreamSubscription<List<int>> chunks;

    void fail(Object error, StackTrace stackTrace) {
      if (collected.isCompleted) return;
      chunks.cancel();
      collected.completeError(error, stackTrace);
    }

    final whole = Timer(
      _totalTimeout,
      () => fail(TimeoutException('body', _totalTimeout), StackTrace.current),
    );

    chunks = body
        .timeout(_stallTimeout)
        .listen(
          (chunk) {
            bytes.add(chunk);
            if (bytes.length > _maximumBodyBytes) {
              fail(const _BodyTooLarge(), StackTrace.current);
            }
          },
          onError: fail,
          onDone: () {
            if (!collected.isCompleted) collected.complete(bytes.takeBytes());
          },
          cancelOnError: true,
        );

    return collected.future.whenComplete(whole.cancel);
  }

  /// `Retry-After` is seconds or an HTTP date. A date already in the past comes
  /// back negative and the policy reads that as no hint at all.
  Duration? _retryAfter(String? value) {
    if (value == null) return null;

    final seconds = int.tryParse(value.trim());
    if (seconds != null) return Duration(seconds: seconds);

    try {
      return HttpDate.parse(value).difference(DateTime.now());
    } on Object {
      return null;
    }
  }

  TransportFailure _transportFailure(Object error) => switch (error) {
    TimeoutException() => TransportFailure.timeout,
    TlsException() => TransportFailure.tls,
    // A lookup that failed never got as far as an address to connect to.
    SocketException(address: null) => TransportFailure.dns,
    _ => TransportFailure.unreachable,
  };
}

const _hwidHeader = 'x-hwid';

/// A validator goes back to the server, and a redirect is followed, as it
/// arrived.
const _opaqueHeaders = {HttpHeaders.etagHeader, HttpHeaders.locationHeader};

/// `dart:io` hands a header's bytes over as Latin-1. A panel that writes a name
/// or an announcement as it is sends UTF-8, so bytes that read as UTF-8 are
/// that text and any others stay as they arrived.
String _headerText(String value) {
  try {
    return utf8.decode(latin1.encode(value));
  } on FormatException {
    return value;
  }
}

/// A body that outran [HttpSubscriptionTransport._maximumBodyBytes]. It never
/// leaves the transport: like any unfinished fetch it becomes a transient
/// failure, so the caller keeps the list it has and retries.
class _BodyTooLarge implements Exception {
  const _BodyTooLarge();
}
