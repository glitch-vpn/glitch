// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:ui' show AppExitResponse, AppLifecycleState;

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/connection_info/application/inspector_recording.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/settle_recorded_frame.dart';

Future<void> _flush() => settleRecordedFrame();

void _hideAndReturn() {
  final binding = TestWidgetsFlutterBinding.instance;
  for (final step in [
    AppLifecycleState.inactive,
    AppLifecycleState.hidden,
    AppLifecycleState.paused,
    AppLifecycleState.hidden,
    AppLifecycleState.inactive,
    AppLifecycleState.resumed,
  ]) {
    binding.handleAppLifecycleStateChanged(step);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeVpnService vpn;
  late DateTime now;
  late ProviderContainer container;

  setUp(() {
    vpn = FakeVpnService();
    now = DateTime.utc(2026, 11, 26, 12);
    container = ProviderContainer(
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        clockProvider.overrideWithValue(() => now),
      ],
    );
    addTearDown(container.dispose);
  });

  InspectorRecordingState state() => container.read(inspectorRecordingProvider);
  InspectorRecording recording() =>
      container.read(inspectorRecordingProvider.notifier);

  Future<void> emit(int count, {String prefix = 'host'}) async {
    for (var index = 0; index < count; index++) {
      vpn.emitConnection(
        connectionEvent(millisecond: 0, host: '$prefix-$index.example'),
      );
    }
    await _flush();
  }

  test('is idle, and the core stays off, until a recording starts', () async {
    await _flush();

    expect(state().phase, RecordingPhase.idle);
    expect(vpn.inspectorSwitches, isEmpty);
  });

  test('start switches the core on only once it has loaded', () async {
    final initialization = Completer<void>();
    final switches = <bool>[];
    final service = VpnService(
      initializeCore: () => initialization.future,
      setConnectionInspector: (on) async => switches.add(on),
      setLogsVerbosity: (_) async {},
    );
    final slowContainer = ProviderContainer(
      overrides: [vpnServiceProvider.overrideWithValue(service)],
    );
    addTearDown(slowContainer.dispose);

    final started =
        slowContainer.read(inspectorRecordingProvider.notifier).start();
    await _flush();
    expect(switches.where((on) => on), isEmpty);
    expect(
      slowContainer.read(inspectorRecordingProvider).phase,
      RecordingPhase.idle,
    );

    initialization.complete();
    await started;
    expect(switches.where((on) => on), [true]);
    expect(
      slowContainer.read(inspectorRecordingProvider).phase,
      RecordingPhase.recording,
    );
  });

  test('a recording ends five minutes after it starts', () {
    fakeAsync((async) {
      unawaited(recording().start());
      async.flushMicrotasks();
      expect(state().phase, RecordingPhase.recording);
      expect(state().endsAt, now.add(InspectorRecording.duration));

      now = now.add(InspectorRecording.duration);
      async.elapse(InspectorRecording.duration);

      expect(state().phase, RecordingPhase.stopped);
      expect(vpn.inspectorSwitches, [true, false]);
    });
  });

  test('stop switches the core off and keeps what was caught', () async {
    await recording().start();
    await emit(3);
    recording().stop();
    await emit(2);

    expect(state().phase, RecordingPhase.stopped);
    expect(state().endsAt, isNull);
    expect(state().count, 3);
    expect(vpn.inspectorSwitches, [true, false]);
  });

  test('the clock reaching the end time stops it as the app returns', () async {
    await recording().start();
    await emit(1);

    now = now.add(const Duration(minutes: 4, seconds: 59));
    _hideAndReturn();
    expect(state().phase, RecordingPhase.recording);

    now = now.add(const Duration(seconds: 1));
    _hideAndReturn();

    expect(state().phase, RecordingPhase.stopped);
    expect(state().count, 1);
    expect(vpn.inspectorSwitches, [true, false]);
  });

  test('a clock set back does not make a recording longer', () {
    fakeAsync((async) {
      unawaited(recording().start());
      async.flushMicrotasks();

      now = now.subtract(const Duration(hours: 1));
      _hideAndReturn();
      async.elapse(InspectorRecording.duration);

      expect(state().phase, RecordingPhase.stopped);
      expect(vpn.inspectorSwitches, [true, false]);
    });
  });

  test('a route heard past the end time stops it and is not kept', () async {
    await recording().start();
    await emit(1);

    now = now.add(InspectorRecording.duration);
    await emit(1, prefix: 'late');

    expect(state().phase, RecordingPhase.stopped);
    expect(state().records.map((record) => record.event.host), [
      'host-0.example',
    ]);
    expect(vpn.inspectorSwitches, [true, false]);
  });

  test('the app quitting switches the core off', () async {
    await recording().start();

    final response =
        await TestWidgetsFlutterBinding.instance.handleRequestAppExit();

    expect(response, AppExitResponse.exit);
    expect(state().phase, RecordingPhase.stopped);
    expect(vpn.inspectorSwitches, [true, false]);
  });

  test('a second recording appends to the buffer', () async {
    await recording().start();
    await emit(2, prefix: 'first');
    recording().stop();
    await recording().start();
    await emit(2, prefix: 'second');

    expect(state().records.map((record) => record.event.host), [
      'first-0.example',
      'first-1.example',
      'second-0.example',
      'second-1.example',
    ]);
    expect(vpn.inspectorSwitches, [true, false, true]);
  });

  test('holds the newest 2000 routes', () async {
    expect(inspectorCapacity, 2000);
    await recording().start();
    await emit(inspectorCapacity + 5);

    expect(state().count, inspectorCapacity);
    expect(state().records.first.event.host, 'host-5.example');
  });

  test('clear empties the buffer and leaves a recording running', () async {
    await recording().start();
    await emit(3);
    final endsAt = state().endsAt;
    recording().clear();
    await emit(1);

    expect(state().count, 1);
    expect(state().phase, RecordingPhase.recording);
    expect(state().endsAt, endsAt);
    expect(vpn.inspectorSwitches, [true]);
  });

  test('hiding the app and a disconnect do not stop it', () async {
    await recording().start();
    _hideAndReturn();
    vpn.emit(VpnStatus.connected);
    vpn.emit(VpnStatus.disconnected);
    await emit(1);

    expect(state().phase, RecordingPhase.recording);
    expect(state().count, 1);
    expect(vpn.inspectorSwitches, [true]);
  });
}
