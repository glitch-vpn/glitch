// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// Checks on the devices attached to this computer what no emulator can show,
/// with nobody at them: `dart run tool/devices/run.dart`, from the checkout's
/// root. It builds the app, runs each file for as long as its devices are free,
/// prints a table and ends with 1 where a check failed. `--no-build` takes the
/// app built before. With `night` it does stops_test.dart alone instead: a
/// hundred forced stops while the app writes, on both devices side by side.
///
/// Never in CI: a runner registered for a public repository would run what
/// anybody sends it on this computer.
Future<void> main(List<String> arguments) async {
  if (!arguments.contains('--no-build')) await _build();
  final attached = await _attached();
  final isNight = arguments.contains('night');
  final rows = <_Row>[
    ...(await [
          for (final (device, file) in [
            (_Device.phone, 'phone_test.dart'),
            (_Device.television, 'tv_test.dart'),
          ])
            _run(
              isNight ? 'stops_test.dart' : file,
              needs: {device},
              only: isNight ? 'on the ${device.name}' : '',
              attached,
            ),
        ].wait)
        .expand((rows) => rows),
    // Both devices at once, so after both.
    if (!isNight)
      ...await _run(
        'phone_and_tv_test.dart',
        needs: _Device.values.toSet(),
        attached,
      ),
  ];
  for (final row in rows) {
    stdout.writeln('| ${row.device} | ${row.check} | ${row.outcome} |');
  }
  if (rows.any((row) => row.outcome != _passed)) exitCode = 1;
}

enum _Device { phone, television }

typedef _Row = ({String device, String check, String outcome});

const _passed = 'passed';

/// A release build with an id of its own, for a phone and for a television of
/// 32 bits. Gradle's daemon would hold 6 GB after it.
Future<void> _build() async {
  final build = await Process.start(
    'flutter',
    const [
      'build',
      'apk',
      '--release',
      '--target-platform',
      'android-arm64,android-arm',
      '-P',
      'outlives=true',
    ],
    runInShell: true,
    mode: ProcessStartMode.inheritStdio,
  );
  final built = await build.exitCode;
  await Process.run(
    Platform.isWindows ? 'gradlew.bat' : './gradlew',
    const ['--stop'],
    workingDirectory: 'android',
    runInShell: true,
  );
  if (built != 0) exit(built);
}

Future<Set<_Device>> _attached() async {
  final listed = await Process.run('adb', const ['devices']);
  final devices = <_Device>{};
  for (final line in const LineSplitter().convert('${listed.stdout}')) {
    if (!line.endsWith('\tdevice')) continue;
    final features = await Process.run('adb', [
      '-s',
      line.split('\t').first,
      ...const ['shell', 'pm', 'list', 'features'],
    ]);
    final isTelevision = '${features.stdout}'.contains(
      'android.software.leanback',
    );
    devices.add(isTelevision ? _Device.television : _Device.phone);
  }
  return devices;
}

Future<List<_Row>> _run(
  String file,
  Set<_Device> attached, {
  required Set<_Device> needs,
  String only = '',
}) async {
  final device = needs.map((device) => device.name).join(' and ');
  final missing = needs.difference(attached);
  if (missing.isNotEmpty) {
    final names = missing.map((device) => device.name).join(', ');
    return [(device: device, check: file, outcome: 'not run: no $names')];
  }
  final record =
      'build/devices/${needs.map((each) => each.name).join('-')}-$file';
  final report = File('$record.json');
  await report.parent.create(recursive: true);
  final log = await Process.run(
    'flutter',
    [
      ...const ['test', '--no-pub', '--timeout', '8x'],
      ...['--plain-name', only, '--file-reporter', 'json:${report.path}'],
      'tool/devices/$file',
    ],
    runInShell: true,
    stdoutEncoding: utf8,
  );
  await File('$record.log').writeAsString('${log.stdout}');
  return _read(device, await report.readAsLines());
}

/// One row a check, of what `flutter test` reported line by line.
List<_Row> _read(String device, List<String> report) {
  final names = <int, String>{};
  final errors = <int, String>{};
  final rows = <_Row>[];
  for (final line in report) {
    switch (jsonDecode(line)) {
      case {
        'type': 'testStart',
        'test': {'id': final int id, 'name': final String name},
      }:
        names[id] = name;
      case {
        'type': 'error',
        'testID': final int id,
        'error': final String error,
      }:
        errors[id] ??= error.replaceAll(RegExp(r'\s*\n\s*'), ' ').trim();
      case {
        'type': 'testDone',
        'testID': final int id,
        'hidden': final bool hidden,
        'skipped': final bool skipped,
      }:
        final error = errors[id];
        if (hidden && error == null) continue;
        rows.add((
          device: device,
          check: names[id]!,
          outcome: error ?? (skipped ? 'not run' : _passed),
        ));
    }
  }
  return rows;
}
