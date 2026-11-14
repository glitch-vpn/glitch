// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/vpn/running_processes.dart';

void main() {
  test('names are sorted by the shown name, ignoring case', () {
    const processes = [
      RunningProcess(exeName: 'zeta.exe', path: r'C:\z\zeta.exe'),
      RunningProcess(
        exeName: 'a.exe',
        path: r'C:\a\a.exe',
        description: 'Mid Tool',
      ),
      RunningProcess(exeName: 'Alpha.exe', path: r'C:\b\Alpha.exe'),
    ];

    expect(sortedByShownName(processes).map(shownName), [
      'Alpha.exe',
      'Mid Tool',
      'zeta.exe',
    ]);
  });

  test(
    'Windows lists this test runner once, by path, sorted',
    () async {
      final processes = await const WindowsRunningProcesses().list();

      final own = Platform.resolvedExecutable.split(r'\').last.toLowerCase();
      expect(
        processes.where((process) => process.exeName.toLowerCase() == own),
        hasLength(1),
      );
      expect(processes.every((process) => process.path.isNotEmpty), isTrue);
      final names = [for (final process in processes) shownName(process)];
      expect(
        names,
        orderedEquals(
          [...names]
            ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase())),
        ),
      );
      expect({
        for (final process in processes) process.exeName.toLowerCase(),
      }, hasLength(processes.length));
    },
    skip: Platform.isWindows ? false : 'reads the Windows process table',
  );

  test('elsewhere nothing is listed', () async {
    expect(await const NoRunningProcesses().list(), isEmpty);
  });
}
