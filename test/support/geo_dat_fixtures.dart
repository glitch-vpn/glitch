// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:typed_data';

/// By-hand `.dat` framing for the geo tests: a GeoIPList / GeoSiteList is a run
/// of `field #1, wire 2` records, each a country_code and its entries. The
/// readers are exercised against the format, not against their own writer.

List<int> varint(int value) {
  final out = <int>[];
  var v = value;
  while (true) {
    final b = v & 0x7f;
    v >>= 7;
    if (v == 0) {
      out.add(b);
      break;
    }
    out.add(b | 0x80);
  }
  return out;
}

/// Frames one record: country_code [tag] then [entries] field-#2 payloads, each
/// a domain of one letter or an IPv4 network.
Uint8List record(String tag, {int entries = 0, bool addresses = false}) {
  final body = BytesBuilder();
  final tagBytes = utf8.encode(tag);
  body.addByte(0x0A);
  body.add(varint(tagBytes.length));
  body.add(tagBytes);
  for (var i = 0; i < entries; i++) {
    final payload =
        addresses
            ? [10, 4, 192, 0, 2, i % 256, 16, 32]
            : [0x12, 0x01, 0x41 + i % 26];
    body.addByte(0x12);
    body.add(varint(payload.length));
    body.add(payload);
  }
  final bodyBytes = body.toBytes();

  final framed = BytesBuilder();
  framed.addByte(0x0A);
  framed.add(varint(bodyBytes.length));
  framed.add(bodyBytes);
  return framed.toBytes();
}

Uint8List recordWithEntry(String tag, List<int> entry) {
  final code = utf8.encode(tag);
  final body = [
    10,
    ...varint(code.length),
    ...code,
    18,
    ...varint(entry.length),
    ...entry,
  ];
  return Uint8List.fromList([10, ...varint(body.length), ...body]);
}

/// Concatenates framed [records] into one buffer.
Uint8List datOf(List<Uint8List> records) {
  final out = BytesBuilder();
  for (final r in records) {
    out.add(r);
  }
  return out.toBytes();
}

/// The records of [dat] in order: the tag as it is written, how many entries
/// and how many framed bytes each has.
List<({String tag, int entries, int bytes})> recordsOf(Uint8List dat) {
  var offset = 0;
  int readVarint() {
    var value = 0;
    for (var shift = 0; ; shift += 7) {
      final byte = dat[offset++];
      value |= (byte & 0x7f) << shift;
      if (byte & 0x80 == 0) return value;
    }
  }

  final records = <({String tag, int entries, int bytes})>[];
  while (offset < dat.length) {
    final start = offset;
    if (readVarint() != 0x0A) throw FormatException('not a record', dat, start);
    final length = readVarint();
    final end = offset + length;
    String? tag;
    var entries = 0;
    while (offset < end) {
      final field = readVarint();
      final size = readVarint();
      if (field == 0x0A) {
        tag = utf8.decode(dat.sublist(offset, offset + size));
      }
      if (field == 0x12) entries++;
      offset += size;
    }
    records.add((tag: tag!, entries: entries, bytes: end - start));
  }
  return records;
}

/// A file cut off in its first record: the length names a body that is not
/// there.
final truncatedGeoFile = Uint8List.fromList(const [0x0A, 0x05, 0x0A]);
