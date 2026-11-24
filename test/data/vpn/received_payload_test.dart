// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/vpn/diagnostics.dart';
import 'package:glitch_vpn/data/vpn/received_payload.dart';

import '../../support/diagnostics_run.dart';

const _logs =
    '2026-11-13T09:30:05.000Z info core: started\n'
    '2026-11-13T09:30:06.000Z error xray: handshake failed';

const _connections =
    '2026-11-13T09:30:05.000Z opened xray tcp example.org:443 (socks) '
    '-> <server> [Proxy]\n'
    '2026-11-13T09:30:06.000Z closed xray udp <host>:53 (tun) -> direct';

Uint8List _bytes(String text) => Uint8List.fromList(utf8.encode(text));

void main() {
  group('a report', () {
    test('reads back as the run it was written from', () async {
      final run = sampleMixedRun();
      final bytes = sampleReport(run).bytes;

      final payload = await readReceivedBytes(bytes);

      expect(payload, isA<ReceivedReport>());
      final received = payload! as ReceivedReport;
      expect(received.run.servers, hasLength(run.servers.length));
      expect(received.run.servers.whereType<ServerAnswered>(), hasLength(10));
      expect(received.run.servers.whereType<ServerFailed>(), hasLength(2));
      expect(
        received.run.servers.whereType<ServerWaiting>(),
        hasLength(run.servers.length - 12),
      );
      expect(received.report.bytes, bytes);
      expect(
        received.report.fileName,
        'glitch-vpn-diagnostics-20261113-093005.json',
      );
    });

    test('keeps a run stopped part-way', () async {
      final payload = await readReceivedBytes(
        sampleReport(sampleRun(count: 4, checked: 2, stopped: true)).bytes,
      );

      expect((payload! as ReceivedReport).run.stopped, isTrue);
    });

    test('is refused when a server is not an object', () {
      final json = _reportJson()..['servers'] = ['x'];

      expect(readReceivedText(jsonEncode(json)), isNull);
    });

    test('is refused when the format is another', () {
      final json = _reportJson()..['format'] = 'something-else';

      expect(readReceivedText(jsonEncode(json)), isNull);
    });

    test('is refused when a failure names a kind that does not exist', () {
      final json = _reportJson();
      final servers = json['servers']! as List<Object?>;
      servers.add({
        'name': 'x',
        'protocol': 'vless',
        'host': 'h',
        'port': 1,
        'status': 'failed',
        'connect': {
          'failure': {'kind': 'exploded'},
        },
      });

      expect(readReceivedText(jsonEncode(json)), isNull);
    });

    test('is refused when a port is not a number', () {
      final json = _reportJson();
      (json['servers']! as List<Object?>).add({
        'name': 'x',
        'protocol': 'vless',
        'host': 'h',
        'port': '443',
        'status': 'notChecked',
      });

      expect(readReceivedText(jsonEncode(json)), isNull);
    });
  });

  group('text', () {
    test('of log lines is the logs', () {
      expect(readReceivedText(_logs), isA<ReceivedLogs>());
      expect((readReceivedText(_logs)! as ReceivedLogs).text, _logs);
    });

    test('of connection rows is the connections', () {
      expect(readReceivedText(_connections), isA<ReceivedConnections>());
    });

    test('of both kinds mixed is refused', () {
      expect(readReceivedText('$_logs\n$_connections'), isNull);
    });

    test('that is empty is refused', () {
      expect(readReceivedText(''), isNull);
    });

    test('that is prose is refused', () {
      expect(readReceivedText('hello there'), isNull);
    });

    test('with a bidi override in a line is refused', () {
      expect(readReceivedText('$_logs\u202e'), isNull);
    });

    test('with a control character is refused', () {
      expect(readReceivedText('$_logs\u0007'), isNull);
    });
  });

  test('bytes that are not UTF-8 are refused', () async {
    expect(await readReceivedBytes(Uint8List.fromList([0xff, 0xfe])), isNull);
  });

  test('a document nested past what is readable is refused', () async {
    final nested = '${'[' * 200000}${']' * 200000}';

    expect(await readReceivedBytes(_bytes(nested)), isNull);
  });
}

Map<String, Object?> _reportJson() =>
    jsonDecode(utf8.decode(sampleReport(sampleRun(count: 2)).bytes))
        as Map<String, Object?>;
