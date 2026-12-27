// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/utils/untrusted_input.dart'
    show holdsUnsafeCharacter, maximumDisplayedText, maximumDocumentLine;
import 'package:glitch/data/net/device_link/link_envelope.dart';
import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/data/vpn/received_document.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

import '../../support/diagnostics_run.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';

const _logs =
    '2026-11-13T09:30:05.000Z info core: started\n'
    '2026-11-13T09:30:06.000Z error xray: handshake failed';

const _connections =
    '2026-11-13T09:30:05.000Z opened xray tcp example.org:443 (socks) '
    '-> <server> [Proxy]\n'
    '2026-11-13T09:30:06.000Z closed xray udp <host>:53 (tun) -> direct';

Uint8List _on(LinkDocumentKind kind, String text) =>
    writeLinkEnvelope(kind, utf8.encode(text));

ReceivedDocument? _read(LinkDocumentKind kind, String text) =>
    readReceivedText(kind, text);

ReceivedDocument? _readReport(Map<String, Object?> json) =>
    _read(LinkDocumentKind.report, jsonEncode(json));

String _bytesOf(ReceivedDocument? document) =>
    utf8.decode((document! as ReceivedReport).report.bytes);

void main() {
  group('a report', () {
    test('reads back as the run it was written from', () async {
      final run = sampleMixedRun();
      final body = sampleReport(run).bytes;

      final document = await readReceivedBytes(
        writeLinkEnvelope(LinkDocumentKind.report, body),
      );

      expect(document, isA<ReceivedReport>());
      final received = document! as ReceivedReport;
      expect(received.run.servers, hasLength(run.servers.length));
      expect(received.run.servers.whereType<ServerAnswered>(), hasLength(10));
      expect(received.run.servers.whereType<ServerFailed>(), hasLength(2));
      expect(
        received.run.servers.whereType<ServerWaiting>(),
        hasLength(run.servers.length - 12),
      );
      for (final (index, sent) in run.servers.indexed) {
        final read = received.run.servers[index];
        expect(read.server.name, sent.server.name, reason: 'server $index');
        expect(read.server.host, sent.server.host);
        expect(read.server.port, sent.server.port);
        switch ((sent, read)) {
          case (final ServerAnswered sent, final ServerAnswered read):
            expect(read.pingMilliseconds, sent.pingMilliseconds);
            expect(read.connectMilliseconds, sent.connectMilliseconds);
            expect(read.engine, sent.engine);
            expect(read.exitIpv4, sent.exitIpv4);
            expect(read.exitIpv6, sent.exitIpv6);
            expect(read.checks.length, sent.checks.length);
            // The report writes an address bare, without its path.
            final written =
                (jsonDecode(utf8.decode(body))['servers']
                        as List)[index]['checks']
                    as List;
            for (final (position, check) in read.checks.indexed) {
              expect(check.address, written[position]['address']);
              expect(check.status, sent.checks[position].status);
              expect(check.milliseconds, sent.checks[position].milliseconds);
              expect(check.passed, sent.checks[position].passed);
            }
          case (final ServerFailed sent, final ServerFailed read):
            expect(read.failure.kind, sent.failure.kind);
          case (ServerWaiting(), ServerWaiting()):
            break;
          default:
            fail(
              'server $index read as ${read.runtimeType}, sent as ${sent.runtimeType}',
            );
        }
      }
      expect(received.report.bytes, body);
      expect(
        received.report.fileName,
        'glitch-diagnostics-20261113-093005.json',
      );
    });

    test('counts a check as its run did, a redirect among them', () {
      final document =
          _readReport(
                _withServer({
                  'status': 'answered',
                  'engine': 'xray',
                  'connect': {'ms': 1},
                  'checks': [
                    for (final (status, passed) in [
                      (301, true),
                      (302, false),
                      (200, true),
                      (503, true),
                    ])
                      {
                        'address': 'https://example.com:443',
                        'status': status,
                        'passed': passed,
                      },
                  ],
                }),
              )!
              as ReceivedReport;

      final read = document.run.servers.last as ServerAnswered;
      expect(
        [for (final check in read.checks) check.passed],
        [true, false, true, false],
      );
    });

    test('keeps a run stopped part-way', () async {
      final document = await readReceivedBytes(
        writeLinkEnvelope(
          LinkDocumentKind.report,
          sampleReport(sampleRun(count: 4, checked: 2, stopped: true)).bytes,
        ),
      );

      expect((document! as ReceivedReport).run.stopped, isTrue);
    });

    test('is refused when a server is not an object', () {
      final json = _reportJson()..['servers'] = ['x'];

      expect(_readReport(json), isNull);
    });

    test('is refused when a part of the context it was run on is missing', () {
      for (final key in ['app', 'os', 'provider', 'engineMode', 'checks']) {
        final json = _reportJson()..remove(key);

        expect(_readReport(json), isNull, reason: key);
      }
      expect(_readReport(_reportJson()..remove('core')), isNotNull);
    });

    test('says the provider has at least the servers it lists', () {
      for (final total in [0, null, 'many']) {
        final json = _reportJson()..['serversTotal'] = total;

        final written =
            jsonDecode(_bytesOf(_readReport(json))) as Map<String, Object?>;

        expect(written['serversTotal'], 2, reason: '$total');
      }
    });

    test('keeps the provider\'s whole count beside the servers it lists', () {
      final json = _reportJson()..['serversTotal'] = 4200;

      final written =
          jsonDecode(_bytesOf(_readReport(json))) as Map<String, Object?>;

      expect(written['serversTotal'], 4200);
      expect(written['serversChecked'], 2);
    });

    test('is refused when the format is another', () {
      final json = _reportJson()..['format'] = 'something-else';

      expect(_readReport(json), isNull);
    });

    test('is refused when a failure names a kind that does not exist', () {
      final json = _reportJson();
      (json['servers']! as List<Object?>).add({
        'name': 'x',
        'protocol': 'vless',
        'host': 'h',
        'port': 1,
        'status': 'failed',
        'connect': {
          'failure': {'kind': 'exploded'},
        },
      });

      expect(_readReport(json), isNull);
    });

    test('is refused when a port is not a number', () {
      expect(_readReport(_withServer({'port': '443'})), isNull);
    });

    group('keeps only the fields it reads', () {
      test('so an unknown key never goes out on Save or Share', () {
        final json = _reportJson()..['extra'] = 'smuggled';
        final server =
            (json['servers']! as List<Object?>).first! as Map<String, Object?>;
        server['note'] = 'smuggled too';

        final document = _readReport(json);

        expect(_bytesOf(document), isNot(contains('smuggled')));
        expect(_bytesOf(document), contains('"format"'));
      });

      test('and a key nested past what can be encoded is dropped', () {
        final json = _reportJson();
        final nested = '${'[' * 100000}0${']' * 100000}';
        final text = jsonEncode(
          json,
        ).replaceFirst('"stopped"', '"deep":$nested,"stopped"');
        expect(text, contains('"deep"'));

        final document = _read(LinkDocumentKind.report, text);

        expect(document, isA<ReceivedReport>());
        expect(_bytesOf(document), isNot(contains('deep')));
      });

      test('with the log lines of a server as written', () {
        final json =
            _withServer({
                'status': 'failed',
                'connect': {
                  'failure': {'kind': 'timedOut'},
                },
                'log': [
                  {
                    'at': '2026-11-13T09:30:05.000Z',
                    'level': 'info',
                    'component': 'core',
                    'message': 'started',
                  },
                ],
              })
              ..['serversTotal'] = 3
              ..['serversChecked'] = 3;

        expect(jsonDecode(_bytesOf(_readReport(json))), json);
      });

      test('with the servers, their logs and the context as written', () {
        final json = _reportJson();

        expect(jsonDecode(_bytesOf(_readReport(json))), json);
      });
    });

    group('is refused', () {
      for (final (name, character) in [
        ('a bidi override', '\u202e'),
        ('a null character', '\u0000'),
        ('a lone surrogate', '\ud800'),
        ('a soft hyphen', '\u00ad'),
        ('a zero-width joiner', '\u200d'),
        ('a line separator', '\u2028'),
        ('a line feed', '\n'),
      ]) {
        test('for $name in a server name, written as an escape', () {
          final text = _escaped(_withServer({'name': 'a${character}b'}));
          expect(text, isNot(contains(character)), reason: 'it is escaped');

          expect(_read(LinkDocumentKind.report, text), isNull);
        });
      }

      test('for an unsafe character in the context', () {
        final json = _reportJson()..['provider'] = 'ok\u202e';

        expect(_readReport(json), isNull);
      });

      test('for a port outside 1 to 65535', () {
        for (final port in [0, -1, 65536, 1 << 40]) {
          expect(_readReport(_withServer({'port': port})), isNull);
        }
        expect(_readReport(_withServer({'port': 65535})), isNotNull);
        expect(_readReport(_withServer({'port': 1})), isNotNull);
      });

      test('for a time below zero', () {
        const answered = {'status': 'answered', 'engine': 'xray'};
        expect(
          _readReport(
            _withServer({
              ...answered,
              'ping': {'ms': -5},
              'connect': {'ms': 10},
              'checks': <Object?>[],
            }),
          ),
          isNull,
        );
        expect(
          _readReport(
            _withServer({
              ...answered,
              'connect': {'ms': -1},
              'checks': <Object?>[],
            }),
          ),
          isNull,
        );
        expect(
          _readReport(
            _withServer({
              ...answered,
              'connect': {'ms': 1},
              'checks': [
                {'address': 'https://a:443', 'status': 200, 'ms': -3},
              ],
            }),
          ),
          isNull,
        );
      });

      test('for more servers than a run can hold', () {
        final json = _reportJson();
        final server = (json['servers']! as List<Object?>).first;
        json['servers'] = List.filled(maximumReportServers + 1, server);

        expect(_readReport(json), isNull);

        json['servers'] = List.filled(maximumReportServers, server);
        expect(_readReport(json), isNotNull);
      });
    });
  });

  group('logs', () {
    test('are the body as it was written', () {
      final document = _read(LinkDocumentKind.logs, _logs);

      expect(document, isA<ReceivedLogs>());
      expect((document! as ReceivedLogs).text, _logs);
    });

    test('read whatever a message holds, shown as escapes', () {
      const lines =
          '2026-11-13T09:30:05.000Z info core: a\u202eb\u200dc\u0007d\n'
          'continued after a break\n'
          '2026-11-13T09:30:06.000Z warn x';

      final document = _read(LinkDocumentKind.logs, lines);

      expect(document, isA<ReceivedLogs>());
      expect(
        (document! as ReceivedLogs).text,
        '2026-11-13T09:30:05.000Z info core: a\\u202Eb\\u200Dc\\u0007d\n'
        'continued after a break\n'
        '2026-11-13T09:30:06.000Z warn x',
      );
    });

    test('are refused above what the log keeps', () {
      final line = _logs.split('\n').first;
      String lines(int count) => List.filled(count, line).join('\n');

      expect(
        _read(LinkDocumentKind.logs, lines(VpnService.logCapacity)),
        isNotNull,
      );
      expect(
        _read(LinkDocumentKind.logs, lines(VpnService.logCapacity + 1)),
        isNull,
      );
    });

    test('are refused when empty', () {
      expect(_read(LinkDocumentKind.logs, ''), isNull);
    });

    test('are refused for a line over the longest one', () {
      expect(
        _read(LinkDocumentKind.logs, 'a' * maximumDocumentLine),
        isNotNull,
      );
      expect(
        _read(LinkDocumentKind.logs, 'a' * (maximumDocumentLine + 1)),
        isNull,
      );
      expect(
        _read(LinkDocumentKind.logs, '$_logs\n${'a' * 200000}\n$_logs'),
        isNull,
      );
    });

    test('are refused for a text over the longest one', () {
      final line = 'a' * maximumDocumentLine;
      String lines(int count) => List.filled(count, line).join('\n');
      final fitting = maximumDocumentText ~/ (maximumDocumentLine + 1);

      expect(_read(LinkDocumentKind.logs, lines(fitting)), isNotNull);
      expect(_read(LinkDocumentKind.logs, lines(fitting + 1)), isNull);
    });

    test('arrive whole for the full log of the Logs list', () {
      final text = [
        for (var index = 0; index < VpnService.logCapacity; index++)
          '2026-11-13T09:30:05.000Z info mihomo: [TCP] <ip>:50097(<app>) '
              '--> api.example.org:443 match DomainSuffix(example.org) '
              'using proxy $index',
      ].join('\n');

      final document = _read(LinkDocumentKind.logs, text);

      expect(document, isA<ReceivedLogs>());
      expect((document! as ReceivedLogs).text, text);
    });

    test('are refused when spelling their characters out is too long', () {
      // Each one is six characters once spelled, and the lines stay short.
      final line = '\u202e' * (maximumDocumentLine ~/ 2);
      final text = List.filled(60, line).join('\n');
      expect(text.length, lessThan(maximumDocumentText));

      expect(_read(LinkDocumentKind.logs, text), isNull);
    });
  });

  group('connections', () {
    test('are the body as it was written', () {
      final document = _read(LinkDocumentKind.connections, _connections);

      expect(document, isA<ReceivedConnections>());
      expect((document! as ReceivedConnections).text, _connections);
    });

    test('read a row with empty fields', () {
      const row = '2026-11-13T09:30:05.000Z opened xray tcp :0 () -> ';

      expect(_read(LinkDocumentKind.connections, row), isNotNull);
    });

    test('are refused for a line over the longest one', () {
      expect(
        _read(LinkDocumentKind.connections, 'a' * (maximumDocumentLine + 1)),
        isNull,
      );
    });

    String fullBuffer({required String hostSuffix}) {
      final redactor = FakeVpnService().recordRedactor;
      return routesShareText([
        for (var index = 0; index < inspectorCapacity; index++)
          redactor.connection(
            connectionEvent(
              millisecond: index % 1000,
              host: 'edge-$index$hostSuffix',
              outbound: 'rt-s$index',
              rule: 'GeoSite category-ads-all',
            ),
          ),
      ]);
    }

    test('a full buffer of typical Routing Inspector rows goes through the '
        'link whole', () {
      final text = fullBuffer(hostSuffix: '.cdn.some-long-service-name.com');

      expect(text.split('\n'), hasLength(inspectorCapacity));
      expect(text.length, lessThan(maximumDocumentText));
      expect(clippedToDocumentLimits(text), text);
      expect(_read(LinkDocumentKind.connections, text), isNotNull);
    });

    test('a full buffer of 200-character hosts keeps its newest rows on the '
        'link', () {
      final text = fullBuffer(hostSuffix: '.${'a' * 190}.example');
      final rows = text.split('\n');

      final clipped = clippedToDocumentLimits(text).split('\n');

      expect(text.length, greaterThan(maximumDocumentText));
      expect(clipped.length, lessThan(rows.length));
      expect(clipped, rows.sublist(rows.length - clipped.length));
      expect(
        _read(LinkDocumentKind.connections, clipped.join('\n')),
        isNotNull,
      );
    });

    test('are refused above what the inspector keeps', () {
      final row = _connections.split('\n').first;
      String rows(int count) => List.filled(count, row).join('\n');

      expect(
        _read(LinkDocumentKind.connections, rows(inspectorCapacity)),
        isNotNull,
      );
      expect(
        _read(LinkDocumentKind.connections, rows(inspectorCapacity + 1)),
        isNull,
      );
    });
  });

  group('what a TV writes for a phone to read', () {
    test('is left as it is when it fits', () {
      expect(clippedToDocumentLimits(_logs), _logs);
    });

    test('has each line clipped to the longest one', () {
      final clipped = clippedToDocumentLimits(
        '$_logs\n${'a' * 200000}\n$_logs',
      ).split('\n');

      expect(clipped, hasLength(5));
      expect(clipped[2], hasLength(maximumDocumentLine));
      expect(clipped[2], endsWith('…'));
      expect(clipped[4], _logs.split('\n').last);
    });

    test('is not cut between the halves of a surrogate pair', () {
      final line = '${'a' * (maximumDocumentLine - 2)}\u{1f600}\u{1f600}';

      final clipped = clippedToDocumentLimits(line);

      expect(clipped, hasLength(maximumDocumentLine - 1));
      expect(clipped, endsWith('…'));
      expect(holdsUnsafeCharacter(clipped), isFalse);
    });

    test('loses its oldest lines first when it is too long', () {
      final lines = [for (var i = 0; i < 400; i++) '$i ${'a' * 2000}'];

      final clipped = clippedToDocumentLimits(lines.join('\n')).split('\n');

      expect(clipped.last, lines.last);
      expect(clipped.first, lines[lines.length - clipped.length]);
      expect(clipped.length, lessThan(lines.length));
      expect(
        _read(LinkDocumentKind.logs, clipped.join('\n')),
        isA<ReceivedLogs>(),
      );
    });

    test('counts the characters as they are spelled out', () {
      final lines = List.filled(100, '\u202e' * 1000);

      final clipped = clippedToDocumentLimits(lines.join('\n'));

      expect(_read(LinkDocumentKind.logs, clipped), isA<ReceivedLogs>());
      expect(clipped.split('\n').length, lessThan(lines.length));
    });

    test('has a report written for it read back with a long log line', () {
      final redactor = RecordRedactor(
        serverHosts: const {},
        subscriptionHosts: const {},
        proxyNames: const {},
        poolProxyNames: const {},
      );
      final line = redactor.reportLog(
        VpnLog(
          at: DateTime.utc(2026, 11, 13, 9, 30, 5),
          level: VpnLogLevel.info,
          component: 'core ' * 60,
          message: 'line ' * 2000,
        ),
        keepHosts: const {},
      );
      final report = sampleReport(
        DiagnosticsProgress(
          servers: [
            ServerFailed(
              server: const DiagnosticsServer(
                id: 1,
                name: 'Frankfurt 1',
                protocol: 'vless',
                host: 'node1.vpn-example.net',
                port: 443,
              ),
              failure: const DiagnosticFailure(
                kind: DiagnosticFailureKind.engineRefused,
                code: 'config',
              ),
              engine: VpnEngine.xray,
              log: [line],
            ),
          ],
        ),
      );

      final document = _read(
        LinkDocumentKind.report,
        utf8.decode(report.bytes),
      );

      expect(document, isA<ReceivedReport>());
      final logged =
          ((document! as ReceivedReport).run.servers.single as ServerFailed)
              .log
              .single;
      expect(logged.messageText, hasLength(maximumDocumentLine));
      expect(logged.messageText, endsWith('…'));
      expect(logged.componentText, hasLength(maximumDisplayedText));
      expect(logged.componentText, endsWith('…'));
    });

    test('is never refused, whatever it holds', () {
      final text = List.filled(
        VpnService.logCapacity,
        'b' * maximumDocumentLine * 3,
      ).join('\n');

      expect(
        _read(LinkDocumentKind.logs, clippedToDocumentLimits(text)),
        isA<ReceivedLogs>(),
      );
    });
  });

  group('the envelope', () {
    test('names the kind, so a log-shaped body in a report is no logs', () {
      expect(_read(LinkDocumentKind.report, _logs), isNull);
    });

    test('is refused without a known kind', () async {
      expect(
        await readReceivedBytes(Uint8List.fromList(utf8.encode('hi\n$_logs'))),
        isNull,
      );
      expect(
        await readReceivedBytes(Uint8List.fromList(utf8.encode(_logs))),
        isNull,
      );
      expect(await readReceivedBytes(Uint8List(0)), isNull);
    });

    test('carries the kind each sender wrote', () async {
      expect(
        await readReceivedBytes(_on(LinkDocumentKind.logs, _logs)),
        isA<ReceivedLogs>(),
      );
      expect(
        await readReceivedBytes(
          _on(LinkDocumentKind.connections, _connections),
        ),
        isA<ReceivedConnections>(),
      );
    });
  });

  test('a body that is not UTF-8 is refused', () async {
    expect(
      await readReceivedBytes(
        writeLinkEnvelope(LinkDocumentKind.logs, [0xff, 0xfe]),
      ),
      isNull,
    );
  });

  test('a log body preserves UTF-8 text after the envelope header', () async {
    final document = await readReceivedBytes(
      _on(LinkDocumentKind.logs, 'Server: München'),
    );

    expect(document, isA<ReceivedLogs>());
    expect((document as ReceivedLogs).text, 'Server: München');
  });

  test('a document nested past what is readable is refused', () async {
    final nested = '${'[' * 200000}${']' * 200000}';

    expect(
      await readReceivedBytes(_on(LinkDocumentKind.report, nested)),
      isNull,
    );
  });
}

/// The report as JSON text in which every character outside ASCII, and every
/// control, is an escape: what a TV's own encoder writes for a lone surrogate
/// or a null, and what a hostile one writes for the rest.
String _escaped(Map<String, Object?> json) {
  final buffer = StringBuffer();
  for (final unit in jsonEncode(json).codeUnits) {
    if (unit < 0x20 || unit > 0x7e) {
      buffer.write('\\u${unit.toRadixString(16).padLeft(4, '0')}');
    } else {
      buffer.writeCharCode(unit);
    }
  }
  return buffer.toString();
}

Map<String, Object?> _reportJson() =>
    jsonDecode(utf8.decode(sampleReport(sampleRun(count: 2)).bytes))
        as Map<String, Object?>;

/// The report with one more server, [overrides] laid over a notChecked one.
Map<String, Object?> _withServer(Map<String, Object?> overrides) {
  final json = _reportJson();
  (json['servers']! as List<Object?>).add({
    'name': 'x',
    'protocol': 'vless',
    'host': 'h',
    'port': 443,
    'status': 'notChecked',
    ...overrides,
  });
  return json;
}
