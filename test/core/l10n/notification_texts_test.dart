// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/notification_texts.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/i18n/translations.g.dart';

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

  test('a running proxy titles the notification with the address', () {
    final translations = AppLocale.en.buildSync();
    const password = 'sample-secret-1';
    final proxy = notificationTexts(
      translations,
      proxy: const SessionProxy(mode: ConnectionMode.proxy, port: 10808),
    );
    final system = notificationTexts(
      translations,
      proxy: const SessionProxy(mode: ConnectionMode.systemProxy, port: 10808),
    );
    expect(proxy.title, 'Proxy 127.0.0.1:10808');
    expect(system.title, 'System proxy 127.0.0.1:10808');
    expect(proxy.title.contains(password), isFalse);
    expect(system.title.contains(password), isFalse);
    expect(
      notificationTexts(
        translations,
        proxy: const SessionProxy(mode: ConnectionMode.proxy, port: null),
      ).title,
      translations.proxy.mode.proxy,
    );
    expect(
      notificationTexts(translations).title,
      translations.notification.title,
    );
  });
}
