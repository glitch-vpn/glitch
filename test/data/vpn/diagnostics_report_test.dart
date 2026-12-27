// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/diagnostics.dart';
import 'package:glitch/data/vpn/diagnostics_report.dart';
import 'package:glitch/data/vpn/diagnostics_run.dart' show diagnosticsLogLimit;
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

final _redactor = RecordRedactor(
  serverHosts: {'node1.vpn-example.net', '198.51.100.7'},
  subscriptionHosts: {'sub.provider-example.org'},
  proxyNames: {'Frankfurt 1'},
  poolProxyNames: {'Frankfurt 1'},
);

SharedLogLine _log(String message, {String component = 'core'}) =>
    _redactor.log(
      VpnLog(
        at: DateTime.utc(2026, 11, 13, 9, 30, 5),
        level: VpnLogLevel.info,
        component: component,
        message: message,
      ),
    );

/// A line as a run collects it: hosts other apps visited are masked.
SharedLogLine _reportLog(String message, {String component = 'core'}) =>
    _redactor.reportLog(
      VpnLog(
        at: DateTime.utc(2026, 11, 13, 9, 30, 5),
        level: VpnLogLevel.info,
        component: component,
        message: message,
      ),
      keepHosts: const {'connectivity.example.net', 'node1.vpn-example.net'},
    );

DiagnosticsServer _server(
  int id,
  String name,
  String host, {
  String protocol = 'vless',
  int port = 443,
}) => DiagnosticsServer(
  id: id,
  name: name,
  protocol: protocol,
  host: host,
  port: port,
);

final _context = ReportContext(
  createdAt: DateTime.utc(2026, 11, 13, 9, 30, 5),
  appVersion: '0.4.2',
  coreVersion: '1.8.0',
  engines: const {'xray': '25.10.15', 'mihomo': '1.19.2'},
  os: 'Android 13',
  engineMode: EngineMode.auto,
  routingMode: RoutingDepth.standard,
  providerName: 'Example Provider',
  providerServerCount: 4200,
  checkAddresses: const [
    'https://connectivity.example.net/generate_204',
    'http://captive.example.net/hotspot',
    'https://ip.example.net/',
  ],
);

DiagnosticsProgress _run({bool stopped = false}) => DiagnosticsProgress(
  stopped: stopped,
  servers: [
    ServerAnswered(
      server: _server(1, 'Frankfurt 1', 'node1.vpn-example.net'),
      pingMilliseconds: 48,
      engine: VpnEngine.xray,
      connectMilliseconds: 910,
      checks: const [
        CheckResult(
          address: 'https://connectivity.example.net/generate_204',
          status: 204,
          milliseconds: 120,
        ),
        CheckResult(
          address: 'http://captive.example.net/hotspot',
          status: 302,
          milliseconds: 95,
        ),
        CheckResult(
          address: 'https://ip.example.net/',
          failure: DiagnosticFailure(
            kind: DiagnosticFailureKind.timedOut,
            code: 'deadline',
          ),
        ),
      ],
      exitIpv4: '203.0.113.9',
      exitIpv6: '2001:db8::9',
      log: [
        _log('start node1.vpn-example.net:443 vless'),
        _reportLog(
          'from 203.0.*.*:51234 accepted tcp:mail.foreign-example.org:443',
          component: 'xray',
        ),
        _reportLog(
          'app/dns: domain cdn.foreign-example.net will use DNS',
          component: 'xray',
        ),
        _reportLog(
          'taking detour [proxy] for [tcp:connectivity.example.net:443]',
          component: 'xray',
        ),
        _reportLog(
          '[TCP] 192.0.2.44:51234(app.exe) --> www.foreign-example.com:443 '
          'match Domain(foreign-example.com) using PROXY',
          component: 'mihomo',
        ),
      ],
    ),
    ServerFailed(
      server: _server(2, 'Amsterdam 2', 'node2.vpn-example.net', port: 8443),
      pingMilliseconds: 61,
      engine: VpnEngine.mihomo,
      failure: DiagnosticFailure(
        kind: DiagnosticFailureKind.engineRefused,
        code: 'config',
      ),
      log: [_log('engine refused the config', component: 'mihomo')],
    ),
    ServerFailed(
      server: _server(3, 'Oslo 3', 'node3.vpn-example.net', protocol: 'ss'),
      failure: const DiagnosticFailure(kind: DiagnosticFailureKind.notCarried),
      log: const [],
    ),
    ServerWaiting(server: _server(4, 'Madrid 4', 'node4.vpn-example.net')),
  ],
);

Map<String, Object?> _decode(DiagnosticsReport report) =>
    jsonDecode(utf8.decode(report.bytes)) as Map<String, Object?>;

void main() {
  test('a stopped run matches the checked-in report', () {
    final report = DiagnosticsReport.of(_run(stopped: true), _context);
    final expected = File(
      'test/fixtures/diagnostics/report.json',
    ).readAsStringSync().replaceAll('\r\n', '\n');
    expect(utf8.decode(report.bytes), expected.trimRight());
  });

  test('no host other apps visited is in the checked-in report', () {
    final text =
        File('test/fixtures/diagnostics/report.json').readAsStringSync();
    expect(text, isNot(contains('foreign-example')));
  });

  test('a run that was not stopped says so', () {
    final json = _decode(DiagnosticsReport.of(_run(), _context));
    expect(json['stopped'], isFalse);
    expect(json['serversTotal'], 4200);
    expect(json['serversChecked'], 4);
  });

  test('a run over the most servers a run checks stays within bounds', () {
    final run = DiagnosticsProgress(
      servers: [
        for (var id = 1; id <= 51; id++)
          ServerFailed(
            server: _server(id, 'S $id', 'node$id.vpn-example.net'),
            failure: const DiagnosticFailure(
              kind: DiagnosticFailureKind.timedOut,
            ),
            log: [
              for (var line = 0; line < diagnosticsLogLimit; line++)
                _log('node$id.vpn-example.net:443 line $line of a long run'),
            ],
          ),
      ],
    );

    final report = DiagnosticsReport.of(run, _context);

    expect(_decode(report)['serversChecked'], 51);
    expect(report.bytes.length, lessThan(5 * 1024 * 1024));
  });

  test('the file name is the UTC time of the report', () {
    final report = DiagnosticsReport.of(
      const DiagnosticsProgress(servers: []),
      ReportContext(
        createdAt: DateTime.parse('2026-11-13T01:02:03+03:00'),
        appVersion: '0.4.2',
        coreVersion: null,
        engines: const {},
        os: 'Windows 10.0.22631',
        engineMode: EngineMode.xray,
        routingMode: RoutingDepth.advanced,
        providerName: 'P',
        providerServerCount: 0,
        checkAddresses: const [],
      ),
    );
    expect(report.fileName, 'glitch-diagnostics-20261112-220203.json');
    expect(_decode(report).containsKey('core'), isFalse);
  });

  test('the bytes are UTF-8 with a two-space indent', () {
    final report = DiagnosticsReport.of(
      DiagnosticsProgress(
        servers: [
          ServerWaiting(server: _server(1, 'Франкфурт', 'h.example.net')),
        ],
      ),
      _context,
    );
    final text = utf8.decode(report.bytes);
    expect(text, contains('\n  "format": "glitch-diagnostics"'));
    expect(text, contains('Франкфурт'));
    expect(report.bytes.length, greaterThan(text.length));
  });

  test('a check address is written bare with its port explicit', () {
    final progress = DiagnosticsProgress(
      servers: [
        ServerAnswered(
          server: _server(1, 'A', 'h.example.net'),
          engine: VpnEngine.xray,
          connectMilliseconds: 1,
          checks: const [
            CheckResult(
              address:
                  'https://user:hunter2@check.example.net/path/tok3n?key=abc#frag',
              status: 200,
            ),
            CheckResult(address: 'http://plain.example.net/x?y=1', status: 200),
            CheckResult(address: 'https://[2001:db8::1]:8443/p', status: 200),
          ],
          log: const [],
        ),
      ],
    );
    final report = DiagnosticsReport.of(
      progress,
      ReportContext(
        createdAt: DateTime.utc(2026, 11, 13),
        appVersion: '0.4.2',
        coreVersion: null,
        engines: const {},
        os: 'Android 13',
        engineMode: EngineMode.auto,
        routingMode: RoutingDepth.standard,
        providerName: 'P',
        providerServerCount: progress.servers.length,
        checkAddresses: const [
          'https://user:hunter2@check.example.net/path/tok3n?key=abc#frag',
          'http://plain.example.net/x?y=1',
          'https://[2001:db8::1]:8443/p',
        ],
      ),
    );
    final text = utf8.decode(report.bytes);
    for (final leaked in [
      'hunter2',
      'tok3n',
      'key=abc',
      'frag',
      '/path',
      '/x?y',
    ]) {
      expect(text, isNot(contains(leaked)));
    }
    final json = _decode(report);
    expect(json['checks'], [
      'https://check.example.net:443',
      'http://plain.example.net:80',
      'https://[2001:db8::1]:8443',
    ]);
    final server = (json['servers'] as List).single as Map<String, Object?>;
    expect([
      for (final check in server['checks'] as List) (check as Map)['address'],
    ], json['checks']);
  });

  test('a redirect that passed is written with the status it answered', () {
    final json = _decode(
      DiagnosticsReport.of(
        DiagnosticsProgress(
          servers: [
            ServerAnswered(
              server: _server(1, 'A', 'h.example.net'),
              engine: VpnEngine.xray,
              connectMilliseconds: 1,
              checks: const [
                CheckResult(
                  address: 'https://example.com/',
                  status: 301,
                  isSentOn: true,
                  milliseconds: 80,
                ),
              ],
              log: const [],
            ),
          ],
        ),
        _context,
      ),
    );

    final server = (json['servers']! as List).single as Map<String, Object?>;
    expect(server['checks'], [
      {
        'address': 'https://example.com:443',
        'status': 301,
        'ms': 80,
        'passed': true,
      },
    ]);
  });

  test('a server is written as name, protocol, host and port only', () {
    final json = _decode(DiagnosticsReport.of(_run(), _context));
    for (final server in json['servers'] as List) {
      expect(
        (server as Map).keys.toSet().intersection({
          'id',
          'link',
          'uuid',
          'password',
          'sni',
          'params',
          'countryCode',
        }),
        isEmpty,
      );
    }
  });

  test('bytes are computed once and reused', () {
    final report = DiagnosticsReport.of(_run(), _context);
    final first = report.bytes;
    final second = report.bytes;
    expect(identical(first, second), isTrue);
  });

  test('encodeBytes encodes once on a worker and caches for bytes', () async {
    final report = DiagnosticsReport.of(_run(), _context);
    final first = await report.encodeBytes();
    final second = await report.encodeBytes();
    expect(identical(first, second), isTrue);
    expect(identical(first, report.bytes), isTrue);
    expect(utf8.decode(first), contains('"format": "glitch-diagnostics"'));
  });
}
