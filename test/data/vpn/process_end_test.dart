// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/process_end.dart';

/// The same boot the tunnel was recorded on, and a reason to judge.
PreviousProcessFacts _facts({
  int? reason,
  int recordedBootCount = 4,
  int currentBootCount = 4,
  bool available = true,
}) {
  return PreviousProcessFacts(
    available: available,
    recordedBootCount: recordedBootCount,
    currentBootCount: currentBootCount,
    reason: reason,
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
      processExitPackageUpdated,
      processExitUserRequested,
      processExitCrash,
      processExitCrashNative,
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
          reason: processExitOther,
        ),
      ),
      isFalse,
    );
  });
}
