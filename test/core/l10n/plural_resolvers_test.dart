// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/l10n/plural_resolvers.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

void main() {
  test('russian counts the servers in all three of its forms', () async {
    final translations = await AppLocale.ru.build();
    final count = translations.serverSelection.serverCount;

    expect(count(n: 1), contains('1 сервер'));
    expect(count(n: 3), contains('3 сервера'));
    expect(count(n: 5), contains('5 серверов'));
  });

  test('russian gives an empty count the genitive plural', () async {
    final translations = await AppLocale.ru.build();

    expect(translations.serverSelection.serverCount(n: 0), '0 серверов');
    expect(translations.subscription.expiresIn(n: 0), 'осталось 0 дней');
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

  test('the languages slang carries no resolver for are given one', () async {
    final printed = <String>[];

    await runZoned(
      () async {
        await applyPluralResolvers();

        for (final locale in AppLocale.values) {
          await LocaleSettings.setLocale(locale);
          final translations = locale.translations;

          expect(translations.$meta.locale, locale);
          translations.serverSelection.serverCount(n: 3);
        }
      },
      zoneSpecification: ZoneSpecification(
        print: (_, _, _, line) => printed.add(line),
      ),
    );

    expect(printed, isEmpty);
  });
}
