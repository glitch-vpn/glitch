// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/updates/app_update_downloader.dart';
import 'package:glitch/data/updates/release_manifest.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('glitch_self_update_test_');
  });

  tearDown(() async {
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('ReleaseManifest APKs', () {
    test(
      'parses apks by ABI, rejects unsafe file names and picks by ABI order',
      () {
        final goodHash = 'a' * 64;
        final manifest = ReleaseManifest.tryParse(
          jsonEncode({
            'version': '1.4.0',
            'security': false,
            'play': false,
            'notes': {'en': 'Fixes.'},
            'apks': {
              'arm64-v8a': {
                'file': 'Glitch-1.4.0-arm64-v8a.apk',
                'sha256': goodHash.toUpperCase(),
                'size': 31 * 1024 * 1024,
              },
              'armeabi-v7a': {'file': '../evil.apk', 'sha256': goodHash},
              'x86_64': {
                'file': 'Glitch-1.4.0-x86_64.apk',
                'sha256': 'not-a-hash',
              },
            },
          }),
        );

        expect(manifest, isNotNull);
        expect(manifest!.apks.keys, ['arm64-v8a']);
        final apk = manifest.apkForAbis(['x86_64', 'arm64-v8a']);
        expect(apk?.file, 'Glitch-1.4.0-arm64-v8a.apk');
        expect(apk?.sha256, goodHash);
        expect(apk?.sizeMb, 31);
        expect(
          releaseAssetUri(manifest.version, apk!.file).toString(),
          'https://github.com/glitch-vpn/glitch/releases/download/v1.4.0/Glitch-1.4.0-arm64-v8a.apk',
        );
      },
    );
  });

  group('downloadVerifiedApk', () {
    test('downloads, reports progress, and verifies SHA-256', () async {
      // Three bursts of three chunks spaced 15 ms apart with 150 ms pauses:
      // chunks inside a burst fall under the 100 ms interval, including the
      // opening burst and the last chunk.
      const bursts = 3;
      const chunksPerBurst = 3;
      const chunkBytes = 16 * 1024;
      const totalChunks = bursts * chunksPerBurst;
      final payload = Uint8List.fromList(
        List<int>.generate(totalChunks * chunkBytes, (i) => i % 251),
      );
      final expectedHash = sha256.convert(payload).toString();
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      server.listen((request) async {
        request.response
          ..statusCode = HttpStatus.ok
          ..contentLength = payload.length
          ..bufferOutput = false;
        var offset = 0;
        for (var burst = 0; burst < bursts; burst++) {
          if (burst > 0) {
            await Future<void>.delayed(const Duration(milliseconds: 150));
          }
          for (var chunk = 0; chunk < chunksPerBurst; chunk++) {
            if (chunk > 0) {
              await Future<void>.delayed(const Duration(milliseconds: 15));
            }
            request.response.add(
              payload.sublist(offset, offset + chunkBytes),
            );
            await request.response.flush();
            offset += chunkBytes;
          }
        }
        await request.response.close();
      });

      final progress = <(int, int?)>[];
      final reportedAt = <Duration>[];
      final clock = Stopwatch()..start();
      final result = await downloadVerifiedApk(
        uri: Uri.http('127.0.0.1:${server.port}', '/update.apk'),
        fileName: 'Glitch-1.4.0-arm64-v8a.apk',
        expectedSha256: expectedHash,
        onProgress: (received, total) {
          progress.add((received, total));
          reportedAt.add(clock.elapsed);
        },
        cancellation: DownloadCancellation(),
        cacheDirectory: tempDir,
        allowHttpForTesting: true,
      );

      expect(result, isA<ApkDownloadReady>());
      final path = (result as ApkDownloadReady).filePath;
      expect(File(path).existsSync(), isTrue);
      expect(File(path).readAsBytesSync(), payload);
      expect(progress.first, (0, payload.length));
      expect(progress.last, (payload.length, payload.length));
      expect(progress.length, greaterThanOrEqualTo(bursts + 1));
      expect(progress.length, lessThan(totalChunks));
      for (var i = 1; i < progress.length; i++) {
        expect(progress[i].$1, greaterThan(progress[i - 1].$1));
        expect(progress[i].$2, payload.length);
      }
      var spaced = 0;
      for (var index = 1; index < reportedAt.length - 1; index++) {
        expect(
          reportedAt[index] - reportedAt[index - 1],
          greaterThanOrEqualTo(const Duration(milliseconds: 90)),
        );
        spaced++;
      }
      expect(spaced, greaterThanOrEqualTo(bursts - 1));
    });

    test('deletes the file and fails on SHA-256 mismatch', () async {
      final payload = Uint8List.fromList(utf8.encode('corrupted apk bytes'));
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      server.listen((request) async {
        request.response
          ..statusCode = HttpStatus.ok
          ..contentLength = payload.length
          ..add(payload);
        await request.response.close();
      });

      const fileName = 'Glitch-1.4.0-arm64-v8a.apk';
      final result = await downloadVerifiedApk(
        uri: Uri.http('127.0.0.1:${server.port}', '/update.apk'),
        fileName: fileName,
        expectedSha256: '0' * 64,
        onProgress: (_, _) {},
        cancellation: DownloadCancellation(),
        cacheDirectory: tempDir,
        allowHttpForTesting: true,
      );

      expect(result, isA<ApkDownloadHashMismatch>());
      expect(
        File(p.join(tempDir.path, 'self_update', fileName)).existsSync(),
        isFalse,
      );
    });

    test('cancel aborts download and deletes partial file', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final firstChunkSent = Completer<void>();
      final holdOpen = Completer<void>();
      addTearDown(() {
        if (!holdOpen.isCompleted) holdOpen.complete();
      });

      server.listen((request) async {
        request.response
          ..statusCode = HttpStatus.ok
          ..contentLength = 1024 * 1024;
        request.response.add(Uint8List(16 * 1024));
        await request.response.flush();
        if (!firstChunkSent.isCompleted) firstChunkSent.complete();
        await holdOpen.future;
      });

      final cancellation = DownloadCancellation();
      const fileName = 'Glitch-1.4.0-arm64-v8a.apk';
      final downloadFuture = downloadVerifiedApk(
        uri: Uri.http('127.0.0.1:${server.port}', '/update.apk'),
        fileName: fileName,
        expectedSha256: 'a' * 64,
        onProgress: (_, _) {},
        cancellation: cancellation,
        cacheDirectory: tempDir,
        allowHttpForTesting: true,
      );

      await firstChunkSent.future;
      cancellation.cancel();
      final result = await downloadFuture;
      expect(result, isA<ApkDownloadCancelled>());
      expect(
        File(p.join(tempDir.path, 'self_update', fileName)).existsSync(),
        isFalse,
      );
    });

    test('fails and deletes partial file on short download', () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(server.close);
      server.listen((request) async {
        final socket = await request.response.detachSocket(writeHeaders: false);
        socket.write(
          'HTTP/1.1 200 OK\r\n'
          'Content-Length: 10000\r\n'
          'Connection: close\r\n'
          '\r\n'
          'only-a-few-bytes',
        );
        await socket.flush();
        await socket.close();
      });

      const fileName = 'Glitch-1.4.0-arm64-v8a.apk';
      final result = await downloadVerifiedApk(
        uri: Uri.http('127.0.0.1:${server.port}', '/update.apk'),
        fileName: fileName,
        expectedSha256: 'a' * 64,
        onProgress: (_, _) {},
        cancellation: DownloadCancellation(),
        cacheDirectory: tempDir,
        allowHttpForTesting: true,
      );

      expect(result, isA<ApkDownloadNetworkFailed>());
      expect(
        File(p.join(tempDir.path, 'self_update', fileName)).existsSync(),
        isFalse,
      );
    });

    test(
      'fails on non-200 status and refuses plain http outside tests',
      () async {
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(server.close);
        server.listen((request) async {
          request.response.statusCode = HttpStatus.notFound;
          await request.response.close();
        });

        final notFound = await downloadVerifiedApk(
          uri: Uri.http('127.0.0.1:${server.port}', '/missing.apk'),
          fileName: 'Glitch-1.4.0-arm64-v8a.apk',
          expectedSha256: 'a' * 64,
          onProgress: (_, _) {},
          cancellation: DownloadCancellation(),
          cacheDirectory: tempDir,
          allowHttpForTesting: true,
        );
        expect(notFound, isA<ApkDownloadNetworkFailed>());

        final plainHttp = await downloadVerifiedApk(
          uri: Uri.http('example.com', '/update.apk'),
          fileName: 'Glitch-1.4.0-arm64-v8a.apk',
          expectedSha256: 'a' * 64,
          onProgress: (_, _) {},
          cancellation: DownloadCancellation(),
          cacheDirectory: tempDir,
        );
        expect(plainHttp, isA<ApkDownloadNetworkFailed>());
      },
    );

    test(
      'clears older versions from cache/self_update at the start of a download',
      () async {
        final staleDir = Directory(p.join(tempDir.path, 'self_update'))
          ..createSync(recursive: true);
        final staleApk = File(
          p.join(staleDir.path, 'Glitch-1.3.0-arm64-v8a.apk'),
        )..writeAsBytesSync([1, 2, 3]);

        final payload = Uint8List.fromList(utf8.encode('fresh apk bytes'));
        final expectedHash = sha256.convert(payload).toString();
        final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
        addTearDown(server.close);
        server.listen((request) async {
          request.response
            ..statusCode = HttpStatus.ok
            ..contentLength = payload.length
            ..add(payload);
          await request.response.close();
        });

        final result = await downloadVerifiedApk(
          uri: Uri.http('127.0.0.1:${server.port}', '/update.apk'),
          fileName: 'Glitch-1.4.0-arm64-v8a.apk',
          expectedSha256: expectedHash,
          onProgress: (_, _) {},
          cancellation: DownloadCancellation(),
          cacheDirectory: tempDir,
          allowHttpForTesting: true,
        );

        expect(result, isA<ApkDownloadReady>());
        expect(staleApk.existsSync(), isFalse);
        expect(
          File((result as ApkDownloadReady).filePath).existsSync(),
          isTrue,
        );
      },
    );
  });
}
