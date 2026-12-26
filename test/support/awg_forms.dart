// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

/// Every form a person is given an AmneziaWG config in, written from the `.conf`
/// of `awg-quick`.
final awgForms = <String, String Function(String conf)>{
  'a .conf': (conf) => conf,
  'a .conf with [Device]': _deviceConf,
  'an awg:// link of one': (conf) => _awgLink(_deviceConf(conf)),
  'an awg:// link': _awgLink,
  'an AmneziaVPN key': _amneziaVpnKey,
  'an INCY link': _incyLink,
  'a Clash document': _clashDocument,
};

/// The AmneziaWG lines of [conf], by their keys.
Map<String, String> awgTuning(String conf) => {
  for (final MapEntry(:key, :value) in _section(conf, 'Interface').entries)
    if (!const {'PrivateKey', 'Address', 'DNS', 'MTU'}.contains(key))
      key: value,
};

/// [conf] with [value] as its only [key], in the section that has it already or
/// in `[Interface]`.
String withAwgLine(String conf, String key, String value) {
  final line = RegExp('^$key = .*', multiLine: true);
  return line.hasMatch(conf)
      ? conf.replaceFirst(line, '$key = $value')
      : conf.replaceFirst('[Interface]', '[Interface]\n$key = $value');
}

/// The tuning of [conf] on the server that gave out [other], with its keys.
String pointedAt(String other, String conf) {
  final interface = _section(other, 'Interface');
  final peer = _section(other, 'Peer');
  return {
    'PrivateKey': interface['PrivateKey']!,
    'PublicKey': peer['PublicKey']!,
    'Endpoint': peer['Endpoint']!,
  }.entries.fold(conf, (text, e) => withAwgLine(text, e.key, e.value));
}

/// A plain WireGuard [conf] in Xray's own JSON.
String xrayWireGuard(String conf) {
  final interface = _section(conf, 'Interface');
  final peer = _section(conf, 'Peer');
  final outbound = {
    'tag': 'proxy',
    'protocol': 'wireguard',
    'settings': {
      'secretKey': interface['PrivateKey'],
      'address': [interface['Address']],
      'mtu': int.parse(interface['MTU']!),
      'peers': [
        {'publicKey': peer['PublicKey'], 'endpoint': peer['Endpoint']},
      ],
    },
  };
  return jsonEncode({
    'remarks': 'Made up',
    'outbounds': [outbound],
  });
}

Map<String, String> _section(String conf, String name) {
  final lines = conf.split('\n').skipWhile((line) => line != '[$name]');
  return {
    for (final line in lines.skip(1).takeWhile((line) => !line.startsWith('[')))
      if (line.split(' = ') case [final key, final value]) key: value,
  };
}

String _encoded(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

/// AmneziaVPN's export: JSON in the frame of Qt's `qCompress`.
String _amneziaVpnKey(String conf) {
  final export = utf8.encode(
    jsonEncode({
      'description': 'Made up',
      'defaultContainer': 'amnezia-awg2',
      'containers': [
        {
          'container': 'amnezia-awg2',
          'awg': {
            'last_config': jsonEncode({'config': conf}),
          },
        },
      ],
    }),
  );
  final size = ByteData(4)..setUint32(0, export.length);
  final frame = [...size.buffer.asUint8List(), ...zlib.encode(export)];
  return 'vpn://${_encoded(frame)}';
}

String _awgLink(String conf) => 'awg://${_encoded(utf8.encode(conf))}';

String _incyLink(String conf) =>
    'amneziawg://${_encoded(utf8.encode(_deviceConf(conf)))}';

/// The tuning in a section of its own, as AmneziaWG's documentation writes it.
String _deviceConf(String conf) {
  final tuning = awgTuning(conf).entries.map((e) => '${e.key} = ${e.value}\n');
  final rest = tuning.fold(conf, (text, line) => text.replaceFirst(line, ''));
  return '[Device]\n${tuning.join()}\n$rest';
}

String _clashDocument(String conf) {
  final interface = _section(conf, 'Interface');
  final peer = _section(conf, 'Peer');
  final endpoint = peer['Endpoint']!.split(':');
  final tuning = awgTuning(conf);
  final proxy = {
    'name': 'Made up',
    'type': 'wireguard',
    'server': endpoint.first,
    'port': int.parse(endpoint.last),
    'ip': interface['Address'],
    'mtu': int.parse(interface['MTU']!),
    'private-key': interface['PrivateKey'],
    'public-key': peer['PublicKey'],
    'udp': true,
    'amnezia-wg-option': {
      if (tuning.containsKey('RekeyTimeout')) 'version': 3,
      for (final MapEntry(:key, :value) in tuning.entries)
        _hyphenated(key): switch (value) {
          'true' || 'false' => value == 'true',
          _ => int.tryParse(value) ?? value,
        },
    },
  };
  return 'proxies: [${jsonEncode(proxy)}]';
}

String _hyphenated(String key) =>
    key
        .replaceAllMapped(RegExp('(?<!^)[A-Z]'), (letter) => '-${letter[0]}')
        .toLowerCase();
