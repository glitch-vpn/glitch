// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// How long a diagnostics run has left, estimated from the servers still to
/// come: a silent one takes [silentServer], a living one what the living ones
/// finished so far took on average, [firstLivingServer] before there is one.
///
/// What it shows only goes down. A shorter estimate is taken at once; where the
/// run falls behind, the time holds at what it showed until the estimate comes
/// down to it, and it never reads less than a second, since a run that goes on
/// is not over.
final class DiagnosticsTimeLeft {
  DiagnosticsTimeLeft({
    required DateTime Function() now,
    required this.silentServer,
    this.firstLivingServer = const Duration(seconds: 1),
  }) : _now = now;

  /// What a server that does not answer its ping costs the run.
  final Duration silentServer;

  /// What a living server is taken to cost until one has finished.
  final Duration firstLivingServer;

  static const _floor = Duration(seconds: 1);

  final DateTime Function() _now;
  int _silentToCome = 0;
  int _livingToCome = 0;
  int _livingFinished = 0;
  Duration _livingTime = Duration.zero;

  DateTime? _anchoredAt;
  Duration _estimate = Duration.zero;
  Duration? _shown;

  /// Whether the servers are known yet: nothing is shown before that.
  bool get started => _anchoredAt != null;

  /// Counts the servers of the run by kind, once the pings have told them
  /// apart.
  void start({required int silent, required int living}) {
    _silentToCome = silent;
    _livingToCome = living;
    _reanchor();
  }

  /// One server is done, [took] long.
  void finished({required bool living, required Duration took}) {
    if (living) {
      if (_livingToCome > 0) _livingToCome--;
      _livingFinished++;
      _livingTime += took;
    } else if (_silentToCome > 0) {
      _silentToCome--;
    }
    _reanchor();
  }

  /// The time left now, or null before [start].
  Duration? left() {
    final anchoredAt = _anchoredAt;
    if (anchoredAt == null) return null;
    final counted = _estimate - _now().difference(anchoredAt);
    final shown = _shown;
    final value = shown != null && shown < counted ? shown : counted;
    return value < _floor ? _floor : value;
  }

  void _reanchor() {
    final before = left();
    final livingEach =
        _livingFinished == 0
            ? firstLivingServer
            : _livingTime ~/ _livingFinished;
    _estimate = silentServer * _silentToCome + livingEach * _livingToCome;
    _anchoredAt = _now();
    _shown = before;
  }
}
