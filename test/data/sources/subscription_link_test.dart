// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/subscription_link.dart';

void main() {
  group('subscriptionUrlFrom', () {
    test('takes a lone http(s) address', () {
      expect(
        subscriptionUrlFrom('https://panel.example.com/sub/tok'),
        'https://panel.example.com/sub/tok',
      );
      expect(subscriptionUrlFrom('  http://host/x  '), 'http://host/x');
    });

    test('unwraps an incy import deep link', () {
      const url =
          'https://panel.example.com/api/v1/incy/server_clients/0123456789abcdef0123456789abcdef';
      expect(subscriptionUrlFrom('incy://import/$url'), url);
      expect(subscriptionUrlFrom('INCY://import/$url'), url);
    });

    test('unwraps a happ import deep link, plain or base64', () {
      const url = 'https://panel.example.com/sub/tok';
      expect(subscriptionUrlFrom('happ://add/$url'), url);

      final encoded = base64.encode(utf8.encode(url));
      expect(subscriptionUrlFrom('happ://add/$encoded'), url);
    });

    test('accepts the schemes routing delivery accepts', () {
      const url = 'https://host/s';
      expect(subscriptionUrlFrom('glitchvpn://import/$url'), url);
      expect(subscriptionUrlFrom('glitch://add/$url'), url);
    });

    test('is not a routing deep link', () {
      expect(subscriptionUrlFrom('incy://routing/add/eyJ9'), isNull);
      expect(subscriptionUrlFrom('happ://routing/onadd/eyJ9'), isNull);
    });

    test('refuses a wrapped payload that is not a fetchable address', () {
      for (final input in const [
        'incy://import/file:///etc/passwd',
        'incy://import/vless://uuid@h:443#a',
        'happ://add/not-base64-and-not-a-url',
        'incy://import/',
      ]) {
        expect(subscriptionUrlFrom(input), isNull, reason: input);
      }
    });

    test('is nothing else', () {
      for (final input in const [
        'vless://uuid@h:443#a',
        'https://a\nhttps://b',
        'https://a/sub\nvless://uuid@h:443#a',
        '[Interface]\nPrivateKey=...',
        '',
        '   ',
        'ftp://h/x',
        'http://',
        'example.com',
      ]) {
        expect(subscriptionUrlFrom(input), isNull, reason: input);
      }
    });

    test('does not fold a config that trails the address on one line', () {
      expect(
        subscriptionUrlFrom(
          'https://good.example.com/sub vless://uuid@h:443#a',
        ),
        isNull,
      );
    });
  });
}
