// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// A SOCKS5 listener on this device whose connections leave through one
/// server. It is no connection: the home shows nothing, and it runs with a
/// tunnel up or not.
final class ServerRelay {
  const ServerRelay({
    required this.address,
    required Future<void> Function() close,
  }) : _close = close;

  /// How long an unused relay stays open before the core closes it. A caller
  /// that keeps one for a later download stops trusting it well before this.
  static const idle = Duration(seconds: 60);

  /// `socks5://user:password@127.0.0.1:port`, the login inside. It is read by
  /// `ProxyAddress.parse` and is not for logs.
  final String address;

  final Future<void> Function() _close;

  /// Ends the relay and its connections. Closing one the core already closed
  /// is not an error.
  Future<void> close() => _close();

  @override
  String toString() => 'ServerRelay()';
}

sealed class RelayFailure {
  const RelayFailure();
}

/// The core in this build opens no relays (`LINK_RELAY_NOT_IN_BUILD`).
final class RelaysNotInBuild extends RelayFailure {
  const RelaysNotInBuild();
}

/// The core did not open the relay: no engine carries the link, or too many
/// relays are open (`LINK_RELAY_FAILED`).
final class RelayRefused extends RelayFailure {
  const RelayRefused();
}
