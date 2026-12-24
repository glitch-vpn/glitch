// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _read(String path) =>
    File(path).readAsStringSync().replaceAll('\r\n', '\n');

String _constant(String source, RegExp pattern) =>
    pattern.firstMatch(source)!.group(1)!;

/// From its heading to the end of its body.
String _routine(String source, String heading) {
  final start = source.indexOf(heading);
  return source.substring(start, source.indexOf('\nend;', start));
}

void main() {
  final installer = _read('installer/inno/glitch_vpn.iss');
  final runner = _read('windows/runner/hotspot_switch.cpp');

  test('the uninstaller and the runner agree on the hotspot switch', () {
    expect(
      _constant(installer, RegExp("STOP_HOTSPOT_SWITCH = '(.+)';")),
      _constant(runner, RegExp('kStopHotspotSwitch\\[\\] = "(.+)";')),
    );
    expect(
      _constant(installer, RegExp(r'HOTSPOT_OF_ANOTHER_COPY = (\d+);')),
      _constant(runner, RegExp(r'kHotspotOfAnotherCopy = (\d+);')),
    );
  });

  test('the runner starts an entry point the app has', () {
    final entryPoint = _constant(
      runner,
      RegExp(r'kStopHotspotEntryPoint\[\] = "(.+)";'),
    );
    expect(
      _read('lib/main.dart'),
      contains("@pragma('vm:entry-point')\nFuture<void> $entryPoint()"),
    );
  });

  test('a start with the switch stops the hotspot and nothing else', () {
    final start = _read('windows/runner/main.cpp');
    final dispatch = start.indexOf(
      'if (const auto exit_code = RunHotspotSwitch(arguments)) return *exit_code;',
    );
    expect(dispatch, isPositive);
    expect(dispatch, lessThan(start.indexOf('OpenInstanceMutex(')));
  });

  test('the uninstaller runs the switch where settings are saved', () {
    final stop = _routine(installer, 'procedure StopHotspot;');
    expect(
      stop,
      contains(
        'if not FileExists(ExpandConstant(HOTSPOT_SAVED_FILE)) then\n    Exit;',
      ),
    );
    expect(stop, contains('RC := RunAppSwitch(STOP_HOTSPOT_SWITCH, '));
    expect(
      _routine(installer, 'function RunAppSwitch('),
      contains('WaitForExit(15000)'),
    );
  });

  test('settings that were not put back stay when the data goes', () {
    expect(
      installer,
      isNot(
        matches(
          RegExp(
            r'(DeleteFile|DelTree)\([^;]*(HOTSPOT_SAVED|glitch_vpn_core\\)',
          ),
        ),
      ),
    );
    expect(
      _routine(installer, 'procedure RemoveUserData;'),
      contains("Log('Kept the saved hotspot settings, not put back: '"),
    );
  });

  test('the hotspot stops before the app and its block go', () {
    final uninstall = installer.substring(
      installer.indexOf('procedure CurUninstallStepChanged'),
    );
    final stop = uninstall.indexOf('StopHotspot;');
    expect(stop, isPositive);
    expect(stop, lessThan(uninstall.indexOf('RepairKillSwitchFilters;')));
    final appEnds = uninstall.indexOf('StopAppProcesses;');
    expect(stop, lessThan(appEnds));
    expect(uninstall.indexOf('StopHotspot;', appEnds), isPositive);
  });

  test('an update leaves the hotspot and its saved settings alone', () {
    final update = installer.substring(
      installer.indexOf('function PrepareToInstall'),
      installer.indexOf('procedure CurUninstallStepChanged'),
    );
    expect(update, isNot(contains('StopHotspot')));
    expect(update, isNot(contains('HOTSPOT_SAVED_FILE')));
  });
}
