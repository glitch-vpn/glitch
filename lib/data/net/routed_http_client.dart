// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'socks5_connector.dart';
import 'update_route.dart';

/// A download was asked for under a route that names no way to dial.
class UpdateRouteUnusable implements Exception {
  const UpdateRouteUnusable();
}

/// The `HttpClient` a download runs on, built for the route the user has chosen
/// at the moment of the request, so a change in the settings reaches the next
/// download without rebuilding anything that holds this.
///
/// A proxy route never falls back: an address that cannot be dialled is a
/// failed download, not a direct one.
class RoutedHttpClient {
  RoutedHttpClient({
    required String userAgent,
    required Duration connectionTimeout,
    required UpdateRouteSource route,
  }) : _userAgent = userAgent,
       _connectionTimeout = connectionTimeout,
       _route = route;

  final String _userAgent;
  final Duration _connectionTimeout;
  final UpdateRouteSource _route;

  HttpClient? _client;
  UpdateRoute? _built;

  /// The client for the route as it stands now. Throws [UpdateRouteUnusable]
  /// when the route names no way to dial.
  Future<HttpClient> obtain() async {
    final route = await _route();
    if (route is UnusableUpdateRoute) throw const UpdateRouteUnusable();
    final current = _client;
    if (current != null && _sameRoute(_built!, route)) return current;
    current?.close();
    _built = route;
    return _client = _build(route);
  }

  void close() {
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
            client.findProxy = (_) => 'DIRECT';
            client.connectionFactory =
                (url, proxyHost, proxyPort) => connectThroughSocks5(
                  url,
                  proxy,
                  timeout: _connectionTimeout,
                );
        }
      case UnusableUpdateRoute():
        throw const UpdateRouteUnusable();
    }
    return client;
  }

  bool _sameRoute(UpdateRoute a, UpdateRoute b) => switch ((a, b)) {
    (DirectUpdates(), DirectUpdates()) => true,
    (ProxiedUpdates(:final proxy), ProxiedUpdates(proxy: final other)) =>
      proxy == other,
    _ => false,
  };
}
