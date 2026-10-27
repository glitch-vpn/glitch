// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// Fixtures are the raw wire bytes of a GeoIPList / GeoSiteList, framed by hand
// so the reader is tested against the format and not against its own writer.
// The one check these cannot make is that mihomo actually loads a slice — that
// is the DoD live Windows run, where the geoip/geosite pair must be accepted.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/geo/geo_dat.dart';

import '../../support/geo_dat_fixtures.dart';

/// The exact bytes `geoSlice` appends for an injected empty `cn` record.
const _emptyCn = [0x0A, 0x04, 0x0A, 0x02, 0x43, 0x4E];

void main() {
  group('geoInventory', () {
    test('reports tag, entry count and framed byte length per record', () {
      final cn = record('cn', entries: 2);
      final ru = record('ru', entries: 3);
      final us = record('us');
      final specs = geoInventory(datOf([cn, ru, us]), GeoTagKind.ip);

      expect(specs.map((s) => s.tag), ['cn', 'ru', 'us']);
      expect(specs.map((s) => s.entries), [2, 3, 0]);
      expect(specs.map((s) => s.bytes), [cn.length, ru.length, us.length]);
      expect(specs.map((s) => s.kind), everyElement(GeoTagKind.ip));
    });

    test('preserves tag case verbatim', () {
      final specs = geoInventory(record('RU', entries: 1), GeoTagKind.site);

      expect(specs.single.tag, 'RU');
    });

    test('reads fields in any order', () {
      // Field #2 (0x12) before field #1 (0x0A) — same record, reordered.
      final body = BytesBuilder();
      body.addByte(0x12);
      body.add(varint(1));
      body.addByte(0x41);
      body.addByte(0x0A);
      body.add(varint(2));
      body.add(utf8.encode('ru'));
      final bodyBytes = body.toBytes();
      final framed = datOf([
        Uint8List.fromList([0x0A, ...varint(bodyBytes.length)]),
        bodyBytes,
      ]);

      final specs = geoInventory(framed, GeoTagKind.ip);
      expect(specs.single.tag, 'ru');
      expect(specs.single.entries, 1);
    });
  });

  group('geoSlice', () {
    final cn = record('cn', entries: 2);
    final ru = record('ru', entries: 3);
    final us = record('us', entries: 1);
    final all = datOf([cn, ru, us]);

    test('keeps only named tags, verbatim, in source order', () {
      final sliced = geoSlice(all, {'us', 'ru'}, ensureCn: false);

      expect(sliced, datOf([ru, us]));
    });

    test('matches case-insensitively', () {
      final upper = record('RU', entries: 2);
      final sliced = geoSlice(datOf([upper, us]), {'ru'}, ensureCn: false);

      expect(sliced, upper);
    });

    test('appends the 6-byte empty cn only when no cn is kept', () {
      final sliced = geoSlice(all, {'ru', 'us'}, ensureCn: true);

      expect(sliced, datOf([ru, us, Uint8List.fromList(_emptyCn)]));
      expect(sliced.sublist(sliced.length - 6), _emptyCn);
    });

    test('never appends the empty cn ahead of a kept real cn', () {
      final sliced = geoSlice(all, {'cn', 'ru'}, ensureCn: true);

      expect(sliced, datOf([cn, ru]));
      final specs = geoInventory(sliced, GeoTagKind.ip);
      expect(specs.map((s) => s.tag), ['cn', 'ru']);
      expect(specs.first.entries, 2, reason: 'the real cn, not the empty one');
    });

    test('does not inject cn when ensureCn is false', () {
      final sliced = geoSlice(all, {'ru'}, ensureCn: false);

      expect(sliced, ru);
    });

    test('injects cn when it is requested but absent from the source', () {
      final sliced = geoSlice(datOf([ru, us]), {'cn', 'ru'}, ensureCn: true);

      expect(sliced, datOf([ru, Uint8List.fromList(_emptyCn)]));
    });

    test('yields an empty buffer when nothing matches', () {
      expect(geoSlice(all, {'de'}, ensureCn: false), isEmpty);
    });

    test('keeps no record whose raw tag is not a code, whatever it '
        'lower-cases to', () {
      // U+212A KELVIN SIGN lower-cases to a plain k.
      final kelvin = record('\u212Ax');
      final ru = record('ru');

      final sliced = geoSlice(datOf([kelvin, ru]), {
        'kx',
        'ru',
      }, ensureCn: false);

      expect(sliced, ru);
    });
  });

  group('geoPrefixTags', () {
    final prefixed = geoPrefixTags(
      datOf([record('ru', entries: 2), record('US', entries: 1)]),
      'g3_',
    );

    test('puts the prefix before every tag and writes it upper-case', () {
      final specs = geoInventory(prefixed, GeoTagKind.ip);

      expect(specs.map((s) => s.tag), ['G3_RU', 'G3_US']);
    });

    test('keeps the entries of every record', () {
      final specs = geoInventory(prefixed, GeoTagKind.ip);

      expect(specs.map((s) => s.entries), [2, 1]);
    });

    test('an empty slice stays empty', () {
      expect(geoPrefixTags(Uint8List(0), 'g0_'), isEmpty);
    });

    test('rejects malformed input the way geoSlice does', () {
      expect(
        () =>
            geoPrefixTags(Uint8List.fromList(const [0x0A, 0x05, 0x0A]), 'g0_'),
        throwsA(isA<GeoDatFailure>()),
      );
    });
  });

  group('geoSliceIsSound', () {
    final cn = record('cn', entries: 2);
    final ru = record('ru', entries: 3);
    final us = record('us', entries: 1);
    final all = datOf([cn, ru, us]);

    test(
      'accepts a slice whose tag set matches, cn included when injected',
      () {
        final sliced = geoSlice(all, {'ru', 'us'}, ensureCn: true);

        expect(geoSliceIsSound(sliced, {'ru', 'us'}, ensureCn: true), isTrue);
      },
    );

    test('accepts a slice with no injection expected', () {
      final sliced = geoSlice(all, {'ru', 'us'}, ensureCn: false);

      expect(geoSliceIsSound(sliced, {'ru', 'us'}, ensureCn: false), isTrue);
    });

    test('rejects a slice missing a tag the caller expected', () {
      final sliced = geoSlice(all, {'ru'}, ensureCn: false);

      expect(geoSliceIsSound(sliced, {'ru', 'us'}, ensureCn: false), isFalse);
    });

    test('rejects a slice carrying a tag the caller did not expect', () {
      final sliced = geoSlice(all, {'ru', 'us'}, ensureCn: false);

      expect(geoSliceIsSound(sliced, {'ru'}, ensureCn: false), isFalse);
    });

    test('rejects a corrupted slice rather than throwing', () {
      final sliced = geoSlice(all, {'ru', 'us'}, ensureCn: false);
      final corrupted = Uint8List.fromList(sliced);
      corrupted[1] = 0x7f; // record length now reaches past the buffer

      expect(
        geoSliceIsSound(corrupted, {'ru', 'us'}, ensureCn: false),
        isFalse,
      );
    });
  });

  group('malformed input', () {
    test('truncated varint throws the typed failure', () {
      expect(
        () => geoInventory(Uint8List.fromList([0x0A]), GeoTagKind.ip),
        throwsA(isA<GeoDatFailure>()),
      );
    });

    test('record length past the end throws the typed failure', () {
      // key 0x0A, length 5, but only 4 body bytes follow.
      final bytes = Uint8List.fromList([0x0A, 0x05, 0x0A, 0x02, 0x63, 0x6E]);

      expect(
        () => geoInventory(bytes, GeoTagKind.ip),
        throwsA(isA<GeoDatFailure>()),
      );
    });

    test('a non-#1 top-level field throws the typed failure', () {
      // key 0x12 = field #2, wire 2 — not allowed at the top level.
      final bytes = Uint8List.fromList([0x12, 0x02, 0x63, 0x6E]);

      expect(
        () => geoInventory(bytes, GeoTagKind.ip),
        throwsA(isA<GeoDatFailure>()),
      );
    });

    test('an unknown wire type inside a record throws the typed failure', () {
      // record body: field #3 wire 3 (group start, unsupported), then cn.
      final body = BytesBuilder();
      body.addByte((3 << 3) | 3);
      body.addByte(0x0A);
      body.add(varint(2));
      body.add(utf8.encode('cn'));
      final bodyBytes = body.toBytes();
      final framed = datOf([
        Uint8List.fromList([0x0A, ...varint(bodyBytes.length)]),
        bodyBytes,
      ]);

      expect(
        () => geoInventory(framed, GeoTagKind.ip),
        throwsA(isA<GeoDatFailure>()),
      );
    });

    test('a record without a country_code throws the typed failure', () {
      // record body: one field #2 entry, no field #1.
      final body = BytesBuilder();
      body.addByte(0x12);
      body.add(varint(1));
      body.addByte(0x41);
      final bodyBytes = body.toBytes();
      final framed = datOf([
        Uint8List.fromList([0x0A, ...varint(bodyBytes.length)]),
        bodyBytes,
      ]);

      expect(
        () => geoInventory(framed, GeoTagKind.ip),
        throwsA(isA<GeoDatFailure>()),
      );
    });

    test('geoSlice rejects malformed input the same way', () {
      expect(
        () => geoSlice(Uint8List.fromList([0x0A]), {'cn'}, ensureCn: false),
        throwsA(isA<GeoDatFailure>()),
      );
    });
  });
}
