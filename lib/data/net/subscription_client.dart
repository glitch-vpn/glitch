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
import '../db/tables.dart' show UpdateRouteChoice;
import '../sources/payload_limit.dart';
import 'address_policy.dart';
import 'fetch_leave.dart';
import 'response_policy.dart';
import 'routed_http_client.dart';
import 'socks5_connector.dart';
import 'subscription_move.dart';
import 'update_route.dart';
import 'update_routes.dart';

/// One fetch, as far as the transport can describe it.
///
/// The body stays bytes because the charset is the parser's problem, and it
/// stays out of [toString] because a subscription body is a list of config
/// links and `debugPrint` survives a release build. So do the addresses in
/// [asked], which only tell what of the answer repeats them, and [movedTo], a
/// permanent redirect to another host, with the first redirect's headers. The
/// hops also say whether every one was on the user's own network, and whether any
/// was `https`, so the addresses the response names are judged against the
/// strictest of the origin and the hops. [headers] ride along lower-cased for the
/// metadata reader and stay out of [toString] for the same reason the body does: a
/// `Set-Cookie` or an auth header must never reach a log.
class FetchResponse {
  FetchResponse({
    required this.status,
    required this.everyHopOnUsersNetwork,
    required this.anyHopHttps,
    this.redirected = false,
    this.movedTo,
    this.redirectMove,
    this.etag,
    this.lastModified,
    this.retryAfter,
    this.mayBeCut = false,
    this.asked = const [],
    Map<String, String>? headers,
    Uint8List? body,
  }) : headers = headers ?? const {},
       body = body ?? _noBody;

  factory FetchResponse.failed(
    FetchStatus status, {
    HopTrail? trail,
    bool localRoute = false,
  }) => FetchResponse(
    status: status,
    everyHopOnUsersNetwork:
        localRoute && (trail?.everyHopOnUsersNetwork ?? false),
    anyHopHttps: trail?.anyHopHttps ?? true,
    asked: trail?.asked ?? const [],
    redirected: trail?.redirected ?? false,
    movedTo: trail?.movedTo,
    redirectMove: trail?.redirectMove,
  );

  static final _noBody = Uint8List(0);

  final FetchStatus status;

  /// Whether the server named no end of the body, as HTTP/1.0 does not: a cut
  /// one looks the same as a whole one.
  final bool mayBeCut;

  /// Every address the fetch asked, the first and each redirect's.
  final List<Uri> asked;

  final bool everyHopOnUsersNetwork;
  final bool anyHopHttps;
  final bool redirected;
  final Uri? movedTo;
  final PendingMove? redirectMove;
  final String? etag;
  final String? lastModified;
  final Duration? retryAfter;
  final Map<String, String> headers;
  final Uint8List body;

  /// The same answer without its body and headers, which [status] says why the
  /// app did not take.
  FetchResponse unreadAs(FetchStatus status) => FetchResponse(
    status: status,
    everyHopOnUsersNetwork: everyHopOnUsersNetwork,
    anyHopHttps: anyHopHttps,
    asked: asked,
    redirected: redirected,
    movedTo: movedTo,
    redirectMove: redirectMove,
  );

  @override
  String toString() => 'FetchResponse($status, ${body.length} bytes)';
}

extension on HopTrail {
  PendingMove? get redirectMove =>
      newUrl == null && newDomain == null
          ? null
          : PendingMove(newUrl: newUrl, newDomain: newDomain);
}

const subscriptionTimeout = Duration(minutes: 5);

abstract interface class SubscriptionTransport {
  Duration get totalTimeout;

  /// [owner] is whose servers may carry the download if the route the user chose
  /// does not connect.
  ///
  /// With [letThrough] the request passes the Windows kill switch, straight to
  /// the addresses it allows, whatever route the user chose. It is made once and
  /// sends no validators. The turn it takes is the leave's until that is
  /// cancelled. [within] is this request's share of the update.
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    Duration within = subscriptionTimeout,
  });
}

/// Opens a pass to [address] for a download of [owner]'s
/// (`VpnService.openFetchPass`).
typedef FetchPassOpener =
    Future<FetchPass> Function(Uri address, UpdateOwner owner);

/// The published contract fixes the request: a user agent, `Accept`, and the
/// device identifier when the user has left it on. Nothing else — no model, no
/// OS version, no locale.
///
/// A route that does not bring a whole answer has failed at whatever hop it
/// broke, and the next one starts at the original URL, as it does after a server
/// was refused ([attemptAcross]). A `402` brings a list and is no refusal.
class HttpSubscriptionTransport implements SubscriptionTransport {
  HttpSubscriptionTransport({
    required String version,
    String? platform,
    UpdateRoutes? routes,
    Duration stallTimeout = const Duration(seconds: 10),
    this.totalTimeout = subscriptionTimeout,
    int maximumBodyBytes = maximumPayloadBytes,
    FetchPassOpener? openFetchPass,
  }) : _openFetchPass = openFetchPass,
       _userAgent = clientUserAgent(version, platform: platform),
       _routes = routes ?? const FixedUpdateRoute(DirectUpdates()),
       _stallTimeout = stallTimeout,
       _maximumBodyBytes = maximumBodyBytes;

  final UpdateRoutes _routes;
  final _downloadsInFlight = <RoutedHttpClient>{};
  final String _userAgent;

  /// Null where nothing can be let past a kill switch.
  final FetchPassOpener? _openFetchPass;

  /// Completes once every download asked past the kill switch has ended. The
  /// service carries one connection at a time, so the next waits for them.
  Future<void> _lastLetThrough = Future.value();

  /// The wait of each leave for its turn, which lasts until the leave is
  /// cancelled: another download between two addresses of one would keep the
  /// servers it has in hand from the store.
  final _turns = Expando<Future<void>>();

  Future<void> _turnOf(FetchLeave leave) => _turns[leave] ??= _takeTurn(leave);

  Future<void> _takeTurn(FetchLeave leave) {
    final previous = _lastLetThrough;
    _lastLetThrough = previous.then((_) => leave.cancelled);
    return previous;
  }

  /// A fetch that has produced nothing for this long is abandoned.
  final Duration _stallTimeout;

  /// One deadline for route selection, connections, redirects and bodies.
  @override
  final Duration totalTimeout;

  /// No other route is begun once this has passed since the second one was: the
  /// time three servers take when none of them connects.
  Duration get _laterRoutesTimeout => _stallTimeout * 3;

  final int _maximumBodyBytes;

  @override
  Future<FetchResponse> get(
    Uri url, {
    required UpdateOwner owner,
    String? etag,
    String? lastModified,
    String? hwid,
    FetchLeave? letThrough,
    Duration within = subscriptionTimeout,
  }) {
    final timeLimit = within < totalTimeout ? within : totalTimeout;
    if (letThrough != null) {
      return _getLetThrough(url, owner, letThrough, timeLimit, hwid: hwid);
    }

    // Expiry must close this download's dial without closing a concurrent one.
    final client = RoutedHttpClient(
      userAgent: _userAgent,
      connectionTimeout: _stallTimeout,
    );
    _downloadsInFlight.add(client);
    var trail = HopTrail();
    var localRoute = false;
    final elapsed = Stopwatch()..start();
    var routesTried = 0;
    Duration? secondRouteBegan;
    UpdateRouteChoice? held;
    FetchResponse timedOut() => FetchResponse.failed(
      TransportFailed(TransportFailure.timeout, chosenRoute: held),
      trail: trail,
      localRoute: localRoute,
    );
    return attemptAcross(
      _routes.attempts(owner, url),
      (route, chosenRoute) {
        held = chosenRoute;
        trail = HopTrail();
        localRoute = routeAnswersFromUsersNetwork(route);
        if (++routesTried == 2) secondRouteBegan = elapsed.elapsed;
        return client.fetch(
          route,
          url,
          stallTimeout: _stallTimeout,
          hops: trail,
          prepare: (headers, hop) {
            if (hwid != null) headers.set(_hwidHeader, hwid);
            // A redirect points at a different address, and the stored validators
            // belong to the first: a 304 to headers it never set reads as an
            // answer.
            if (hop > 0) return;
            if (etag != null) headers.set(HttpHeaders.ifNoneMatchHeader, etag);
            if (lastModified != null) {
              headers.set(HttpHeaders.ifModifiedSinceHeader, lastModified);
            }
          },
          read:
              (response, trail) async => (
                outcome: await _read(
                  response,
                  trail: trail,
                  localRoute: localRoute,
                ),
                end:
                    _isRefusal(response.statusCode)
                        ? AttemptEnd.refused
                        : AttemptEnd.answered,
              ),
          failed: (error, trail) {
            final routeFailed = error != null && error is! _BodyTooLarge;
            return (
              outcome: FetchResponse.failed(
                switch (error) {
                  null when trail.endedAtInsecureRedirect =>
                    const InsecureRedirect(),
                  _BodyTooLarge() => const AnswerTooLarge(),
                  _ => TransportFailed(
                    transportFailureOf(error),
                    chosenRoute: routeFailed ? chosenRoute : null,
                  ),
                },
                trail: trail,
                localRoute: localRoute,
              ),
              end: routeFailed ? AttemptEnd.failed : AttemptEnd.answered,
            );
          },
        );
      },
      permission: () async {
        final began = secondRouteBegan;
        return elapsed.elapsed < timeLimit &&
            (began == null || elapsed.elapsed - began < _laterRoutesTimeout);
      },
      refused: timedOut,
    ).timeout(timeLimit, onTimeout: timedOut).whenComplete(() {
      _downloadsInFlight.remove(client);
      client.close();
    });
  }

  /// Fetches [url] past the kill switch, each hop over a pass and a client of
  /// its own: a pass is one connection to one host. An address [leave] does not
  /// allow is not dialled.
  Future<FetchResponse> _getLetThrough(
    Uri url,
    UpdateOwner owner,
    FetchLeave leave,
    Duration timeLimit, {
    required String? hwid,
  }) async {
    HttpClient? client;
    unawaited(leave.cancelled.then((_) => client?.close(force: true)));
    var expired = false;
    Timer? deadline;

    Future<HttpClientResponse> ask(Uri address) async {
      if (leave.isCancelled || expired) throw const SocketException.closed();
      client?.close(force: true);
      final pass = await _openFetchPass!(address, owner);
      if (leave.isCancelled || expired) throw const SocketException.closed();
      client = switch (ProxyAddress.parse(pass.address)) {
        Ok(:final value) => _clientOver(value, leave),
        Err() => throw const Socks5Refused('address'),
      };
      final request = await client!.getUrl(address).timeout(_passTimeout);
      request.persistentConnection = false;
      request.followRedirects = false;
      request.headers.set(HttpHeaders.acceptHeader, '*/*');
      if (hwid != null) request.headers.set(_hwidHeader, hwid);
      return request.close().timeout(_stallTimeout);
    }

    var current = url;
    final trail = HopTrail();
    var hop = 0;
    FetchResponse failed([
      TransportFailure failure = TransportFailure.unreachable,
    ]) => FetchResponse.failed(TransportFailed(failure), trail: trail);
    try {
      await _turnOf(leave);
      // The wait for a turn spends none of the download's own time.
      leave.taken.start();
      deadline = Timer(timeLimit, () {
        expired = true;
        client?.close(force: true);
      });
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
          return await _read(response, trail: trail, localRoute: false);
        }
        final next = redirectTarget(
          origin: url,
          from: current,
          location: response.headers.value(HttpHeaders.locationHeader),
        );
        trail.redirect(
          response.statusCode,
          response.headers,
          hop < maximumRedirects ? next : null,
        );
        if (trail.endedAtInsecureRedirect) {
          return FetchResponse.failed(const InsecureRedirect(), trail: trail);
        }
        if (next == null || hop >= maximumRedirects) return failed();
        current = next;
        hop++;
      }
    } on Object catch (error) {
      if (expired) return failed(TransportFailure.timeout);
      leave.end =
          leave.isCancelled
              ? const BrokenOff()
              : _letThroughEndOf(error, isUsed: leave.isUsed);
      return error is _BodyTooLarge
          ? FetchResponse.failed(const AnswerTooLarge(), trail: trail)
          : failed(transportFailureOf(error));
    } finally {
      leave.taken.stop();
      deadline?.cancel();
      client?.close(force: true);
    }
  }

  /// How long a pass may take to connect: the core answers the CONNECT within
  /// 12 seconds, and TLS follows it.
  Duration get _passTimeout => const Duration(seconds: 12) + _stallTimeout;

  HttpClient _clientOver(ProxyAddress pass, FetchLeave leave) =>
      HttpClient()
        ..userAgent = _userAgent
        ..findProxy = ((_) => 'DIRECT')
        ..connectionFactory =
            (url, _, _) => connectThroughSocks5(
              url,
              pass,
              timeout: _passTimeout,
              closesDuringTls: true,
              onConnected: () => leave.isUsed = true,
            );

  /// What [error] says of the leave, or null where the address is the reason.
  /// A connection that ended is all the app sees, whoever ended it. A leave that
  /// [isUsed] cannot be tried again without asking the person.
  static LetThroughEnd? _letThroughEndOf(Object error, {required bool isUsed}) {
    final reply = switch (error) {
      Socks5Refused(:final code?) => FetchPassReply.fromCode(code),
      PlatformException(code: 'FETCH_PASS_NO_SERVICE') =>
        FetchPassReply.noService,
      Socks5Refused() || PlatformException() => FetchPassReply.unknown,
      _ => null,
    };
    return switch (reply) {
      FetchPassReply.noService when !isUsed => const NoServiceAnswer(),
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

  Future<FetchResponse> _read(
    HttpClientResponse response, {
    required HopTrail trail,
    required bool localRoute,
  }) async {
    final redirected = trail.redirected;
    final status = response.statusCode;
    // A refusal is heard by its status, whatever comes of the words with it.
    final body =
        _isRefusal(status)
            ? await _bodyOf(
              response,
            ).timeout(_stallTimeout).onError((_, _) => Uint8List(0))
            : await _bodyOf(response);

    final headers = <String, String>{};
    response.headers.forEach((name, values) {
      final key = name.toLowerCase();
      final read =
          _opaqueHeaders.contains(key) ? values : values.map(_headerText);
      headers[key] = read.join(', ');
    });

    return FetchResponse(
      status: StatusCode(status),
      asked: trail.asked,
      everyHopOnUsersNetwork: localRoute && trail.everyHopOnUsersNetwork,
      anyHopHttps: trail.anyHopHttps,
      redirected: redirected,
      movedTo: trail.movedTo,
      redirectMove: trail.redirectMove,
      etag: redirected ? null : response.headers.value(HttpHeaders.etagHeader),
      lastModified:
          redirected
              ? null
              : response.headers.value(HttpHeaders.lastModifiedHeader),
      retryAfter: _retryAfter(
        response.headers.value(HttpHeaders.retryAfterHeader),
      ),
      // dart:io reports an early end where the server named one.
      mayBeCut:
          response.contentLength < 0 &&
          !response.headers.chunkedTransferEncoding,
      headers: headers,
      body: body,
    );
  }

  static bool _isRefusal(int status) =>
      status >= HttpStatus.badRequest && status != HttpStatus.paymentRequired;

  Future<Uint8List> _bodyOf(HttpClientResponse response) async {
    final body = BytesBuilder(copy: false);
    await for (final chunk in response.timeout(_stallTimeout)) {
      body.add(chunk);
      if (body.length > _maximumBodyBytes) throw const _BodyTooLarge();
    }
    return body.takeBytes();
  }

  void close() {
    for (final client in _downloadsInFlight) {
      client.close();
    }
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
/// leaves the transport, which tells it as [AnswerTooLarge].
class _BodyTooLarge implements Exception {
  const _BodyTooLarge();
}
