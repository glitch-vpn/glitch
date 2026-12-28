// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/fake_provider/vless_server.dart';
import '../support/localhost_certificate.dart';

/// Asks [host] for its page the way a VLESS client does.
Future<Socket> _ask(
  FakeVlessServer server,
  String host, {
  int port = 80,
  String path = '/',
}) async {
  final link = Uri.parse(server.link);
  final userId = link.userInfo.replaceAll('-', '');
  final client =
      link.queryParameters['security'] == 'tls'
          ? await SecureSocket.connect(
            link.host,
            link.port,
            context:
                SecurityContext()..setTrustedCertificatesBytes(
                  utf8.encode(localhostCertificate),
                ),
          )
          : await Socket.connect(link.host, link.port);
  client.add([
    0,
    for (var i = 0; i < 32; i += 2)
      int.parse(userId.substring(i, i + 2), radix: 16),
    0,
    1,
    port >> 8,
    port & 0xff,
    2,
    host.length,
    ...ascii.encode(host),
    ...ascii.encode(
      'GET $path HTTP/1.1\r\nHost: $host\r\nConnection: close\r\n\r\n',
    ),
  ]);
  return client;
}

/// All that came back for [host]'s page.
Future<String> _open(
  FakeVlessServer server,
  String host, {
  int port = 80,
}) async {
  final client = await _ask(server, host, port: port);
  final answer = await client.fold(
    BytesBuilder(),
    (all, chunk) => all..add(chunk),
  );
  client.destroy();
  final bytes = answer.takeBytes();
  if (bytes.isEmpty) return '';
  expect(bytes.take(2), [0, 0]);
  return utf8.decode(bytes.sublist(2));
}

void main() {
  group('FakeVlessServer', () {
    test('serves its own site to a VLESS client and records the ask', () async {
      final server = await FakeVlessServer.start(name: 'Harbor 01');
      addTearDown(server.close);

      final answer = await _open(server, siteBehindServer);

      expect(answer, startsWith('HTTP/1.1 200'));
      expect(answer, endsWith('\r\n\r\n${server.page}'));
      expect(server.page, startsWith('Harbor 01, '));
      expect(server.page, endsWith(' gave $siteBehindServer:80'));
      expect(server.asked, ['$siteBehindServer:80']);
    });

    test('gives a page of its own beside a server of the same name', () async {
      final server = await FakeVlessServer.start(name: 'Harbor 01');
      addTearDown(server.close);
      final namesake = await FakeVlessServer.start(name: 'Harbor 01');
      addTearDown(namesake.close);

      expect(namesake.page, isNot(server.page));
    });

    test('counts the bytes of a name outside ASCII, not its letters', () async {
      final server = await FakeVlessServer.start(name: 'Café');
      addTearDown(server.close);

      final [head, body] = (await _open(
        server,
        siteBehindServer,
      )).split('\r\n\r\n');

      expect(body, server.page);
      expect(head, contains('Content-Length: ${utf8.encode(body).length}\r\n'));
    });

    test('hands out the list behind it over TLS, and only a slow server never '
        'ends it', () async {
      final server = await FakeVlessServer.start(
        name: 'Kestrel 02',
        certificate: (
          context: localhostServerContext(),
          pem: localhostCertificate,
        ),
      );
      addTearDown(server.close);
      server.subscription = server.link;

      expect(
        server.link,
        matches(RegExp(r'security=tls&sni=localhost&pcs=[0-9a-f]{64}#')),
      );
      for (final host in [providerBehindServer, slowProviderBehindServer]) {
        expect(await _open(server, host), endsWith('\r\n\r\n${server.link}'));
      }

      server.isSlow = true;
      expect(
        await _open(server, providerBehindServer),
        endsWith('\r\n\r\n${server.link}'),
      );
      final client = await _ask(server, slowProviderBehindServer);
      addTearDown(client.destroy);
      var received = '';
      await for (final part in client) {
        received += latin1.decode(part);
        if ('# more'.allMatches(received).length == 3) break;
      }
      expect(received, contains('${server.link}\n# more to come\n'));
    });

    test('keeps a page asked for at /stay going', () async {
      final server = await FakeVlessServer.start(name: 'Harbor 01');
      addTearDown(server.close);
      final client = await _ask(server, siteBehindServer, path: '/stay');
      addTearDown(client.destroy);

      var received = '';
      await for (final part in client) {
        received += ascii.decode(part);
        if (received.endsWith('...')) break;
      }
      expect(received, contains(server.page));
    });

    test('answers the ping address with no page', () async {
      final server = await FakeVlessServer.start(name: 'Harbor 01');
      addTearDown(server.close);

      final answer = await _open(server, pingBehindServer);

      expect(answer, startsWith('HTTP/1.1 204'));
      expect(answer, endsWith('\r\n\r\n'));
    });

    test('closes a connection to any other place', () async {
      final server = await FakeVlessServer.start(name: 'Harbor 01');
      addTearDown(server.close);

      expect(await _open(server, 'example.com'), isEmpty);
      expect(await _open(server, 'not$siteBehindServer'), isEmpty);
      expect(await _open(server, siteBehindServer, port: 81), isEmpty);
      expect(server.asked, [
        'example.com:80',
        'not$siteBehindServer:80',
        '$siteBehindServer:81',
      ]);
    });

    test('is silent while it does not answer, and answers after', () async {
      final server = await FakeVlessServer.start(name: 'Harbor 01');
      addTearDown(server.close);

      server.answers = false;
      final unanswered = _open(
        server,
        siteBehindServer,
      ).timeout(const Duration(milliseconds: 300));
      await expectLater(unanswered, throwsA(isA<TimeoutException>()));
      server.answers = true;
      final answer = await _open(server, siteBehindServer);

      expect(answer, endsWith(server.page));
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
