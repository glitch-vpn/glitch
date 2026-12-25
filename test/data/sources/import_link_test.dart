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

    test('takes the link that a message begins with', () {
      for (final link in [
        'happ://add/$address',
        'incy://add/$address',
        'glitch://add/${_base64(address)}',
        'happ://import/${Uri.encodeComponent(address)}',
      ]) {
        for (final message in [
          '$link\nPress to connect',
          '$link\r\n\r\nPress to connect',
          '$link Press to connect',
          '$link\nThe bot: https://t.me/example_bot',
        ]) {
          expect(
            pastedLinkFrom(message),
            subscription(address),
            reason: message,
          );
        }
      }
    });

    test('takes the server that a link at the start of a message carries', () {
      expect(
        pastedLinkFrom('glitch://add/$server\nPress to connect'),
        isA<ImportedConfigs>().having((link) => link.blob, 'blob', server),
      );
      expect(
        pastedLinkFrom('happ://add/${_base64(server)}\nPress to connect'),
        isA<ImportedConfigs>().having((link) => link.blob, 'blob', server),
      );
    });

    test('offers apart the links of a message that begins with one', () {
      const first = 'happ://add/$address';
      const second = 'happ://add/https://other.example.com/s/1';

      expect(
        pastedLinkFrom('$first\n$second'),
        isA<ImportedSeveral>().having((link) => link.links, 'links', [
          first,
          second,
        ]),
      );
    });

    test('names the app of an encrypted link a message begins with', () {
      expect(
        pastedLinkFrom('happ://crypt5/abc==\nPress to connect'),
        isA<ImportedEncrypted>(),
      );
      expect(
        pastedLinkFrom('happ://crypt5/abc==\n$address'),
        isA<ImportedSeveral>(),
      );
      expect(pastedLinkFrom('://crypt1/abc'), isA<ImportedEncrypted>());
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

  group('a page that opens an app, with the link in its query', () {
    const url = 'https://sub.example.com/abc';
    const server = 'vless://uuid@a.example.com:443#A';

    Matcher subscription(String url) =>
        isA<ImportedSubscription>().having((link) => link.url, 'url', url);
    Matcher configs(String blob) =>
        isA<ImportedConfigs>().having((link) => link.blob, 'blob', blob);
    String page(String link) =>
        'https://page.example/r?url=${Uri.encodeComponent(link)}';

    test('is read as the link of any app, its slashes escaped or not', () {
      for (final address in [
        'https://page.example/r?url=happ%3A//add/https%3A//sub.example.com/abc',
        'https://page.example/r?url=happ://add/https://sub.example.com/abc',
        'https://page.example/?happ%3A//add/https%3A//sub.example.com/abc',
        'http://page.example?id=1&to=HAPP%3a%2f%2fadd%2f${Uri.encodeComponent(url)}#go',
        page('glitch://import/$url'),
        page('incy://add/${_base64(url)}'),
        page('happ://add/${Uri.encodeComponent(url)}'),
        'glitch://add/${page('happ://add/$url')}',
        'glitch://add/${Uri.encodeComponent(page('happ://add/$url'))}',
      ]) {
        expect(importedLinkFrom(address), subscription(url), reason: address);
        expect(pastedLinkFrom(address), subscription(url), reason: address);
      }
    });

    test('keeps the query of the address inside', () {
      const signed = 'https://sub.example.com/s?token=a+b%2Fc&format=x';
      expect(
        importedLinkFrom(page('happ://add/$signed')),
        subscription(signed),
      );
    });

    test('gives what the link inside gives on its own', () {
      expect(
        importedLinkFrom(page('incy://crypt1/abc')),
        isA<ImportedEncrypted>().having((link) => link.app, 'app', 'INCY'),
      );
      expect(
        importedLinkFrom(page('happ://crypt4/abc')),
        isA<ImportedEncrypted>().having((link) => link.app, 'app', 'Happ'),
      );
      expect(
        importedLinkFrom(page('glitch://routing/add/${_base64('{}')}')),
        isA<ImportedRoutingProfile>(),
      );
    });

    test('gives its server, alone or in a message', () {
      final address = page('happ://add/$server');
      expect(importedLinkFrom(address), configs(server));
      expect(pastedLinkFrom(address), configs(server));
      expect(pastedLinkFrom('Your key: $address.'), configs(server));
      expect(
        pastedLinkFrom('$address\nvless://uuid@b.example.com:443#B'),
        configs('$server\nvless://uuid@b.example.com:443#B'),
      );
    });

    test('keeps the configs of two pages apart, for the user to take one', () {
      const config =
          '[Interface]\nPrivateKey = a\nAddress = 10.0.0.2/32\n'
          '[Peer]\nPublicKey = b\nEndpoint = a.example.com:51820\n';
      final pages = [
        page('happ://add/${_base64(config)}'),
        page('incy://add/${_base64(config.replaceAll('a.e', 'b.e'))}'),
      ];
      expect(
        pastedLinkFrom(pages.join('\n')),
        isA<ImportedSeveral>().having((link) => link.links, 'links', pages),
      );
    });

    test('is taken out of a message like any address', () {
      final address = page('happ://add/$url');
      for (final message in [
        'Add to Happ: $address',
        '[Add to Happ]($address)',
        '$address。',
        'https://page.example/r?url=happ%3A//add/$url，请导入',
        'https://t.me/share/url?url=${Uri.encodeComponent('happ://add/$url')}\n'
            'The bot: https://t.me/example_bot',
        'Happ: $address\nINCY: ${page('incy://add/$url')}',
      ]) {
        expect(pastedLinkFrom(message), subscription(url), reason: message);
      }
      final other = page('incy://add/https://other.example.com/s');
      expect(
        pastedLinkFrom('$address\n$other'),
        isA<ImportedSeveral>().having((link) => link.links, 'links', [
          address,
          other,
        ]),
      );
    });

    test('is a subscription where its query holds no such link', () {
      for (final address in [
        'https://sub.example.com/s?from=https%3A%2F%2Fpage.example%2Fa',
        'https://sub.example.com/s?from=https://page.example/a',
        'https://sub.example.com/s?url=vless%3A%2F%2Fuuid%40a.example.com%3A443',
        'https://sub.example.com/s?url=%3A%2F%2Fadd%2Fhttps%3A%2F%2Fa.example',
        'https://sub.example.com/s?app=happ',
        'https://sub.example.com/s?back=happ%3A%2F%2Fopen',
        page('incy://autorouting/add/https://host.example/p'),
        page('happ://routing/off'),
        page('happ://add/file:///etc/passwd'),
        'https://sub.example.com/s?note=see%20happ%3A%2F%2Fadd%2Fx',
        'https://sub.example.com/happ%3A//add/https%3A//a.example',
        'https://sub.example.com/s?bad=%zz%FF',
        'https://sub.example.com/s#happ://add/https://a.example',
      ]) {
        expect(
          importedLinkFrom(address),
          subscription(address),
          reason: address,
        );
      }
    });

    test('stays an address where its link leads to another page', () {
      final nested = page('happ://add/${page('incy://add/$url')}');
      for (final text in [
        nested,
        'glitch://add/$nested',
        'Your key: $nested',
      ]) {
        expect(pastedLinkFrom(text), subscription(nested), reason: text);
      }
    });

    test(
      'gives an address whose query holds a link the app does not act on',
      () {
        for (final back in ['happ://open', 'happ://routing/off']) {
          final kept = '$url?back=$back';
          expect(
            importedLinkFrom(page('happ://add/$kept')),
            subscription(kept),
            reason: back,
          );
          expect(importedLinkFrom(kept), subscription(kept), reason: back);
        }
      },
    );

    test(
      'is read past the space before it, and a broken one is an address',
      () {
        expect(importedLinkFrom('glitch://add/%20$url'), subscription(url));
        expect(
          importedLinkFrom('glitch://add/%20${page('happ://add/%20$url')}'),
          subscription(url),
        );
        const broken = 'https://page.example/r?url=happ%3A%2F%2Fadd%2F%E0%A4%A';
        expect(importedLinkFrom(broken), subscription(broken));
      },
    );

    test('gives the first link that can be used', () {
      String both(String first, String second) =>
          'https://page.example/r?a=${Uri.encodeComponent(first)}'
          '&b=${Uri.encodeComponent(second)}';

      for (final unusable in [
        'happ://routing/off',
        'happ://open',
        'happ://add/file:///x',
        'happ://crypt4/abc',
      ]) {
        expect(
          importedLinkFrom(both(unusable, 'incy://add/$url')),
          subscription(url),
          reason: unusable,
        );
      }
      expect(
        importedLinkFrom(both('happ://routing/off', 'happ://crypt4/abc')),
        isA<ImportedEncrypted>(),
      );
    });

    test('keeps the whole query where the link is all of it', () {
      const signed = 'https://sub.example.com/s?token=a%2Fb&sig=c';
      expect(
        importedLinkFrom('https://page.example/?happ://add/$signed'),
        subscription(signed),
      );
      expect(
        importedLinkFrom(
          'https://page.example/?happ://add/$url&utm_source=bot',
        ),
        subscription(url),
      );
    });

    test('is not searched for a link longer than one can be', () async {
      final address = page('happ://add/$url?pad=${'a' * (3 * 1024 * 1024)}');
      expect(await readImportedLink(address), subscription(address));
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
