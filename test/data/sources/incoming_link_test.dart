// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/utils/untrusted_input.dart';
import 'package:glitch/data/net/device_link/link_direction.dart';
import 'package:glitch/data/net/device_link/link_invitation.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/server_share_link.dart';

import '../../support/base64_text.dart';
import '../../support/vmess_json_link.dart';

const _vless =
    'vless://00000000-0000-4000-8000-000000000000@ams1.example.invalid:443'
    '?type=xhttp&security=reality&sni=sni.example.invalid&path=%2Fxhttp'
    '&fp=chrome&pbk=FAKEKEY#Amsterdam%201';

IncomingLink _read(String link) => incomingLinkFrom(link);

void main() {
  group('a subscription link', () {
    test('is read plain and shows its scheme and host masked', () {
      final link = _read(
        'glitch://import/https://sub.example.invalid/api/token123',
      );

      expect(link, isA<IncomingSubscription>());
      final subscription = link as IncomingSubscription;
      expect(subscription.url, 'https://sub.example.invalid/api/token123');
      expect(
        subscription.maskedAddress,
        'https://sub.example.invalid/********',
      );
      expect(subscription.maskedAddress, isNot(contains('token123')));
    });

    test('is read percent-encoded', () {
      final link = _read(
        'glitch://add/https%3A%2F%2Fsub.example.invalid%3A8443%2Fx%3Fk%3D1',
      );

      final subscription = link as IncomingSubscription;
      expect(subscription.url, 'https://sub.example.invalid:8443/x?k=1');
      expect(
        subscription.maskedAddress,
        'https://sub.example.invalid:8443/********',
      );
    });

    test('is read as base64, padding escaped or not', () {
      final payload = base64Text('https://sub.example.invalid/t');

      for (final written in [payload, payload.replaceAll('=', '%3D')]) {
        final link = _read('glitch://import/$written');
        expect(
          (link as IncomingSubscription).url,
          'https://sub.example.invalid/t',
        );
      }
    });

    test('is read out of a page that opens an app, from outside, a scan and '
        'another device', () {
      const page =
          'https://page.example.invalid/r'
          '?url=happ%3A//add/https%3A//sub.example.invalid/t';

      for (final link in [
        _read('glitch://add/$page'),
        scannedImportFrom(page),
        receivedConfigFrom(page),
      ]) {
        final subscription = link as IncomingSubscription;
        expect(subscription.url, 'https://sub.example.invalid/t');
        expect(
          subscription.maskedAddress,
          'https://sub.example.invalid/********',
        );
      }
      expect(_read(page), isA<IncomingRefused>());
    });

    test('never opens a device link out of a page', () {
      final invitation = Uri.encodeComponent(
        writeLinkInvitation((
          address: InternetAddress('192.168.1.24'),
          port: 41873,
          code: 'K7QM2X',
          direction: LinkDirection.toListener,
        )),
      );

      expect(
        scannedImportFrom('https://page.example.invalid/r?url=$invitation'),
        isNot(isA<IncomingDeviceLink>()),
      );
    });

    test('never shows userinfo in its masked address', () {
      final link = _read(
        'glitch://import/https://user:secret@sub.example.invalid/t',
      );

      final masked = (link as IncomingSubscription).maskedAddress;
      expect(masked, 'https://sub.example.invalid/********');
      expect(masked, isNot(contains('secret')));
    });

    test('warns insecure for any http address and local for a local https '
        'one', () {
      SubscriptionAddressWarning? warning(String address) =>
          (_read('glitch://import/$address') as IncomingSubscription).warning;

      expect(warning('https://sub.example.invalid/t'), isNull);
      expect(
        warning('https://192.168.1.10/t'),
        SubscriptionAddressWarning.local,
      );
      expect(
        warning('https://localhost:8443/t'),
        SubscriptionAddressWarning.local,
      );
      expect(
        warning('http://192.168.1.10/t'),
        SubscriptionAddressWarning.insecure,
      );
      expect(
        warning('http://sub.example.invalid/t'),
        SubscriptionAddressWarning.insecure,
      );
    });

    test('keeps an IPv6 host in brackets', () {
      final link = _read('glitch://import/https://[2001:db8::1]:8443/t');

      expect(
        (link as IncomingSubscription).maskedAddress,
        'https://[2001:db8::1]:8443/********',
      );
    });
  });

  group('a one-server link', () {
    test('describes the server from the link and keeps the link apart', () {
      final link = _read('glitch://import/${base64Text(_vless)}');

      expect(link, isA<IncomingServer>());
      final server = link as IncomingServer;
      expect(server.server.protocol, ServerProtocol.vless);
      expect(server.server.rawLink, _vless);
      expect(server.details.name, 'Amsterdam 1');
      expect(server.details.address, 'ams1.example.invalid:443');
      expect(server.server.security, 'reality');
      expect(server.details.serverName, 'sni.example.invalid');
      expect(server.details.path, '/xhttp');
      expect(server.details.fingerprint, 'chrome');
      expect(server.details.setsFingerprint, isTrue);
    });

    test('names no field the link does not set', () {
      const bare =
          'vless://00000000-0000-4000-8000-000000000000@h.example.invalid:8443'
          '?type=tcp#x';
      final server =
          _read('glitch://import/${base64Text(bare)}') as IncomingServer;

      expect(server.server.security, isNull);
      expect(server.details.serverName, isNull);
      expect(server.details.path, isNull);
      expect(server.details.fingerprint, isNull);
    });

    test('draws an IPv6 address whole', () {
      const link =
          'trojan://pw@[2001:db8::2]:8443?security=tls&sni=a.example.invalid#v6';
      final server =
          _read('glitch://import/${base64Text(link)}') as IncomingServer;

      expect(server.details.address, '[2001:db8::2]:8443');
    });

    test(
      'keeps the port on a long host and uses the address as a fallback',
      () {
        final host = [
          ...List.filled(3, 'a' * 63),
          'a' * 53,
          'invalid',
        ].join('.');
        final link = 'trojan://pw@$host:65535#%E2%80%8B';
        final server =
            _read('glitch://import/${base64Text(link)}') as IncomingServer;

        expect(server.details.address, '$host:65535');
        expect(server.details.name, server.details.address);
      },
    );

    test('cleans a name and a path an attacker wrote for the screen', () {
      final link =
          'vless://00000000-0000-4000-8000-000000000000@h.example.invalid:443'
          '?type=ws&path=${Uri.encodeQueryComponent('/a\nb\u202ec')}'
          '#${Uri.encodeComponent('Line\none\u202e')}';
      final server =
          _read('glitch://import/${base64Text(link)}') as IncomingServer;

      expect(server.details.name, 'Line one');
      expect(server.details.path, '/a bc');
    });

    test('draws a name and a host without zero-width or bidi characters', () {
      final link =
          'vless://00000000-0000-4000-8000-000000000000@h.example.invalid:443'
          '?type=tcp#${Uri.encodeComponent('Ams\u200bter\u202edam')}';
      final server =
          _read('glitch://import/${base64Text(link)}') as IncomingServer;

      expect(server.details.name, 'Amsterdam');
    });

    test('draws the address for a name that is nothing once cleaned', () {
      final link =
          'vless://00000000-0000-4000-8000-000000000000@h.example.invalid:443'
          '?type=tcp#${Uri.encodeComponent('\u200b\u202e')}';
      final server =
          _read('glitch://import/${base64Text(link)}') as IncomingServer;

      expect(server.details.name, 'h.example.invalid:443');
    });

    test('cuts a transport that is long or carries direction marks', () {
      final link =
          'vless://00000000-0000-4000-8000-000000000000@h.example.invalid:443'
          '?type=${'x' * 5000}%E2%80%AE#n';
      final server =
          _read('glitch://import/${base64Text(link)}') as IncomingServer;

      expect(
        server.details.transport!.length,
        lessThanOrEqualTo(maximumDisplayedTransport),
      );
      expect(server.details.transport, isNot(contains('\u202e')));
    });

    test('clamps a path of any length', () {
      final link =
          'vless://00000000-0000-4000-8000-000000000000@h.example.invalid:443'
          '?type=ws&path=/${'a' * 5000}#n';
      final server =
          _read('glitch://import/${base64Text(link)}') as IncomingServer;

      expect(
        server.details.path!.length,
        lessThanOrEqualTo(maximumDisplayedText),
      );
    });

    test('reads a vmess link', () {
      final link = vmessJsonLink({
        'v': '2',
        'ps': 'Vmess one',
        'add': 'v.example.invalid',
        'port': '443',
        'id': '00000000-0000-4000-8000-000000000000',
        'net': 'ws',
        'path': '/ws',
        'tls': 'tls',
        'sni': 'v.example.invalid',
        'fp': 'firefox',
      });
      final server =
          _read('glitch://import/${base64Text(link)}') as IncomingServer;

      expect(server.server.security, 'tls');
      expect(server.details.path, '/ws');
      expect(server.details.fingerprint, 'firefox');
    });

    test('does not offer a fingerprint for a protocol without one', () {
      final link =
          'ss://${base64Text('aes-128-gcm:pw')}@s.example.invalid:8388#ss';
      final server =
          _read('glitch://import/${base64Text(link)}') as IncomingServer;

      expect(server.details.setsFingerprint, isFalse);
    });

    test('keeps the payload and ordered servers for a batch', () {
      const blob =
          '$_vless\ntrojan://example-password@ams2.example.invalid:443'
          '?type=ws#Amsterdam%202';

      final link = _read('glitch://import/${base64Text(blob)}');

      final configs = link as IncomingConfigs;
      expect(configs.blob, blob);
      expect(configs.serverCount, 2);
      expect(configs.servers.map((server) => server.host), [
        'ams1.example.invalid',
        'ams2.example.invalid',
      ]);
      expect(configs.servers.last.transport, 'ws');

      final single =
          _read('glitch://import/${base64Text(blob.split('\n').last)}')
              as IncomingServer;
      expect(single.details.transport, configs.servers.last.transport);
    });
  });

  group('a routing link', () {
    test('hands its profile on as JSON', () {
      final link = _read('glitch://routing/add/${base64Text('{"Name":"x"}')}');

      expect((link as IncomingRoutingProfile).json, '{"Name":"x"}');
    });

    test('is read percent-encoded', () {
      final payload = Uri.encodeComponent(base64Text('{"Name":"y"}'));

      final link = _read('glitch://routing/add/$payload');

      expect((link as IncomingRoutingProfile).json, '{"Name":"y"}');
    });

    test('is refused for autorouting', () {
      final link = _read(
        'glitch://autorouting/https://example.invalid/profile.json',
      );

      expect(link, isA<IncomingRefused>());
    });
  });

  group('a device link', () {
    test('an invitation is read back from its link', () {
      final invitation = (
        address: InternetAddress('192.168.1.24'),
        port: 41873,
        code: 'K7QM2X',
        direction: LinkDirection.fromListener,
      );
      final link = _read(writeLinkInvitation(invitation));

      expect(link, isA<IncomingDeviceLink>());
      final read = (link as IncomingDeviceLink).invitation;
      expect(read.address.address, '192.168.1.24');
      expect(read.port, 41873);
      expect(read.code, 'K7QM2X');
      expect(read.direction, LinkDirection.fromListener);
    });

    test('a public address still reaches the client to refuse', () {
      final link = _read('glitch://link/to-listener/8.8.8.8:41873/K7QM2X');
      expect(link, isA<IncomingDeviceLink>());
    });

    test('a malformed one is refused', () {
      for (final text in [
        'glitch://link/',
        'glitch://link/to-listener/192.168.1.24:41873',
        'glitch://link/to-listener/192.168.01.24:41873/K7QM2X',
        'glitch://link/to-listener/192.168.1.24:0/K7QM2X',
        'glitch://link/to-listener/192.168.1.24:41873/K7QM2',
        'glitch://link/sideways/192.168.1.24:41873/K7QM2X',
        'glitch://link/to-listener/[::1]:41873/K7QM2X',
        'glitch-link:1:to-listener:192.168.1.24:41873:K7QM2X',
      ]) {
        expect(_read(text), isA<IncomingRefused>(), reason: text);
      }
    });

    test('is read on a worker', () async {
      final link = await readIncomingLink(
        'glitch://link/to-listener/192.168.1.24:41873/K7QM2X',
      );
      expect(link, isA<IncomingDeviceLink>());
    });
  });

  test(
    'a received config can exceed the OS link limit without losing text',
    () async {
      final config = '$_vless\n${' ' * maximumIncomingLinkLength}';
      final incoming = await readReceivedConfig(config);

      expect(
        incoming,
        isA<IncomingServer>()
            .having((server) => server.blob, 'config text', config)
            .having(
              (server) => server.details.address,
              'display address',
              'ams1.example.invalid:443',
            ),
      );
    },
  );

  group('a server share link', () {
    test('reads back as the server it was written from', () {
      final link = _read(serverShareLink(_vless));

      expect(link, isA<IncomingServer>());
      final server = link as IncomingServer;
      expect(server.server.rawLink, _vless);
      expect(server.details.address, 'ams1.example.invalid:443');
    });

    test('is written for one server only', () {
      for (final text in [
        '$_vless\n$_vless',
        'https://sub.example.invalid/token',
        'not a server',
        '',
      ]) {
        expect(() => serverShareLink(text), throwsArgumentError, reason: text);
      }
    });
  });

  group('a link with a line break', () {
    test('is refused', () {
      for (final text in [
        'glitch://link/to-listener/192.168.1.24:41873/K7QM2X\n$_vless',
        'glitch://anything\n$_vless',
        'glitch://import/\n$_vless',
        'glitch://import/$_vless\r\n$_vless',
        'glitch://add/https://sub.example.invalid/t\nhttps://b.invalid/t',
      ]) {
        expect(_read(text), isA<IncomingRefused>(), reason: text);
      }
    });
  });

  group('a refused link', () {
    test('names a crypt link as encrypted', () {
      final link = _read('glitch://crypt2/abcdef');

      expect((link as IncomingRefused).encryptedFor, 'Happ');
    });

    for (final value in [
      'happ://add/https://sub.example.invalid/t',
      'incy://import/https://sub.example.invalid/t',
      'glitchvpn://import/https://sub.example.invalid/t',
      '://import/https://sub.example.invalid/t',
      'https://sub.example.invalid/t',
      'glitch://',
      'glitch://import/',
      'glitch://import/not-a-payload',
      'glitch://import/file:///etc/passwd',
      'glitch://import/javascript:alert(1)',
      'glitch://import/https://a.invalid/ b',
      'glitch://unknown/abc',
    ]) {
      test('reads $value as refused', () {
        expect(_read(value), isA<IncomingRefused>());
      });
    }

    test('refuses a link over the length the platforms allow', () async {
      final link =
          'glitch://import/https://sub.example.invalid/${'a' * maximumIncomingLinkLength}';

      expect(await readIncomingLink(link), isA<IncomingRefused>());
      expect(_read(link), isA<IncomingRefused>());
    });

    test('reads on a worker what it can read', () async {
      final link = await readIncomingLink(
        'glitch://import/https://sub.example.invalid/t',
      );

      expect(link, isA<IncomingSubscription>());
    });
  });

  group('a server link given another fingerprint', () {
    test('replaces the link\'s own and leaves the rest as written', () {
      expect(
        linkWithFingerprint(_vless, 'firefox'),
        _vless.replaceFirst('fp=chrome&pbk=FAKEKEY', 'pbk=FAKEKEY&fp=firefox'),
      );
    });

    test('drops it for the settings', () {
      final changed = linkWithFingerprint(_vless, null);

      expect(changed, isNot(contains('fp=')));
      expect(changed, contains('pbk=FAKEKEY#Amsterdam%201'));
    });

    test('adds one to a link that had none, keeping the fragment', () {
      const bare = 'trojan://pw@h.example.invalid:443#n%20m';

      expect(
        linkWithFingerprint(bare, 'chrome'),
        'trojan://pw@h.example.invalid:443?fp=chrome#n%20m',
      );
    });

    test('leaves a name that contains fp= alone', () {
      const link = 'trojan://pw@h.example.invalid:443?security=tls#fp=x';

      expect(linkWithFingerprint(link, null), link);
    });

    test('edits the fingerprint of vmess JSON', () {
      final link =
          '${vmessJsonLink({'v': '2', 'add': 'v.example.invalid', 'port': '443', 'id': '00000000-0000-4000-8000-000000000000', 'fp': 'firefox'})}#n';

      Map<String, Object?> fieldsOf(String edited) =>
          jsonDecode(
                utf8.decode(
                  base64Decode(edited.substring(8, edited.indexOf('#'))),
                ),
              )
              as Map<String, Object?>;

      final changed = linkWithFingerprint(link, 'safari');
      expect(fieldsOf(changed)['fp'], 'safari');
      expect(fieldsOf(changed)['add'], 'v.example.invalid');
      expect(changed, endsWith('#n'));
      expect(fieldsOf(linkWithFingerprint(link, null)), isNot(contains('fp')));
    });
  });

  group('text a QR code carried', () {
    test('a server link opens its confirmation as an import does', () {
      expect(
        scannedImportFrom(
          'vless://00000000-0000-4000-8000-000000000000@a.example.invalid:443#A',
        ),
        isA<IncomingServer>(),
      );
    });

    test('a subscription address is a subscription', () {
      expect(
        scannedImportFrom('https://sub.example.invalid/token'),
        isA<IncomingSubscription>(),
      );
    });

    test('text that is none of these is refused', () {
      expect(scannedImportFrom('hello'), isA<IncomingRefused>());
      expect(scannedImportFrom('   '), isA<IncomingRefused>());
    });

    test('a link in the own scheme is not read as a device link', () {
      expect(
        scannedImportFrom(
          'glitch://link/to-listener/192.168.1.24:41873/K7QM2X',
        ),
        isNot(isA<IncomingDeviceLink>()),
      );
    });
  });
}
