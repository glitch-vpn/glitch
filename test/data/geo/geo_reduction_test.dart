// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/geo/geo_reduction.dart';
import 'package:path/path.dart' as p;

import '../../support/geo_dat_fixtures.dart';

void main() {
  late Directory directory;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('geo_reduction_test');
  });

  tearDown(() => directory.delete(recursive: true));

  Future<GeoReduction> reduce(
    Uint8List source,
    Set<String> wanted, {
    GeoTagKind kind = GeoTagKind.site,
  }) {
    final input = File(p.join(directory.path, 'source.dat'))
      ..writeAsBytesSync(source);
    return reduceGeoFile(
      source: input,
      destination: File(p.join(directory.path, 'held.dat')),
      wanted: wanted,
      kind: kind,
    );
  }

  Uint8List held() =>
      File(p.join(directory.path, 'held.dat')).readAsBytesSync();

  test(
    'keeps exactly the wanted records, verbatim and in source order',
    () async {
      final cn = record('cn', entries: 2);
      final ru = record('ru', entries: 3);
      final us = record('us', entries: 1);

      final reduction = await reduce(datOf([cn, ru, us]), {'us', 'cn'});

      expect(held(), datOf([cn, us]));
      expect(reduction.bytes, cn.length + us.length);
      expect(reduction.sha256, sha256.convert(datOf([cn, us])).toString());
    },
  );

  test('lists every record of the source and marks the held ones', () async {
    final reduction = await reduce(
      datOf([record('CN', entries: 2), record('RU', entries: 3)]),
      {'ru'},
    );

    expect([for (final tag in reduction.tags) tag.tag], ['CN', 'RU']);
    expect([for (final tag in reduction.tags) tag.held], [false, true]);
    expect([for (final tag in reduction.tags) tag.entries], [2, 3]);
    expect(reduction.tags.every((tag) => tag.kind == GeoTagKind.site), isTrue);
  });

  test('matches case-insensitively', () async {
    final upper = record('RU', entries: 1);

    await reduce(datOf([upper]), {'Ru'});

    expect(held(), upper);
  });

  test('never keeps a record whose tag the engines cannot seek', () async {
    final spaced = record('r u', entries: 1);

    final reduction = await reduce(datOf([spaced]), {'r u'});

    expect(held(), isEmpty);
    expect(reduction.tags.single.held, isFalse);
  });

  test(
    'wanting nothing writes an empty file and still lists the tags',
    () async {
      final reduction = await reduce(datOf([record('ru'), record('us')]), {});

      expect(held(), isEmpty);
      expect(reduction.bytes, 0);
      expect(reduction.sha256, sha256.convert(const <int>[]).toString());
      expect(reduction.tags, hasLength(2));
    },
  );

  test('counts the entries and the bytes of every record', () async {
    final source = datOf([
      record('cn', entries: 4),
      record('ru', entries: 2),
      record('ads', entries: 7),
    ]);

    final reduction = await reduce(source, {'ads', 'ru'});

    final inventory = recordsOf(source);
    expect(
      [for (final tag in reduction.tags) (tag.tag, tag.entries, tag.bytes)],
      [for (final tag in inventory) (tag.tag, tag.entries, tag.bytes)],
    );
  });

  test('reads a record far larger than its window and one after it', () async {
    final big = record('big', entries: 120000);
    final after = record('after', entries: 1);
    expect(big.length, greaterThan(256 * 1024));

    final reduction = await reduce(datOf([big, after]), {'big', 'after'});

    expect(held(), datOf([big, after]));
    expect(reduction.tags.first.entries, 120000);
  });

  test('a record of codes alone is refused, not kept in memory', () async {
    final body = Uint8List(4 << 20);
    for (var offset = 0; offset < body.length; offset += 2) {
      body[offset] = 0x0A;
    }
    final source = Uint8List.fromList([0x0A, ...varint(body.length), ...body]);

    await expectLater(reduce(source, const {}), throwsA(isA<GeoDatFailure>()));
  });

  group('a record whose name cannot be told for certain', () {
    List<int> name(String code) => lengthDelimited(1, code.codeUnits);
    final entry = lengthDelimited(2, [0x41]);
    for (final MapEntry(key: what, value: body)
        in {
          'two names': [...name('ru'), ...entry, ...name('us')],
          'one name twice': [...name('ru'), ...entry, ...name('ru')],
          'an empty second name': [...name('ru'), ...entry, ...name('')],
          'a second name past every length': [
            ...name('ru'),
            ...name('a' * 1025),
            ...name('us'),
            ...entry,
          ],
          'a second name after a group': [
            ...name('ru'),
            ...[0x1B, 0x1C],
            ...name('us'),
            ...entry,
          ],
        }.entries) {
      test('is left out, and the others stay: $what', () async {
        final unsure = Uint8List.fromList(lengthDelimited(1, body));
        final sound = record('cn', entries: 1);
        final source = datOf([unsure, sound]);

        final reduction = await reduce(source, {'ru', 'us', 'cn'});

        expect([for (final tag in reduction.tags) tag.tag], ['cn']);
        expect(held(), sound);

        // A file held whole goes into the merged one with no cut before it.
        final whole = File(p.join(directory.path, 'source.dat'));
        final merged = File(p.join(directory.path, 'merged.dat'));
        final writer = GeoMergeWriter(merged);
        expect(writer.add(whole, {'ru', 'us', 'cn'}, prefix: 'g1_'), {'g1_cn'});
        writer
          ..finish()
          ..close();
        expect(merged.readAsBytesSync(), record('G1_CN', entries: 1));
        expect(geoCodesIn(whole), {'cn'});
      });
    }
  });

  test('a tag listed twice is one row that is held when either is', () async {
    final first = record('ru', entries: 1);
    final second = record('ru', entries: 2);

    final reduction = await reduce(datOf([first, second]), {'ru'});

    expect(reduction.tags, hasLength(1));
    expect(reduction.tags.single.entries, 3);
    expect(held(), datOf([first, second]));
  });

  test('twenty megabytes of tiny kept records are cut in seconds', () async {
    final one = record('ru');
    final source = Uint8List(one.length * 3000000);
    for (var offset = 0; offset < source.length; offset += one.length) {
      source.setRange(offset, offset + one.length, one);
    }
    final watch = Stopwatch()..start();

    final reduction = await reduce(source, {'ru'});

    expect(reduction.bytes, source.length);
    expect(reduction.sha256, sha256.convert(source).toString());
    // Writing and hashing each record on its own takes about eighteen seconds
    // on a desktop; buffered, a loaded CI runner takes six.
    expect(watch.elapsed, lessThan(const Duration(seconds: 12)));
  });

  test('an empty source is an empty list', () async {
    final reduction = await reduce(Uint8List(0), {'ru'});

    expect(reduction.tags, isEmpty);
    expect(held(), isEmpty);
  });

  group('a source that is not a list', () {
    final broken = <String, Uint8List>{
      'html': Uint8List.fromList('<html>nope</html>'.codeUnits),
      'a frame running past the end': Uint8List.fromList([0x0A, 0x7f, 0x0A]),
      'a truncated varint': Uint8List.fromList([0x0A]),
      'a length that overflows to a negative one': Uint8List.fromList([
        0x0A,
        ...List.filled(9, 0xFF),
        0x01,
      ]),
      'a country code of negative length': Uint8List.fromList([
        0x0A,
        0x0C,
        0x0A,
        ...List.filled(9, 0xFF),
        0x01,
      ]),
      'a field of an unknown wire type': Uint8List.fromList([
        0x0A,
        0x05,
        0x1B,
        ...[0x0A, 0x02, 0x72, 0x75],
      ]),
      'a record without a country code': Uint8List.fromList([
        0x0A,
        0x03,
        0x12,
        0x01,
        0x41,
      ]),
    };
    for (final MapEntry(:key, :value) in broken.entries) {
      test('is refused: $key', () {
        expect(reduce(value, {'ru'}), throwsA(isA<GeoDatFailure>()));
      });
    }
  });

  test('a list broken past its code goes into the merged file under its name, '
      'with the others whole', () async {
    final broken = Uint8List.fromList([
      ...[0x0A, 0x0E, 0x0A, 0x02, 0x72, 0x75],
      ...[0x12, ...List.filled(8, 0xFF), 0x7F],
    ]);
    await reduce(datOf([broken, record('us', entries: 1)]), {'ru', 'us'});

    final merged = File(p.join(directory.path, 'merged.dat'));
    GeoMergeWriter(merged)
      ..add(File(p.join(directory.path, 'held.dat')), {
        'ru',
        'us',
      }, prefix: 'g1_')
      ..finish()
      ..close();

    expect(geoCodesIn(merged), {'g1_ru', 'g1_us'});
    final body = [...lengthDelimited(1, 'G1_RU'.codeUnits), ...broken.skip(6)];
    expect(merged.readAsBytesSync(), [
      ...lengthDelimited(1, body),
      ...record('G1_US', entries: 1),
    ]);
  });

  group('GeoMergeWriter', () {
    File source(String name, List<Uint8List> records) =>
        File(p.join(directory.path, name))..writeAsBytesSync(datOf(records));

    File merged() => File(p.join(directory.path, 'merged.dat'));

    test('renames each wanted code, whole and upper-case, and keeps its '
        'entries', () {
      final first = source('first.dat', [
        record('cn', entries: 4),
        record('Ru', entries: 2),
        record('us', entries: 1),
      ]);
      final second = source('second.dat', [record('ru', entries: 7)]);
      final destination = merged();

      final writer = GeoMergeWriter(destination);
      expect(writer.add(first, {'cn', 'ru'}, prefix: 'g1_'), {
        'g1_cn',
        'g1_ru',
      });
      expect(writer.add(second, {'ru', 'missing'}, prefix: 'g2_'), {'g2_ru'});
      writer
        ..finish()
        ..close();

      final bytes = destination.readAsBytesSync();
      expect(
        [for (final record in recordsOf(bytes)) (record.tag, record.entries)],
        [('G1_CN', 4), ('G1_RU', 2), ('G2_RU', 7)],
      );
      expect(geoCodesIn(destination), {'g1_cn', 'g1_ru', 'g2_ru'});
    });

    test('keeps a code written after the entries, once', () {
      final late = source('late.dat', [
        Uint8List.fromList([
          ...[0x0A, 0x09],
          ...[0x12, 0x03, 0x41, 0x41, 0x41],
          ...[0x0A, 0x02, 0x72, 0x75],
        ]),
      ]);
      final destination = merged();

      GeoMergeWriter(destination)
        ..add(late, {'ru'}, prefix: 'g1_')
        ..finish()
        ..close();

      expect(recordsOf(destination.readAsBytesSync()).first, (
        tag: 'G1_RU',
        entries: 1,
        bytes: 14,
      ));
    });

    test('writes one record of a file two groups read', () {
      final shared = source('shared.dat', [record('ru', entries: 1)]);
      final destination = merged();

      GeoMergeWriter(destination)
        ..add(shared, {'ru'}, prefix: 'g1_')
        ..add(shared, {'ru'}, prefix: 'g1_')
        ..finish()
        ..close();

      expect(recordsOf(destination.readAsBytesSync()), hasLength(1));
    });

    test('refuses a source that is not a list', () {
      final broken = File(p.join(directory.path, 'broken.dat'))
        ..writeAsBytesSync(truncatedGeoFile);
      final writer = GeoMergeWriter(merged());
      addTearDown(writer.close);

      expect(
        () => writer.add(broken, {'ru'}, prefix: 'g1_'),
        throwsA(isA<GeoDatFailure>()),
      );
    });
  });
}
