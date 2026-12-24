// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/l10n/failure_text.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch/core/utils/picked_text_file.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/data/sources/link_label.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/server_share_link.dart';
import 'package:glitch/data/sources/subscription_body.dart';

import '../../support/fixtures.dart';

final _config = '''
[Interface]
PrivateKey = $wireguardPrivateKey
Address = 10.24.0.2/32
MTU = 1380
Jc = 4
Jmin = 40
Jmax = 70
S1 = 86
S2 = 574
H1 = 1234567890

[Peer]
PublicKey = $wireguardPublicKey
AllowedIPs = 0.0.0.0/0, ::/0
Endpoint = awg.example.invalid:51820
PersistentKeepalive = 25''';

const _flag = '\u{1F1E9}\u{1F1EA}';

String _encoded(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

String _compressedKey(String text, {int? declaredSize}) {
  final bytes = utf8.encode(text);
  final header = ByteData(4)..setUint32(0, declaredSize ?? bytes.length);
  return 'vpn://${_encoded([...header.buffer.asUint8List(), ...zlib.encode(bytes)])}';
}

Map<String, Object> _container(String name, String protocol, String config) => {
  'container': name,
  protocol: {
    'last_config': jsonEncode({'config': config}),
  },
};

final _panelKey =
    'vpn://${_encoded(utf8.encode(_config.replaceFirst('[Peer]', '# $_flag Berlin\n[Peer]')))}';
final _incyKey =
    'amneziawg://${_encoded(utf8.encode(_config))}#${Uri.encodeComponent('$_flag Berlin')}';
final _exportKey = _compressedKey(
  jsonEncode({
    'description': '$_flag Berlin',
    'hostName': 'unused.example.invalid',
    'defaultContainer': 'amnezia-awg2',
    'containers': [_container('amnezia-awg2', 'awg', _config)],
  }),
);
final _exportBytes = base64Url.decode(
  base64Url.normalize(_exportKey.substring(6)),
);

void main() {
  test(
    'a pasted full-access key gives only the fact in every language',
    () async {
      final key = _compressedKey(
        jsonEncode({
          'hostName': 'admin.test',
          'userName': 'root',
          'password': 'made-up',
          'port': 22,
          'containers': [_container('amnezia-awg', 'awg', _config)],
        }),
      );
      expect(pastedLinkFrom(key), isA<ImportedConfigs>());
      final blob = parseConfigBlob(key);
      expect(blob.servers, isEmpty);
      for (final (locale, message) in [
        (AppLocale.en, 'AmneziaVPN key with full access'),
        (AppLocale.ru, 'Ключ AmneziaVPN с полным доступом'),
        (AppLocale.de, 'AmneziaVPN-Schlüssel mit Vollzugriff'),
        (AppLocale.es, 'Clave de AmneziaVPN con acceso completo'),
        (AppLocale.zh, '具有完全访问权限的 AmneziaVPN 密钥'),
        (AppLocale.tr, 'Tam erişimli AmneziaVPN anahtarı'),
      ]) {
        expect(configRejectionLines(blob.failures, await locale.build()), [
          message,
        ]);
      }
    },
  );
  test('each writer imports and shares with the awg name and country', () {
    for (final key in [_exportKey, _panelKey, _incyKey]) {
      final blob = parseConfigBlob(key);
      expect(blob.failures, isEmpty);
      final server = blob.servers.single;
      expect(server.protocol, ServerProtocol.amneziaWg);
      expect(server.host, 'awg.example.invalid');
      expect(server.port, 51820);
      expect(server.name, 'Berlin');
      expect(server.countryCode, 'de');
      expect(server.rawLink, startsWith('awg://'));
      final shared = incomingLinkFrom(serverShareLink(server.rawLink));
      expect(shared, isA<IncomingServer>());
      expect((shared as IncomingServer).server.countryCode, 'de');
      expect(shared.server.name, 'Berlin');
    }
  });

  test('an export keeps both tunnel configs and counts other containers', () {
    final wireguard = _config
        .replaceFirst(RegExp(r'Jc = 4[\s\S]*?(?=\[Peer\])'), '')
        .replaceFirst('awg.example.invalid', 'wg.example.invalid');
    final key = _compressedKey(
      jsonEncode({
        'description': 'Berlin',
        'defaultContainer': 'amnezia-awg',
        'containers': [
          for (final protocol in ['openvpn', 'openvpn-cloak', 'xray', 'ssxray'])
            _container('amnezia-$protocol', protocol, 'unsupported'),
          _container('amnezia-wireguard', 'wireguard', wireguard),
          _container('amnezia-awg', 'awg', _config),
        ],
      }),
    );
    final body = parseSubscriptionBody(key);
    expect(body.servers.map((server) => server.protocol), [
      ServerProtocol.amneziaWg,
      ServerProtocol.wireguard,
    ]);
    expect(
      body.servers.every((server) => server.rawLink.startsWith('awg://')),
      isTrue,
    );
    expect(body.failures, everyElement(isA<UnsupportedServer>()));
    expect(unreadServerKinds(body), hasLength(4));
    expect(scannedImportFrom(key), isA<IncomingConfigs>());
  });

  test('INCY device tuning is present in the stored Interface settings', () {
    final config = _config.replaceFirst(
      RegExp(r'Jc = 4[\s\S]*?(?=\[Peer\])'),
      '',
    );
    final payload = _encoded(utf8.encode('[Device]\nJc = 4\n\n$config'));
    final server = parsedServer('amneziawg://$payload#INCY');
    expect(server.protocol, ServerProtocol.amneziaWg);
    expect(parsedServer(server.rawLink).protocol, ServerProtocol.amneziaWg);
  });

  test('a 3x-ui remark changes the link name without changing its config', () {
    final renamed = _config.replaceFirst('[Peer]', '# Renamed\n[Peer]');
    final original = parsedServer(_panelKey);
    final updated = parsedServer('vpn://${_encoded(utf8.encode(renamed))}');
    expect(updated.name, 'Renamed');
    expect(linkWithoutName(updated.rawLink), linkWithoutName(original.rawLink));
  });

  test('commented-out settings never supply the name above a peer', () {
    for (final setting in [
      'PresharedKey = $wireguardPublicKey',
      ' PrivateKey=$wireguardPrivateKey',
      ' # PresharedKey = $wireguardPublicKey',
      ' MTU = 1380',
    ]) {
      final config = _config.replaceFirst('[Peer]', '#$setting\n[Peer]');
      final server = parsedServer('vpn://${_encoded(utf8.encode(config))}');
      expect(server.name, 'awg.example.invalid:51820');
      expect(Uri.parse(server.rawLink).hasFragment, isFalse);
    }
  });

  test('a malformed client config leaves another container importable', () {
    final key = _compressedKey(
      jsonEncode({
        'description': 'Berlin',
        'defaultContainer': 'amnezia-awg',
        'containers': [
          {
            'container': 'amnezia-awg',
            'awg': {'last_config': '{"nested":${'[' * 40}0${']' * 40}}'},
          },
          _container('amnezia-awg2', 'awg', _config),
        ],
      }),
    );
    final blob = parseConfigBlob('$key#Renamed');
    expect(blob.failures.single, isA<MalformedLink>());
    expect(blob.servers.single.name, 'Renamed');
    expect(parsedServer(key).name, 'Berlin');
  });

  test('an Amnezia service key counts as unsupported without exposing it', () {
    final key = _compressedKey(
      jsonEncode({
        'config_version': 2,
        'api_config': {
          'service_type': 'amnezia-premium',
          'api_key': 'synthetic-service-key',
        },
      }),
    );
    final failure = parseConfigBlob(key).failures.single;
    expect(failure, isA<UnsupportedServer>());
    expect(failure.entry, 'vpn://\u2026');
    expect(pastedLinkFrom(key), isA<ImportedConfigs>());
  });

  test(
    'malformed, oversized and deeply nested keys leave the next line readable',
    () {
      final invalidKeys = [
        'vpn://not-base64!',
        'vpn://${'A' * maximumLinkLength}',
        _compressedKey('{}', declaredSize: 0xffffffff),
        _compressedKey('a' * (2 * 1024 * 1024), declaredSize: 16),
        _compressedKey('{}', declaredSize: 8),
        _compressedKey('{"nested":${'[' * 10000}0${']' * 10000}}'),
        'vpn://${_encoded(_exportBytes.sublist(0, _exportBytes.length - 4))}',
      ];
      for (final invalid in invalidKeys) {
        final body = parseSubscriptionBody('$invalid\n$_incyKey');
        expect(body.failures.single, isA<MalformedLink>());
        expect(body.servers.single.name, 'Berlin');
      }
    },
  );

  test('plain and base64 subscription lists need no provider signature', () {
    final links = '$_exportKey\n$_panelKey\n$_incyKey';
    for (final body in [links, _encoded(utf8.encode(links))]) {
      final parsed = withoutSignedOnlyServers(parseSubscriptionBody(body));
      expect(parsed.failures, isEmpty);
      expect(parsed.servers, hasLength(3));
      final signed = '#profile-title: Berlin\n$links';
      final signedBody = body == links ? signed : _encoded(utf8.encode(signed));
      expect(parseSubscriptionBody(signedBody).servers, hasLength(3));
      expect(parseSubscriptionBody(signedBody).metadata.title, 'Berlin');
    }
  });

  test('the same import limits the combined inflation of many exports', () {
    final key = _compressedKey(
      jsonEncode({
        'ignored': 'a' * 1024 * 1000,
        'containers': [_container('amnezia-awg2', 'awg', _config)],
      }),
    );
    final links = [...List.filled(9, key), _incyKey].join('\n');
    final body = parseSubscriptionBody(links);
    expect(body.failures.single, isA<MalformedLink>());
    expect(body.servers, hasLength(9));
    expect(body.servers.last.name, 'Berlin');
  });

  test(
    'paste, QR, file, deep link and TV read the same server links',
    () async {
      final links = '$_exportKey\n$_panelKey\n$_incyKey';
      expect(pastedLinkFrom(links), isA<ImportedConfigs>());
      expect(await readScannedImport(_incyKey), isA<IncomingServer>());
      expect(textTypeGroup.extensions, contains('vpn'));
      expect(
        (await readConfigBlob(links, wireguardConfigName: 'file.vpn'))?.servers,
        hasLength(3),
      );
      expect(
        incomingLinkFrom('glitch://import/${_encoded(utf8.encode(links))}'),
        isA<IncomingConfigs>(),
      );
      expect(await readReceivedConfig(links), isA<IncomingConfigs>());
    },
  );
}
