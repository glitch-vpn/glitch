// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:typed_data';

import '../db/tables.dart' show GeoTagKind;
import '../repositories/geo_repository.dart' show GeoTagSpec;
import 'geo_file_tags.dart' show isGeoCodeTag;

/// A `.dat` buffer that is not a well-formed GeoIPList / GeoSiteList.
///
/// Every buffer access below is bounds-checked, so a truncated varint, a length
/// reaching past the end, an unknown wire type or a non-UTF-8 tag surface as
/// this type — never a `RangeError` or `FormatException` escaping. `offset`
/// names where parsing gave up; the buffer holds public geo lists, so no
/// fragment of it is carried in the message.
final class GeoDatFailure implements Exception {
  const GeoDatFailure(this.reason, this.offset);

  final String reason;
  final int offset;

  @override
  String toString() => 'GeoDatFailure($reason @ $offset)';
}

/// The empty `cn` record mihomo needs a `geoip`/`geosite` file to carry when a
/// slice references no real `cn` — framed country_code "CN", as the published
/// lists write it, with zero entries.
/// Appended, never prepended, so a real `cn` kept from the source always loads
/// first (the loader returns the first match).
const _emptyCnRecord = [0x0A, 0x04, 0x0A, 0x02, 0x43, 0x4E];

/// One [GeoTagSpec] per top-level record: its tag verbatim, how many field-#2
/// entries (cidr for geoip, domain for geosite) it holds, and the framed byte
/// length of the record. [kind] is stamped onto every spec — it is not derivable
/// from the bytes, which are structurally identical for geoip and geosite.
List<GeoTagSpec> geoInventory(Uint8List bytes, GeoTagKind kind) => [
  for (final record in _records(bytes))
    GeoTagSpec(
      kind: kind,
      tag: record.tag,
      entries: record.entries,
      bytes: record.bytes,
    ),
];

/// The framed bytes of every record whose tag is in [tags], copied verbatim in
/// source order, concatenated into a fresh GeoIPList / GeoSiteList. Matching is
/// case-insensitive: a source `RU` record matches a `ru` in [tags]. A record
/// whose raw tag is not a code the engines read ([isGeoCodeTag]) is never kept,
/// whatever it lower-cases to.
///
/// With [ensureCn] and no record tagged `cn` kept, [_emptyCnRecord] is appended
/// last. A real `cn` that was kept is emitted as-is and never duplicated.
Uint8List geoSlice(
  Uint8List bytes,
  Set<String> tags, {
  required bool ensureCn,
}) {
  final wanted = {for (final tag in tags) tag.toLowerCase()};
  final out = BytesBuilder();
  var keptCn = false;
  var offset = 0;

  while (offset < bytes.length) {
    final record = _frame(bytes, offset);
    final rawTag = _scan(bytes, record.bodyStart, record.end).tag;
    final tag = rawTag.toLowerCase();
    if (isGeoCodeTag(rawTag) && wanted.contains(tag)) {
      out.add(Uint8List.sublistView(bytes, offset, record.end));
      keptCn = keptCn || tag == 'cn';
    }
    offset = record.end;
  }

  if (ensureCn && !keptCn) out.add(_emptyCnRecord);
  return out.toBytes();
}

/// [slice] with [prefix] put before the tag of every record and the whole code
/// written upper-case, the rest of each record copied as it is. xray reads a
/// code upper-cased and seeks its bytes exactly, so only an upper-case code is
/// found. The tag field is written first in the record.
Uint8List geoPrefixTags(Uint8List slice, String prefix) {
  final out = BytesBuilder();
  var offset = 0;
  while (offset < slice.length) {
    final record = _frame(slice, offset);
    final tag = _scan(slice, record.bodyStart, record.end).tag;
    final tagBytes = utf8.encode('$prefix$tag'.toUpperCase());
    final body =
        BytesBuilder()
          ..addByte(0x0A)
          ..add(_varint(tagBytes.length))
          ..add(tagBytes);

    var field = record.bodyStart;
    while (field < record.end) {
      final key = _readKey(slice, field);
      final end = _skip(slice, key.wire, key.next, record.end);
      if (!(key.field == 1 && key.wire == 2)) {
        body.add(Uint8List.sublistView(slice, field, end));
      }
      field = end;
    }

    final bodyBytes = body.toBytes();
    out
      ..addByte(0x0A)
      ..add(_varint(bodyBytes.length))
      ..add(bodyBytes);
    offset = record.end;
  }
  return out.toBytes();
}

List<int> _varint(int value) {
  final bytes = <int>[];
  var rest = value;
  while (rest >= 0x80) {
    bytes.add((rest & 0x7f) | 0x80);
    rest >>= 7;
  }
  bytes.add(rest);
  return bytes;
}

/// The records of [slices] concatenated in order into one list. A tag an
/// earlier slice already carries is dropped from every later one, so where two
/// slices hold the same tag the first slice's content stands. Matching is
/// case-insensitive, as in [geoSlice].
///
/// With [ensureCn] and no record tagged `cn` kept, [_emptyCnRecord] is appended
/// last.
Uint8List geoMerge(List<Uint8List> slices, {required bool ensureCn}) {
  final out = BytesBuilder();
  final kept = <String>{};
  for (final slice in slices) {
    final keptBySlice = <String>{};
    var offset = 0;
    while (offset < slice.length) {
      final record = _frame(slice, offset);
      final tag = _scan(slice, record.bodyStart, record.end).tag.toLowerCase();
      if (!kept.contains(tag)) {
        out.add(Uint8List.sublistView(slice, offset, record.end));
        keptBySlice.add(tag);
      }
      offset = record.end;
    }
    kept.addAll(keptBySlice);
  }

  if (ensureCn && !kept.contains('cn')) out.add(_emptyCnRecord);
  return out.toBytes();
}

/// Re-reads a slice and confirms its tag set is exactly [expected] (lower-cased),
/// plus `cn` when [ensureCn] injected it. A malformed slice reads as unsound.
/// The caller must treat `false` as a hard block on activating the slice.
bool geoSliceIsSound(
  Uint8List sliced,
  Set<String> expected, {
  required bool ensureCn,
}) {
  final List<({String tag, int entries, int bytes})> records;
  try {
    records = _records(sliced);
  } on GeoDatFailure {
    return false;
  }

  final got = {for (final record in records) record.tag.toLowerCase()};
  final want = {
    for (final tag in expected) tag.toLowerCase(),
    if (ensureCn) 'cn',
  };
  return got.length == want.length && got.containsAll(want);
}

List<({String tag, int entries, int bytes})> _records(Uint8List bytes) {
  final records = <({String tag, int entries, int bytes})>[];
  var offset = 0;
  while (offset < bytes.length) {
    final record = _frame(bytes, offset);
    final scanned = _scan(bytes, record.bodyStart, record.end);
    records.add((
      tag: scanned.tag,
      entries: scanned.entries,
      bytes: record.end - offset,
    ));
    offset = record.end;
  }
  return records;
}

/// Consumes one top-level `field #1, wire 2` frame at [start], returning where
/// its body begins and ends. The top level admits nothing else.
({int bodyStart, int end}) _frame(Uint8List bytes, int start) {
  final key = _readKey(bytes, start);
  if (key.field != 1 || key.wire != 2) {
    throw GeoDatFailure('top-level field is not #1 length-delimited', start);
  }
  final (length, bodyStart) = _readVarint(bytes, key.next);
  return (
    bodyStart: bodyStart,
    end: _bounded(bodyStart + length, bytes.length, start),
  );
}

/// Reads a record body: its single `country_code` (field #1) and the count of
/// field-#2 entries. Fields may appear in any order; anything else is skipped by
/// wire type. A body with no `country_code` is malformed.
({String tag, int entries}) _scan(Uint8List bytes, int start, int end) {
  var offset = start;
  String? tag;
  var entries = 0;

  while (offset < end) {
    final key = _readKey(bytes, offset);
    offset = key.next;
    if (key.field == 1 && key.wire == 2) {
      final (length, valueStart) = _readVarint(bytes, offset);
      final valueEnd = _bounded(valueStart + length, end, offset);
      tag = _decodeTag(bytes, valueStart, valueEnd);
      offset = valueEnd;
    } else if (key.field == 2 && key.wire == 2) {
      entries++;
      final (length, valueStart) = _readVarint(bytes, offset);
      offset = _bounded(valueStart + length, end, offset);
    } else {
      offset = _skip(bytes, key.wire, offset, end);
    }
  }

  if (tag == null) throw GeoDatFailure('record without country_code', start);
  return (tag: tag, entries: entries);
}

({int field, int wire, int next}) _readKey(Uint8List bytes, int offset) {
  final (key, next) = _readVarint(bytes, offset);
  return (field: key >> 3, wire: key & 7, next: next);
}

/// LEB128: 7 payload bits per byte, most-significant bit continues. Capped at
/// ten bytes so a run of continuation bits cannot spin or overflow the shift.
(int value, int next) _readVarint(Uint8List bytes, int offset) {
  var value = 0;
  var shift = 0;
  var i = offset;
  while (true) {
    if (i >= bytes.length) throw GeoDatFailure('truncated varint', offset);
    if (shift >= 64) throw GeoDatFailure('varint too long', offset);
    final byte = bytes[i];
    i++;
    value |= (byte & 0x7f) << shift;
    if (byte & 0x80 == 0) return (value, i);
    shift += 7;
  }
}

int _skip(Uint8List bytes, int wire, int offset, int end) {
  switch (wire) {
    case 0:
      final (_, next) = _readVarint(bytes, offset);
      return next;
    case 1:
      return _bounded(offset + 8, end, offset);
    case 2:
      final (length, next) = _readVarint(bytes, offset);
      return _bounded(next + length, end, offset);
    case 5:
      return _bounded(offset + 4, end, offset);
    default:
      throw GeoDatFailure('unknown wire type $wire', offset);
  }
}

String _decodeTag(Uint8List bytes, int start, int end) {
  try {
    return utf8.decode(Uint8List.sublistView(bytes, start, end));
  } on FormatException {
    throw GeoDatFailure('country_code is not valid UTF-8', start);
  }
}

int _bounded(int next, int limit, int at) {
  if (next < 0 || next > limit) throw GeoDatFailure('field runs past end', at);
  return next;
}
