// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/sources/provider_app_list.dart';
import 'package:glitch_vpn/data/sources/subscription_metadata.dart';

void main() {
  group('the list', () {
    test('reads comma-separated package names in bypass mode', () {
      final list = providerAppListFrom(
        mode: 'bypass',
        list: 'com.google.chrome,com.meta.instagram',
      );

      expect(list.apps, ['com.google.chrome', 'com.meta.instagram']);
      expect(list.refused, isEmpty);
    });

    test('trims spaces and square brackets and ignores empty entries', () {
      final list = providerAppListFrom(
        mode: ' Bypass ',
        list: ' [com.a.one , com.b.two ],, ',
      );

      expect(list.apps, ['com.a.one', 'com.b.two']);
      expect(list.refused, isEmpty);
    });

    test('keeps a repeated app once', () {
      final list = providerAppListFrom(mode: 'bypass', list: 'a.b,a.b');

      expect(list.apps, ['a.b']);
    });

    for (final mode in [null, '', 'off', 'whitelist', 'bypas']) {
      test('acts on nothing in mode ${mode ?? 'absent'}', () {
        final list = providerAppListFrom(mode: mode, list: 'com.a.one');

        expect(list.apps, isEmpty);
        expect(list.refused, isEmpty);
      });
    }

    test('reads the list of mode on as the only apps in the tunnel', () {
      final list = providerAppListFrom(
        mode: ' On ',
        list: '[com.google.chrome, com.meta.instagram, nope]',
      );

      expect(list.outcome, RuleOutcome.proxy);
      expect(list.apps, ['com.google.chrome', 'com.meta.instagram']);
      expect(list.refused, ['nope']);
    });

    test('reads the list of mode bypass as apps leaving the tunnel', () {
      final list = providerAppListFrom(mode: 'bypass', list: 'com.a.one');

      expect(list.outcome, RuleOutcome.direct);
      expect(list.apps, ['com.a.one']);
    });

    test('acts on nothing without a list', () {
      expect(providerAppListFrom(mode: 'bypass').apps, isEmpty);
    });
  });

  group('an entry that is not an Android package name', () {
    const invalid = [
      'chrome',
      'com..app',
      '.com.app',
      'com.app.',
      'com.1app',
      '1com.app',
      'com.app-name',
      'com.app name',
      'com.app/x',
      'process.exe;rm',
      'com.приложение',
    ];

    for (final entry in invalid) {
      test('"$entry" is dropped and named', () {
        final list = providerAppListFrom(
          mode: 'bypass',
          list: 'com.kept.app,$entry',
        );

        expect(list.apps, ['com.kept.app']);
        expect(list.refused, [entry]);
      });
    }

    test('a name past $packageNameLimit characters is dropped', () {
      final long = 'com.${'a' * packageNameLimit}';
      final list = providerAppListFrom(mode: 'bypass', list: long);

      expect(list.apps, isEmpty);
      expect(list.refused, [long]);
    });

    test('a name of exactly $packageNameLimit characters is kept', () {
      final longest = 'a.${'b' * (packageNameLimit - 2)}';
      final list = providerAppListFrom(mode: 'bypass', list: longest);

      expect(list.apps, [longest]);
    });
  });

  test('a list past $providerAppListLimit apps keeps the first and names '
      'the next', () {
    final names = [for (var i = 0; i < providerAppListLimit + 3; i++) 'a.b$i'];
    final list = providerAppListFrom(mode: 'bypass', list: names.join(','));

    expect(list.apps, names.take(providerAppListLimit));
    expect(list.refused, [names[providerAppListLimit]]);
  });

  group('text from a stranger is read in bounded time', () {
    const bounded = Timeout(Duration(seconds: 5));

    test('20 KB of padding around an entry', () {
      final padded = '${' ' * 20000}com.a.one${' ' * 20000}';
      final list = providerAppListFrom(mode: 'bypass', list: padded);

      expect(list.apps, ['com.a.one']);
    }, timeout: bounded);

    test(
      'a list past $providerAppListTextLimit characters is refused unread',
      () {
        final huge = '[${' ' * 7000000}]';
        final list = providerAppListFrom(mode: 'bypass', list: huge);

        expect(list.apps, isEmpty);
        expect(list.refused, hasLength(1));
      },
      timeout: bounded,
    );

    test('brackets and spaces filling the limit', () {
      final filled = '[${' [' * (providerAppListTextLimit ~/ 2 - 2)}]';
      final list = providerAppListFrom(mode: 'bypass', list: filled);

      expect(list.apps, isEmpty);
      expect(list.refused, isEmpty);
    }, timeout: bounded);

    test('one entry that is far too long is refused whole', () {
      final long = 'com.${'a' * 100000}';
      final list = providerAppListFrom(mode: 'bypass', list: long);

      expect(list.apps, isEmpty);
      expect(list.refused, [long]);
    }, timeout: bounded);
  });

  group('the metadata', () {
    test('carries both headers as written', () {
      final metadata = parseMetadataHeaders({
        'Per-App-Proxy-Mode': 'bypass',
        'per-app-proxy-list': '[com.a.one]',
      });

      expect(metadata.perAppProxyMode, 'bypass');
      expect(metadata.perAppProxyList, '[com.a.one]');
    });

    test('reads both from `#` lines in the body', () {
      final metadata = parseMetadataLines([
        '#per-app-proxy-mode: bypass',
        '#per-app-proxy-list: com.a.one,com.b.two',
      ]);

      expect(metadata.perAppProxyMode, 'bypass');
      expect(metadata.perAppProxyList, 'com.a.one,com.b.two');
    });

    test('a header wins over the body', () {
      final merged = mergeMetadata(
        parseMetadataHeaders({'per-app-proxy-mode': 'off'}),
        parseMetadataLines(['#per-app-proxy-mode: bypass']),
      );

      expect(merged.perAppProxyMode, 'off');
    });
  });
}
