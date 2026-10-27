// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/l10n/plural_resolvers.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

void main() {
  test('russian counts the seconds down in all three of its forms', () async {
    final translations = await AppLocale.ru.build();
    final countdown = translations.home.deleteServer.countdown;

    expect(countdown(n: 1, name: 'Tokyo'), contains('1 секунду'));
    expect(countdown(n: 3, name: 'Tokyo'), contains('3 секунды'));
    expect(countdown(n: 5, name: 'Tokyo'), contains('5 секунд'));
  });

  test('russian gives an empty count the genitive plural', () async {
    final translations = await AppLocale.ru.build();

    expect(translations.serverSelection.serverCount(n: 0), '0 серверов');
    expect(translations.subscription.expiresIn(n: 0), 'осталось 0 дней');
    expect(
      translations.serverSelection.search.all(n: 0),
      'Поиск по 0 серверам: имя, протокол, страна',
    );
    expect(
      translations.home.deleteServer.countdown(n: 0, name: 'Tokyo'),
      'Сервер Tokyo будет удалён через 0 секунд',
    );
    expect(
      translations.routingImport.outsideVpn(n: 0),
      '0 правил пускают трафик мимо VPN',
    );
  });

  test('russian names a provider after a colon, in no case', () async {
    final translations = await AppLocale.ru.build();

    expect(
      translations.serverSelection.search.inProvider(provider: 'Мои серверы'),
      'Поиск: Мои серверы',
    );
    expect(
      translations.serverSelection.auto.strategyInProvider(
        strategy: 'Мин. задержка',
        provider: 'Мои серверы',
      ),
      'Мин. задержка: Мои серверы',
    );
  });

  test('every locale keeps the server and the count it counts down', () async {
    for (final locale in AppLocale.values) {
      final translations = await locale.build();

      for (final seconds in [1, 2, 5]) {
        final message = translations.home.deleteServer.countdown(
          n: seconds,
          name: 'Tokyo',
        );

        expect(
          message,
          contains('Tokyo'),
          reason: '${locale.languageCode} drops the server name',
        );
        expect(
          message,
          contains('$seconds'),
          reason: '${locale.languageCode} drops the count',
        );
      }
    }
  });

  test('the languages slang carries no resolver for are given one', () async {
    final printed = <String>[];

    await runZoned(
      () async {
        await applyPluralResolvers();

        for (final locale in AppLocale.values) {
          await LocaleSettings.setLocale(locale);
          final translations = locale.translations;

          expect(translations.$meta.locale, locale);
          translations.home.deleteServer.countdown(n: 3, name: 'Tokyo');
        }
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => printed.add(line),
      ),
    );

    expect(printed, isEmpty);
  });
}
