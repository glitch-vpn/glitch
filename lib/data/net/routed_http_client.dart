// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'socks5_connector.dart';
import 'update_route.dart';

/// The User-Agent every download sends: the client's name, its version and the
/// system. Providers' panels choose a subscription's format by it.
String clientUserAgent(String version, {String? platform}) =>
    'Glitch/$version (${platform ?? Platform.operatingSystem})';

/// A download was asked for under a route that names no way to dial.
class UpdateRouteUnusable implements Exception {
  const UpdateRouteUnusable();
}

/// The `HttpClient` a download runs on, built for the route it was handed and
/// kept while the next download takes the same one.
///
/// A proxy route never falls back: an address that cannot be dialled is a
/// failed download, not a direct one.
class RoutedHttpClient {
  RoutedHttpClient({
    required String userAgent,
    required Duration connectionTimeout,
    void Function()? onSocks5Connected,
  }) : _userAgent = userAgent,
       _connectionTimeout = connectionTimeout,
       _onSocks5Connected = onSocks5Connected;

  final String _userAgent;
  final Duration _connectionTimeout;

  /// Called when a SOCKS5 proxy or a relay has answered with a connection.
  final void Function()? _onSocks5Connected;

  HttpClient? _client;
  UpdateRoute? _built;

  /// The client for [route]. Throws [UpdateRouteUnusable] when the route names
  /// no way to dial.
  HttpClient obtain(UpdateRoute route) {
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
        (url, proxyHost, proxyPort) => connectThroughSocks5(
          url,
          proxy,
          timeout: _connectionTimeout,
          onConnected: _onSocks5Connected,
        );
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
