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

  group('the address is the content', () {
    test('a written blob is addressed by the sha256 of its bytes', () async {
      final bytes = bytesOf('geoip-payload');

      final digest = await store.write(bytes);

      expect(digest, sha256.convert(bytes).toString());
      expect(digest, matches(RegExp(r'^[0-9a-f]{64}$')));
    });

    test('a stored blob reads back byte for byte', () async {
      final bytes = bytesOf('geosite-payload');
      final digest = await store.write(bytes);

      expect(await store.read(digest), bytes);
    });

    test('a digest that was never stored reads back null', () async {
      expect(await store.read('0' * 64), isNull);
    });

    test('the file lives under geo/blobs, named by its digest', () async {
      final digest = await store.write(bytesOf('x'));

      final file = await store.fileFor(digest);
      expect(p.basename(file.path), '$digest.dat');
      expect(p.dirname(file.path), blobs().path);
      expect(await file.exists(), isTrue);
    });
  });

  group('same content, one blob', () {
    test('identical bytes land on one path', () async {
      final first = await store.write(bytesOf('same'));
      final again = await store.write(bytesOf('same'));

      expect(again, first);
      expect(blobFiles(), hasLength(1));
    });

    test('different content is a different blob', () async {
      await store.write(bytesOf('one'));
      await store.write(bytesOf('two'));

      expect(blobFiles(), hasLength(2));
    });

    test('a present blob is not rewritten', () async {
      final bytes = bytesOf('immutable');
      final digest = await store.write(bytes);

      // Corrupt the stored blob, then ask for the same content again. A rewrite
      // would restore the original; skipping the write leaves the sentinel.
      final file = await store.fileFor(digest);
      await file.writeAsBytes(bytesOf('sentinel'));

      final again = await store.write(bytes);

      expect(again, digest);
      expect(await store.read(digest), bytesOf('sentinel'));
    });
  });
}
