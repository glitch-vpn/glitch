// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/import_link.dart';
import 'package:glitch_vpn/data/sources/payload_limit.dart';

String _base64(String value) => base64.encode(utf8.encode(value));

void main() {
  group('readImportedLink', () {
    test('reads a config link as configs', () async {
      expect(
        await readImportedLink('vless://uuid@a.example.com:443#A'),
        isA<ImportedConfigs>(),
      );
    });

    test('calls a payload over the limit unreadable', () async {
      final huge =
          'vless://uuid@a.example.com:443#A\n${' ' * maximumPayloadBytes}';

      expect(await readImportedLink(huge), isA<ImportedUnreadable>());
    });
  });

  group('importedLinkFrom', () {
    const url = 'https://panel.example.com/sub/tok';
    const config = 'vless://uuid@a.example.com:443#A';

    test('takes a lone http(s) address as a subscription', () {
      expect(
        importedLinkFrom(url),
        isA<ImportedSubscription>().having((i) => i.url, 'url', url),
      );
      expect(
        importedLinkFrom('  http://host/x  '),
        isA<ImportedSubscription>().having(
          (i) => i.url,
          'url',
          'http://host/x',
        ),
      );
    });

    test('unwraps an incy import deep link', () {
      const address =
          'https://panel.example.com/api/v1/incy/server_clients/01234567';
      expect(
        importedLinkFrom('incy://import/$address'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', address),
      );
      expect(
        importedLinkFrom('INCY://import/$address'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', address),
      );
    });

    test('unwraps a happ import deep link, plain or base64', () {
      expect(
        importedLinkFrom('happ://add/$url'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', url),
      );
      expect(
        importedLinkFrom('happ://add/${_base64(url)}'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', url),
      );
    });

    test('accepts the schemes routing delivery accepts', () {
      for (final link in const [
        'glitchvpn://import/https://host/s',
        'glitch://add/https://host/s',
      ]) {
        expect(
          importedLinkFrom(link),
          isA<ImportedSubscription>(),
          reason: link,
        );
      }
    });

    test('a wrapped config is configs, not a subscription', () {
      expect(
        importedLinkFrom('incy://add/$config'),
        isA<ImportedConfigs>().having((i) => i.blob, 'blob', config),
      );
      expect(
        importedLinkFrom('incy://import/${_base64(config)}'),
        isA<ImportedConfigs>().having((i) => i.blob, 'blob', config),
      );
    });

    test('a wrapped WireGuard file is configs', () {
      const ini = '[Interface]\nPrivateKey = key\n[Peer]\nEndpoint = h:51820';
      expect(
        importedLinkFrom('incy://import/${_base64(ini)}'),
        isA<ImportedConfigs>().having((i) => i.blob, 'blob', ini),
      );
    });

    test('a crypt link is named as unreadable rather than refused', () {
      for (final link in const [
        'happ://crypt2/QUJD',
        'happ://crypt3/QUJD',
        'happ://crypt4/QUJD',
        'incy://crypt1/QUJD',
      ]) {
        expect(importedLinkFrom(link), isA<ImportedEncrypted>(), reason: link);
      }
    });

    test('takes the schemeless form INCY sends', () {
      expect(
        importedLinkFrom('://import/$url'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', url),
      );
      expect(
        importedLinkFrom('://add/$config'),
        isA<ImportedConfigs>().having((i) => i.blob, 'blob', config),
      );
    });

    test('a truncated crypt link is still named as one', () {
      expect(importedLinkFrom('happ://crypt2'), isA<ImportedEncrypted>());
      expect(importedLinkFrom('HAPP://CRYPT4/QUJD'), isA<ImportedEncrypted>());
    });

    test('leaves a routing deep link to routing delivery', () {
      for (final link in const [
        'incy://routing/add/eyJ9',
        'happ://routing/onadd/eyJ9',
        'incy://autorouting/add/https://host/p',
      ]) {
        expect(
          importedLinkFrom(link),
          isA<ImportedConfigs>().having((i) => i.blob, 'blob', link),
          reason: link,
        );
      }
    });

    test('a wrapped payload it cannot use is unreadable, not config text', () {
      for (final input in const [
        'incy://import/file:///etc/passwd',
        'happ://add/not-base64-and-not-a-url',
        'incy://import/',
      ]) {
        expect(
          importedLinkFrom(input),
          isA<ImportedUnreadable>(),
          reason: input,
        );
      }
    });

    test('hands pasted config text on unchanged', () {
      for (final input in const [
        config,
        'https://a\nhttps://b',
        'https://a/sub\nvless://uuid@h:443#a',
        '[Interface]\nPrivateKey=...',
        '',
        '   ',
        'ftp://h/x',
        'http://',
        'example.com',
      ]) {
        expect(
          importedLinkFrom(input),
          isA<ImportedConfigs>().having((i) => i.blob, 'blob', input),
          reason: input,
        );
      }
    });

    test('does not fold a config that trails the address on one line', () {
      const pasted = 'https://good.example.com/sub $config';
      expect(
        importedLinkFrom(pasted),
        isA<ImportedConfigs>().having((i) => i.blob, 'blob', pasted),
      );
    });
  });
}
