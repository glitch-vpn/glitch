// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'repositories/server_group.dart';

part 'ping_runs.g.dart';

/// How far one ping run is: [measured] links have a result, of [total].
@immutable
class PingProgress {
  const PingProgress(this.measured, this.total);

  final int measured;
  final int total;

  @override
  bool operator ==(Object other) =>
      other is PingProgress &&
      other.measured == measured &&
      other.total == total;

  @override
  int get hashCode => Object.hash(measured, total);
}

/// The open runs' fast state. [HomeState] keeps only which target has a run
/// open; a window of results changes this and nothing else.
@immutable
class PingRunsView {
  const PingRunsView({
    this.waiting = const {},
    this.progress = const {},
    this.every,
  });

  /// Servers still waiting on an open run, whichever group it belongs to.
  final Set<int> waiting;

  /// The open run of each group.
  final Map<GroupKey, PingProgress> progress;

  /// The run over every provider, absent when that run is closed.
  final PingProgress? every;

  bool awaits(int serverId) => waiting.contains(serverId);

  @override
  bool operator ==(Object other) =>
      other is PingRunsView &&
      other.every == every &&
      other.waiting.length == waiting.length &&
      other.waiting.containsAll(waiting) &&
      _sameProgress(other.progress, progress);

  @override
  int get hashCode => Object.hash(every, waiting.length, progress.length);
}

bool _sameProgress(
  Map<GroupKey, PingProgress> a,
  Map<GroupKey, PingProgress> b,
) {
  if (a.length != b.length) return false;
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) return false;
  }
  return true;
}

/// Counts a server row's builds, so a test can see that a result window
/// rebuilds only the rows whose servers arrived. Production leaves it null.
void Function(int serverId)? debugPingRowBuild;

@Riverpod(keepAlive: true)
class PingRuns extends _$PingRuns {
  final _groups = <GroupKey, _GroupRun>{};
  _EveryRun? _every;

  @override
  PingRunsView build() => const PingRunsView();

  void beginGroup(GroupKey key) {
    if (!ref.mounted) return;
    _groups[key] = _GroupRun();
    _publish();
  }

  void setServers(GroupKey key, Set<int> serverIds) {
    if (!ref.mounted) return;
    final run = _groups[key];
    if (run == null) return;
    run.serverIds = serverIds;
    _publish();
  }

  /// [serverIds] arrived in this window. A server already counted changes
  /// nothing, so a repeat result does not publish.
  void arrived(GroupKey key, Iterable<int> serverIds) {
    if (!ref.mounted) return;
    final run = _groups[key];
    if (run == null) return;
    final before = run.arrived.length;
    run.arrived.addAll(serverIds);
    final gained = run.arrived.length - before;
    if (gained == 0) return;
    final every = _every;
    if (every != null) every.measured += gained;
    _publish();
  }

  void endGroup(GroupKey key) {
    if (!ref.mounted) return;
    if (_groups.remove(key) == null) return;
    _publish();
  }

  void beginEvery(int total) {
    if (!ref.mounted) return;
    _every = _EveryRun(total);
    _publish();
  }

  void endEvery() {
    if (!ref.mounted || _every == null) return;
    _every = null;
    _publish();
  }

  void _publish() {
    final waiting = <int>{};
    final progress = <GroupKey, PingProgress>{};
    for (final entry in _groups.entries) {
      final run = entry.value;
      for (final id in run.serverIds) {
        if (!run.arrived.contains(id)) waiting.add(id);
      }
      progress[entry.key] = PingProgress(
        run.arrived.length,
        run.serverIds.length,
      );
    }
    final every = _every;
    state = PingRunsView(
      waiting: waiting,
      progress: progress,
      every: every == null ? null : PingProgress(every.measured, every.total),
    );
  }
}

class _GroupRun {
  Set<int> serverIds = const {};
  final arrived = <int>{};
}

class _EveryRun {
  _EveryRun(this.total);

  final int total;
  var measured = 0;
}
