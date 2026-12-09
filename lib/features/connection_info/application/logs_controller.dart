// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
import '../../../data/repositories/automatic_start_repository.dart';
import '../../../data/vpn/record_redaction.dart';
import '../../../data/vpn/session_records.dart';
import '../../../data/vpn/vpn_service.dart';

part 'logs_controller.g.dart';

/// What K23 draws: the lines the screen holds, the level, the search and
/// whether the stream is held.
class LogsState {
  const LogsState({
    required this.buffer,
    required this.level,
    this.held,
    this.query = '',
  });

  /// The newest lines, oldest first; it keeps growing while the stream is held.
  final List<VpnLog> buffer;

  /// The list as it stood when Pause was pressed; null while the stream runs.
  final List<VpnLog>? held;

  final LogLevelChoice level;
  final String query;

  bool get paused => held != null;

  /// The lines the list draws: the held ones or the live ones, narrowed by the
  /// search over component and message.
  List<VpnLog> get visible {
    final source = held ?? buffer;
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return source;
    return [
      for (final line in source)
        if (line.component.toLowerCase().contains(needle) ||
            line.message.toLowerCase().contains(needle))
          line,
    ];
  }

  LogsState copyWith({
    List<VpnLog>? buffer,
    LogLevelChoice? level,
    String? query,
  }) => LogsState(
    buffer: buffer ?? this.buffer,
    held: held,
    level: level ?? this.level,
    query: query ?? this.query,
  );

  LogsState withHeld(List<VpnLog>? held) =>
      LogsState(buffer: buffer, held: held, level: level, query: query);
}

/// The newest line Clear emptied the list of, held for the session so that
/// leaving Logs and opening it again does not seed the lines back from the
/// plugin's ring. A line is the same instance in the ring and on the stream,
/// so the ring is cut after it by identity. An automatic start is not in the
/// ring: when Clear's newest line is one, lines from that moment and earlier
/// stay hidden by time.
@Riverpod(keepAlive: true)
class LogsClearedMark extends _$LogsClearedMark {
  var _markIsAutomaticStart = false;

  @override
  VpnLog? build() => null;

  void mark(VpnLog newest, {bool automaticStart = false}) {
    _markIsAutomaticStart = automaticStart;
    state = newest;
  }

  /// What of [ring] came after the cleared line.
  List<VpnLog> after(List<VpnLog> ring) {
    final mark = state;
    if (mark == null) return ring;
    final index = ring.lastIndexWhere((line) => identical(line, mark));
    if (index >= 0) return ring.sublist(index + 1);
    if (!_markIsAutomaticStart) return ring;
    return [
      for (final line in ring)
        if (line.at.isAfter(mark.at)) line,
    ];
  }
}

@riverpod
class LogsController extends _$LogsController {
  /// What the plugin's own ring holds.
  static const capacity = VpnService.logCapacity;

  /// An automatic start names no subsystem, so the row is the time, the level
  /// and the text.
  static const automaticStartComponent = '';

  List<VpnLog> _coreLines = const [];
  List<AutomaticStart> _starts = const [];
  Set<VpnLog> _startLines = const {};
  var _built = false;

  @override
  LogsState build() {
    _built = false;
    final service = ref.watch(vpnServiceProvider);
    _coreLines = ref
        .read(logsClearedMarkProvider.notifier)
        .after(service.recentLogs);
    final logs = service.onLog.listen(_appendCoreLine);
    ref.onDispose(logs.cancel);
    final starts = ref.watch(automaticStartRepositoryProvider).watch().listen(
      (records) {
        _starts = records;
        if (_built) _publish();
      },
      // A store error leaves the core's lines on screen.
      onError: (Object _, StackTrace _) {},
    );
    ref.onDispose(starts.cancel);
    _built = true;
    return _view(_merged());
  }

  void _appendCoreLine(VpnLog line) {
    final grown = [..._coreLines, line];
    _coreLines =
        grown.length > capacity
            ? grown.sublist(grown.length - capacity)
            : grown;
    _publish();
  }

  void _publish() {
    state = LogsState(
      buffer: _merged(),
      held: state.held,
      level: state.level,
      query: state.query,
    );
  }

  LogsState _view(List<VpnLog> buffer) =>
      LogsState(buffer: buffer, level: ref.read(vpnServiceProvider).logLevel);

  List<VpnLog> _merged() {
    final mark = ref.read(logsClearedMarkProvider);
    final startLines = <VpnLog>[];
    for (final start in _starts) {
      if (mark != null && !start.at.isAfter(mark.at)) continue;
      startLines.add(_line(start));
    }
    _startLines = Set.of(startLines);
    final merged = _byTime(_coreLines, startLines);
    if (merged.length <= capacity) return merged;
    return merged.sublist(merged.length - capacity);
  }

  VpnLog _line(AutomaticStart start) => VpnLog(
    at: start.at,
    level: VpnLogLevel.info,
    component: automaticStartComponent,
    message: start.message,
  );

  /// Core lines keep their order when the time ties; a start at that same
  /// moment follows them.
  List<VpnLog> _byTime(List<VpnLog> core, List<VpnLog> starts) {
    final ordered = <({VpnLog line, int kind, int index})>[
      for (var index = 0; index < core.length; index++)
        (line: core[index], kind: 0, index: index),
      for (var index = 0; index < starts.length; index++)
        (line: starts[index], kind: 1, index: index),
    ];
    ordered.sort((a, b) {
      final byTime = a.line.at.compareTo(b.line.at);
      if (byTime != 0) return byTime;
      final byKind = a.kind.compareTo(b.kind);
      if (byKind != 0) return byKind;
      return a.index.compareTo(b.index);
    });
    return [for (final entry in ordered) entry.line];
  }

  Future<void> setLevel(LogLevelChoice level) async {
    state = state.copyWith(level: level);
    await ref.read(vpnServiceProvider).setLogLevel(level);
  }

  void setQuery(String query) => state = state.copyWith(query: query);

  /// Pause holds the list where it is; Resume brings back what arrived since.
  void togglePause() =>
      state = state.withHeld(state.paused ? null : state.buffer);

  /// Empties the list with no dialog.
  void clear() {
    if (state.buffer.isNotEmpty) {
      final newest = state.buffer.last;
      ref
          .read(logsClearedMarkProvider.notifier)
          .mark(newest, automaticStart: _startLines.contains(newest));
    }
    _coreLines = const [];
    state = LogsState(
      buffer: _merged(),
      held: state.paused ? const [] : null,
      level: state.level,
      query: state.query,
    );
  }

  /// The lines on screen, each through the redactor, so a raw line never
  /// becomes share text. One string per line: the joined text is built when
  /// it leaves.
  List<String> shareLines({required bool hideAppNames}) => _redactedLines(
    state.visible,
    hideAppNames: hideAppNames,
    redactor: ref.read(vpnServiceProvider).recordRedactor,
  );

  /// [shareLines] as one string.
  String textToShare({required bool hideAppNames}) =>
      shareLines(hideAppNames: hideAppNames).join('\n');

  /// [textToShare] over the lines on screen now. The lines and the redactor
  /// are the ones from this call: a television send runs the closure later,
  /// after this controller can be gone.
  String Function({required bool hideAppNames}) shareSnapshot() {
    final lines = List.of(state.visible);
    final redactor = ref.read(vpnServiceProvider).recordRedactor;
    return ({required hideAppNames}) => _redactedLines(
      lines,
      hideAppNames: hideAppNames,
      redactor: redactor,
    ).join('\n');
  }

  List<String> _redactedLines(
    List<VpnLog> lines, {
    required bool hideAppNames,
    required RecordRedactor redactor,
  }) => [
    for (final line in lines)
      shareText([redactor.log(line, hideAppNames: hideAppNames)]),
  ];
}
