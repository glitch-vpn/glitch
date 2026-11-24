// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:typed_data';

import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_logs_channel.dart' show VpnLogLevel;

import '../../core/utils/untrusted_input.dart';
import '../net/check_addresses.dart' show maxCheckAddresses;
import '../net/device_link/link_envelope.dart';
import '../sources/payload_limit.dart';
import 'diagnostics.dart';
import 'diagnostics_report.dart';
import 'diagnostics_run.dart' show diagnosticsLogLimit;
import 'engine_support.dart' show EngineMode;
import 'record_redaction.dart' show SharedLogLine, inspectorCapacity;
import 'routing_plan.dart' show RoutingDepth;
import 'vpn_service.dart';

/// What a TV sent, read: the report it ran, or the text of its logs or of its
/// connections, which are what its own Share would hand a system.
sealed class ReceivedDocument {
  const ReceivedDocument();
}

final class ReceivedReport extends ReceivedDocument {
  const ReceivedReport({required this.report, required this.run});

  /// Written again from the fields that were read, so it holds nothing the TV
  /// added.
  final DiagnosticsReport report;
  final DiagnosticsProgress run;
}

final class ReceivedLogs extends ReceivedDocument {
  const ReceivedLogs(this.text);

  /// The TV's text with each unsafe character spelled out: shown, copied and
  /// shared as that, never as the characters themselves.
  final String text;
}

final class ReceivedConnections extends ReceivedDocument {
  const ReceivedConnections(this.text);

  /// As [ReceivedLogs.text].
  final String text;
}

/// The most servers a received report may hold. A number chosen here, not a
/// limit a run enforces: above any provider's list, and low enough that a
/// received report cannot make the panel hold and list servers without bound.
const maximumReportServers = 1000;

// The longest a name, host or any other word of a report is: the app's own cut
// for text drawn from a link.
const _maximumWord = maximumDisplayedText;

// A failure's own code (an error name) and an exit address are short.
const _maximumCode = 64;

// One log line's message is bounded as one server's log is.
const _maximumLogMessage = 4096;

/// Reads what a link delivered, off the interface's isolate; null for bytes
/// that are not what a TV sends: no kind in the envelope, a body that is not
/// UTF-8 or not the kind's, or one over what a TV can make. Nothing of it is
/// trusted until it has been read whole.
Future<ReceivedDocument?> readReceivedBytes(Uint8List bytes) async {
  final envelope = readLinkEnvelope(bytes);
  if (envelope == null) return null;
  final String text;
  try {
    text = utf8.decode(envelope.body);
  } on FormatException {
    return null;
  }
  final kind = envelope.kind;
  return parseOnWorker<ReceivedDocument?>(
    text,
    (text) => readReceivedText(kind, text),
  );
}

/// [readReceivedBytes] over a body already decoded, as a TV's own Save or Share
/// of the [kind] writes it.
///
/// Logs and connections are shown as text, never read as lines: a message may
/// hold a line break, a control character or an empty field. They are bounded
/// by what the TV keeps, counted in lines.
ReceivedDocument? readReceivedText(LinkDocumentKind kind, String text) {
  if (text.isEmpty) return null;
  return switch (kind) {
    LinkDocumentKind.report => _readReport(text),
    LinkDocumentKind.logs =>
      _lineCount(text) > VpnService.logCapacity
          ? null
          : ReceivedLogs(spellUnsafeCharacters(text)),
    LinkDocumentKind.connections =>
      _lineCount(text) > inspectorCapacity
          ? null
          : ReceivedConnections(spellUnsafeCharacters(text)),
  };
}

int _lineCount(String text) => '\n'.allMatches(text).length + 1;

ReceivedDocument? _readReport(String text) {
  final Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    return null;
  }
  if (decoded is! Map<String, Object?> || !isReportDocument(decoded)) {
    return null;
  }
  final createdAt = switch (decoded['createdAt']) {
    final String value => DateTime.tryParse(value)?.toUtc(),
    _ => null,
  };
  final servers = decoded['servers'];
  final stopped = decoded['stopped'] ?? false;
  if (createdAt == null ||
      servers is! List<Object?> ||
      servers.length > maximumReportServers ||
      stopped is! bool) {
    return null;
  }
  final context = _readContext(createdAt, decoded);
  if (context == null) return null;

  final checks = <ServerCheck>[];
  for (final (index, entry) in servers.indexed) {
    final check = _readServer(index, entry);
    if (check == null) return null;
    checks.add(check);
  }
  // The file is written again from what was read, by the writer that owns its
  // format: a key the TV added, however deep, is not in it.
  final run = DiagnosticsProgress(servers: checks, stopped: stopped);
  return ReceivedReport(report: DiagnosticsReport.of(run, context), run: run);
}

/// What a report says it was run on: each one a word, an engine mode, a routing
/// mode, the engines' versions or the user's check addresses. Null for one
/// that is missing or is none of these; only the core's version may be absent,
/// as the writer leaves it out for a core that does not report one.
ReportContext? _readContext(DateTime createdAt, Map<String, Object?> decoded) {
  final appVersion = _word(decoded['app']);
  final os = _word(decoded['os']);
  final providerName = _word(decoded['provider']);
  final coreValue = decoded['core'];
  final coreVersion = coreValue == null ? null : _word(coreValue);
  final engines = _readEngines(decoded['engines']);
  final engineMode = EngineMode.values.asNameMap()[decoded['engineMode']];
  final routingMode = RoutingDepth.values.asNameMap()[decoded['routingMode']];
  final checkAddresses = _readWords(
    decoded['checks'],
    maximumCount: maxCheckAddresses,
  );
  if (appVersion == null ||
      os == null ||
      providerName == null ||
      (coreValue != null && coreVersion == null) ||
      engines == null ||
      engineMode == null ||
      routingMode == null ||
      checkAddresses == null) {
    return null;
  }
  return ReportContext(
    createdAt: createdAt,
    appVersion: appVersion,
    coreVersion: coreVersion,
    engines: engines,
    os: os,
    engineMode: engineMode,
    routingMode: routingMode,
    providerName: providerName,
    checkAddresses: checkAddresses,
  );
}

Map<String, String>? _readEngines(Object? value) {
  if (value is! Map<String, Object?> ||
      value.length > VpnEngine.values.length) {
    return null;
  }
  final versions = <String, String>{};
  for (final MapEntry(:key, :value) in value.entries) {
    final name = _word(key);
    final version = _word(value);
    if (name == null || version == null) return null;
    versions[name] = version;
  }
  return versions;
}

List<String>? _readWords(Object? value, {required int maximumCount}) {
  if (value is! List<Object?> || value.length > maximumCount) return null;
  final words = <String>[];
  for (final entry in value) {
    final word = _word(entry);
    if (word == null) return null;
    words.add(word);
  }
  return words;
}

/// A string with nothing in it that acts on a screen or a file, of a bounded
/// length; null for any other value. Read from the decoded value, since a JSON
/// escape only becomes the character once it is decoded.
String? _word(Object? value, {int maximum = _maximumWord}) =>
    value is String && value.length <= maximum && !holdsUnsafeCharacter(value)
        ? value
        : null;

ServerCheck? _readServer(int index, Object? entry) {
  if (entry is! Map<String, Object?>) return null;
  final name = _word(entry['name']);
  final protocol = _word(entry['protocol']);
  final host = _word(entry['host']);
  final port = entry['port'];
  if (name == null ||
      protocol == null ||
      host == null ||
      port is! int ||
      port < 1 ||
      port > 65535) {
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
      final pingTime = _readMilliseconds(ping);
      final log = _readLog(entry['log']);
      if (failure == null || !pingTime.valid || log == null) return null;
      return ServerFailed(
        server: server,
        pingMilliseconds: pingTime.milliseconds,
        failure: failure,
        engine: engine,
        log: log,
      );
    case 'answered':
      if (engine == null || connect is! Map<String, Object?>) return null;
      final connectMilliseconds = connect['ms'];
      final results = _readChecks(entry['checks']);
      final pingTime = _readMilliseconds(ping);
      final pingFailureValue =
          ping is Map<String, Object?> ? ping['failure'] : null;
      final pingFailure =
          pingFailureValue == null ? null : _readFailure(pingFailureValue);
      final exit = entry['exit'];
      final ipv4 = exit is Map<String, Object?> ? exit['ipv4'] : null;
      final ipv6 = exit is Map<String, Object?> ? exit['ipv6'] : null;
      final log = _readLog(entry['log']);
      if (connectMilliseconds is! int ||
          connectMilliseconds < 0 ||
          results == null ||
          !pingTime.valid ||
          (pingFailureValue != null && pingFailure == null) ||
          (ipv4 != null && _word(ipv4, maximum: _maximumCode) == null) ||
          (ipv6 != null && _word(ipv6, maximum: _maximumCode) == null) ||
          log == null) {
        return null;
      }
      return ServerAnswered(
        server: server,
        pingMilliseconds: pingTime.milliseconds,
        pingFailure: pingFailure,
        engine: engine,
        connectMilliseconds: connectMilliseconds,
        checks: results,
        exitIpv4: ipv4 as String?,
        exitIpv6: ipv6 as String?,
        log: log,
      );
  }
  return null;
}

final _engines = VpnEngine.values.asNameMap();
final _failureKinds = DiagnosticFailureKind.values.asNameMap();
final _logLevels = VpnLogLevel.values.asNameMap();

/// The time a `{"ms": n}` or a failure-only ping holds. [valid] is false for a
/// ping that is present and is not a time; [milliseconds] is null for none.
typedef _ReadTime = ({bool valid, int? milliseconds});

_ReadTime _readMilliseconds(Object? ping) {
  if (ping == null) return (valid: true, milliseconds: null);
  if (ping is! Map<String, Object?>) return (valid: false, milliseconds: null);
  final milliseconds = ping['ms'];
  if (milliseconds == null) return (valid: true, milliseconds: null);
  return milliseconds is int && milliseconds >= 0
      ? (valid: true, milliseconds: milliseconds)
      : (valid: false, milliseconds: null);
}

DiagnosticFailure? _readFailure(Object? value) {
  if (value is! Map<String, Object?>) return null;
  final kind = _failureKinds[value['kind']];
  final code = value['code'];
  if (kind == null ||
      (code != null && _word(code, maximum: _maximumCode) == null)) {
    return null;
  }
  return DiagnosticFailure(kind: kind, code: code as String?);
}

List<CheckResult>? _readChecks(Object? value) {
  if (value is! List<Object?> || value.length > maxCheckAddresses) return null;
  final results = <CheckResult>[];
  for (final entry in value) {
    if (entry is! Map<String, Object?>) return null;
    final address = _word(entry['address']);
    final status = entry['status'];
    final milliseconds = entry['ms'];
    final failureValue = entry['failure'];
    final failure = failureValue == null ? null : _readFailure(failureValue);
    if (address == null ||
        (status != null && (status is! int || status < 0 || status > 999)) ||
        (milliseconds != null && (milliseconds is! int || milliseconds < 0)) ||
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

/// A server's log lines. The log is kept for the file only; a message is
/// spelled out rather than refused, since what a core logged may hold anything.
List<SharedLogLine>? _readLog(Object? value) {
  if (value == null) return const [];
  if (value is! List<Object?> || value.length > diagnosticsLogLimit) {
    return null;
  }
  final lines = <SharedLogLine>[];
  for (final entry in value) {
    if (entry is! Map<String, Object?>) return null;
    final at = switch (entry['at']) {
      final String text => DateTime.tryParse(text)?.toUtc(),
      _ => null,
    };
    final level = _logLevels[entry['level']];
    final component = entry['component'];
    final message = entry['message'];
    if (at == null ||
        level == null ||
        component is! String ||
        component.length > _maximumWord ||
        message is! String ||
        message.length > _maximumLogMessage) {
      return null;
    }
    lines.add(
      SharedLogLine.received(
        at: at,
        level: level,
        component: spellUnsafeCharacters(component),
        message: spellUnsafeCharacters(message),
      ),
    );
  }
  return lines;
}
