// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/process_end.dart';

/// ApplicationExitInfo reasons that are not a kill by the system.
const _crash = 4;
const _nativeCrash = 5;
const _userRequested = 10;
const _packageUpdated = 16;

/// The process that held the tunnel has ended, on the same boot.
PreviousProcessFacts _facts({
  int? reason,
  int recordedBootCount = 4,
  int currentBootCount = 4,
  bool available = true,
  int? recordedProcessId = 10,
  int? currentProcessId = 11,
  List<RecordedProcessExit>? exits,
}) {
  return PreviousProcessFacts(
    available: available,
    recordedBootCount: recordedBootCount,
    currentBootCount: currentBootCount,
    recordedProcessId: recordedProcessId,
    currentProcessId: currentProcessId,
    exits:
        exits ??
        (reason == null || recordedProcessId == null
            ? const []
            : [
              RecordedProcessExit(processId: recordedProcessId, reason: reason),
            ]),
  );
}

void main() {
  test('a kill by the system is the one that shows the toast', () {
    for (final reason in [
      processExitLowMemory,
      processExitFreezer,
      processExitOther,
    ]) {
      expect(
        systemKilledTheTunnel(_facts(reason: reason)),
        isTrue,
        reason: '$reason',
      );
    }
  });

  test('a reboot, an update, a force-stop and a crash do not', () {
    expect(
      systemKilledTheTunnel(
        _facts(reason: processExitLowMemory, currentBootCount: 5),
      ),
      isFalse,
      reason: 'the record is from an earlier boot',
    );
    for (final reason in [
      _packageUpdated,
      _userRequested,
      _crash,
      _nativeCrash,
    ]) {
      expect(
        systemKilledTheTunnel(_facts(reason: reason)),
        isFalse,
        reason: '$reason',
      );
    }
  });

  test('below Android 11, and a death with no record, do not', () {
    expect(
      systemKilledTheTunnel(
        _facts(reason: processExitLowMemory, available: false),
      ),
      isFalse,
    );
    expect(systemKilledTheTunnel(_facts()), isFalse);
    expect(
      systemKilledTheTunnel(
        const PreviousProcessFacts(
          available: true,
          recordedBootCount: null,
          currentBootCount: 4,
          recordedProcessId: null,
          currentProcessId: 11,
          exits: [],
        ),
      ),
      isFalse,
    );
  });

  test('the process that holds the tunnel has not ended', () {
    expect(
      systemKilledTheTunnel(
        _facts(
          recordedProcessId: 10,
          currentProcessId: 10,
          exits: const [
            RecordedProcessExit(processId: 9, reason: processExitLowMemory),
          ],
        ),
      ),
      isFalse,
    );
  });

  test("a later process's exit is not the tunnel's", () {
    expect(
      systemKilledTheTunnel(
        _facts(
          recordedProcessId: 10,
          currentProcessId: 30,
          exits: const [
            RecordedProcessExit(processId: 20, reason: processExitOther),
            RecordedProcessExit(processId: 10, reason: _crash),
          ],
        ),
      ),
      isFalse,
      reason: 'the newest exit would be a kill, and it is another process',
    );
    expect(
      systemKilledTheTunnel(
        _facts(
          recordedProcessId: 10,
          currentProcessId: 30,
          exits: const [
            RecordedProcessExit(processId: 20, reason: _crash),
            RecordedProcessExit(processId: 10, reason: processExitLowMemory),
          ],
        ),
      ),
      isTrue,
      reason: "the tunnel's own exit is the kill, under a later process",
    );
  });
}
