// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/subscription_metadata.dart';

/// The response of `docs/providers/subscription.md`, header for header.
const _documentedHeaders = {
  'profile-title': 'My VPN',
  'subscription-userinfo':
      'upload=0; download=2153701362; total=107374182400; expire=1790951622',
  'profile-update-interval': '12',
  'support-url': 'https://t.me/example_support',
  'profile-web-page-url': 'https://example.com/account',
};

/// The same subscription described in the body instead, as the doc writes it.
const _documentedLines = [
  '#profile-title: My VPN',
  '#subscription-userinfo: upload=0; download=2153701362; total=0; '
      'expire=1790951622',
];

TrafficInfo? _userinfo(String value) =>
    parseMetadataHeaders({'subscription-userinfo': value}).userinfo;

String? _title(Map<String, String> headers) =>
    parseMetadataHeaders(headers).title;

void main() {
  group('documented response headers', () {
    final metadata = parseMetadataHeaders(_documentedHeaders);

    test('reads every field the table names', () {
      expect(metadata.title, 'My VPN');
      expect(metadata.updateIntervalHours, 12);
      expect(metadata.supportUrl, 'https://t.me/example_support');
      expect(metadata.webPageUrl, 'https://example.com/account');
    });

    test('reads traffic and expiry off the userinfo header', () {
      expect(metadata.userinfo?.up, 0);
      expect(metadata.userinfo?.down, 2153701362);
      expect(metadata.userinfo?.total, 107374182400);
      expect(
        metadata.userinfo?.expiresAt,
        DateTime.fromMillisecondsSinceEpoch(1790951622000, isUtc: true),
      );
    });

    test('matches header names whatever case they arrived in', () {
      final shouted = parseMetadataHeaders({
        'Profile-Title': 'My VPN',
        'PROFILE-UPDATE-INTERVAL': '12',
      });

      expect(shouted.title, 'My VPN');
      expect(shouted.updateIntervalHours, 12);
    });

    test('leaves every field null when nothing was carried', () {
      expect(parseMetadataHeaders(const {}), SubscriptionMetadata.empty);
    });

    test('reads the fields the table lists beside the five in the example', () {
      final metadata = parseMetadataHeaders(const {
        'routing': 'https://example.com/routing.json',
        'new-url': 'https://new.example.com/sub',
        'new-domain': 'new.example.com',
        'fallback-url': 'https://mirror.example.com/sub',
      });

      expect(metadata.routing, 'https://example.com/routing.json');
      expect(metadata.newUrl, 'https://new.example.com/sub');
      expect(metadata.newDomain, 'new.example.com');
      expect(metadata.fallbackUrl, 'https://mirror.example.com/sub');
    });
  });

  group('documented body lines', () {
    final metadata = parseMetadataLines(_documentedLines);

    test('reads the same fields the headers carry', () {
      expect(metadata.title, 'My VPN');
      expect(metadata.userinfo?.down, 2153701362);
    });

    test('reads total zero as unlimited rather than as absent', () {
      expect(metadata.userinfo?.total, 0);
      expect(metadata.userinfo?.hidden, isFalse);
    });

    test('takes a line whose hash was already stripped', () {
      expect(parseMetadataLines(['profile-title: My VPN']).title, 'My VPN');
    });

    test('ignores a hash line that is not a key and a value', () {
      expect(
        parseMetadataLines(['# just a note', '#', '#: nothing']),
        SubscriptionMetadata.empty,
      );
    });

    test('keeps the colons inside a value', () {
      expect(
        parseMetadataLines(['#support-url: https://t.me/x']).supportUrl,
        'https://t.me/x',
      );
    });
  });

  group('title', () {
    test('decodes a base64 value as utf-8', () {
      final encoded = base64.encode(utf8.encode('🇩🇪 Meine VPN'));

      expect(_title({'profile-title': 'base64:$encoded'}), '🇩🇪 Meine VPN');
    });

    test('uses a base64 value that does not decode verbatim', () {
      expect(_title({'profile-title': 'base64:!!!'}), 'base64:!!!');
    });

    test('falls back to subscription-name', () {
      expect(_title({'subscription-name': 'Mirror'}), 'Mirror');
    });

    test('prefers profile-title over the fallbacks', () {
      expect(
        _title({
          'profile-title': 'My VPN',
          'subscription-name': 'Mirror',
          'content-disposition': 'attachment; filename="Third.txt"',
        }),
        'My VPN',
      );
    });

    test('takes the content-disposition filename without its extension', () {
      expect(
        _title({'content-disposition': 'attachment; filename="My VPN.txt"'}),
        'My VPN',
      );
      expect(
        _title({'content-disposition': 'attachment; filename=config.yaml'}),
        'config',
      );
    });

    test('keeps a dot the filename ends on for another reason', () {
      expect(
        _title({'content-disposition': 'attachment; filename="VPN 2.0"'}),
        'VPN 2.0',
      );
    });

    test('reads the extended filename form', () {
      expect(
        _title({
          'content-disposition':
              "attachment; filename*=UTF-8''%D0%9C%D0%BE%D0%B9%20VPN.txt",
        }),
        'Мой VPN',
      );
    });

    test('falls back to the plain filename when the extended one does not '
        'decode', () {
      for (final extended in [
        "ISO-8859-1''%A3%20rates.txt",
        "UTF-8''%FF.txt",
        "UTF-8''%zz.txt",
      ]) {
        expect(
          _title({
            'content-disposition':
                'attachment; filename="Rates.txt"; filename*=$extended',
          }),
          'Rates',
          reason: extended,
        );
        expect(
          _title({'content-disposition': 'attachment; filename*=$extended'}),
          isNull,
          reason: extended,
        );
      }
    });
  });

  group('update interval', () {
    int? hours(String value) =>
        parseMetadataHeaders({
          'profile-update-interval': value,
        }).updateIntervalHours;

    test('reads whole hours', () => expect(hours('12'), 12));

    test('refuses a value that is not a whole number', () {
      expect(hours('12.5'), isNull);
      expect(hours('soon'), isNull);
    });

    test('refuses zero and negative hours', () {
      expect(hours('0'), isNull);
      expect(hours('-1'), isNull);
    });
  });

  group('traffic and expiry', () {
    test('defaults the numbers the header left out to zero', () {
      final info = _userinfo('total=107374182400')!;

      expect(info.up, 0);
      expect(info.down, 0);
      expect(info.total, 107374182400);
      expect(info.expiresAt, isNull);
    });

    test('reads a value below the millisecond cutoff as seconds', () {
      expect(_userinfo('expire=4102444800')?.expiresAt, DateTime.utc(2100));
    });

    test('reads a value above the cutoff as milliseconds', () {
      expect(
        _userinfo('expire=32000000001')?.expiresAt,
        DateTime.fromMillisecondsSinceEpoch(32000000000, isUtc: true),
      );
    });

    test('refuses an expiry the window cannot hold', () {
      expect(_userinfo('expire=4102444801')?.expiresAt, isNull);
      expect(_userinfo('expire=32000000000')?.expiresAt, isNull);
    });

    test('keeps the traffic figures beside an expiry out of range', () {
      final info =
          _userinfo('upload=1;download=2;total=3;expire=9000000000000000')!;

      expect(info.up, 1);
      expect(info.down, 2);
      expect(info.total, 3);
      expect(info.expiresAt, isNull);
    });

    test('reads expiry zero as no expiry', () {
      expect(_userinfo('total=0; expire=0')?.expiresAt, isNull);
    });

    test('reads a bare zero as the request to hide the traffic block', () {
      expect(_userinfo('0'), const TrafficInfo.hidden());
    });

    test('tells hiding apart from a header that carried nothing usable', () {
      expect(_userinfo('nonsense'), isNull);
      expect(_userinfo(''), isNull);
    });

    test('keeps the pairs it understands when one is unreadable', () {
      final info = _userinfo('upload=oops; download=17; total=0')!;

      expect(info.up, 0);
      expect(info.down, 17);
      expect(info.hidden, isFalse);
    });
  });

  group('the announcement', () {
    String? announce(String value) =>
        parseMetadataHeaders({'announce': value}).announce;

    test('reads plain text', () {
      expect(announce('Maintenance at 02:00'), 'Maintenance at 02:00');
    });

    test('decodes a base64 value the way a title is', () {
      expect(announce('base64:SGVsbG8gdGhlcmU='), 'Hello there');
    });

    test('is one line, with no control characters', () {
      expect(announce('one\ntwo\u0007 three'), 'one two three');
    });

    test('is cut to 300 characters', () {
      expect(announce('a' * 500)!.length, 300);
    });

    test('is absent when empty or not sent', () {
      expect(announce('   '), isNull);
      expect(parseMetadataHeaders(const {}).announce, isNull);
    });

    test('comes from a body line when the header is silent', () {
      final merged = mergeMetadata(
        parseMetadataHeaders(const {}),
        parseMetadataLines(['#announce: From the body']),
      );
      expect(merged.announce, 'From the body');
    });
  });

  group('the refill date', () {
    final reset = DateTime.fromMillisecondsSinceEpoch(
      1790951622000,
      isUtc: true,
    );

    DateTime? refill(String value) =>
        parseMetadataHeaders({'subscription-refill-date': value}).refillAt;

    test('reads epoch seconds as the instant they name', () {
      expect(refill('1790951622'), reset);
    });

    test('reads the same instant handed over in milliseconds', () {
      expect(refill('1790951622000'), reset);
    });

    test('leaves the field null when nothing usable arrived', () {
      expect(parseMetadataHeaders(const {}).refillAt, isNull);
      expect(refill('0'), isNull);
      expect(refill('next month'), isNull);
    });

    test('refuses a value the window cannot hold', () {
      expect(refill('9000000000000000'), isNull);
      expect(refill('1790951622000000000'), isNull);
      expect(
        parseMetadataLines(const [
          '#subscription-refill-date: 9000000000000000',
        ]).refillAt,
        isNull,
      );
    });

    test('refuses a value that is not plain decimal digits', () {
      expect(refill('0x7FFFFFFFFFFFFFFF'), isNull);
      expect(refill('+1790951622'), isNull);
    });

    test('reads the body line as well as the header', () {
      expect(
        parseMetadataLines(const [
          '#subscription-refill-date: 1790951622',
        ]).refillAt,
        reset,
      );
    });
  });

  group('the routing switch', () {
    bool? enabled(String value) =>
        parseMetadataHeaders({'routing-enable': value}).routingEnabled;

    test('reads every spelling of off', () {
      for (final value in const ['0', 'false', 'OFF']) {
        expect(enabled(value), isFalse, reason: value);
      }
    });

    test('reads every spelling of on', () {
      for (final value in const ['1', 'true', 'On']) {
        expect(enabled(value), isTrue, reason: value);
      }
    });

    test('leaves the field unset when nothing usable arrived', () {
      expect(parseMetadataHeaders(const {}).routingEnabled, isNull);
      expect(enabled('maybe'), isNull);
      expect(enabled(''), isNull);
    });

    test('reads the body line as well as the header', () {
      expect(
        parseMetadataLines(const ['#routing-enable: 0']).routingEnabled,
        isFalse,
      );
    });

    test('lets the header win over the body line', () {
      final merged = mergeMetadata(
        parseMetadataHeaders(const {'routing-enable': '1'}),
        parseMetadataLines(const ['#routing-enable: 0']),
      );

      expect(merged.routingEnabled, isTrue);
    });
  });

  group('merging a header over a body', () {
    test('lets the header win field by field', () {
      final merged = mergeMetadata(
        parseMetadataHeaders(const {'profile-title': 'From the header'}),
        parseMetadataLines(const [
          '#profile-title: From the body',
          '#support-url: https://t.me/body',
        ]),
      );

      expect(merged.title, 'From the header');
      expect(merged.supportUrl, 'https://t.me/body');
    });

    test('lets the body fill in a traffic block the header left out', () {
      final merged = mergeMetadata(
        parseMetadataHeaders(const {'profile-title': 'My VPN'}),
        parseMetadataLines(_documentedLines),
      );

      expect(merged.userinfo?.down, 2153701362);
    });

    test('keeps the header traffic block over a body asking to hide it', () {
      final merged = mergeMetadata(
        parseMetadataHeaders(_documentedHeaders),
        parseMetadataLines(const ['#subscription-userinfo: 0']),
      );

      expect(merged.userinfo?.hidden, isFalse);
      expect(merged.userinfo?.total, 107374182400);
    });

    test('takes hiding from the body when the header said nothing', () {
      final merged = mergeMetadata(
        SubscriptionMetadata.empty,
        parseMetadataLines(const ['#subscription-userinfo: 0']),
      );

      expect(merged.userinfo, const TrafficInfo.hidden());
    });

    test('keeps the header refill date over the one the body names', () {
      final merged = mergeMetadata(
        parseMetadataHeaders(const {'subscription-refill-date': '1790951622'}),
        parseMetadataLines(const ['#subscription-refill-date: 1759329222']),
      );

      expect(
        merged.refillAt,
        DateTime.fromMillisecondsSinceEpoch(1790951622000, isUtc: true),
      );
    });

    test('takes the refill date from the body when the header left it out', () {
      final merged = mergeMetadata(
        parseMetadataHeaders(_documentedHeaders),
        parseMetadataLines(const ['#subscription-refill-date: 1790951622']),
      );

      expect(
        merged.refillAt,
        DateTime.fromMillisecondsSinceEpoch(1790951622000, isUtc: true),
      );
    });
  });
}
