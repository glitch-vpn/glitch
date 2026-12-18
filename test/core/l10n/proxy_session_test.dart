// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/proxy_session.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/i18n/translations.g.dart';

void main() {
  final translations = AppLocale.en.buildSync();
  const password = 'sample-secret-1';
  const credentials = ProxyCredentials(login: 'reader12', password: password);

  ProxyStatusLine line({
    required ConnectionPhase phase,
    ConnectionMode chosen = ConnectionMode.vpn,
    SessionProxy? running,
    bool collecting = false,
    bool reconnecting = false,
  }) => proxyStatusLine(
    translations: translations,
    phase: phase,
    chosen: chosen,
    running: running,
    collecting: collecting,
    reconnecting: reconnecting,
  );

  test('a disconnected proxy is the not-running phrase', () {
    final proxy = line(
      phase: ConnectionPhase.disconnected,
      chosen: ConnectionMode.proxy,
    );
    expect(proxy.status, 'Proxy not running');
    expect(proxy.modeWord, isNull);
    expect(proxy.address, isNull);

    final system = line(
      phase: ConnectionPhase.disconnected,
      chosen: ConnectionMode.systemProxy,
    );
    expect(system.status, 'System proxy not running');
    expect(system.address, isNull);
  });

  test('a tunnel keeps the status word', () {
    final disconnected = line(phase: ConnectionPhase.disconnected);
    expect(disconnected.status, translations.home.status.notConnected);
    expect(disconnected.modeWord, isNull);

    final connected = line(phase: ConnectionPhase.connected);
    expect(connected.status, translations.connectionInfo.state.connected);
    expect(connected.address, isNull);
  });

  test('collecting stays the collecting word in a proxy mode', () {
    final shown = line(
      phase: ConnectionPhase.disconnected,
      chosen: ConnectionMode.proxy,
      collecting: true,
    );
    expect(shown.status, translations.home.status.collecting);
    expect(shown.modeWord, isNull);
  });

  test('a listening proxy is the mode and the address, not Connected', () {
    final shown = line(
      phase: ConnectionPhase.connected,
      chosen: ConnectionMode.proxy,
      running: const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
    );
    expect(shown.modeWord, 'Proxy');
    expect(shown.address, '127.0.0.1:10808');
    expect(shown.status, translations.connectionInfo.state.connected);
  });

  test('the address is not the link while the session is still coming up', () {
    final shown = line(
      phase: ConnectionPhase.connecting,
      chosen: ConnectionMode.proxy,
      running: const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
    );
    expect(shown.address, isNull);
    expect(shown.modeWord, 'Proxy');
    expect(shown.status, translations.connectionInfo.state.connecting);
  });

  test('an error names the mode and the state', () {
    final shown = line(
      phase: ConnectionPhase.error,
      chosen: ConnectionMode.proxy,
    );
    expect(shown.modeWord, 'Proxy');
    expect(shown.status, translations.connectionInfo.state.error);
    expect(shown.address, isNull);
  });

  test('a reconnecting proxy names the mode and hides the address', () {
    final shown = line(
      phase: ConnectionPhase.connected,
      chosen: ConnectionMode.proxy,
      running: const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
      reconnecting: true,
    );
    expect(shown.address, isNull);
    expect(shown.modeWord, 'Proxy');
    expect(shown.status, translations.connectionInfo.state.reconnecting);
  });

  test('the clipboard URL carries a login only when the mode asks', () {
    const address = '127.0.0.1:10808';
    expect(
      proxyAccessUrl(address: address, credentials: credentials),
      'socks5://reader12:$password@$address',
    );
    expect(proxyAccessUrl(address: address), 'socks5://$address');
    expect(proxyAsksLogin(ConnectionMode.systemProxy, auth: true), isFalse);
    expect(proxyAsksLogin(ConnectionMode.proxy, auth: true), isTrue);
    expect(proxyAsksLogin(ConnectionMode.proxy, auth: false), isFalse);
  });

  test('a tray line and a notification title never carry the password', () {
    const address = '127.0.0.1:10808';
    final tray = proxySessionLine(
      translations,
      const SessionProxy.withReportedLogin(
        mode: ConnectionMode.proxy,
        port: 10808,
        credentials: credentials,
      ),
      notification: false,
    );
    final title = proxySessionLine(
      translations,
      const SessionProxy(mode: ConnectionMode.systemProxy, port: 10808),
      notification: true,
    );
    expect(tray, 'Proxy $address');
    expect(title, 'System proxy $address');
    expect(tray.contains(password), isFalse);
    expect(title.contains(password), isFalse);
  });
}
