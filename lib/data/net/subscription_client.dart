// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show FetchPass, FetchPassReply;

import '../../core/result.dart';
import '../../core/utils/untrusted_input.dart' show isLocalHost;
import '../sources/payload_limit.dart';
import '../vpn/vpn_service.dart'
    show
        FetchPassAddressUnusable,
        FetchPassFailure,
        FetchPassServiceNotRunning,
        FetchPassUnavailable;
import 'address_policy.dart';
import 'fetch_leave.dart';
import 'response_policy.dart';
import 'routed_http_client.dart';
import 'socks5_connector.dart' show Socks5Refused;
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
  }) : letThroughEnd = null,
       headers = headers ?? const {},
       body = body ?? _noBody;

  /// A fetch that ended without an answer names nothing, and what it would have
  /// named is judged as strictly as possible.
  FetchResponse.failed(this.status, {this.letThroughEnd})
    : everyHopOnUsersNetwork = false,
      anyHopHttps = true,
      etag = null,
      lastModified = null,
      retryAfter = null,
      headers = const {},
      body = _noBody;

  static final _noBody = Uint8List(0);

  final FetchStatus status;

  /// Set when a fetch that was let through ended for a reason of its leave. No
  /// answer arrived, and nothing is known of the address.
  final LetThroughEnd? letThroughEnd;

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

/// [VpnService.openFetchPass].
typedef FetchPassOpener =
    Future<Result<FetchPass, FetchPassFailure>> Function(
      String host,
      int port, {
      required bool Function() cancelled,
    });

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
    Duration refusedPassWait = const Duration(milliseconds: 300),
  }) : _openFetchPass = openFetchPass,
       _refusedPassWait = refusedPassWait,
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

  /// How long the service is given to notice that the hop before has closed its
  /// connection, when it refuses the next one.
  final Duration _refusedPassWait;

  /// The service carries one download at a time, including its redirects.
  final _downloads = <FetchLeave, Completer<void>>{};

  /// How long a pass may take to connect: the core answers the CONNECT within
  /// 12 seconds, and TLS follows it.
  Duration get _passTimeout => const Duration(seconds: 12) + _stallTimeout;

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
    if (letThrough != null) return _getLetThrough(url, letThrough, hwid: hwid);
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
  /// its own: the service gives one pass at a time, and a pass is one connection
  /// to one host. An origin [leave] does not name is not dialled.
  Future<FetchResponse> _getLetThrough(
    Uri url,
    FetchLeave leave, {
    required String? hwid,
  }) async {
    if (leave.isCancelled) return _ended(const BrokenOff());
    if (!leave.spend()) return _ended(const NotLetThrough());
    return Future.any([
      _downloadInTurn(url, leave, hwid: hwid),
      leave.cancelled.then((_) => _ended(const BrokenOff())),
    ]);
  }

  Future<FetchResponse> _downloadInTurn(
    Uri url,
    FetchLeave leave, {
    required String? hwid,
  }) async {
    final previous = _downloads.values.lastOrNull;
    final done = Completer<void>();
    _downloads[leave] = done;
    try {
      if (previous != null) await previous.future;
      if (leave.isCancelled) return _ended(const BrokenOff());
      return await _followLetThrough(
        url,
        leave,
        hwid: hwid,
        waited: previous != null,
      );
    } finally {
      _downloads.remove(leave);
      done.complete();
    }
  }

  Future<FetchResponse> _followLetThrough(
    Uri url,
    FetchLeave leave, {
    required String? hwid,
    required bool waited,
  }) async {
    var current = url;
    final trail = HopTrail();
    for (var hop = 0; ; hop++) {
      if (!leave.allows(current)) {
        return _ended(NeedsOrigin(FetchOrigin.of(current)));
      }
      if (isLocalHost(current.host)) return _unreachable();
      trail.add(current);

      var result = await _hopLetThrough(url, current, leave, trail, hwid: hwid);
      if (result is _HopRefused && (waited || hop > 0)) {
        await Future<void>.delayed(_refusedPassWait);
        result = await _hopLetThrough(url, current, leave, trail, hwid: hwid);
      }
      switch (result) {
        case _HopAnswered(:final response):
          return response;
        case _HopRefused():
          return _ended(const NotLetThrough());
        case _HopUnserved(:final running):
          // Past the first hop the provider was asked, and the leave is used.
          return _ended(
            hop == 0
                ? NoServiceAnswer(running: running)
                : const NotLetThrough(),
          );
        case _HopRedirected(:final target):
          if (target == null || hop >= maximumRedirects) return _unreachable();
          current = target;
      }
    }
  }

  Future<_LetThroughHop> _hopLetThrough(
    Uri origin,
    Uri address,
    FetchLeave leave,
    HopTrail trail, {
    required String? hwid,
  }) async {
    if (leave.isCancelled) return _HopAnswered(_ended(const BrokenOff()));
    var connected = false;
    final client = RoutedHttpClient(
      userAgent: _userAgent,
      // Past the wait below, which tells a timeout from a cut connection.
      connectionTimeout: _passTimeout + const Duration(seconds: 1),
      onSocks5Connected: () => connected = true,
    );
    unawaited(leave.cancelled.then((_) => client.close()));
    try {
      final RelayedUpdates route;
      switch (await _passTo(address, cancelled: () => leave.isCancelled)) {
        case Ok(:final value):
          route = RelayedUpdates(value);
        case Err(failure: FetchPassAddressUnusable()):
          return _HopAnswered(_unreachable());
        case Err(failure: FetchPassServiceNotRunning()):
          return const _HopUnserved(running: false);
        case Err(failure: FetchPassUnavailable()):
          return _HopAnswered(_ended(const NotLetThrough()));
      }
      if (leave.isCancelled) return _HopAnswered(_ended(const BrokenOff()));

      final request = await client
          .obtain(route)
          .getUrl(address)
          .timeout(_passTimeout);
      request.persistentConnection = false;
      _prepare(request, hwid: hwid);
      final response = await request.close().timeout(_stallTimeout);

      if (isFollowedRedirect(response.statusCode)) {
        return _HopRedirected(
          redirectTarget(
            origin: origin,
            from: address,
            location: response.headers.value(HttpHeaders.locationHeader),
          ),
        );
      }
      return _HopAnswered(
        await _read(
          response,
          everyHopOnUsersNetwork: false,
          anyHopHttps: trail.anyHopHttps,
        ),
      );
    } on Object catch (error) {
      return _letThroughFailure(error, connected: connected);
    } finally {
      client.close();
    }
  }

  Future<Result<ProxyAddress, FetchPassFailure>> _passTo(
    Uri address, {
    required bool Function() cancelled,
  }) async {
    final open = _openFetchPass;
    if (open == null) return const Err(FetchPassUnavailable());
    return switch (await open(
      address.host,
      address.port,
      cancelled: cancelled,
    )) {
      Ok(:final value) => switch (ProxyAddress.parse(value.address)) {
        Ok(:final value) => Ok(value),
        Err() => const Err(FetchPassUnavailable()),
      },
      Err(:final failure) => Err(failure),
    };
  }

  /// What a hop's [error] says. Before the pass carried anything, it is the
  /// service's reply or its absence. After, a connection that ended is all the
  /// app sees, whoever ended it.
  _LetThroughHop _letThroughFailure(Object error, {required bool connected}) {
    if (!connected) {
      final code = error is Socks5Refused ? error.code : null;
      return switch (code == null ? null : FetchPassReply.fromCode(code)) {
        FetchPassReply.refused => const _HopRefused(),
        FetchPassReply.noService => const _HopUnserved(running: true),
        FetchPassReply.ended => _HopAnswered(_ended(const BrokenOff())),
        FetchPassReply.offline ||
        FetchPassReply.addressRejected ||
        FetchPassReply.unreachable => _HopAnswered(_unreachable()),
        _ => _HopAnswered(_ended(const NotLetThrough())),
      };
    }
    return _HopAnswered(switch (error) {
      HandshakeException(message: _cutHandshake) => _ended(const BrokenOff()),
      TimeoutException() || TlsException() || _BodyTooLarge() =>
        FetchResponse.failed(TransportFailed(_transportFailure(error))),
      _ => _ended(const BrokenOff()),
    });
  }

  static FetchResponse _unreachable() =>
      FetchResponse.failed(const TransportFailed(TransportFailure.unreachable));

  static FetchResponse _ended(LetThroughEnd end) => FetchResponse.failed(
    const TransportFailed(TransportFailure.unreachable),
    letThroughEnd: end,
  );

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
    response.headers.forEach(
      (name, values) => headers[name.toLowerCase()] = values.join(', '),
    );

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

  void close() {
    _clients.close();
    for (final leave in _downloads.keys) {
      leave.cancel();
    }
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

/// What `dart:io` says of a connection that closed during the TLS handshake. A
/// refused certificate is a [HandshakeException] too, and only the message
/// tells them apart.
const _cutHandshake = 'Connection terminated during handshake';

/// What one hop of a fetch that was let through came to.
sealed class _LetThroughHop {
  const _LetThroughHop();
}

final class _HopAnswered extends _LetThroughHop {
  const _HopAnswered(this.response);

  final FetchResponse response;
}

/// The address answered with a redirect to [target], null where the policy does
/// not follow it.
final class _HopRedirected extends _LetThroughHop {
  const _HopRedirected(this.target);

  final Uri? target;
}

/// The service gave no pass at this moment.
final class _HopRefused extends _LetThroughHop {
  const _HopRefused();
}

/// There was no service to give a pass: [NoServiceAnswer].
final class _HopUnserved extends _LetThroughHop {
  const _HopUnserved({required this.running});

  final bool running;
}

/// A body that outran [HttpSubscriptionTransport._maximumBodyBytes]. It never
/// leaves the transport: like any unfinished fetch it becomes a transient
/// failure, so the caller keeps the list it has and retries.
class _BodyTooLarge implements Exception {
  const _BodyTooLarge();
}
