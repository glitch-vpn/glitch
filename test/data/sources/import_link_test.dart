// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/payload_limit.dart';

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

  test('keeps a link that asks for a plugin, to say it is not supported', () {
    const plugin = 'ss://aes-256-gcm:pw@192.0.2.1:8388?plugin=obfs-local';
    const readable = 'ss://aes-256-gcm:pw@192.0.2.2:8388';

    expect(pastedLinkFrom(plugin), isA<ImportedConfigs>());
    expect(
      pastedLinkFrom('Keys:\n$plugin\n$readable'),
      isA<ImportedConfigs>().having(
        (link) => link.blob,
        'blob',
        allOf(contains(plugin), contains(readable)),
      ),
    );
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
          'https://api.example.net/api/v1/incy/server_clients/0000a1dd';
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
        'glitch://import/https://host/s',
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
      for (final (link, app) in const [
        ('happ://crypt2/QUJD', 'Happ'),
        ('happ://crypt3/QUJD', 'Happ'),
        ('happ://crypt4/QUJD', 'Happ'),
        ('incy://crypt1/QUJD', 'INCY'),
        ('INCY://crypt1/QUJD', 'INCY'),
        ('://crypt1/QUJD', 'INCY'),
      ]) {
        expect(
          importedLinkFrom(link),
          isA<ImportedEncrypted>().having((i) => i.app, 'app', app),
          reason: link,
        );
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
        importedLinkFrom('glitch://add/${Uri.encodeComponent(url)}'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', url),
      );
      expect(
        importedLinkFrom('glitch://import/${Uri.encodeComponent(config)}'),
        isA<ImportedConfigs>().having((i) => i.blob, 'blob', config),
      );
    });

    test('percent-decodes the padding of a base64 payload', () {
      final escaped = Uri.encodeComponent(_base64('$url/a'));
      expect(escaped, contains('%3D'));
      expect(
        importedLinkFrom('glitch://add/$escaped'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', '$url/a'),
      );
    });

    test('keeps an escape inside an address that already reads as one', () {
      const escaped = 'https://host.example.com/a%2Fb';
      expect(
        importedLinkFrom('glitch://add/$escaped'),
        isA<ImportedSubscription>().having((i) => i.url, 'url', escaped),
      );
    });

    test('reads a malformed escape as unreadable rather than throwing', () {
      expect(
        importedLinkFrom('glitch://add/%zz%FF'),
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
      expect(profileOf('glitch://routing/add/$encoded'), profile);
      expect(profileOf('glitch://routing/onadd/$encoded'), profile);
      expect(
        profileOf('glitch://routing/add/${Uri.encodeComponent(encoded)}'),
        profile,
      );
    });

    test('survives whitespace in the payload, as a header does', () {
      final encoded = _base64(profile);
      expect(
        profileOf(
          'glitch://routing/add/${encoded.substring(0, 8)}\n${encoded.substring(8)}',
        ),
        profile,
      );
    });

    test('is unreadable, never configs, when the payload is not a profile', () {
      for (final link in [
        'glitch://routing/add/${_base64('[1]')}',
        'glitch://routing/add/!!',
        'glitch://routing/off',
        'glitch://autorouting/add/https://host.example/p',
      ]) {
        expect(importedLinkFrom(link), isA<ImportedUnreadable>(), reason: link);
      }
    });

    test('is not what the add action carries', () {
      expect(
        importedLinkFrom('glitch://add/${_base64(profile)}'),
        isNot(isA<ImportedRoutingProfile>()),
      );
    });
  });

  group('pastedLinkFrom', () {
    const address = 'https://panel.example.com/sub/token';
    const server = 'vless://uuid@a.example.com:443#My server';

    Matcher subscription(String url) =>
        isA<ImportedSubscription>().having((link) => link.url, 'url', url);

    test('takes the one address out of a message', () {
      for (final message in [
        'Your subscription: $address',
        'Hello!\n\nYour link: $address.\nEnjoy',
        'Open <$address> in the app',
        '[Your link]($address)',
        '$address\nThe bot: https://t.me/example_bot',
        '$address\n$address',
      ]) {
        expect(pastedLinkFrom(message), subscription(address), reason: message);
      }
    });

    test('takes the address letter by letter, whatever it ends in', () {
      for (final ending in ['_', '__', '-', '*', ')', "'", '(a)', '[1]']) {
        final url = '$address$ending';
        for (final message in [
          'Your subscription: $url',
          'Your subscription: $url.',
          'Your subscription: $url, copy it',
          '*$url*',
          '__${url}__',
          '`$url`',
        ]) {
          expect(pastedLinkFrom(message), subscription(url), reason: message);
        }
      }
      for (final message in [
        '($address)',
        '(your link is $address).',
        '**$address**!',
        '[$address]($address)',
      ]) {
        expect(pastedLinkFrom(message), subscription(address), reason: message);
      }
    });

    test('takes the address without the full-width marks around it', () {
      for (final message in [
        '订阅链接：$address。',
        '订阅链接：$address，请导入',
        '（$address）',
        '「$address」',
        '您的订阅：$address…',
        '$address。',
        '$address，请导入',
        '链接$address；备用：https://t.me/example_bot',
      ]) {
        expect(pastedLinkFrom(message), subscription(address), reason: message);
      }
      const named = 'vless://uuid@a.example.com:443#香港（测试）';
      for (final message in [named, '密钥：$named。']) {
        expect(
          pastedLinkFrom(message),
          isA<ImportedConfigs>().having((link) => link.blob, 'blob', named),
          reason: message,
        );
      }
    });

    test('takes the one config out of a message, with its whole name where '
        'the line is its own', () {
      expect(
        pastedLinkFrom('Your key:\n$server\nHelp: https://t.me/example_bot'),
        isA<ImportedConfigs>().having((link) => link.blob, 'blob', server),
      );
      expect(
        pastedLinkFrom('Key vless://uuid@a.example.com:443#A, copy it'),
        isA<ImportedConfigs>().having(
          (link) => link.blob,
          'blob',
          'vless://uuid@a.example.com:443#A',
        ),
      );
    });

    test('several servers are one list, and several links of which one is a '
        'subscription are a choice', () {
      const other = 'vless://uuid@b.example.com:443#B';
      expect(
        pastedLinkFrom('Keys:\n$server\n$other'),
        isA<ImportedConfigs>().having(
          (link) => link.blob,
          'blob',
          '$server\n$other',
        ),
      );
      expect(
        pastedLinkFrom('$address\nhttps://other.example.com/s/1'),
        isA<ImportedSeveral>().having((link) => link.links, 'links', [
          address,
          'https://other.example.com/s/1',
        ]),
      );
      expect(
        pastedLinkFrom('$address\n$other'),
        isA<ImportedSeveral>().having((link) => link.links, 'links', [
          address,
          other,
        ]),
      );
    });

    test('a link for Happ is known as such, alone or in a message', () {
      for (final text in [
        'happ://crypt/anything',
        'happ://crypt4/abc',
        'Your link: happ://crypt5/abc==',
      ]) {
        expect(pastedLinkFrom(text), isA<ImportedEncrypted>(), reason: text);
      }
    });

    test('a text with no link and no config is unreadable', () {
      for (final text in ['hello', 'see t.me/example_bot', 'a://', '://']) {
        expect(pastedLinkFrom(text), isA<ImportedUnreadable>(), reason: text);
      }
    });

    test('a whole document stays as it is, its addresses included', () {
      const clash =
          'proxies:\n'
          '  - {name: A, type: ss, server: a.example.com, port: 443, '
          'cipher: aes-128-gcm, password: p}\n'
          'proxy-groups:\n'
          '  - {name: G, type: url-test, url: "https://example.com/204"}\n';
      expect(
        pastedLinkFrom(clash),
        isA<ImportedConfigs>().having((link) => link.blob, 'blob', clash),
      );
    });
  });

  test('an address inside a pasted Xray configuration is not the paste', () {
    const text = '''
{
  "remarks": "Berlin",
  "outbounds": [
    {"protocol": "trojan", "settings": {"servers": [{"address": "a.test",
      "port": 443, "password": "p",
      "email": "https://panel.test/"}]}, "streamSettings": {"security": "tls"}}
  ]
}''';
    expect(pastedLinkFrom(text), isA<ImportedConfigs>());
  });
}
