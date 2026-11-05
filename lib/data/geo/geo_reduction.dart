// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import '../db/tables.dart' show GeoTagKind;
import '../repositories/geo_repository.dart' show GeoTagSpec;
import 'chunked_sha256.dart';
import 'geo_dat.dart' show GeoDatFailure;
import 'geo_file_tags.dart' show isGeoCodeTag;

/// What cutting a `.dat` down to the wanted categories produced: every record
/// the source had as a [GeoTagSpec] whose `held` says whether the cut kept it,
/// and the size and digest of the file written.
final class GeoReduction {
  const GeoReduction({
    required this.tags,
    required this.sha256,
    required this.bytes,
  });

  final List<GeoTagSpec> tags;
  final String sha256;
  final int bytes;
}

/// The most distinct tags a source may list. A real `.dat` has a few hundred to a few
/// thousand, and each is a row; a file of millions of empty records is not one.
const maximumGeoTags = 100000;

/// The longest country code read. One that long is no code the engines seek.
const _maximumTagBytes = 1024;

const _windowBytes = 256 * 1024;

/// Streams [source], a GeoIPList or GeoSiteList, through a fixed window on a
/// worker isolate and writes to [destination] the records whose tag is in
/// [wanted], verbatim and in source order, so a file of any size costs no
/// more memory than a small one. Matching is case-insensitive, and a record whose raw
/// tag is not a code the engines read is never kept, as in `geoSlice`.
///
/// Throws [GeoDatFailure] for a source that is not a well-formed list, and
/// leaves a partly written [destination] for the caller to delete.
Future<GeoReduction> reduceGeoFile({
  required File source,
  required File destination,
  required Set<String> wanted,
  required GeoTagKind kind,
}) {
  final sourcePath = source.path;
  final destinationPath = destination.path;
  final wantedLowerCase = {for (final tag in wanted) tag.toLowerCase()};
  return Isolate.run(
    () => _reduce(sourcePath, destinationPath, wantedLowerCase, kind),
  );
}

GeoReduction _reduce(
  String sourcePath,
  String destinationPath,
  Set<String> wanted,
  GeoTagKind kind,
) {
  final input = File(sourcePath).openSync();
  final output = File(destinationPath).openSync(mode: FileMode.write);
  try {
    final window = _Window(input);
    final kept = _KeptWriter(output);
    final tallies = <String, _Tally>{};
    final order = <_Tally>[];

    while (window.position < window.length) {
      final start = window.position;
      final key = window.readVarint();
      if (key >> 3 != 1 || key & 7 != 2) {
        throw GeoDatFailure(
          'top-level field is not #1 length-delimited',
          start,
        );
      }
      final length = window.readVarint();
      if (length < 0 || length > window.length - window.position) {
        throw GeoDatFailure('field runs past end', start);
      }
      final end = window.position + length;
      if (end > window.length) {
        throw GeoDatFailure('field runs past end', start);
      }

      final (:tag, :entries) = _scanBody(window, end);
      final isKept = isGeoCodeTag(tag) && wanted.contains(tag.toLowerCase());
      if (isKept) {
        window.copy(start, end, kept.add);
        window.position = end;
      }

      final tally = tallies[tag];
      if (tally == null) {
        if (order.length >= maximumGeoTags) {
          throw GeoDatFailure('too many distinct tags', start);
        }
        final first = _Tally(tag);
        tallies[tag] = first;
        order.add(first);
        first.add(entries, end - start, isKept);
      } else {
        tally.add(entries, end - start, isKept);
      }
    }

    return GeoReduction(
      tags: [
        for (final tally in order)
          GeoTagSpec(
            kind: kind,
            tag: tally.tag,
            entries: tally.entries,
            bytes: tally.bytes,
            held: tally.held,
          ),
      ],
      sha256: kept.finish(),
      bytes: kept.written,
    );
  } finally {
    input.closeSync();
    output.closeSync();
  }
}

/// What the records of one tag add up to; a tag listed twice is one row.
class _Tally {
  _Tally(this.tag);

  final String tag;
  int entries = 0;
  int bytes = 0;
  bool held = false;

  void add(int moreEntries, int moreBytes, bool kept) {
    entries += moreEntries;
    bytes += moreBytes;
    held = held || kept;
  }
}

/// Collects the kept records into one buffer and writes and hashes it a buffer
/// at a time, since a file of millions of tiny records would otherwise cost a
/// write and a hash update for each.
class _KeptWriter {
  _KeptWriter(this._output);

  final RandomAccessFile _output;
  final Uint8List _pending = Uint8List(_windowBytes);
  final ChunkedSha256 _hasher = ChunkedSha256();
  int _used = 0;
  int written = 0;

  void add(Uint8List buffer, int from, int to) {
    var offset = from;
    while (offset < to) {
      if (_used == _pending.length) _flush();
      final take = (to - offset).clamp(0, _pending.length - _used);
      _pending.setRange(_used, _used + take, buffer, offset);
      _used += take;
      offset += take;
    }
    written += to - from;
  }

  String finish() {
    _flush();
    _output.flushSync();
    return _hasher.close();
  }

  void _flush() {
    if (_used == 0) return;
    _output.writeFromSync(_pending, 0, _used);
    _hasher.add(Uint8List.sublistView(_pending, 0, _used));
    _used = 0;
  }
}

/// Reads a record body up to [end]: its `country_code` (field #1) and how many
/// field-#2 entries it holds, skipping each entry unread. A body with no
/// `country_code` is malformed.
({String tag, int entries}) _scanBody(_Window window, int end) {
  final bodyStart = window.position;
  String? tag;
  var entries = 0;

  while (window.position < end) {
    final key = window.readVarint();
    final field = key >> 3;
    final wire = key & 7;
    switch (wire) {
      case 0:
        window.readVarint();
      case 1:
        window.skip(8, end);
      case 5:
        window.skip(4, end);
      case 2:
        final length = window.readVarint();
        if (field == 1) {
          if (length > _maximumTagBytes) {
            throw GeoDatFailure('country_code too long', window.position);
          }
          if (length < 0 || length > end - window.position) {
            throw GeoDatFailure('field runs past end', window.position);
          }
          tag = _decodeTag(window.read(length), window.position);
        } else {
          if (field == 2) entries++;
          window.skip(length, end);
        }
      default:
        throw GeoDatFailure('unknown wire type $wire', window.position);
    }
    if (window.position > end) {
      throw GeoDatFailure('field runs past end', window.position);
    }
  }

  if (tag == null) {
    throw GeoDatFailure('record without country_code', bodyStart);
  }
  return (tag: tag, entries: entries);
}

String _decodeTag(Uint8List bytes, int at) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    throw GeoDatFailure('country_code is not valid UTF-8', at);
  }
}

/// A forward reader over a file through one fixed buffer. Skipping inside the
/// buffer costs nothing, so a record of a million entries is passed over
/// without a read per entry; a jump outside it refills from the new position.
class _Window {
  _Window(this._file) : length = _file.lengthSync();

  final RandomAccessFile _file;
  final int length;
  final Uint8List _buffer = Uint8List(_windowBytes);

  /// The file offsets [_buffer] holds: `[_bufferStart, _bufferEnd)`.
  int _bufferStart = 0;
  int _bufferEnd = 0;

  /// The absolute offset of the next byte.
  int position = 0;

  int readByte() {
    _ensure();
    return _buffer[position++ - _bufferStart];
  }

  /// LEB128: 7 payload bits per byte, most-significant bit continues. Capped at
  /// ten bytes so a run of continuation bits cannot spin or overflow the shift.
  int readVarint() {
    final from = position;
    var value = 0;
    var shift = 0;
    while (true) {
      if (position >= length) throw GeoDatFailure('truncated varint', from);
      if (shift >= 64) throw GeoDatFailure('varint too long', from);
      final byte = readByte();
      value |= (byte & 0x7f) << shift;
      if (byte & 0x80 == 0) return value;
      shift += 7;
    }
  }

  Uint8List read(int count) {
    final bytes = Uint8List(count);
    for (var i = 0; i < count; i++) {
      bytes[i] = readByte();
    }
    return bytes;
  }

  /// Moves past [count] bytes, which must end within [limit].
  void skip(int count, int limit) {
    if (count < 0 || count > limit - position) {
      throw GeoDatFailure('field runs past end', position);
    }
    position += count;
  }

  /// Hands the bytes of `[from, to)` to [sink] a buffer at a time and leaves
  /// [position] at [to].
  void copy(int from, int to, void Function(Uint8List, int, int) sink) {
    position = from;
    while (position < to) {
      _ensure();
      final take = (to - position).clamp(0, _bufferEnd - position);
      final offset = position - _bufferStart;
      sink(_buffer, offset, offset + take);
      position += take;
    }
  }

  void _ensure() {
    if (position >= _bufferStart && position < _bufferEnd) return;
    if (position >= length) throw GeoDatFailure('truncated', position);
    _file.setPositionSync(position);
    final read = _file.readIntoSync(_buffer);
    if (read == 0) throw GeoDatFailure('truncated', position);
    _bufferStart = position;
    _bufferEnd = position + read;
  }
}
