// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/notification_texts.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

void main() {
  test(
    'a start carries Switching alongside the normal notification text',
    () async {
      for (final locale in AppLocale.values) {
        final translations = await locale.build();
        final sentToService = notificationTexts(translations).toMap();

        expect(
          sentToService['switching'],
          translations.home.status.switching,
          reason: locale.languageTag,
        );
        expect(
          sentToService['connecting'],
          translations.notification.connecting,
        );
        expect(sentToService['connected'], translations.notification.connected);
      }
    },
  );

  test('the notification says Reconnecting as Home does', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();
      expect(
        notificationTexts(translations).reconnecting,
        translations.connectionInfo.state.reconnecting,
        reason: locale.languageTag,
      );
    }
  });

  test(
    'a running proxy is its mode and address, and nothing says Connected',
    () {
      final translations = AppLocale.en.buildSync();
      VpnNotificationTexts texts(SessionProxy? proxy) =>
          notificationTexts(translations, proxy: proxy);
      for (final (proxy, title) in const [
        (
          SessionProxy.withReportedLogin(
            mode: ConnectionMode.proxy,
            port: 10808,
            credentials: ProxyCredentials(
              login: 'reader12',
              password: 'sample-secret-1',
            ),
          ),
          'Proxy 127.0.0.1:10808',
        ),
        (
          SessionProxy(mode: ConnectionMode.systemProxy, port: 10808),
          'System proxy 127.0.0.1:10808',
        ),
        (SessionProxy(mode: ConnectionMode.proxy, port: null), 'Proxy'),
      ]) {
        expect(texts(proxy).title, title);
        expect(texts(proxy).connected, isEmpty);
      }
      expect(texts(null).title, translations.notification.title);
      expect(texts(null).connected, translations.notification.connected);
    },
  );
}
