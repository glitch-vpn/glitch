// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import 'system_proxy.dart';

/// The reason of the `error` a session ends with when Windows was not pointed
/// at it.
const systemProxyRefusedReason = 'system proxy refused';

/// Keeps Windows pointed at the proxy for as long as a System proxy session
/// serves it, and relays the core's status so that such a session reads
/// connected only once Windows points at it (`docs/map/vpn.md`, *System proxy
/// follows the session*).
class SystemProxySession {
  SystemProxySession({
    required SystemProxy setting,
    required Stream<VpnStatusUpdate> coreStatuses,
    required VpnStatusUpdate Function() coreStatus,
    required Future<void> Function() stopCore,
  }) : _setting = setting,
       _coreStatus = coreStatus,
       _stopCore = stopCore,
       _reported = coreStatus() {
    _coreReports = coreStatuses.listen(_follow);
  }

  /// How long an end waits for the person's setting before the core stops. The
  /// restore goes on past it. Shorter than a quit's whole wait, so that the core
  /// is still asked to stop within it.
  static const restoreLimit = Duration(seconds: 2);

  final SystemProxy _setting;
  final VpnStatusUpdate Function() _coreStatus;
  final Future<void> Function() _stopCore;
  late final StreamSubscription<VpnStatusUpdate> _coreReports;
  StreamSubscription<void>? _takenNotices;

  // Synchronous, as the core's own stream is, so [status] and the stream never
  // disagree.
  final _statuses = StreamController<VpnStatusUpdate>.broadcast(sync: true);
  VpnStatusUpdate _reported;

  /// The port Windows has to point at while the session is up; null for a
  /// session of another mode, or none.
  int? _wantedPort;

  /// The wanted port of the session a start under way takes over from, while
  /// that session still runs.
  int? _replacedPort;
  var _replacedRuns = false;

  /// Whether that session had lost the setting, so that it does not take the
  /// setting back where the start is refused.
  var _replacedTaken = false;

  var _handovers = 0;

  /// From the handover to the core until the core's answer. A `connected`
  /// heard meanwhile can be either session's.
  var _startUnderway = false;

  /// An end was asked for, and the core has not reported it.
  var _ending = false;
  Future<void>? _closing;

  var _endAsked = false;
  bool get endAsked => _endAsked;

  /// The refused session that is being stopped, until its end is reported.
  Object? _refusal;

  var _pointsSent = 0;
  var _restoresSent = 0;

  /// The port of the last point, until a restore is sent.
  int? _pointedPort;

  /// The port a point was confirmed at, until a restore is sent.
  int? _confirmedPort;

  /// A point was sent, and no restore since has given the setting back.
  var _restoreOwed = false;

  /// The wait for the restore that no point has followed yet.
  Future<void>? _restoring;

  var _settingTaken = false;
  final _settingTakenChanges = StreamController<bool>.broadcast(sync: true);

  /// Whether another program or the person set Windows elsewhere under the
  /// running session, which is then a proxy like any other.
  bool get settingTaken => _settingTaken;

  Stream<bool> get onSettingTakenChanged => _settingTakenChanges.stream;

  VpnStatusUpdate get status => _reported;

  Stream<VpnStatusUpdate> get onStatusChanged => _statuses.stream;

  /// Called right before the core is asked for a session, with [port] for
  /// System proxy and null for any other mode. Windows leaves a port the new
  /// session will not serve while the old one still serves it. The answer names
  /// the handover to [startAnswered].
  Future<int> handOver({required int? port}) async {
    final handover = ++_handovers;
    // A start that takes over from another replaces the session that one was to.
    if (!_startUnderway || !_replacedRuns) {
      _replacedRuns = _isUp(_coreStatus().status);
      _replacedPort = _replacedRuns ? _wantedPort : null;
      _replacedTaken = _settingTaken;
    }
    final samePort = port != null && port == _replacedPort;
    if (_replacedPort != null && !samePort) _reportConnecting();
    _setSettingTaken(samePort && _replacedTaken);
    _wantedPort = port;
    _startUnderway = true;
    _ending = false;
    _endAsked = false;
    _refusal = null;
    if (port == null || _pointedPort != port) await _giveBack();
    return handover;
  }

  /// The core's answer to the start of [handover]; nothing once another start
  /// has taken over. A refused one can leave the session before it running,
  /// which Windows then points at again unless it had lost the setting.
  void startAnswered(int handover, {required bool accepted}) {
    if (!_startUnderway || handover != _handovers) return;
    _startUnderway = false;
    if (!accepted) {
      _wantedPort = _replacedRuns ? _replacedPort : null;
      _setSettingTaken(_wantedPort != null && _replacedTaken);
    }
    _replacedRuns = false;
    _replacedPort = null;
    final core = _coreStatus();
    if (_isUp(core.status)) {
      _follow(core);
    } else {
      _sessionEnded();
    }
  }

  /// Called before the core is asked to stop.
  Future<void> end() => _closing ?? _end();

  /// [end] for a quit or a sign-out: nothing is pointed after it, and a later
  /// [end] does not wait for the setting again.
  Future<void> close() => _closing ??= _end();

  void dispose() {
    unawaited(_coreReports.cancel());
    unawaited(_takenNotices?.cancel());
    unawaited(_statuses.close());
    unawaited(_settingTakenChanges.close());
  }

  Future<void> _end() async {
    _endAsked = true;
    _ending = _wantedPort != null || _replacedPort != null;
    _wantedPort = null;
    _replacedPort = null;
    _replacedRuns = false;
    _startUnderway = false;
    if (_refusal != null) {
      _refusal = null;
      final core = _coreStatus();
      if (core.status == VpnStatus.disconnecting) _report(core);
    }
    await _giveBack();
  }

  void _follow(VpnStatusUpdate update) {
    switch (update.status) {
      case VpnStatus.connected:
        _followConnected(update);
      case VpnStatus.connecting:
        _replacedRuns = false;
        if (_wantedPort == null) unawaited(_giveBack());
        _report(update);
      // The refused session never read connected, and its end is its error.
      case VpnStatus.disconnecting when _refusal != null:
        _sessionEnded();
      case VpnStatus.disconnecting:
        _sessionEnded();
        _report(update);
      case VpnStatus.disconnected when _refusal != null:
        _refusedSessionEnded();
      case VpnStatus.disconnected || VpnStatus.error:
        _sessionEnded();
        _ending = false;
        _refusal = null;
        _report(update);
    }
  }

  void _followConnected(VpnStatusUpdate update) {
    final port = _wantedPort;
    final awaitsAnswer =
        _startUnderway && (port != null || _replacedPort != null);
    if (_ending || _refusal != null) return;
    if (awaitsAnswer) return _hold();
    if (port == null) return _report(update);
    if (_settingTaken && _pointedPort != port) return _report(update);
    if (identical(update, _reported) && _pointedPort == port) return;
    _hold();
    unawaited(_point(port));
  }

  /// The core is up. A session reads connected meanwhile only where Windows
  /// already points at its port.
  void _hold() {
    final standsConnected =
        _reported.status == VpnStatus.connected &&
        _wantedPort != null &&
        _confirmedPort == _wantedPort;
    if (!standsConnected) _reportConnecting();
  }

  void _reportConnecting() {
    if (_reported.status == VpnStatus.connecting) return;
    _report(VpnStatusUpdate.now(VpnStatus.connecting));
  }

  void _refusedSessionEnded() {
    _sessionEnded();
    _ending = false;
    _refusal = null;
    _report(
      VpnStatusUpdate.now(VpnStatus.error, reason: systemProxyRefusedReason),
    );
  }

  void _sessionEnded() {
    _replacedRuns = false;
    // A start can clear an earlier session away before its own begins.
    if (!_startUnderway) _wantedPort = null;
    unawaited(_giveBack());
  }

  Future<void> _point(int port) async {
    if (_closing != null) return;
    _takenNotices ??= _setting.onTaken.listen((_) {
      if (_confirmedPort == null) return;
      _replacedTaken = true;
      _setSettingTaken(true);
    });
    final point = ++_pointsSent;
    final restoresBefore = _restoresSent;
    _pointedPort = port;
    _restoreOwed = true;
    _restoring = null;
    final outcome = await _outcomeOf(() => _setting.point(port));
    // Calls are answered in their order, so a later point has the last word.
    if (point != _pointsSent) return;

    final refusal = switch (outcome) {
      SystemProxyDone() || SystemProxyNotOurs() => null,
      SystemProxyPolicyForbids() => 'a policy forbids it',
      SystemProxyAnotherAccount() => 'the app runs as another account',
      SystemProxyFailed(:final code) => 'error $code',
      SystemProxyUnsupported() => 'unsupported',
    };
    final sessionLeftIt =
        restoresBefore != _restoresSent || _wantedPort != port;
    if (sessionLeftIt || refusal != null) unawaited(_restore());
    if (!sessionLeftIt && refusal == null) _confirmedPort = port;
    final core = _coreStatus();
    if (sessionLeftIt || _startUnderway || core.status != VpnStatus.connected) {
      return;
    }
    if (refusal == null) {
      _setSettingTaken(switch (outcome) {
        SystemProxyNotOurs() => true,
        SystemProxyDone() ||
        SystemProxyPolicyForbids() ||
        SystemProxyAnotherAccount() ||
        SystemProxyFailed() ||
        SystemProxyUnsupported() => false,
      });
      return _report(core);
    }

    debugPrint('System proxy refused: $refusal');
    await _refuse();
  }

  /// The end is reported as the refusal once the core has stopped, so a
  /// Connect pressed on it does not meet a session still running.
  Future<void> _refuse() async {
    final refusal = _refusal = Object();
    await _restoring;
    // Another start or a disconnect has taken over, or the session has ended.
    if (!identical(_refusal, refusal)) return;
    try {
      await _stopCore();
    } on Object catch (error) {
      debugPrint('Core not stopped: ${error.runtimeType}');
      if (identical(_refusal, refusal)) _refusedSessionEnded();
    }
  }

  static Future<SystemProxyOutcome> _outcomeOf(
    Future<SystemProxyOutcome> Function() call,
  ) async {
    try {
      return await call();
    } on Object {
      return const SystemProxyFailed(null);
    }
  }

  Future<void> _giveBack() async {
    if (_restoring case final restoring?) return restoring;
    if (_restoreOwed) await _restore();
  }

  Future<void> _restore() {
    final restore = ++_restoresSent;
    final pointsBefore = _pointsSent;
    _pointedPort = null;
    _confirmedPort = null;
    bool isLatest() => restore == _restoresSent && pointsBefore == _pointsSent;

    final answered = _outcomeOf(_setting.restore).then((outcome) {
      if (!isLatest()) return;
      _restoring = null;
      switch (outcome) {
        case SystemProxyNotOurs():
          _restoreOwed = false;
          if (_replacedPort != null) _replacedTaken = true;
        case SystemProxyDone() || SystemProxyUnsupported():
          _restoreOwed = false;
        // What stood there is still saved, and the next end tries again.
        case SystemProxyPolicyForbids() ||
            SystemProxyAnotherAccount() ||
            SystemProxyFailed():
          debugPrint('System proxy not restored: ${outcome.runtimeType}');
      }
    });
    return _restoring = answered.timeout(
      restoreLimit,
      onTimeout: () {
        // So that the next end asks again.
        if (isLatest()) _restoring = null;
      },
    );
  }

  void _setSettingTaken(bool taken) {
    if (taken == _settingTaken || _settingTakenChanges.isClosed) return;
    _settingTaken = taken;
    _settingTakenChanges.add(taken);
  }

  void _report(VpnStatusUpdate update) {
    if (identical(update, _reported) || _statuses.isClosed) return;
    _reported = update;
    _statuses.add(update);
  }

  static bool _isUp(VpnStatus status) => switch (status) {
    VpnStatus.connected || VpnStatus.connecting => true,
    VpnStatus.disconnecting ||
    VpnStatus.disconnected ||
    VpnStatus.error => false,
  };
}
