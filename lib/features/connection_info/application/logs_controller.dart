// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/off_ui_thread.dart';
import '../../../data/data_providers.dart';
import '../../../data/repositories/automatic_start_repository.dart';
import '../../../data/vpn/record_redaction.dart';
import '../../../data/vpn/session_records.dart';
import '../../../data/vpn/vpn_service.dart';
import 'publish_on_frame.dart';
import 'record_ring.dart';

part 'logs_controller.g.dart';

/// What K23 draws: the lines the screen holds, the level, the search and
/// whether the stream is held.
class LogsState {
  LogsState({
    required this.buffer,
    required this.level,
    this.held,
    this.query = '',
  }) : visible = linesMatching(held ?? buffer, query);

  LogsState._({
    required this.buffer,
    required this.held,
    required this.level,
    required this.query,
    required this.visible,
  });

  /// The newest lines, oldest first; it keeps growing while the stream is held.
  final List<VpnLog> buffer;

  /// The list as it stood when Pause was pressed; null while the stream runs.
  final List<VpnLog>? held;

  final LogLevelChoice level;
  final String query;

  /// The lines the list draws. An empty search is [buffer], or [held] while
  /// paused, so a second read does not walk the lines again.
  final List<VpnLog> visible;

  bool get paused => held != null;

  static List<VpnLog> linesMatching(List<VpnLog> source, String query) {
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
  }) {
    final nextBuffer = buffer ?? this.buffer;
    final nextQuery = query ?? this.query;
    final nextSource = held ?? nextBuffer;
    final previousSource = held ?? this.buffer;
    final sameLines =
        identical(nextSource, previousSource) && nextQuery == this.query;
    return LogsState._(
      buffer: nextBuffer,
      held: held,
      level: level ?? this.level,
      query: nextQuery,
      visible: sameLines ? visible : linesMatching(nextSource, nextQuery),
    );
  }

  LogsState withHeld(List<VpnLog>? held) {
    final nextSource = held ?? buffer;
    final previousSource = this.held ?? buffer;
    return LogsState._(
      buffer: buffer,
      held: held,
      level: level,
      query: query,
      visible:
          identical(nextSource, previousSource)
              ? visible
              : linesMatching(nextSource, query),
    );
  }
}

/// The last line Clear emptied the list of, held for the session so that
/// leaving Logs and opening it again does not seed the lines back from the
/// plugin's ring. A line is the same instance in the ring and on the stream,
/// so the ring is cut after it by identity. An automatic start is not in the
/// ring. [newestClearedAt] hides one at or before the newest time Clear
/// removed: the core's lines stay in arrival order, so the last line is not
/// that time.
@Riverpod(keepAlive: true)
class LogsClearedMark extends _$LogsClearedMark {
  var _markIsAutomaticStart = false;
  DateTime? _newestClearedAt;

  @override
  VpnLog? build() => null;

  DateTime? get newestClearedAt => _newestClearedAt;

  void mark(
    VpnLog last, {
    required DateTime newestClearedAt,
    bool automaticStart = false,
  }) {
    _markIsAutomaticStart = automaticStart;
    _newestClearedAt = newestClearedAt;
    state = last;
  }

  /// What of [ring] came after the cleared line.
  List<VpnLog> after(List<VpnLog> ring) {
    final mark = state;
    if (mark == null) return ring;
    final index = ring.lastIndexWhere((line) => identical(line, mark));
    if (index >= 0) return ring.sublist(index + 1);
    if (!_markIsAutomaticStart) return ring;
    final newest = _newestClearedAt ?? mark.at;
    return [
      for (final line in ring)
        if (line.at.isAfter(newest)) line,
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

  final _coreLines = RecordRing<VpnLog>(capacity);
  late final PublishOnFrame _onFrame = PublishOnFrame(_publish);
  List<AutomaticStart> _starts = const [];
  Set<VpnLog> _startLines = const {};
  var _built = false;

  @override
  LogsState build() {
    _built = false;
    _coreLines.clear();
    final service = ref.watch(vpnServiceProvider);
    for (final line in ref
        .read(logsClearedMarkProvider.notifier)
        .after(service.recentLogs)) {
      _coreLines.add(line);
    }
    final logs = service.onLog.listen(_appendCoreLine);
    ref.onDispose(logs.cancel);
    ref.onDispose(_onFrame.cancel);
    final starts = ref.watch(automaticStartRepositoryProvider).watch().listen(
      (records) {
        _starts = records;
        if (_built) _onFrame.schedule();
      },
      // A store error leaves the core's lines on screen.
      onError: (Object _, StackTrace _) {},
    );
    ref.onDispose(starts.cancel);
    _built = true;
    return _view(_merged());
  }

  void _appendCoreLine(VpnLog line) {
    _coreLines.add(line);
    _onFrame.schedule();
  }

  void _publish() {
    if (!_built || !ref.mounted) return;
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
    final newestClearedAt =
        ref.read(logsClearedMarkProvider.notifier).newestClearedAt;
    final startLines = <VpnLog>[];
    for (final start in _starts) {
      if (newestClearedAt != null && !start.at.isAfter(newestClearedAt)) {
        continue;
      }
      startLines.add(_line(start));
    }
    _startLines = Set.of(startLines);
    final merged = _byTime(_coreLines.toList(), startLines);
    if (merged.length <= capacity) return merged;
    return merged.sublist(merged.length - capacity);
  }

  VpnLog _line(AutomaticStart start) => VpnLog(
    at: start.at,
    level: VpnLogLevel.info,
    component: automaticStartComponent,
    message: start.message,
  );

  /// Core lines stay in the order they arrived, so a line that reaches the
  /// log stays where the list already drew it. A start is placed before the
  /// first core line later than it, which puts one at the same moment after
  /// the core lines at that moment.
  List<VpnLog> _byTime(List<VpnLog> core, List<VpnLog> starts) {
    if (starts.isEmpty) return core;
    final merged = <VpnLog>[];
    var nextStart = 0;
    for (final line in core) {
      while (nextStart < starts.length &&
          starts[nextStart].at.isBefore(line.at)) {
        merged.add(starts[nextStart]);
        nextStart++;
      }
      merged.add(line);
    }
    if (nextStart < starts.length) {
      merged.addAll(starts.sublist(nextStart));
    }
    return merged;
  }

  Future<void> setLevel(LogLevelChoice level) async {
    state = state.copyWith(level: level);
    await ref.read(vpnServiceProvider).setLogLevel(level);
  }

  void setQuery(String query) => state = state.copyWith(query: query);

  /// Pause holds the list where it is; Resume brings back what arrived since,
  /// including lines not yet published.
  void togglePause() {
    if (state.paused) {
      _onFrame.cancel();
      state = LogsState(
        buffer: _merged(),
        level: state.level,
        query: state.query,
      );
      return;
    }
    state = state.withHeld(state.buffer);
  }

  /// Empties the list with no dialog.
  void clear() {
    final live = _merged();
    if (live.isNotEmpty) {
      final last = live.last;
      var newestClearedAt = last.at;
      for (final line in live) {
        if (line.at.isAfter(newestClearedAt)) newestClearedAt = line.at;
      }
      ref
          .read(logsClearedMarkProvider.notifier)
          .mark(
            last,
            newestClearedAt: newestClearedAt,
            automaticStart: _startLines.contains(last),
          );
    }
    _coreLines.clear();
    _onFrame.cancel();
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
  List<String> shareLines({required bool hideAppNames}) => _redactLogLines(
    state.visible,
    hideAppNames: hideAppNames,
    redactor: ref.read(vpnServiceProvider).recordRedactor,
  );

  /// [shareLines] as one string.
  String textToShare({required bool hideAppNames}) =>
      shareLines(hideAppNames: hideAppNames).join('\n');

  /// Snapshots the lines on screen now and returns a loader that redacts them
  /// on a worker isolate for either position of «Hide app names».
  Future<List<String>> Function({required bool hideAppNames})
  shareLinesLoader() {
    final lines = List<VpnLog>.of(state.visible);
    final redactor = ref.read(vpnServiceProvider).recordRedactor.detached();
    final offUiThread = ref.read(offUiThreadProvider);
    return ({required hideAppNames}) => offUiThread(
      () => _redactLogLines(
        lines,
        hideAppNames: hideAppNames,
        redactor: redactor,
      ),
    );
  }

  /// [textToShare] over the lines on screen now, redacted on a worker isolate.
  /// The lines and the redactor are the ones from this call: a television send
  /// runs the closure later, after this controller can be gone.
  Future<String> Function({required bool hideAppNames}) shareSnapshot() {
    final lines = List<VpnLog>.of(state.visible);
    final redactor = ref.read(vpnServiceProvider).recordRedactor.detached();
    final offUiThread = ref.read(offUiThreadProvider);
    return ({required hideAppNames}) => offUiThread(
      () => _redactLogLines(
        lines,
        hideAppNames: hideAppNames,
        redactor: redactor,
      ).join('\n'),
    );
  }
}

List<String> _redactLogLines(
  List<VpnLog> lines, {
  required bool hideAppNames,
  required RecordRedactor redactor,
}) => [
  for (final line in lines)
    shareText([redactor.log(line, hideAppNames: hideAppNames)]),
];
