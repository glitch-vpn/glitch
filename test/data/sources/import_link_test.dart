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

    test('names a routing deep link of any scheme for what it is', () {
      expect(
        importedLinkFrom('incy://routing/add/eyJ9'),
        isA<ImportedRoutingProfile>(),
      );
      expect(
        importedLinkFrom('happ://routing/onadd/eyJ9'),
        isA<ImportedRoutingProfile>(),
      );
      expect(
        importedLinkFrom('incy://autorouting/add/https://host/p'),
        isA<ImportedUnreadable>(),
      );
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

    test('percent-decodes a payload, so %2F arrives as a slash', () {
      expect(
        importedLinkFrom('glitchvpn://add/${Uri.encodeComponent(url)}'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', url),
      );
      expect(
        importedLinkFrom('glitchvpn://import/${Uri.encodeComponent(config)}'),
        isA<ImportedConfigs>().having((i) => i.blob, 'blob', config),
      );
    });

    test('percent-decodes the padding of a base64 payload', () {
      final escaped = Uri.encodeComponent(_base64('$url/a'));
      expect(escaped, contains('%3D'));
      expect(
        importedLinkFrom('glitchvpn://add/$escaped'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', '$url/a'),
      );
    });

    test('keeps an escape inside an address that already reads as one', () {
      const escaped = 'https://host.example.com/a%2Fb';
      expect(
        importedLinkFrom('glitchvpn://add/$escaped'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', escaped),
      );
    });

    test('reads a malformed escape as unreadable rather than throwing', () {
      expect(
        importedLinkFrom('glitchvpn://add/%zz%FF'),
        isA<ImportedUnreadable>(),
      );
    });
  });

  group('a routing link', () {
    const profile = '{"name":"x","direct":["a.example"]}';

    String? profileOf(String link) => switch (importedLinkFrom(link)) {
      ImportedRoutingProfile(:final json) => json,
      _ => null,
    };

    test('carries its profile, base64 plain or percent-encoded', () {
      final encoded = _base64(profile);
      expect(profileOf('glitchvpn://routing/add/$encoded'), profile);
      expect(profileOf('glitchvpn://routing/onadd/$encoded'), profile);
      expect(
        profileOf('glitchvpn://routing/add/${Uri.encodeComponent(encoded)}'),
        profile,
      );
    });

    test('survives whitespace in the payload, as a header does', () {
      final encoded = _base64(profile);
      expect(
        profileOf(
          'glitchvpn://routing/add/${encoded.substring(0, 8)}\n${encoded.substring(8)}',
        ),
        profile,
      );
    });

    test('is unreadable, never configs, when the payload is not a profile', () {
      for (final link in [
        'glitchvpn://routing/add/${_base64('[1]')}',
        'glitchvpn://routing/add/!!',
        'glitchvpn://routing/off',
        'glitchvpn://autorouting/add/https://host.example/p',
      ]) {
        expect(importedLinkFrom(link), isA<ImportedUnreadable>(), reason: link);
      }
    });

    test('is not what the add action carries', () {
      expect(
        importedLinkFrom('glitchvpn://add/${_base64(profile)}'),
        isNot(isA<ImportedRoutingProfile>()),
      );
    });
  });
}
