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
import 'record_redaction.dart' show inspectorCapacity;
import 'routing_plan.dart' show RoutingDepth;
import 'vpn_service.dart';

/// What a TV sent, read: the report it ran, or the text of its logs or of its
/// connections, which are what its own Share would hand a system.
sealed class ReceivedPayload {
  const ReceivedPayload();
}

final class ReceivedReport extends ReceivedPayload {
  const ReceivedReport({required this.report, required this.run});

  /// Rebuilt from the fields that were read, so it holds nothing the TV added.
  final DiagnosticsReport report;
  final DiagnosticsProgress run;
}

final class ReceivedLogs extends ReceivedPayload {
  const ReceivedLogs(this.text);

  /// The TV's text with each unsafe character spelled out: shown, copied and
  /// shared as that, never as the characters themselves.
  final String text;
}

final class ReceivedConnections extends ReceivedPayload {
  const ReceivedConnections(this.text);

  /// As [ReceivedLogs.text].
  final String text;
}

/// The most servers a received report may hold. A run checks its provider's
/// servers one after another, and the largest subscriptions list a few hundred;
/// the report's rows are all built on the first frame, so a count no run
/// reaches is refused rather than drawn.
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
Future<ReceivedPayload?> readReceivedBytes(Uint8List bytes) async {
  final envelope = readLinkEnvelope(bytes);
  if (envelope == null) return null;
  final String text;
  try {
    text = utf8.decode(envelope.body);
  } on FormatException {
    return null;
  }
  final kind = envelope.kind;
  return parseOnWorker<ReceivedPayload?>(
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
ReceivedPayload? readReceivedText(LinkPayloadKind kind, String text) {
  if (text.isEmpty) return null;
  return switch (kind) {
    LinkPayloadKind.report => _readReport(text),
    LinkPayloadKind.logs =>
      _lineCount(text) > VpnService.logCapacity
          ? null
          : ReceivedLogs(spellUnsafeCharacters(text)),
    LinkPayloadKind.connections =>
      _lineCount(text) > inspectorCapacity
          ? null
          : ReceivedConnections(spellUnsafeCharacters(text)),
  };
}

int _lineCount(String text) => '\n'.allMatches(text).length + 1;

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
  final context = _readContext(decoded);
  if (context == null) return null;

  final checks = <ServerCheck>[];
  final serverJson = <Map<String, Object?>>[];
  for (final (index, entry) in servers.indexed) {
    final read = _readServer(index, entry);
    if (read == null) return null;
    checks.add(read.check);
    serverJson.add(read.json);
  }
  // Rebuilt from what was read, in the order the app writes it: a key the TV
  // added, however deep, is not in it.
  final json = <String, Object?>{
    'format': 'glitch-vpn-diagnostics',
    'version': 1,
    'createdAt': createdAt.toIso8601String(),
    for (final key in _contextKeys)
      if (context.containsKey(key)) key: context[key],
    'serversTotal': servers.length,
    'stopped': stopped,
    if (context.containsKey('checks')) 'checks': context['checks'],
    'servers': serverJson,
  };
  return ReceivedReport(
    report: DiagnosticsReport.received(createdAt, json),
    run: DiagnosticsProgress(servers: checks, stopped: stopped),
  );
}

// The words at a report's head, in the order it writes them.
const _contextKeys = [
  'app',
  'core',
  'engines',
  'os',
  'engineMode',
  'routingMode',
  'provider',
];

/// What a report says it was run on: each present one a word, an engine mode, a
/// routing mode, the engines' versions or the user's check addresses. Null for
/// one that is present and none of these.
Map<String, Object?>? _readContext(Map<String, Object?> decoded) {
  final context = <String, Object?>{};
  for (final key in ['app', 'core', 'os', 'provider']) {
    final value = decoded[key];
    if (value == null) continue;
    final word = _word(value);
    if (word == null) return null;
    context[key] = word;
  }
  final engines = decoded['engines'];
  if (engines != null) {
    if (engines is! Map<String, Object?> ||
        engines.length > VpnEngine.values.length) {
      return null;
    }
    final versions = <String, Object?>{};
    for (final MapEntry(:key, :value) in engines.entries) {
      final name = _word(key);
      final version = _word(value);
      if (name == null || version == null) return null;
      versions[name] = version;
    }
    context['engines'] = versions;
  }
  final engineMode = decoded['engineMode'];
  if (engineMode != null) {
    if (EngineMode.values.asNameMap()[engineMode] == null) return null;
    context['engineMode'] = engineMode;
  }
  final routingMode = decoded['routingMode'];
  if (routingMode != null) {
    if (RoutingDepth.values.asNameMap()[routingMode] == null) return null;
    context['routingMode'] = routingMode;
  }
  final addresses = decoded['checks'];
  if (addresses != null) {
    if (addresses is! List<Object?> || addresses.length > maxCheckAddresses) {
      return null;
    }
    final words = <String>[];
    for (final address in addresses) {
      final word = _word(address);
      if (word == null) return null;
      words.add(word);
    }
    context['checks'] = words;
  }
  return context;
}

/// A string with nothing in it that acts on a screen or a file, of a bounded
/// length; null for any other value. Read from the decoded value, since a JSON
/// escape only becomes the character once it is decoded.
String? _word(Object? value, {int maximum = _maximumWord}) =>
    value is String && value.length <= maximum && !holdsUnsafeCharacter(value)
        ? value
        : null;

typedef _ReadServer = ({ServerCheck check, Map<String, Object?> json});

_ReadServer? _readServer(int index, Object? entry) {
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
  final head = <String, Object?>{
    'name': name,
    'protocol': protocol,
    'host': host,
    'port': port,
  };
  final engineName = entry['engine'];
  final engine = engineName == null ? null : _engines[engineName];
  if (engineName != null && engine == null) return null;
  final ping = entry['ping'];
  final connect = entry['connect'];

  switch (entry['status']) {
    case 'notChecked':
      return (
        check: ServerWaiting(server: server),
        json: {...head, 'status': 'notChecked'},
      );
    case 'failed':
      final failure =
          connect is Map<String, Object?>
              ? _readFailure(connect['failure'])
              : null;
      final pingMilliseconds = _readMilliseconds(ping);
      final log = _readLog(entry['log']);
      if (failure == null || pingMilliseconds == _unreadable || log == null) {
        return null;
      }
      return (
        check: ServerFailed(
          server: server,
          pingMilliseconds: pingMilliseconds,
          failure: failure,
          engine: engine,
          log: const [],
        ),
        json: {
          ...head,
          if (engine != null) 'engine': engine.name,
          'status': 'failed',
          if (pingMilliseconds != null) 'ping': {'ms': pingMilliseconds},
          'connect': {'failure': _failureJson(failure)},
          'log': log,
        },
      );
    case 'answered':
      if (engine == null || connect is! Map<String, Object?>) return null;
      final connectMilliseconds = connect['ms'];
      final results = _readChecks(entry['checks']);
      final pingMilliseconds = _readMilliseconds(ping);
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
          pingMilliseconds == _unreadable ||
          (pingFailureValue != null && pingFailure == null) ||
          (ipv4 != null && _word(ipv4, maximum: _maximumCode) == null) ||
          (ipv6 != null && _word(ipv6, maximum: _maximumCode) == null) ||
          log == null) {
        return null;
      }
      return (
        check: ServerAnswered(
          server: server,
          pingMilliseconds: pingMilliseconds,
          pingFailure: pingFailure,
          engine: engine,
          connectMilliseconds: connectMilliseconds,
          checks: results,
          exitIpv4: ipv4 as String?,
          exitIpv6: ipv6 as String?,
          log: const [],
        ),
        json: {
          ...head,
          'engine': engine.name,
          'status': 'answered',
          if (pingFailure != null)
            'ping': {'failure': _failureJson(pingFailure)}
          else if (pingMilliseconds != null)
            'ping': {'ms': pingMilliseconds},
          'connect': {'ms': connectMilliseconds},
          'checks': [for (final result in results) _checkJson(result)],
          if (ipv4 != null || ipv6 != null)
            'exit': {
              if (ipv4 != null) 'ipv4': ipv4,
              if (ipv6 != null) 'ipv6': ipv6,
            },
          'log': log,
        },
      );
  }
  return null;
}

final _engines = VpnEngine.values.asNameMap();
final _failureKinds = DiagnosticFailureKind.values.asNameMap();
final _logLevels = VpnLogLevel.values.asNameMap();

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
  if (kind == null ||
      (code != null && _word(code, maximum: _maximumCode) == null)) {
    return null;
  }
  return DiagnosticFailure(kind: kind, code: code as String?);
}

Map<String, Object?> _failureJson(DiagnosticFailure failure) => {
  'kind': failure.kind.name,
  if (failure.code != null) 'code': failure.code,
};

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

Map<String, Object?> _checkJson(CheckResult result) => {
  'address': result.address,
  if (result.status != null) 'status': result.status,
  if (result.milliseconds != null) 'ms': result.milliseconds,
  'passed': result.passed,
  if (result.failure != null) 'failure': _failureJson(result.failure!),
};

/// A server's log lines as the report writes them. The log is kept for the file
/// only; a message is spelled out rather than refused, since what a core logged
/// may hold anything.
List<Map<String, Object?>>? _readLog(Object? value) {
  if (value == null) return const [];
  if (value is! List<Object?> || value.length > diagnosticsLogLimit) {
    return null;
  }
  final lines = <Map<String, Object?>>[];
  for (final entry in value) {
    if (entry is! Map<String, Object?>) return null;
    final at = switch (entry['at']) {
      final String text => DateTime.tryParse(text)?.toUtc(),
      _ => null,
    };
    final level = entry['level'];
    final component = entry['component'];
    final message = entry['message'];
    if (at == null ||
        _logLevels[level] == null ||
        component is! String ||
        component.length > _maximumWord ||
        message is! String ||
        message.length > _maximumLogMessage) {
      return null;
    }
    lines.add({
      'at': at.toIso8601String(),
      'level': level,
      'component': spellUnsafeCharacters(component),
      'message': spellUnsafeCharacters(message),
    });
  }
  return lines;
}
