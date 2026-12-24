// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/geo/geo_blob_store.dart';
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
    return digest;
  }

  Future<Uint8List> contentOf(String digest) async =>
      (await store.fileFor(digest)).readAsBytes();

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

      expect(await contentOf(digest), bytes);
    });

    test('a digest that was never stored has no blob', () async {
      expect(await store.whole('0' * 64, bytes: null), isNull);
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

    for (final (damage, left) in [
      ('cut short', 'who'),
      ('emptied', ''),
      ('of the right length', 'WHOLE'),
    ]) {
      test('a blob $damage gives way to the same content', () async {
        final digest = await put(bytesOf('whole'));
        await (await store.fileFor(digest)).writeAsBytes(bytesOf(left));

        expect(await put(bytesOf('whole')), digest);
        expect(await contentOf(digest), bytesOf('whole'));
      });
    }
  });

  group('a scratch file', () {
    test('is adopted by name and leaves no scratch file behind', () async {
      final digest = await put(bytesOf('held'));

      expect(await contentOf(digest), bytesOf('held'));
      expect(blobs().listSync().map((entry) => p.basename(entry.path)), [
        '$digest.dat',
      ]);
    });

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

    test('a crash left behind is swept', () async {
      final scratch = await store.createScratch();

      await GeoBlobStore(() async => root).sweepExcept(const {});

      expect(await scratch.exists(), isFalse);
    });
  });

  test('a sweep ends quietly where the system clears the folder under it', () {
    return IOOverrides.runZoned(
      () => expectLater(store.sweepExcept(const {}), completes),
      createDirectory: _ClearedDirectory.new,
    );
  });

  test('a listed folder that was cleared meanwhile holds nothing', () {
    final gone = Directory(p.join(root.path, 'gone'));

    expect(listWhileThere(gone), emitsDone);
  });

  group('taking turns', () {
    test('a sweep whose reading of the rows began before a blob was adopted '
        'and recorded leaves it', () async {
      final recorded = <String>{};
      final digest = sha256.convert(bytesOf('landing')).toString();
      final scratch = await store.createScratch();
      await scratch.writeAsBytes(bytesOf('landing'));

      final adopting = store.inTurn(() async {
        await store.adopt(scratch, digest);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        recorded.add(digest);
      });
      final sweeping = store.inTurn(() => store.sweepExcept({...recorded}));
      await Future.wait([adopting, sweeping]);

      expect(await contentOf(digest), bytesOf('landing'));
    });

    test('one that throws lets the next begin', () async {
      final failing = store.inTurn<void>(() => throw StateError('boom'));
      final next = store.inTurn(() async => 'done');

      await expectLater(failing, throwsStateError);
      expect(await next, 'done');
    });
  });

  group('a report of damage', () {
    test('deletes the damaged blob', () async {
      final digest = await put(bytesOf('whole'));
      await (await store.fileFor(digest)).writeAsBytes(bytesOf('WHOLE'));

      expect(await store.soundOrDropped(digest), isNull);
      expect(await (await store.fileFor(digest)).exists(), isFalse);
    });

    test('that comes after the repair deletes nothing', () async {
      final digest = await put(bytesOf('whole'));

      expect(await store.soundOrDropped(digest), isNotNull);
      expect(await contentOf(digest), bytesOf('whole'));
    });
  });
}

/// Created, and gone by the time it is listed.
class _ClearedDirectory extends Fake implements Directory {
  _ClearedDirectory(this.path);

  @override
  final String path;

  @override
  Future<Directory> create({bool recursive = false}) async => this;

  @override
  Stream<FileSystemEntity> list({
    bool recursive = false,
    bool followLinks = true,
  }) => Stream.error(PathNotFoundException(path, const OSError()));
}
