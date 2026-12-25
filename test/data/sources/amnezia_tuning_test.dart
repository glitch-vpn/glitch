// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/net/device_link/config_transfer.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/sources/subscription_body.dart';

import '../../support/awg_forms.dart';
import '../../support/fixtures.dart';

/// Every key of AmneziaWG from 1.0 to 3.1. No one version takes them all: which
/// go together is the core's to say, and it can only say it of what it is given.
final _conf = '''
[Interface]
PrivateKey = $wireguardPrivateKey
Address = 10.24.0.2/32
MTU = 1380
Jc = 4
Jmin = 40
Jmax = 70
S1 = 15
S2 = 18
S3 = 20
S4 = 23
H1 = 100000-200000
H2 = 300000-400000
H3 = 500000-600000
H4 = 1148004
I1 = <b 0xc0ff01><r 16>
I2 = <b 0xc0ff02><t>
I3 = <b 0xc0ff03><rc 8>
I4 = <b 0xc0ff04><rd 8>
I5 = <b 0xc0ff05>
J1 = <b 0xc0fe01><r 16>
J2 = <b 0xc0fe02>
J3 = <b 0xc0fe03>
Itime = 60
HeaderProtectionKey = $wireguardPublicKey
ContentPaddingAddition = 8-32
RekeyAfterTime = 100-140
RekeyTimeout = 4-6
RejectAfterTime = 170-200
KeepaliveTimeout = 8-12
MaxHandshakeAttempts = 15-20
RandomTrailers = true
DisableCookies = true

[Peer]
PublicKey = $wireguardPublicKey
AllowedIPs = 0.0.0.0/0
Endpoint = 192.0.2.7:51820
''';

/// The parameters of WireSock's documentation, hidden behind its prefix and not.
final _wireSockConf = '''
[Interface]
PrivateKey = $wireguardPrivateKey
Address = 10.24.0.2/32
DNS = 192.0.2.1
PostUp = cmd /c echo S5 = connected
Jc = 4
Jmin = 8
Jmax = 80
Jd = 0
Id = made-up.example
Ip = quic
Ib = chrome
BypassLanTraffic = true
#@ws:ScriptExecTimeout = 10
@ws:VirtualAdapterMode = true
# S5 = 3

[Peer]
PublicKey = $wireguardPublicKey
AllowedIPs = 0.0.0.0/0, ::/0
Endpoint = 192.0.2.8:51820
AllowedApps = chrome, C:\\Program Files
DisallowedApps = msoffice
DisallowedIPs = 192.168.1.0/24
Socks5Proxy = 192.0.2.10:1080
#@ws:Socks5ProxyAllTraffic = true
''';

/// The configuration a stored server holds.
String _iniOf(String stored) {
  if (!stored.startsWith('awg://')) return stored;
  final payload = stored.replaceFirst('awg://', '').split('#').first;
  return utf8.decode(base64.decode(base64.normalize(payload)));
}

Map<String, String> _readByCore(String stored) => awgTuning(_iniOf(stored));

String _plain(String host, [String tuning = '']) => '''
[Interface]
PrivateKey = $wireguardPrivateKey
Address = 10.24.0.2/32
$tuning
[Peer]
PublicKey = $wireguardPublicKey
AllowedIPs = 0.0.0.0/0
Endpoint = $host:51820
''';

void main() {
  for (final MapEntry(key: form, value: written) in awgForms.entries) {
    test('$form keeps every AmneziaWG key and its value', () {
      final blob = parseConfigBlob(written(_conf));
      expect(blob.failures, isEmpty);
      final server = blob.servers.single;
      expect(server.protocol, ServerProtocol.amneziaWg);
      expect(_readByCore(server.rawLink), awgTuning(_conf));
      expect(_iniOf(server.rawLink), isNot(contains('[Device]')));
      final again = parseConfigBlob(server.rawLink).servers.single;
      expect(again.rawLink, server.rawLink);
    });

    test('$form is not supported with a key of a newer version', () {
      final newer = _conf.replaceFirst('Jc = 4', 'S5 = 3\nJc = 4');
      final blob = parseConfigBlob(written(newer));
      expect(blob.servers, isEmpty);
      if (form == 'a Clash document') {
        expect(blob.failures, hasLength(1));
      } else {
        expect(blob.failures.single, isA<UnsupportedServer>());
      }
    });
  }

  final device = awgForms['a .conf with [Device]']!(_conf);

  test('a config with [Device] keeps its keys among the links of a list', () {
    const link = 'trojan://made-up@192.0.2.9:443#Harbor';
    final body = parseSubscriptionBody(
      '$link\n$device\n$device\n$_conf\n$link',
    );
    expect(body.failures, isEmpty);
    expect(body.servers.map((server) => server.name), [
      'Harbor',
      for (var config = 0; config < 3; config++) '192.0.2.7:51820',
      'Harbor',
    ]);
    for (final server in body.servers.sublist(1, 4)) {
      expect(_readByCore(server.rawLink), awgTuning(_conf));
    }
  });

  test('a file and a config from another device keep the keys of [Device]', () {
    final sent = readConfigTransfer(
      writeConfigTransfer(device, serverName: 'Harbor'),
    );
    final server =
        parseConfigBlob(
          sent.config,
          wireguardConfigName: sent.wireguardConfigName,
        ).servers.single;
    expect(server.name, 'Harbor');
    expect(_readByCore(server.rawLink), awgTuning(_conf));
  });

  test("a WireSock file is read with its own keys passed over", () {
    final blob = parseConfigBlob(_wireSockConf);
    expect(blob.failures, isEmpty);
    final tuning = _readByCore(blob.servers.single.rawLink);
    expect(tuning, containsPair('Jc', '4'));
  });

  test('a subscription keeps a WireSock file beside a newer AmneziaWG', () {
    final newer = _conf.replaceFirst('Endpoint', 'H5 = 9\nEndpoint');
    const link = 'trojan://made-up@192.0.2.9:443#Harbor';
    final body = parseSubscriptionBody('$_wireSockConf\n$newer\n$link');
    expect(body.servers.map((server) => server.host), [
      '192.0.2.8',
      '192.0.2.9',
    ]);
    expect(body.failures.single, isA<UnsupportedServer>());
  });

  test('each config of a list keeps the [Device] after it', () {
    const link = 'trojan://made-up@192.0.2.9:443#Harbor';
    final tuningOf = {
      for (final host in [11, 12, 13]) '192.0.2.$host': '$host',
    };
    final configs = [
      for (final MapEntry(key: host, value: jc) in tuningOf.entries)
        '${_plain(host)}\n[Device]\nJc = $jc\n',
    ];
    final body = parseSubscriptionBody('$link\n${configs.join('\n')}\n$link');
    expect(body.failures, isEmpty);
    expect({
      for (final server in body.servers.sublist(1, 4))
        server.host: _readByCore(server.rawLink)['Jc'],
    }, tuningOf);
  });

  test('[Device] wins over [Interface] only where it has a value', () {
    final config =
        '[Device]\r\nJc = 9\r\nJmin =\r\n# Jmax = 90\r\n\r\n'
        '${_plain('192.0.2.7', 'Jc = 4\nJmin = 40\n').replaceAll('\n', '\r\n')}';
    final stored = parseConfigBlob(config).servers.single.rawLink;
    expect(
      stored.replaceAll('\r\n', '\n'),
      '''
# Jmax = 90
[Interface]
Jc = 9
PrivateKey = $wireguardPrivateKey
Address = 10.24.0.2/32
Jmin = 40

[Peer]
PublicKey = $wireguardPublicKey
AllowedIPs = 0.0.0.0/0
Endpoint = 192.0.2.7:51820'''.trim(),
    );
    expect(stored.replaceAll('\r\n', ''), isNot(contains('\n')));
  });

  for (final unset in ['S5 = 0', 'S5 =', 'I6 =']) {
    test('a config is read where "$unset" sets nothing', () {
      final config = _plain('192.0.2.7', 'Jc = 4\n$unset\n');
      for (final form in ['a .conf', 'an awg:// link']) {
        expect(parseConfigBlob(awgForms[form]!(config)).failures, isEmpty);
      }
      final inDevice = '[Device]\nJc = 4\n$unset\n\n${_plain('192.0.2.7')}';
      expect(parseConfigBlob(inDevice).failures, isEmpty);
    });
  }
}
