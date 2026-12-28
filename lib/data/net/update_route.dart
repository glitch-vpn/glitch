// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/result.dart';
import '../db/tables.dart' show UpdateRouteChoice;

/// The proxy schemes a download can go through. `socks5` names the target to the
/// proxy rather than resolving it here, so the lookup is the proxy's.
enum ProxyScheme {
  http,
  https,
  socks5;

  static ProxyScheme? named(String scheme) => switch (scheme.toLowerCase()) {
    'http' => http,
    'https' => https,
    'socks5' => socks5,
    _ => null,
  };
}

/// Why a typed proxy address was refused.
enum ProxyAddressFailure { notAnAddress, unsupportedScheme, missingPort }

/// A proxy address written as one line, `scheme://[user:password@]host:port`.
///
/// The login rides inside the address, percent-encoded where it holds a
/// reserved character, so one stored field holds the whole proxy. [toString]
/// leaves the login out: the address is read where a log may keep it.
final class ProxyAddress {
  const ProxyAddress._({
    required this.scheme,
    required this.host,
    required this.port,
    this.user,
    this.password,
  });

  final ProxyScheme scheme;
  final String host;
  final int port;
  final String? user;
  final String? password;

  bool get hasLogin => user != null;

  static Result<ProxyAddress, ProxyAddressFailure> parse(String text) {
    final uri = Uri.tryParse(text.trim());
    if (uri == null || !uri.hasScheme || uri.host.isEmpty) {
      return const Err(ProxyAddressFailure.notAnAddress);
    }
    final scheme = ProxyScheme.named(uri.scheme);
    if (scheme == null) return const Err(ProxyAddressFailure.unsupportedScheme);
    if (!uri.hasPort || uri.port == 0) {
      return const Err(ProxyAddressFailure.missingPort);
    }
    if ((uri.path.isNotEmpty && uri.path != '/') ||
        uri.hasQuery ||
        uri.hasFragment) {
      return const Err(ProxyAddressFailure.notAnAddress);
    }

    String? user;
    String? password;
    if (uri.userInfo.isNotEmpty) {
      final colon = uri.userInfo.indexOf(':');
      if (colon <= 0 || colon == uri.userInfo.length - 1) {
        return const Err(ProxyAddressFailure.notAnAddress);
      }
      user = Uri.decodeComponent(uri.userInfo.substring(0, colon));
      password = Uri.decodeComponent(uri.userInfo.substring(colon + 1));
      if (scheme != ProxyScheme.socks5 &&
          (_unusableInHttpLogin.hasMatch(user) ||
              _unusableInHttpLogin.hasMatch(password))) {
        return const Err(ProxyAddressFailure.notAnAddress);
      }
    }
    return Ok(
      ProxyAddress._(
        scheme: scheme,
        host: uri.host,
        port: uri.port,
        user: user,
        password: password,
      ),
    );
  }

  /// `HttpClient.findProxy` reads the login out of `PROXY user:password@host:port`
  /// at the first `@`, so an HTTP proxy's login holding one, or a space, cannot
  /// ride there. A SOCKS5 login is sent as bytes and may hold anything.
  static final _unusableInHttpLogin = RegExp(r'[@\s]');

  /// The address as `HttpClient.findProxy` names a proxy.
  String get findProxyDirective =>
      'PROXY ${hasLogin ? '$user:$password@' : ''}'
      '${host.contains(':') ? '[$host]' : host}:$port';

  @override
  bool operator ==(Object other) =>
      other is ProxyAddress &&
      other.scheme == scheme &&
      other.host == host &&
      other.port == port &&
      other.user == user &&
      other.password == password;

  @override
  int get hashCode => Object.hash(scheme, host, port, user, password);

  @override
  String toString() => 'ProxyAddress(${scheme.name}://$host:$port)';
}

/// Where a subscription, a routing profile or a geo file is downloaded from, as
/// the user chose it.
sealed class UpdateRoute {
  const UpdateRoute();
}

/// On the network the device is on, outside any tunnel of this app.
final class DirectUpdates extends UpdateRoute {
  const DirectUpdates();
}

/// Through the proxy the user typed. It may carry an address on the user's
/// network, since a proxy at home is meant to, but what it brings back is never
/// judged as coming from there: the proxy may be anywhere.
final class ProxiedUpdates extends UpdateRoute {
  const ProxiedUpdates(this.proxy);

  final ProxyAddress proxy;

  @override
  bool operator ==(Object other) =>
      other is ProxiedUpdates && other.proxy == proxy;

  @override
  int get hashCode => proxy.hashCode;
}

/// Through a relay the core opened for one of the user's servers. The server
/// dials the address on its own network, so nothing it answers comes from the
/// user's: such a route never carries an address on the user's network, and what
/// it brings back is never judged as coming from there.
final class RelayedUpdates extends UpdateRoute {
  const RelayedUpdates(this.proxy, {this.search});

  final ProxyAddress proxy;

  /// The time a download has to begin by this route where the person is asked
  /// next; null where a silence alone ends the try.
  final ServerSearch? search;

  @override
  bool operator ==(Object other) =>
      other is RelayedUpdates && other.proxy == proxy;

  @override
  int get hashCode => Object.hash(RelayedUpdates, proxy);
}

/// The user chose a proxy and what is stored for it reads as none, or chose a
/// server and no relay opens through it. A download then fails: handing it to
/// the network directly would send the address the user wanted kept off it.
final class UnusableUpdateRoute extends UpdateRoute {
  const UnusableUpdateRoute([this.choice]);

  final UpdateRouteChoice? choice;
}

/// The time a download has to find a server that brings it before the person is
/// asked for another way: the pings, relays and connections of every server
/// tried. It stands still while the download comes.
class ServerSearch {
  ServerSearch({this.limit = defaultLimit, Stopwatch? stopwatch})
    : _spent = stopwatch ?? Stopwatch();

  static const defaultLimit = Duration(seconds: 10);

  final Duration limit;
  final Stopwatch _spent;
  Duration _keptForOthers = Duration.zero;

  Duration get left {
    final left = limit - _spent.elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  /// What the server being tried has of it.
  Duration get leftForTry {
    final left = this.left - _keptForOthers;
    return left.isNegative ? Duration.zero : left;
  }

  /// A server that lets a connection hang leaves half for those after it, unless
  /// it is the [last].
  void beginTry({required bool last}) =>
      _keptForOthers = last ? Duration.zero : left ~/ 2;

  void resume() => _spent.start();

  void downloadBegan() => _spent.stop();
}
