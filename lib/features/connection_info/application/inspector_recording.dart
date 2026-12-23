// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' show AppExitResponse;

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/result.dart';
import '../../../core/time/clock.dart';
import '../../../data/data_providers.dart';
import '../../../data/vpn/record_redaction.dart';
import '../../../data/vpn/session_records.dart';
import 'publish_on_frame.dart';
import 'record_ring.dart';

part 'inspector_recording.g.dart';

/// One route as the list draws it: the core's event, untouched, and where it
/// went in the app's terms.
class InspectorRecord {
  const InspectorRecord({required this.event, required this.outcome});

  final VpnConnEvent event;
  final RouteOutcome outcome;
}

enum RecordingPhase { idle, recording, stopped }

class InspectorRecordingState {
  const InspectorRecordingState({
    this.phase = RecordingPhase.idle,
    this.endsAt,
    this.records = const [],
  });

  final RecordingPhase phase;

  /// When a running recording stops; null unless [phase] is recording.
  final DateTime? endsAt;

  /// Oldest first, as the core reported them.
  final List<InspectorRecord> records;

  bool get isRecording => phase == RecordingPhase.recording;

  int get count => records.length;
}

/// The Routing Inspector's recording, held for the session: the person starts
/// it, it runs until [duration] has passed or Stop, and the routes it caught
/// stay after that, across leaving the screen. The core's inspector is on only
/// while it runs. Neither a disconnect nor the app's hiding stops it.
@Riverpod(keepAlive: true)
class InspectorRecording extends _$InspectorRecording {
  static const duration = Duration(minutes: 5);

  Timer? _timer;
  StreamSubscription<VpnConnEvent>? _subscription;
  final _records = RecordRing<InspectorRecord>(inspectorCapacity);
  late final PublishOnFrame _onFrame = PublishOnFrame(_publish);

  @override
  InspectorRecordingState build() {
    final lifecycle = AppLifecycleListener(
      onResume: _stopIfPastEnd,
      // The VPN service shares the process, so the core would keep emitting
      // after the app quits; the switch goes off with the window.
      onExitRequested: () async {
        stop();
        return AppExitResponse.exit;
      },
    );
    ref.onDispose(() {
      lifecycle.dispose();
      _timer?.cancel();
      _subscription?.cancel();
      _onFrame.cancel();
    });
    _records.clear();
    return const InspectorRecordingState();
  }

  DateTime Function() get _now => ref.read(clockProvider);

  /// Starts a recording into the buffer it already holds. Nothing is switched
  /// on before the core has loaded; a recording that runs already is left as
  /// it is.
  Future<void> start() async {
    if (state.isRecording) return;
    final initialization = await ref.read(vpnInitializationProvider.future);
    if (initialization is! Ok || state.isRecording) return;

    final service = ref.read(vpnServiceProvider);
    final endsAt = _now().add(duration);
    state = InspectorRecordingState(
      phase: RecordingPhase.recording,
      endsAt: endsAt,
      records: _records.toList(),
    );
    _subscription = service.onConnection.listen(_hear);
    // A timer counts elapsed time, which a change of the device's clock does
    // not move.
    _timer = Timer(duration, stop);
    unawaited(service.setInspector(on: true));
  }

  void stop() {
    if (!state.isRecording) return;
    _timer?.cancel();
    unawaited(_subscription?.cancel());
    _timer = null;
    _subscription = null;
    _onFrame.cancel();
    state = InspectorRecordingState(
      phase: RecordingPhase.stopped,
      records: _records.toList(),
    );
    unawaited(ref.read(vpnServiceProvider).setInspector(on: false));
  }

  /// Empties the buffer; a running recording keeps running.
  void clear() {
    _records.clear();
    _onFrame.cancel();
    state = InspectorRecordingState(phase: state.phase, endsAt: state.endsAt);
  }

  // The timer stands still while the device sleeps, so the clock is read as
  // well. True when the end had passed.
  bool _stopIfPastEnd() {
    final endsAt = state.endsAt;
    if (endsAt == null || _now().isBefore(endsAt)) return false;
    stop();
    return true;
  }

  void _publish() {
    if (!ref.mounted) return;
    state = InspectorRecordingState(
      phase: state.phase,
      endsAt: state.endsAt,
      records: _records.toList(),
    );
  }

  void _hear(VpnConnEvent event) {
    if (_stopIfPastEnd()) return;
    final service = ref.read(vpnServiceProvider);
    _records.add(
      InspectorRecord(
        event: event,
        outcome: routeOutcomeOf(event, poolNames: service.sessionPoolNames),
      ),
    );
    _onFrame.schedule();
  }
}
