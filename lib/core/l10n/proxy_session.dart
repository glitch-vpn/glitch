// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/db/tables.dart';
import '../../data/live_session.dart';
import '../../data/repositories/proxy_settings.dart' show ProxyCredentials;
import '../../i18n/translations.g.dart';
import 'connection_status_text.dart';

/// The address a proxy on this device listens on. v1 is loopback only.
String? proxyListenAddress(int? port) =>
    port == null ? null : '127.0.0.1:$port';

/// An HTTP proxy's URL for the clipboard: the port serves HTTP and SOCKS5, and
/// under `socks5://` a program may ask for a site's address itself, past the
/// proxy, where an HTTP proxy is always given the name. The characters of a
/// stored login are left as they are, so nothing here is encoded. The result
/// carries the password when [credentials] is set: it is copied, never written
/// to a log.
String proxyAccessUrl({
  required String address,
  ProxyCredentials? credentials,
}) =>
    credentials == null
        ? 'http://$address'
        : 'http://${credentials.login}:${credentials.password}@$address';

String proxyModeWord(Translations translations, ConnectionMode mode) =>
    switch (mode) {
      ConnectionMode.vpn => translations.proxy.mode.vpn,
      ConnectionMode.proxy => translations.proxy.mode.proxy,
      ConnectionMode.systemProxy => translations.proxy.mode.systemProxy,
    };

/// The whole status while a proxy mode is chosen and nothing is listening.
String proxyNotRunning(Translations translations, ConnectionMode mode) =>
    mode == ConnectionMode.systemProxy
        ? translations.proxy.systemNotRunning
        : translations.proxy.notRunning;

/// A running proxy in one line: the mode and the address, or the mode alone
/// while the port is not known. The notification has no system-proxy key of
/// its own and takes the tray's.
String proxySessionLine(
  Translations translations, {
  required ConnectionMode mode,
  required int? port,
  required bool notification,
}) {
  final address = proxyListenAddress(port);
  if (address == null) return proxyModeWord(translations, mode);
  if (mode == ConnectionMode.systemProxy) {
    return translations.tray.systemProxy(address: address);
  }
  return notification
      ? translations.notification.proxy(address: address)
      : translations.tray.proxy(address: address);
}

/// What a home status paints. [modeWord] is the mode of a proxy that runs, is
/// coming up, failing or leaving, and [status] the word after it. A running
/// proxy has no [status]: its [address] stands there once the port is known. A
/// tunnel, and a proxy that is not running, are [status] alone.
class ProxyStatusLine {
  const ProxyStatusLine({
    this.status,
    this.modeWord,
    this.address,
    this.tunnelGone = false,
  }) : assert(status != null || modeWord != null, 'a status says something');

  final String? status;
  final bool tunnelGone;
  final String? modeWord;
  final String? address;
}

/// [mode] is the one the session's words take (`statusModeProvider`), [port]
/// the running proxy's.
ProxyStatusLine proxyStatusLine({
  required Translations translations,
  required ConnectionPhase phase,
  required ConnectionMode mode,
  required int? port,
  bool collecting = false,
  bool reconnecting = false,
  bool waitingForNetwork = false,
}) {
  final status = connectionStatusWord(
    translations,
    phase,
    collecting: collecting,
    reconnecting: reconnecting,
    waitingForNetwork: waitingForNetwork,
  );
  if (mode == ConnectionMode.vpn) return ProxyStatusLine(status: status);

  final modeWord = proxyModeWord(translations, mode);
  return switch (phase) {
    ConnectionPhase.disconnected => ProxyStatusLine(
      status: collecting ? status : proxyNotRunning(translations, mode),
    ),
    ConnectionPhase.connected when !reconnecting => ProxyStatusLine(
      modeWord: modeWord,
      address: proxyListenAddress(port),
    ),
    _ => ProxyStatusLine(status: status, modeWord: modeWord),
  };
}
