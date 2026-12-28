// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'address_policy.dart';
import 'response_policy.dart';
import 'socks5_connector.dart';
import 'update_route.dart';
import 'update_routes.dart';

/// The most redirects one download follows.
const maximumRedirects = 5;

/// The User-Agent every download sends: the client's name, its version and the
/// system. Providers' panels choose a subscription's format by it.
String clientUserAgent(String version, {String? platform}) =>
    'Glitch/$version (${platform ?? Platform.operatingSystem})';

/// A download was asked for under a route that names no way to dial.
class UpdateRouteUnusable implements Exception {
  const UpdateRouteUnusable();
}

TransportFailure transportFailureOf(Object? error) => switch (error) {
  TimeoutException() => TransportFailure.timeout,
  TlsException() => TransportFailure.tls,
  // A lookup that failed never got as far as an address to connect to.
  SocketException(address: null) => TransportFailure.dns,
  _ => TransportFailure.unreachable,
};

/// The `HttpClient` a download runs on, built for the route it was handed and
/// kept while the next download takes the same one.
///
/// A proxy route never falls back: an address that cannot be dialled is a
/// failed download, not a direct one.
class RoutedHttpClient {
  RoutedHttpClient({
    required String userAgent,
    required Duration connectionTimeout,
  }) : _userAgent = userAgent,
       _connectionTimeout = connectionTimeout;

  final String _userAgent;
  final Duration _connectionTimeout;

  HttpClient? _client;
  UpdateRoute? _built;
  bool _closed = false;

  /// The client for [route]. Throws [UpdateRouteUnusable] when the route names
  /// no way to dial, or after [close].
  HttpClient obtain(UpdateRoute route) {
    if (_closed || route is UnusableUpdateRoute) {
      throw const UpdateRouteUnusable();
    }
    final current = _client;
    if (current != null && _sameRoute(_built!, route)) return current;
    current?.close();
    _built = route;
    return _client = _build(route);
  }

  /// Asks for [url] by [route], following redirects itself, and hands the answer
  /// to [read]. A route that breaks at any hop has failed, and [failed] is given
  /// its error; it is given null for a hop the policy refuses, which is no fault
  /// of the route. A silence of [stallTimeout] ends a hop, and so does the end of
  /// the route's own time to begin.
  Future<RouteAttempt<T>> fetch<T>(
    UpdateRoute route,
    Uri url, {
    required Duration stallTimeout,
    required void Function(HttpHeaders headers, int hop) prepare,
    required Future<RouteAttempt<T>> Function(
      HttpClientResponse response,
      HopTrail trail,
    )
    read,
    required RouteAttempt<T> Function(Object? error, HopTrail trail) failed,
    HopTrail? hops,
  }) async {
    final search = switch (route) {
      RelayedUpdates(:final search) => search,
      _ => null,
    };
    Duration limit() {
      final left = search?.leftForTry;
      return left != null && left < stallTimeout ? left : stallTimeout;
    }

    var current = url;
    final trail = hops ?? HopTrail();
    for (var hop = 0; ; hop++) {
      if (!routeMayCarry(route, current)) return failed(null, trail);
      trail.add(current);
      HttpClientRequest? request;
      try {
        request = await obtain(route).getUrl(current).timeout(limit());
        request.followRedirects = false;
        request.headers.set(HttpHeaders.acceptHeader, '*/*');
        prepare(request.headers, hop);
        final response = await request.close().timeout(limit());
        // The proxy's own word about its login, not the provider's.
        if (response.statusCode == HttpStatus.proxyAuthenticationRequired) {
          throw const HttpException('proxy authentication required');
        }
        if (!isFollowedRedirect(response.statusCode)) {
          search?.downloadBegan();
          return await read(response, trail);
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
        await response.drain<void>().timeout(limit());
        // A refused downgrade, an absent Location and an exhausted budget are
        // all transient: the caller keeps what it has and retries, never a
        // silent follow of a link we would not have dialled ourselves.
        if (next == null || hop >= maximumRedirects) return failed(null, trail);
        current = next;
      } on Object catch (error) {
        request?.abort();
        return failed(error, trail);
      }
    }
  }

  void close() {
    _closed = true;
    _client?.close(force: true);
    _client = null;
    _built = null;
  }

  HttpClient _build(UpdateRoute route) {
    final client =
        HttpClient()
          ..connectionTimeout = _connectionTimeout
          ..userAgent = _userAgent;
    switch (route) {
      case DirectUpdates():
        // The platform's own proxy settings are not read: this route is the
        // one that dials the network as it is.
        client.findProxy = (_) => 'DIRECT';
      case RelayedUpdates(:final proxy):
        _dialThroughSocks5(client, proxy);
      case ProxiedUpdates(:final proxy):
        switch (proxy.scheme) {
          case ProxyScheme.http:
            client.findProxy = (_) => proxy.findProxyDirective;
          case ProxyScheme.https:
            client.findProxy = (_) => proxy.findProxyDirective;
            client.connectionFactory =
                (url, proxyHost, proxyPort) =>
                    SecureSocket.startConnect(proxy.host, proxy.port);
          case ProxyScheme.socks5:
            _dialThroughSocks5(client, proxy);
        }
      case UnusableUpdateRoute():
        throw const UpdateRouteUnusable();
    }
    return client;
  }

  void _dialThroughSocks5(HttpClient client, ProxyAddress proxy) {
    client.findProxy = (_) => 'DIRECT';
    client.connectionFactory =
        (url, proxyHost, proxyPort) =>
            connectThroughSocks5(url, proxy, timeout: _connectionTimeout);
  }

  bool _sameRoute(UpdateRoute a, UpdateRoute b) => switch ((a, b)) {
    (DirectUpdates(), DirectUpdates()) => true,
    (RelayedUpdates(:final proxy), RelayedUpdates(proxy: final other)) =>
      proxy == other,
    (ProxiedUpdates(:final proxy), ProxiedUpdates(proxy: final other)) =>
      proxy == other,
    _ => false,
  };
}
