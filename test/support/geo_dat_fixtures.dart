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

/// Frames one record: country_code [tag] then [entries] dummy field-#2 payloads.
Uint8List record(String tag, {int entries = 0}) {
  final body = BytesBuilder();
  final tagBytes = utf8.encode(tag);
  body.addByte(0x0A);
  body.add(varint(tagBytes.length));
  body.add(tagBytes);
  for (var i = 0; i < entries; i++) {
    final payload = List<int>.filled(3, 0x41 + i);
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

/// Concatenates framed [records] into one buffer.
Uint8List datOf(List<Uint8List> records) {
  final out = BytesBuilder();
  for (final r in records) {
    out.add(r);
  }
  return out.toBytes();
}

/// A file cut off in its first record: the length names a body that is not
/// there.
final truncatedGeoFile = Uint8List.fromList(const [0x0A, 0x05, 0x0A]);
