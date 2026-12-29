// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/utils/platform_channels.dart';
import 'package:glitch/core/utils/share_cache.dart';
import 'package:glitch/features/diagnostics/application/report_files.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import '../../support/launcher_identity.dart';

Future<Directory> _unusedCacheDirectory() =>
    throw StateError('Unexpected share');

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
      cacheDirectory: _unusedCacheDirectory,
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
      cacheDirectory: _unusedCacheDirectory,
    ).save('report.json', bytes);

    expect(written, isFalse);
  });

  test('save on Android passes a platform failure on', () async {
    answer((call) async => throw PlatformException(code: 'BUSY'));

    expect(
      const SystemReportFiles(
        savesThroughSystemDocuments: true,
        cacheDirectory: _unusedCacheDirectory,
      ).save('report.json', bytes),
      throwsA(isA<PlatformException>().having((e) => e.code, 'code', 'BUSY')),
    );
  });

  test('save on Android passes a missing picker on', () async {
    answer((call) async => throw PlatformException(code: 'NO_PICKER'));

    expect(
      const SystemReportFiles(
        savesThroughSystemDocuments: true,
        cacheDirectory: _unusedCacheDirectory,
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

    test('without a disguise the shared report keeps the app name', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      answerLauncherIdentity(disguised: false);
      const name = 'glitch-diagnostics-report.json';
      await files().share(name, bytes);
      expect(p.basename(sharedPaths.single), name);
    });

    test('a missing launcher channel leaves the name off the report', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await files().share('glitch-diagnostics-report.json', bytes);
      expect(p.basename(sharedPaths.single), 'diagnostics-report.json');
    });

    test(
      'a disguise hides the app name in the picker, title and attachment',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.android;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);
        answerLauncherIdentity(disguised: true);
        String? suggested;
        answer((call) async {
          suggested = (call.arguments as Map)['name'] as String;
          return true;
        });
        final reports = SystemReportFiles(
          savesThroughSystemDocuments: true,
          cacheDirectory: () async => cache,
        );
        await reports.save('glitch-diagnostics-report.json', bytes);
        await files().share('glitch-diagnostics-report.json', bytes);
        ShareParams? sent;
        await shareCachedFile(
          folderName: recordsShareFolder,
          name: 'glitch-routes-date.txt',
          bytes: bytes,
          mimeType: textPlainMimeType,
          cacheDirectory: () async => cache,
          shareSheet: (params) async {
            sent = params;
            return const ShareResult('', ShareResultStatus.success);
          },
        );
        expect(suggested, 'diagnostics-report.json');
        expect(p.basename(sharedPaths.single), suggested);
        expect(sent!.title, 'routes-date.txt');
        expect(p.basename(sent!.files!.single.path), sent!.title);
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

    test('a diagnostics share leaves a records file in place', () async {
      final kept =
          File(p.join(cache.path, recordsShareFolder, 'log.txt'))
            ..createSync(recursive: true)
            ..writeAsStringSync('log');

      await files().share('report.json', bytes);

      expect(kept.readAsStringSync(), 'log');
    });

    test(
      'shareCachedFile writes a text file and hands its path over',
      () async {
        answerLauncherIdentity(disguised: false);
        ShareParams? seen;
        final handed = await shareCachedFile(
          folderName: recordsShareFolder,
          name: 'glitch-logs-20261207T171100Z.txt',
          bytes: Uint8List.fromList(utf8.encode('one\ntwo')),
          mimeType: textPlainMimeType,
          cacheDirectory: () async => cache,
          shareSheet: (params) async {
            seen = params;
            return const ShareResult('', ShareResultStatus.success);
          },
        );

        expect(handed, isTrue);
        expect(seen!.title, 'glitch-logs-20261207T171100Z.txt');
        final file = seen!.files!.single;
        expect(file.mimeType, textPlainMimeType);
        expect(p.dirname(file.path), p.join(cache.path, recordsShareFolder));
        expect(p.basename(file.path), 'glitch-logs-20261207T171100Z.txt');
        expect(File(file.path).readAsStringSync(), 'one\ntwo');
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

    test(
      'clearSharedCache empties each share folder and leaves the rest',
      () async {
        await files().share('report.json', bytes);
        final records =
            File(p.join(cache.path, recordsShareFolder, 'log.txt'))
              ..createSync(recursive: true)
              ..writeAsStringSync('log');
        final pluginCopy =
            File(p.join(cache.path, 'share_plus', 'report.json'))
              ..createSync(recursive: true)
              ..writeAsStringSync('copy');
        final other = File(p.join(cache.path, 'other.txt'))
          ..writeAsStringSync('x');

        await clearSharedCache(cacheDirectory: () async => cache);

        expect(
          Directory(p.join(cache.path, diagnosticsShareFolder)).existsSync(),
          isFalse,
        );
        expect(records.existsSync(), isFalse);
        expect(pluginCopy.existsSync(), isFalse);
        expect(other.existsSync(), isTrue);
      },
    );

    test(
      'clearCachedShareFolder does not throw when the folder is held',
      () async {
        final held = File(
          p.join(cache.path, diagnosticsShareFolder, 'held.json'),
        )..createSync(recursive: true);
        final handle = held.openSync(mode: FileMode.write);
        addTearDown(handle.closeSync);

        await clearCachedShareFolder(
          folderName: diagnosticsShareFolder,
          cacheDirectory: () async => cache,
        );
      },
    );

    test(
      'clearCachedShareFolder does not throw when no cache folder exists',
      () {
        expect(
          clearCachedShareFolder(
            folderName: diagnosticsShareFolder,
            cacheDirectory:
                () async => throw const FileSystemException('no cache'),
          ),
          completes,
        );
      },
    );
  });
}
