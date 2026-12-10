// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:process_end/process_end.dart';

/// `ApplicationExitInfo` reasons that are a kill by the system. The same
/// numbers are the platform's.
const processExitLowMemory = 3;
const processExitOther = 13;
const processExitFreezer = 14;

/// One process's exit, as Android recorded it. Newest first in
/// [PreviousProcessFacts.exits].
class RecordedProcessExit {
  const RecordedProcessExit({required this.processId, required this.reason});

  final int processId;
  final int reason;
}

/// What Android recorded while a tunnel was up, and of the processes that
/// have ended since.
class PreviousProcessFacts {
  const PreviousProcessFacts({
    required this.available,
    required this.recordedBootCount,
    required this.currentBootCount,
    required this.recordedProcessId,
    required this.currentProcessId,
    required this.exits,
  });

  /// Exit reasons exist from Android 11. Earlier releases have nothing to read.
  final bool available;

  /// `Settings.Global.BOOT_COUNT` when the tunnel was recorded, and now.
  final int? recordedBootCount;
  final int? currentBootCount;

  /// The process that held the tunnel, and the process reading it now.
  /// Equal means that process has not ended.
  final int? recordedProcessId;
  final int? currentProcessId;

  final List<RecordedProcessExit> exits;

  static const unavailable = PreviousProcessFacts(
    available: false,
    recordedBootCount: null,
    currentBootCount: null,
    recordedProcessId: null,
    currentProcessId: null,
    exits: [],
  );
}

/// A kill by the system of the process that held the tunnel: low memory, the
/// freezer, or [processExitOther], which is the system's own reason for a
/// kill it does not name. A reboot is a record from an earlier boot. The
/// same process, a later process's exit, an update, a force-stop and a crash
/// are not this, and neither is a release before Android 11.
bool systemKilledTheTunnel(PreviousProcessFacts facts) {
  if (!facts.available) return false;
  final recordedBoot = facts.recordedBootCount;
  final currentBoot = facts.currentBootCount;
  if (recordedBoot == null ||
      currentBoot == null ||
      recordedBoot != currentBoot) {
    return false;
  }
  return switch (_exitReasonOfRecordedProcess(facts)) {
    processExitLowMemory || processExitFreezer || processExitOther => true,
    _ => false,
  };
}

/// The exit of the process that stored [PreviousProcessFacts.recordedProcessId].
/// Null when that process is still this one, or no exit names it: a later
/// process's exit is a different lifetime.
int? _exitReasonOfRecordedProcess(PreviousProcessFacts facts) {
  final recordedProcessId = facts.recordedProcessId;
  final currentProcessId = facts.currentProcessId;
  if (recordedProcessId == null ||
      currentProcessId == null ||
      recordedProcessId == currentProcessId) {
    return null;
  }
  for (final exit in facts.exits) {
    if (exit.processId == recordedProcessId) return exit.reason;
  }
  return null;
}

/// The previous process's end, as Android recorded it, and the boot count
/// stored while a tunnel was up.
abstract interface class PreviousProcessEnd {
  Future<void> rememberBoot();

  Future<PreviousProcessFacts> read();
}

/// Android's answers. Any other platform, and a channel that cannot answer,
/// has no exit reason to read.
class PlatformPreviousProcessEnd implements PreviousProcessEnd {
  @override
  Future<void> rememberBoot() async {
    await _invoke(() => processEndChannel.invokeMethod<void>('rememberBoot'));
  }

  @override
  Future<PreviousProcessFacts> read() async {
    final answer = await _invoke(
      () => processEndChannel.invokeMapMethod<Object?, Object?>('read'),
    );
    if (answer == null) return PreviousProcessFacts.unavailable;
    return PreviousProcessFacts(
      available: answer['available'] == true,
      recordedBootCount: _count(answer['recordedBootCount']),
      currentBootCount: _count(answer['currentBootCount']),
      recordedProcessId: _processId(answer['recordedProcessId']),
      currentProcessId: _processId(answer['currentProcessId']),
      exits: _exits(answer['exits']),
    );
  }

  int? _count(Object? value) => value is int ? value : null;

  int? _processId(Object? value) {
    final processId = _count(value);
    if (processId == null || processId <= 0) return null;
    return processId;
  }

  List<RecordedProcessExit> _exits(Object? value) {
    if (value is! List) return const [];
    final records = <RecordedProcessExit>[];
    for (final item in value) {
      if (item is! Map) continue;
      final processId = _processId(item['processId']);
      final reason = _count(item['reason']);
      if (processId == null || reason == null) continue;
      records.add(RecordedProcessExit(processId: processId, reason: reason));
    }
    return records;
  }
}

final _tunnelTaken = StreamController<void>.broadcast();

/// Fires in this isolate after [noteTunnelTaken]. A later engine reads the
/// flag the plugin stored instead.
Stream<void> get tunnelTakenSignals => _tunnelTaken.stream;

/// Another VPN took the tunnel. The plugin keeps the flag until a tunnel
/// starts or the interface shows it, including when this isolate has no window.
Future<void> noteTunnelTaken() async {
  await _host('noteTaken');
  _tunnelTaken.add(null);
}

/// Drops a takeover noted before the tunnel that is starting. The next open
/// says nothing about it: the connection is this app's.
Future<void> forgetTunnelTaken() async {
  await _host('forgetTaken');
}

/// The flag from [noteTunnelTaken], cleared. False when there is none.
Future<bool> takeTunnelTaken() async {
  final stored = await _host<bool>('takeTaken');
  return stored == true;
}

Future<T?> _host<T>(String method) =>
    _invoke<T?>(() => processEndChannel.invokeMethod<T>(method));

/// Nothing stored and nothing read leaves a reboot indistinguishable from a
/// kill, so the toast stays down. A call before the binding exists is the
/// same case.
Future<T?> _invoke<T>(Future<T> Function() run) async {
  try {
    return await run();
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  } on FlutterError {
    return null;
  }
}
