// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show PlatformException;
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show FetchPass, FetchPassReply;

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart' show isLocalHost;
import '../sources/payload_limit.dart';
import 'address_policy.dart';
import 'fetch_leave.dart';
import 'response_policy.dart';
import 'routed_http_client.dart';
import 'socks5_connector.dart';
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
  ///
  /// With [letThrough] the request passes the Windows kill switch, straight to
  /// the origins it names, whatever route the user chose. It is made once and
  /// sends no validators.
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
  });
}

/// Opens a pass to [address] for a download of [owner]'s
/// (`VpnService.openFetchPass`).
typedef FetchPassOpener =
    Future<FetchPass> Function(Uri address, UpdateOwner owner);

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
    FetchPassOpener? openFetchPass,
  }) : _openFetchPass = openFetchPass,
       _userAgent = clientUserAgent(version, platform: platform),
       _routes = routes ?? const FixedUpdateRoute(DirectUpdates()),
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
  final String _userAgent;

  /// Null where nothing can be let past a kill switch.
  final FetchPassOpener? _openFetchPass;

  /// The last download asked past the kill switch. The service carries one
  /// connection at a time, so the next waits for it.
  Future<void> _lastLetThrough = Future.value();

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
    FetchLeave? letThrough,
  }) {
    if (letThrough != null) {
      return _getLetThrough(url, owner, letThrough, hwid: hwid);
    }
    return attemptAcross(
      _routes.attempts(owner, url),
      (route) => _getVia(
        route,
        url,
        etag: etag,
        lastModified: lastModified,
        hwid: hwid,
      ),
    );
  }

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
        _prepare(request, hwid: hwid);
        // A redirect points at a different address, and the stored validators
        // belong to the first: a 304 to headers it never set reads as an answer.
        if (hop == 0 && etag != null) {
          request.headers.set(HttpHeaders.ifNoneMatchHeader, etag);
        }
        if (hop == 0 && lastModified != null) {
          request.headers.set(HttpHeaders.ifModifiedSinceHeader, lastModified);
        }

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

        return (
          outcome: await _read(
            response,
            everyHopOnUsersNetwork:
                routeAnswersFromUsersNetwork(route) &&
                trail.everyHopOnUsersNetwork,
            anyHopHttps: trail.anyHopHttps,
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

  /// Fetches [url] past the kill switch, each hop over a pass and a client of
  /// its own: a pass is one connection to one host. An origin [leave] does not
  /// name is not dialled.
  Future<FetchResponse> _getLetThrough(
    Uri url,
    UpdateOwner owner,
    FetchLeave leave, {
    required String? hwid,
  }) async {
    final previous = _lastLetThrough;
    final done = Completer<void>();
    _lastLetThrough = done.future;
    HttpClient? client;
    unawaited(leave.cancelled.then((_) => client?.close(force: true)));

    Future<HttpClientResponse> ask(Uri address) async {
      if (leave.isCancelled) throw const SocketException.closed();
      client?.close(force: true);
      final pass = await _openFetchPass!(address, owner);
      if (leave.isCancelled) throw const SocketException.closed();
      client = switch (ProxyAddress.parse(pass.address)) {
        Ok(:final value) => _clientOver(value),
        Err() => throw const Socks5Refused('address'),
      };
      final request = await client!.getUrl(address).timeout(_passTimeout);
      request.persistentConnection = false;
      _prepare(request, hwid: hwid);
      return request.close().timeout(_stallTimeout);
    }

    var current = url;
    final trail = HopTrail();
    var hop = 0;
    FetchResponse failed([
      TransportFailure failure = TransportFailure.unreachable,
    ]) => FetchResponse.failed(TransportFailed(failure));
    try {
      await previous;
      while (true) {
        if (!leave.allows(current)) {
          leave.end = NeedsOrigin(fetchOriginOf(current));
          return failed();
        }
        if (isLocalHost(current.host)) return failed();
        trail.add(current);
        HttpClientResponse response;
        try {
          response = await ask(current);
        } on Socks5Refused catch (refusal) {
          if (refusal.code != FetchPassReply.refused.code) rethrow;
          // The service may not have noticed yet that the connection before
          // this one is closed.
          await Future<void>.delayed(const Duration(milliseconds: 300));
          response = await ask(current);
        }
        if (!isFollowedRedirect(response.statusCode)) {
          return await _read(
            response,
            everyHopOnUsersNetwork: false,
            anyHopHttps: trail.anyHopHttps,
          );
        }
        final next = redirectTarget(
          origin: url,
          from: current,
          location: response.headers.value(HttpHeaders.locationHeader),
        );
        if (next == null || hop >= maximumRedirects) return failed();
        current = next;
        hop++;
      }
    } on Object catch (error) {
      leave.end =
          leave.isCancelled
              ? const BrokenOff()
              : _letThroughEndOf(error, providerAsked: hop > 0);
      return failed(_transportFailure(error));
    } finally {
      client?.close(force: true);
      done.complete();
    }
  }

  /// How long a pass may take to connect: the core answers the CONNECT within
  /// 12 seconds, and TLS follows it.
  Duration get _passTimeout => const Duration(seconds: 12) + _stallTimeout;

  HttpClient _clientOver(ProxyAddress pass) =>
      HttpClient()
        ..userAgent = _userAgent
        ..findProxy = ((_) => 'DIRECT')
        ..connectionFactory =
            (url, _, _) => connectThroughSocks5(
              url,
              pass,
              timeout: _passTimeout,
              closesDuringTls: true,
            );

  /// What [error] says of the leave, or null where the address is the reason.
  /// A connection that ended is all the app sees, whoever ended it. Once the
  /// [providerAsked] has answered with a redirect, the leave is used.
  static LetThroughEnd? _letThroughEndOf(
    Object error, {
    required bool providerAsked,
  }) {
    final reply = switch (error) {
      Socks5Refused(:final code?) => FetchPassReply.fromCode(code),
      PlatformException(code: 'FETCH_PASS_NO_SERVICE') =>
        FetchPassReply.noService,
      Socks5Refused() || PlatformException() => FetchPassReply.unknown,
      _ => null,
    };
    return switch (reply) {
      FetchPassReply.noService when !providerAsked => const NoServiceAnswer(),
      FetchPassReply.offline ||
      FetchPassReply.addressRejected ||
      FetchPassReply.unreachable => null,
      FetchPassReply.ended => const BrokenOff(),
      null => switch (error) {
        HandshakeException(message: _cutHandshake) => const BrokenOff(),
        TimeoutException() || TlsException() || _BodyTooLarge() => null,
        _ => const BrokenOff(),
      },
      _ => const NotLetThrough(),
    };
  }

  void _prepare(HttpClientRequest request, {required String? hwid}) {
    request
      ..followRedirects = false
      ..headers.set(HttpHeaders.acceptHeader, '*/*');
    if (hwid != null) request.headers.set(_hwidHeader, hwid);
  }

  Future<FetchResponse> _read(
    HttpClientResponse response, {
    required bool everyHopOnUsersNetwork,
    required bool anyHopHttps,
  }) async {
    final body = await _collect(response);

    final headers = <String, String>{};
    response.headers.forEach((name, values) {
      final key = name.toLowerCase();
      final read =
          _opaqueHeaders.contains(key) ? values : values.map(_headerText);
      headers[key] = read.join(', ');
    });

    return FetchResponse(
      status: StatusCode(response.statusCode),
      everyHopOnUsersNetwork: everyHopOnUsersNetwork,
      anyHopHttps: anyHopHttps,
      etag: response.headers.value(HttpHeaders.etagHeader),
      lastModified: response.headers.value(HttpHeaders.lastModifiedHeader),
      retryAfter: _retryAfter(
        response.headers.value(HttpHeaders.retryAfterHeader),
      ),
      headers: headers,
      body: body,
    );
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

/// What `dart:io` says of a connection that closed during the TLS handshake. A
/// refused certificate is a [HandshakeException] too, and only the message
/// tells them apart.
const _cutHandshake = 'Connection terminated during handshake';

/// A body that outran [HttpSubscriptionTransport._maximumBodyBytes]. It never
/// leaves the transport: like any unfinished fetch it becomes a transient
/// failure, so the caller keeps the list it has and retries.
class _BodyTooLarge implements Exception {
  const _BodyTooLarge();
}
