// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/db/tables.dart';
import '../../data/live_session.dart';
import '../../data/repositories/proxy_settings.dart';
import '../../i18n/translations.g.dart';
import 'connection_status_text.dart';

/// The address a proxy on this device listens on. v1 is loopback only.
String proxyListenAddress(int port) => '127.0.0.1:$port';

/// A SOCKS5 URL for the clipboard. The characters of a stored login are left
/// as they are, so nothing here is encoded. The result carries the password
/// when [credentials] is set: it is copied, never written to a log.
String proxyAccessUrl({
  required String address,
  ProxyCredentials? credentials,
}) =>
    credentials == null
        ? 'socks5://$address'
        : 'socks5://${credentials.login}:${credentials.password}@$address';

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

/// The second line under a connected proxy: the tray's own words, or the
/// notification's, which has no system-proxy key of its own.
String proxySessionLine(
  Translations translations,
  ConnectionMode mode,
  String address, {
  required bool notification,
}) =>
    mode == ConnectionMode.systemProxy
        ? translations.tray.systemProxy(address: address)
        : notification
        ? translations.notification.proxy(address: address)
        : translations.tray.proxy(address: address);

/// What a home status paints for a proxy. [address] is set only while a proxy
/// session is up and the link is not reconnecting: the address is the link,
/// and [status] is not shown. [modeWord] stands beside [status] while a proxy
/// mode is coming up, failing, or leaving. A disconnected proxy is [status]
/// alone, the not-running phrase.
class ProxyStatusLine {
  const ProxyStatusLine({
    required this.status,
    this.modeWord,
    this.address,
    this.mode,
  });

  final String status;
  final String? modeWord;
  final String? address;
  final ConnectionMode? mode;
}

ProxyStatusLine proxyStatusLine({
  required Translations translations,
  required ConnectionPhase phase,
  required ConnectionMode chosen,
  required SessionProxy? running,
  bool collecting = false,
  bool reconnecting = false,
}) {
  final status = connectionStatusWord(
    translations,
    phase,
    collecting: collecting,
    reconnecting: reconnecting,
  );
  if (collecting && phase == ConnectionPhase.disconnected) {
    return ProxyStatusLine(status: status);
  }

  final sessionUp = phase == ConnectionPhase.connected && !reconnecting;
  if (sessionUp && running != null) {
    return ProxyStatusLine(
      status: status,
      modeWord: proxyModeWord(translations, running.mode),
      address: proxyListenAddress(running.port),
      mode: running.mode,
    );
  }

  final ConnectionMode? mode = switch (phase) {
    ConnectionPhase.disconnected ||
    ConnectionPhase.error => chosen == ConnectionMode.vpn ? null : chosen,
    ConnectionPhase.connecting ||
    ConnectionPhase.disconnecting ||
    ConnectionPhase.switching ||
    ConnectionPhase.connected =>
      running?.mode ?? (chosen == ConnectionMode.vpn ? null : chosen),
  };
  if (mode == null || mode == ConnectionMode.vpn) {
    return ProxyStatusLine(status: status);
  }
  if (phase == ConnectionPhase.disconnected) {
    return ProxyStatusLine(
      status: proxyNotRunning(translations, mode),
      mode: mode,
    );
  }
  return ProxyStatusLine(
    status: status,
    modeWord: proxyModeWord(translations, mode),
    mode: mode,
  );
}
