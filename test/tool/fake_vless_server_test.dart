// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fake_provider/vless_server.dart';

/// Asks [host] for its page the way a VLESS client does and answers
/// with all that came back.
Future<String> _open(FakeVlessServer server, String host) async {
  final link = Uri.parse(server.link);
  final userId = link.userInfo.replaceAll('-', '');
  final client = await Socket.connect(link.host, link.port);
  client.add([
    0,
    for (var i = 0; i < 32; i += 2)
      int.parse(userId.substring(i, i + 2), radix: 16),
    0,
    1,
    0,
    80,
    2,
    host.length,
    ...ascii.encode(host),
    ...ascii.encode(
      'GET / HTTP/1.1\r\nHost: $host\r\nConnection: close\r\n\r\n',
    ),
  ]);
  final answer = await client.fold(
    BytesBuilder(),
    (all, chunk) => all..add(chunk),
  );
  client.destroy();
  final bytes = answer.takeBytes();
  if (bytes.isEmpty) return '';
  expect(bytes.take(2), [0, 0]);
  return ascii.decode(bytes.sublist(2));
}

void main() {
  group('FakeVlessServer', () {
    test('serves its own site to a VLESS client and records the ask', () async {
      final server = await FakeVlessServer.start(name: 'Harbor 01');
      addTearDown(server.close);

      final answer = await _open(server, 'a-site.$sitesBehindServer');

      expect(answer, startsWith('HTTP/1.1 200'));
      expect(answer, endsWith('\r\n\r\nthrough Harbor 01'));
      expect(server.asked, ['a-site.$sitesBehindServer:80']);
    });

    test('closes a connection to any other place', () async {
      final server = await FakeVlessServer.start(name: 'Harbor 01');
      addTearDown(server.close);

      expect(await _open(server, 'example.com'), isEmpty);
      expect(server.asked, ['example.com:80']);
    });

    test('shuts a client with another id out', () async {
      final server = await FakeVlessServer.start(name: 'Harbor 01');
      addTearDown(server.close);
      final client = await Socket.connect(
        InternetAddress.loopbackIPv4,
        Uri.parse(server.link).port,
      );
      client.add(Uint8List(64));

      expect(await client.isEmpty, isTrue);
      expect(server.asked, isEmpty);
    });
  });
}
