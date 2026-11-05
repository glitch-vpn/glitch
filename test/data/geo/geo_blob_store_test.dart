// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/geo/geo_blob_store.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory root;
  late GeoBlobStore store;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('geo_blob_');
    store = GeoBlobStore(() async => root);
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  Directory blobs() => Directory(p.join(root.path, 'geo', 'blobs'));

  List<File> blobFiles() =>
      blobs().existsSync()
          ? blobs()
              .listSync()
              .whereType<File>()
              .where((f) => f.path.endsWith('.dat'))
              .toList()
          : const [];

  Uint8List bytesOf(String content) => Uint8List.fromList(content.codeUnits);

  /// Stores [bytes] the way a download does: into a scratch file, then adopted
  /// under the digest of its content.
  Future<String> put(Uint8List bytes) async {
    final digest = sha256.convert(bytes).toString();
    final scratch = await store.createScratch();
    await scratch.writeAsBytes(bytes);
    await store.adopt(scratch, digest);
    store.release(digest);
    return digest;
  }

  group('the address is the content', () {
    test('a written blob is addressed by the sha256 of its bytes', () async {
      final bytes = bytesOf('geoip-payload');

      final digest = await put(bytes);

      expect(digest, sha256.convert(bytes).toString());
      expect(digest, matches(RegExp(r'^[0-9a-f]{64}$')));
    });

    test('a stored blob reads back byte for byte', () async {
      final bytes = bytesOf('geosite-payload');
      final digest = await put(bytes);

      expect(await store.read(digest), bytes);
    });

    test('a digest that was never stored reads back null', () async {
      expect(await store.read('0' * 64), isNull);
    });

    test('the file lives under geo/blobs, named by its digest', () async {
      final digest = await put(bytesOf('x'));

      final file = await store.fileFor(digest);
      expect(p.basename(file.path), '$digest.dat');
      expect(p.dirname(file.path), blobs().path);
      expect(await file.exists(), isTrue);
    });
  });

  group('same content, one blob', () {
    test('identical bytes land on one path', () async {
      final first = await put(bytesOf('same'));
      final again = await put(bytesOf('same'));

      expect(again, first);
      expect(blobFiles(), hasLength(1));
    });

    test('different content is a different blob', () async {
      await put(bytesOf('one'));
      await put(bytesOf('two'));

      expect(blobFiles(), hasLength(2));
    });

    test('a present blob is not rewritten', () async {
      final bytes = bytesOf('immutable');
      final digest = await put(bytes);

      // Corrupt the stored blob, then ask for the same content again. A rewrite
      // would restore the original; skipping the write leaves the sentinel.
      final file = await store.fileFor(digest);
      await file.writeAsBytes(bytesOf('sentinel'));

      final again = await put(bytes);

      expect(again, digest);
      expect(await store.read(digest), bytesOf('sentinel'));
    });
  });

  group('a scratch file', () {
    test('is adopted by name and leaves no scratch file behind', () async {
      final digest = await put(bytesOf('held'));

      expect(await store.read(digest), bytesOf('held'));
      expect(blobs().listSync().map((entry) => p.basename(entry.path)), [
        '$digest.dat',
      ]);
    });

    test(
      'is adopted under a digest the sweep spares until it is released',
      () async {
        final bytes = bytesOf('held, not yet recorded');
        final digest = sha256.convert(bytes).toString();
        final scratch = await store.createScratch();
        await scratch.writeAsBytes(bytes);
        await store.adopt(scratch, digest);

        await store.sweepExcept(const {});
        expect(await store.read(digest), bytes);

        store.release(digest);
        await store.sweepExcept(const {});
        expect(await store.read(digest), isNull);
      },
    );

    test('survives a sweep while it is being filled', () async {
      final scratch = await store.createScratch();
      await scratch.writeAsBytes(bytesOf('half a download'));

      await store.sweepExcept(const {});

      expect(await scratch.exists(), isTrue);
    });

    test('is deleted by discard and then swept like any other', () async {
      final scratch = await store.createScratch();

      await store.discard(scratch);

      expect(await scratch.exists(), isFalse);
    });

    test('is swept once its work is over and it was left behind', () async {
      final scratch = await store.createScratch();
      await scratch.writeAsBytes(bytesOf('abandoned'));
      final restarted = GeoBlobStore(() async => root);

      await restarted.sweepExcept(const {});

      expect(await scratch.exists(), isFalse);
    });
  });
}
