// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/utils/platform_channels.dart';
import 'package:glitch_vpn/features/diagnostics/application/report_files.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = documentsChannel;
  final bytes = Uint8List.fromList(utf8.encode('{"a":1}'));

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  void answer(Future<Object?> Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, handler);
  }

  test('save on Android asks the system to create a JSON document', () async {
    MethodCall? seen;
    answer((call) async {
      seen = call;
      return true;
    });

    final written = await const SystemReportFiles(
      savesThroughSystemDocuments: true,
    ).save('report.json', bytes);

    expect(written, isTrue);
    expect(seen!.method, 'createDocument');
    final arguments = seen!.arguments as Map;
    expect(arguments['name'], 'report.json');
    expect(arguments['mimeType'], 'application/json');
    expect(arguments['bytes'], bytes);
  });

  test('save on Android answers false when the user cancels', () async {
    answer((call) async => false);

    final written = await const SystemReportFiles(
      savesThroughSystemDocuments: true,
    ).save('report.json', bytes);

    expect(written, isFalse);
  });

  test('save on Android passes a platform failure on', () async {
    answer((call) async => throw PlatformException(code: 'BUSY'));

    expect(
      const SystemReportFiles(
        savesThroughSystemDocuments: true,
      ).save('report.json', bytes),
      throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'BUSY')),
    );
  });

  test('save on Android passes a missing picker on', () async {
    answer((call) async => throw PlatformException(code: 'NO_PICKER'));

    expect(
      const SystemReportFiles(
        savesThroughSystemDocuments: true,
      ).save('report.json', bytes),
      throwsA(
        isA<PlatformException>().having((e) => e.code, 'code', 'NO_PICKER'),
      ),
    );
  });

  group('share', () {
    late Directory cache;
    final sharedPaths = <String>[];

    setUp(() {
      cache = Directory.systemTemp.createTempSync('report_files_test');
      sharedPaths.clear();
    });
    tearDown(() {
      cache.deleteSync(recursive: true);
    });

    SystemReportFiles files() => SystemReportFiles(
      cacheDirectory: () async => cache,
      shareSheet: (params) async {
        sharedPaths.addAll(params.files!.map((file) => file.path));
        return const ShareResult('', ShareResultStatus.success);
      },
    );

    test(
      'writes the report into the diagnostics folder and shares its path',
      () async {
        await files().share('report.json', bytes);

        final path = sharedPaths.single;
        expect(p.dirname(path), p.join(cache.path, 'diagnostics'));
        expect(File(path).readAsBytesSync(), bytes);
      },
    );

    test('empties the folder before the next share, not after one', () async {
      await files().share('first.json', bytes);
      final first = sharedPaths.single;
      expect(File(first).existsSync(), isTrue);

      await files().share('second.json', bytes);

      expect(File(first).existsSync(), isFalse);
      expect(File(sharedPaths.last).existsSync(), isTrue);
    });

    test('clearSharedReports empties the folder and leaves the rest', () async {
      await files().share('report.json', bytes);
      final other = File(p.join(cache.path, 'other.txt'))
        ..writeAsStringSync('x');

      await clearSharedReports(cacheDirectory: () async => cache);

      expect(
        Directory(p.join(cache.path, 'diagnostics')).existsSync(),
        isFalse,
      );
      expect(other.existsSync(), isTrue);
    });

    test('clearSharedReports with no folder does nothing', () async {
      await clearSharedReports(cacheDirectory: () async => cache);
    });

    test('clearSharedReports does not throw when the folder is held', () async {
      final held = File(p.join(cache.path, 'diagnostics', 'held.json'))
        ..createSync(recursive: true);
      final handle = held.openSync(mode: FileMode.write);
      addTearDown(handle.closeSync);

      await clearSharedReports(cacheDirectory: () async => cache);
    });

    test('clearSharedReports does not throw when no cache folder exists', () {
      expect(
        clearSharedReports(
          cacheDirectory:
              () async => throw const FileSystemException('no cache'),
        ),
        completes,
      );
    });
  });
}
