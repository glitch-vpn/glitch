// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:typed_data';

import 'diagnostics.dart';
import 'engine_support.dart';
import 'routing_plan.dart';

const _formatName = 'glitch-vpn-diagnostics';
const _formatVersion = 1;

/// What a run was made on, written once at the head of its report.
final class ReportContext {
  const ReportContext({
    required this.createdAt,
    required this.appVersion,
    required this.coreVersion,
    required this.engines,
    required this.os,
    required this.engineMode,
    required this.routingMode,
    required this.providerName,
    required this.checkAddresses,
  });

  final DateTime createdAt;
  final String appVersion;

  /// Null for a core that does not report its version.
  final String? coreVersion;

  /// Engine name to its version.
  final Map<String, String> engines;
  final String os;
  final EngineMode engineMode;
  final RoutingDepth routingMode;
  final String providerName;

  /// The user's check list, as run.
  final List<String> checkAddresses;
}

/// A run as the file a provider's support reads. Servers appear as name,
/// protocol, host and port only; check addresses are reduced to
/// `scheme://host:port`; log lines are the redacted ones of the run.
final class DiagnosticsReport {
  DiagnosticsReport._(this._createdAt, this._json);

  factory DiagnosticsReport.of(DiagnosticsProgress run, ReportContext context) {
    final createdAt = context.createdAt.toUtc();
    final json = <String, Object?>{
      'format': _formatName,
      'version': _formatVersion,
      'createdAt': createdAt.toIso8601String(),
      'app': context.appVersion,
      'core': context.coreVersion,
      'engines': context.engines,
      'os': context.os,
      'engineMode': context.engineMode.name,
      'routingMode': context.routingMode.name,
      'provider': context.providerName,
      'serversTotal': run.servers.length,
      'stopped': run.stopped,
      'checks': [
        for (final address in context.checkAddresses) _bareAddress(address),
      ],
      'servers': [for (final server in run.servers) _serverJson(server)],
    }..removeWhere((_, value) => value == null);
    return DiagnosticsReport._(createdAt, json);
  }

  /// A report a TV sent, whose content the caller has read in full: it saves
  /// and shares as the TV wrote it.
  DiagnosticsReport.received(DateTime createdAt, Map<String, Object?> json)
    : this._(createdAt.toUtc(), json);

  final DateTime _createdAt;
  final Map<String, Object?> _json;

  String get fileName {
    String two(int value) => value.toString().padLeft(2, '0');
    final created = _createdAt;
    final date =
        '${created.year.toString().padLeft(4, '0')}${two(created.month)}${two(created.day)}';
    final time =
        '${two(created.hour)}${two(created.minute)}${two(created.second)}';
    return 'glitch-vpn-diagnostics-$date-$time.json';
  }

  Uint8List get bytes => Uint8List.fromList(
    utf8.encode(const JsonEncoder.withIndent('  ').convert(_json)),
  );
}

/// `scheme://host:port`, the port explicit: a path, query, fragment or
/// userinfo of the user's address may carry a token.
String _bareAddress(String address) {
  final uri = Uri.tryParse(address);
  if (uri == null || uri.host.isEmpty || uri.scheme.isEmpty) return 'invalid';
  final host = uri.host.contains(':') ? '[${uri.host}]' : uri.host;
  final port = uri.hasPort ? uri.port : (uri.scheme == 'http' ? 80 : 443);
  return '${uri.scheme}://$host:$port';
}

Map<String, Object?> _failureJson(DiagnosticFailure failure) => {
  'kind': failure.kind.name,
  if (failure.code != null) 'code': failure.code,
};

Map<String, Object?> _serverJson(ServerCheck check) {
  final server = check.server;
  return {
    'name': server.name,
    'protocol': server.protocol,
    'host': server.host,
    'port': server.port,
    ...switch (check) {
      ServerAnswered() => {
        'engine': check.engine.name,
        'status': 'answered',
        'ping':
            check.pingFailure != null
                ? {'failure': _failureJson(check.pingFailure!)}
                : check.pingMilliseconds != null
                ? {'ms': check.pingMilliseconds}
                : null,
        'connect': {'ms': check.connectMilliseconds},
        'checks': [
          for (final result in check.checks)
            {
              'address': _bareAddress(result.address),
              if (result.status != null) 'status': result.status,
              if (result.milliseconds != null) 'ms': result.milliseconds,
              'passed': result.passed,
              if (result.failure != null)
                'failure': _failureJson(result.failure!),
            },
        ],
        if (check.exitIpv4 != null || check.exitIpv6 != null)
          'exit': {
            if (check.exitIpv4 != null) 'ipv4': check.exitIpv4,
            if (check.exitIpv6 != null) 'ipv6': check.exitIpv6,
          },
        'log': [for (final line in check.log) line.toJson()],
      },
      ServerFailed() => {
        if (check.engine != null) 'engine': check.engine!.name,
        'status': 'failed',
        'ping':
            check.pingMilliseconds != null
                ? {'ms': check.pingMilliseconds}
                : null,
        'connect': {'failure': _failureJson(check.failure)},
        'log': [for (final line in check.log) line.toJson()],
      },
      ServerWaiting() || ServerChecking() => {'status': 'notChecked'},
    }..removeWhere((_, value) => value == null),
  };
}
