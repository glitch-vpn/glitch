// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn_core/vpn_logs_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../data/data_providers.dart';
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
/// so the ring is cut after it by identity.
@Riverpod(keepAlive: true)
class LogsClearedMark extends _$LogsClearedMark {
  @override
  VpnLog? build() => null;

  void mark(VpnLog newest) => state = newest;

  /// What of [ring] came after the cleared line.
  List<VpnLog> after(List<VpnLog> ring) {
    final mark = state;
    if (mark == null) return ring;
    final index = ring.lastIndexWhere((line) => identical(line, mark));
    return index < 0 ? ring : ring.sublist(index + 1);
  }
}

@riverpod
class LogsController extends _$LogsController {
  /// What the plugin's own ring holds.
  static const capacity = VpnService.logCapacity;

  @override
  LogsState build() {
    final service = ref.watch(vpnServiceProvider);
    final subscription = service.onLog.listen(_append);
    ref.onDispose(subscription.cancel);
    return LogsState(
      buffer: ref
          .read(logsClearedMarkProvider.notifier)
          .after(service.recentLogs),
      level: service.logLevel,
    );
  }

  void _append(VpnLog line) {
    final grown = [...state.buffer, line];
    final kept =
        grown.length > capacity
            ? grown.sublist(grown.length - capacity)
            : grown;
    state = state.copyWith(buffer: kept);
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
      ref.read(logsClearedMarkProvider.notifier).mark(state.buffer.last);
    }
    state = LogsState(
      buffer: const [],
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
