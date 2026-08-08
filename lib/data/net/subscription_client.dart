// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'redirect_policy.dart';
import 'response_policy.dart';

/// One fetch, as far as the transport can describe it.
///
/// The body stays bytes because the charset is the parser's problem, and it
/// stays out of [toString] because a subscription body is a list of config
/// links and `debugPrint` survives a release build. The address the fetch ended
/// on is not here either: a redirect applies to that fetch only and never
/// replaces the stored subscription URL. [headers] ride along lower-cased for
/// the metadata reader and stay out of [toString] for the same reason the body
/// does: a `Set-Cookie` or an auth header must never reach a log.
class FetchResponse {
  FetchResponse({
    required this.status,
    this.etag,
    this.lastModified,
    this.retryAfter,
    Map<String, String>? headers,
    Uint8List? body,
  }) : headers = headers ?? const {},
       body = body ?? _noBody;

  static final _noBody = Uint8List(0);

  final FetchStatus status;
  final String? etag;
  final String? lastModified;
  final Duration? retryAfter;
  final Map<String, String> headers;
  final Uint8List body;

  String get text => utf8.decode(body, allowMalformed: true);

  @override
  String toString() => 'FetchResponse($status, ${body.length} bytes)';
}

abstract interface class SubscriptionTransport {
  Future<FetchResponse> get(
    Uri url, {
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
    Duration stallTimeout = const Duration(seconds: 10),
    Duration totalTimeout = const Duration(minutes: 5),
    int maximumBodyBytes = _defaultMaximumBodyBytes,
  }) : _stallTimeout = stallTimeout,
       _totalTimeout = totalTimeout,
       _maximumBodyBytes = maximumBodyBytes,
       _client =
           HttpClient()
             ..connectionTimeout = stallTimeout
             ..userAgent =
                 'GlitchVPN/$version (${platform ?? Platform.operatingSystem})';

  static const maximumRedirects = 5;

  /// A subscription body is a list of links — hundreds of KB at most; this
  /// ceiling is a guard against a hostile host streaming without end.
  static const _defaultMaximumBodyBytes = 8 * 1024 * 1024;

  final HttpClient _client;

  /// A fetch that has produced nothing for this long is abandoned.
  final Duration _stallTimeout;

  /// A body dripping one byte either side of [_stallTimeout] never stalls, so
  /// the whole read is bounded as well. The contract states only the first.
  final Duration _totalTimeout;

  final int _maximumBodyBytes;

  @override
  Future<FetchResponse> get(
    Uri url, {
    String? etag,
    String? lastModified,
    String? hwid,
  }) async {
    var current = url;
    for (var hop = 0; ; hop++) {
      HttpClientRequest? request;
      try {
        request = await _client.getUrl(current).timeout(_stallTimeout);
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

        if (response.isRedirect) {
          final next = _redirectTarget(current, response);
          await response.drain<void>().timeout(_stallTimeout);
          // A refused downgrade, an absent Location and an exhausted budget are
          // all transient: the caller keeps its list and retries, never a
          // silent follow of a link we would not have dialled ourselves.
          if (next == null || hop >= maximumRedirects) {
            return FetchResponse(
              status: const TransportFailed(TransportFailure.unreachable),
            );
          }
          current = next;
          continue;
        }

        final body = await _collect(response);

        final headers = <String, String>{};
        response.headers.forEach(
          (name, values) => headers[name.toLowerCase()] = values.join(', '),
        );

        return FetchResponse(
          status: StatusCode(response.statusCode),
          etag: response.headers.value(HttpHeaders.etagHeader),
          lastModified: response.headers.value(HttpHeaders.lastModifiedHeader),
          retryAfter: _retryAfter(
            response.headers.value(HttpHeaders.retryAfterHeader),
          ),
          headers: headers,
          body: body,
        );
      } on Object catch (error) {
        request?.abort();
        return FetchResponse(status: TransportFailed(_transportFailure(error)));
      }
    }
  }

  void close() => _client.close(force: true);

  /// The address a redirect points at, or null when it must not be followed:
  /// [redirectAllowed] refused it, or there is no `Location` to resolve.
  Uri? _redirectTarget(Uri from, HttpClientResponse response) {
    final location = response.headers.value(HttpHeaders.locationHeader);
    if (location == null) return null;
    final to = from.resolveUri(Uri.parse(location));
    return redirectAllowed(from, to) ? to : null;
  }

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

/// A body that outran [HttpSubscriptionTransport._maximumBodyBytes]. It never
/// leaves the transport: like any unfinished fetch it becomes a transient
/// failure, so the caller keeps the list it has and retries.
class _BodyTooLarge implements Exception {
  const _BodyTooLarge();
}
