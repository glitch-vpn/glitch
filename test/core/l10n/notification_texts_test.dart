// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/notification_texts.dart';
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
}
