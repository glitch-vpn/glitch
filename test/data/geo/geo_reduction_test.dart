// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/geo/geo_dat.dart';
import 'package:glitch_vpn/data/geo/geo_reduction.dart';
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

  test('agrees with geoSlice and geoInventory on the same bytes', () async {
    final source = datOf([
      record('cn', entries: 4),
      record('ru', entries: 2),
      record('ads', entries: 7),
    ]);

    final reduction = await reduce(source, {'ads', 'ru'});

    expect(held(), geoSlice(source, {'ads', 'ru'}, ensureCn: false));
    final inventory = geoInventory(source, GeoTagKind.site);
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
      'an entry whose length wraps past the end of the file':
          Uint8List.fromList([
            0x0A,
            0x0E,
            0x0A,
            0x02,
            0x72,
            0x75,
            0x12,
            ...List.filled(8, 0xFF),
            0x7F,
          ]),
      'a country code of negative length': Uint8List.fromList([
        0x0A,
        0x0C,
        0x0A,
        ...List.filled(9, 0xFF),
        0x01,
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
}
