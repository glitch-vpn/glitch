// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:typed_data';

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../sources/payload_limit.dart';
import 'diagnostics.dart';
import 'diagnostics_report.dart';

/// What a TV sent, read: the report it ran, or the text of its logs or of its
/// connections, which are what its own Share would hand a system. The link
/// carries no kind, so the content says which.
sealed class ReceivedPayload {
  const ReceivedPayload();
}

/// A diagnostics report, with the run it describes.
final class ReceivedReport extends ReceivedPayload {
  const ReceivedReport({required this.report, required this.run});

  final DiagnosticsReport report;
  final DiagnosticsProgress run;
}

/// Log lines, one per line.
final class ReceivedLogs extends ReceivedPayload {
  const ReceivedLogs(this.text);

  final String text;
}

/// Connection rows, one per line.
final class ReceivedConnections extends ReceivedPayload {
  const ReceivedConnections(this.text);

  final String text;
}

/// Reads what a link delivered, off the interface's isolate; null for bytes that
/// are not what a TV sends. Nothing of it is trusted until it has been read
/// whole: text is strict UTF-8, free of control and format characters, and each
/// line has the shape its kind writes.
Future<ReceivedPayload?> readReceivedBytes(Uint8List bytes) async {
  final String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    return null;
  }
  return parseOnWorker<ReceivedPayload?>(text, readReceivedText);
}

/// [readReceivedBytes] over text already decoded.
ReceivedPayload? readReceivedText(String text) {
  if (text.isEmpty || _unsafeCharacters.hasMatch(text)) return null;
  if (text.trimLeft().startsWith('{')) return _readReport(text);

  final lines = text.split('\n');
  if (lines.every(_logLine.hasMatch)) return ReceivedLogs(text);
  if (lines.every(_connectionLine.hasMatch)) return ReceivedConnections(text);
  return null;
}

// Every control but the line feed and the tab, and the format characters that
// reorder or hide text: a preview shows the text as it was sent, so a payload
// that holds them is not a TV's.
final _unsafeCharacters = RegExp(
  r'[\u0000-\u0008\u000b-\u001f\u007f-\u009f\u061c\u180e\u200b-\u200f\u2028-\u202e\u2060-\u2064\u2066-\u206f\ufeff\ufff9-\ufffb]',
);

const _timestamp = r'\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}(?:\.\d+)?Z';

/// `<time> <level> [<component>: ]<message>`, as `shareText` writes it.
final _logLine = RegExp('^$_timestamp (?:debug|info|warn|error|fatal) .*\$');

/// `<time> <status> <engine> <network> <host>:<port> (<inbound>) -> <outbound>`
/// with an optional `[<rule>]`, as `connectionsShareText` writes it.
final _connectionLine = RegExp(
  '^$_timestamp \\S+ \\S+ \\S+ \\S+:\\d* \\(.*\\) -> .*\$',
);

ReceivedPayload? _readReport(String text) {
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    return null;
  }
  if (decoded is! Map<String, Object?>) return null;
  if (decoded['format'] != 'glitch-vpn-diagnostics' ||
      decoded['version'] != 1) {
    return null;
  }
  final createdAt = switch (decoded['createdAt']) {
    final String value => DateTime.tryParse(value),
    _ => null,
  };
  final servers = decoded['servers'];
  final stopped = decoded['stopped'] ?? false;
  if (createdAt == null || servers is! List<Object?> || stopped is! bool) {
    return null;
  }

  final checks = <ServerCheck>[];
  for (final (index, entry) in servers.indexed) {
    final check = _readServer(index, entry);
    if (check == null) return null;
    checks.add(check);
  }
  return ReceivedReport(
    report: DiagnosticsReport.received(createdAt, decoded),
    run: DiagnosticsProgress(servers: checks, stopped: stopped),
  );
}

ServerCheck? _readServer(int index, Object? entry) {
  if (entry is! Map<String, Object?>) return null;
  final name = entry['name'];
  final protocol = entry['protocol'];
  final host = entry['host'];
  final port = entry['port'];
  if (name is! String ||
      protocol is! String ||
      host is! String ||
      port is! int) {
    return null;
  }
  final server = DiagnosticsServer(
    id: index,
    name: name,
    protocol: protocol,
    host: host,
    port: port,
  );
  final engineName = entry['engine'];
  final engine = engineName == null ? null : _engines[engineName];
  if (engineName != null && engine == null) return null;
  final ping = entry['ping'];
  final connect = entry['connect'];

  switch (entry['status']) {
    case 'notChecked':
      return ServerWaiting(server: server);
    case 'failed':
      final failure =
          connect is Map<String, Object?>
              ? _readFailure(connect['failure'])
              : null;
      final pingMilliseconds = _readMilliseconds(ping);
      if (failure == null || pingMilliseconds == _unreadable) return null;
      return ServerFailed(
        server: server,
        pingMilliseconds: pingMilliseconds,
        failure: failure,
        engine: engine,
        log: const [],
      );
    case 'answered':
      if (engine == null || connect is! Map<String, Object?>) return null;
      final connectMilliseconds = connect['ms'];
      final results = _readChecks(entry['checks']);
      final pingMilliseconds = _readMilliseconds(ping);
      final pingFailure =
          ping is Map<String, Object?> ? _readFailure(ping['failure']) : null;
      final exit = entry['exit'];
      final ipv4 = exit is Map<String, Object?> ? exit['ipv4'] : null;
      final ipv6 = exit is Map<String, Object?> ? exit['ipv6'] : null;
      if (connectMilliseconds is! int ||
          results == null ||
          pingMilliseconds == _unreadable ||
          (ipv4 != null && ipv4 is! String) ||
          (ipv6 != null && ipv6 is! String)) {
        return null;
      }
      return ServerAnswered(
        server: server,
        pingMilliseconds: pingMilliseconds,
        pingFailure: pingFailure,
        engine: engine,
        connectMilliseconds: connectMilliseconds,
        checks: results,
        exitIpv4: ipv4 as String?,
        exitIpv6: ipv6 as String?,
        log: const [],
      );
  }
  return null;
}

final _engines = VpnEngine.values.asNameMap();
final _failureKinds = DiagnosticFailureKind.values.asNameMap();

// What [_readMilliseconds] answers for a ping that is present and not a time.
const _unreadable = -1;

// The time a `{"ms": n}` or a failure-only ping holds: null for none.
int? _readMilliseconds(Object? ping) {
  if (ping == null) return null;
  if (ping is! Map<String, Object?>) return _unreadable;
  final milliseconds = ping['ms'];
  if (milliseconds == null) return null;
  return milliseconds is int && milliseconds >= 0 ? milliseconds : _unreadable;
}

DiagnosticFailure? _readFailure(Object? value) {
  if (value is! Map<String, Object?>) return null;
  final kind = _failureKinds[value['kind']];
  final code = value['code'];
  if (kind == null || (code != null && code is! String)) return null;
  return DiagnosticFailure(kind: kind, code: code as String?);
}

List<CheckResult>? _readChecks(Object? value) {
  if (value is! List<Object?>) return null;
  final results = <CheckResult>[];
  for (final entry in value) {
    if (entry is! Map<String, Object?>) return null;
    final address = entry['address'];
    final status = entry['status'];
    final milliseconds = entry['ms'];
    final failureValue = entry['failure'];
    final failure = failureValue == null ? null : _readFailure(failureValue);
    if (address is! String ||
        (status != null && status is! int) ||
        (milliseconds != null && milliseconds is! int) ||
        (failureValue != null && failure == null)) {
      return null;
    }
    results.add(
      CheckResult(
        address: address,
        status: status as int?,
        milliseconds: milliseconds as int?,
        failure: failure,
      ),
    );
  }
  return results;
}
