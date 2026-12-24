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
import 'geo_file_tags.dart' show isGeoCodeTag, maximumNamespacedGeoCodeLength;

/// A malformed geo list or an entry the engines cannot use. [offset] is
/// where reading gave up.
final class GeoDatFailure implements Exception {
  const GeoDatFailure(this.reason, this.offset);

  final String reason;
  final int offset;

  @override
  String toString() => 'GeoDatFailure($reason @ $offset)';
}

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

/// The most codes one record may give. A real one gives one, and each is kept in
/// memory where it stands.
const _maximumRecordCodes = 16;

/// Streams [source], a GeoIPList or GeoSiteList, through a fixed window on a
/// worker isolate and writes to [destination] the records whose tag is in
/// [wanted], verbatim and in source order, so a file of any size costs no
/// more memory than a small one. Matching is case-insensitive, and a record whose raw
/// tag is not a code the engines read is never kept.
///
/// Throws [GeoDatFailure] for a file that is not a well-formed list, and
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
  final output = File(destinationPath).openSync(mode: FileMode.write);
  try {
    final kept = _KeptWriter(output, hashed: true);
    final tallies = _copyWanted(sourcePath, wanted, kept, kind);
    return GeoReduction(
      tags: [for (final tally in tallies) tally.toSpec(kind, held: tally.held)],
      sha256: kept.finish(),
      bytes: kept.written,
    );
  } finally {
    output.closeSync();
  }
}

/// The categories of [source], read as [reduceGeoFile] reads it. One is held when
/// the engines can seek its code and it has an entry.
///
/// Throws [GeoDatFailure] for a file that is not a well-formed list.
Future<List<GeoTagSpec>> listGeoFile(File source, GeoTagKind kind) {
  final path = source.path;
  return Isolate.run(
    () => [
      for (final tally in _copyWanted(path, const {}, null, kind))
        tally.toSpec(kind, held: tally.entries > 0 && isGeoCodeTag(tally.tag)),
    ],
  );
}

/// Adds to [kept] the records of the file at [path] whose lower-cased code is in
/// [wanted], and tells what every tag of the file adds up to.
Iterable<_Tally> _copyWanted(
  String path,
  Set<String> wanted,
  _KeptWriter? kept,
  GeoTagKind kind,
) {
  final input = File(path).openSync();
  try {
    final window = _Window(input);
    final tallies = <String, _Tally>{};
    while (window.position < window.length) {
      final start = window.position;
      final end = _openRecord(window);
      final body = window.position;
      final (:tag, :entries, codes: _) = _scanBody(window, end);
      final code = tag.toLowerCase();
      final keep = isGeoCodeTag(tag) && wanted.contains(code);
      // The code can follow the entries. Only the categories that will
      // reach an engine need decoding. A whole renewal keeps every category.
      if (entries != 0 && (keep || kept == null && isGeoCodeTag(tag))) {
        window.position = body;
        _scanBody(window, end, check: kind);
      }
      final tally =
          tallies[code] ??=
              tallies.length < maximumGeoTags
                  ? _Tally(tag)
                  : throw GeoDatFailure('too many distinct tags', start);
      tally.add(entries, end - start, keep);
      if (keep && kept != null) window.copy(start, end, kept.add);
    }
    return tallies.values;
  } finally {
    input.closeSync();
  }
}

/// The lower-cased codes of the records in the merged [file] that an engine can
/// seek, each with the namespace in front of it. Throws [GeoDatFailure] for a
/// file that is not a well-formed list.
Set<String> geoCodesIn(File file) {
  final input = file.openSync();
  try {
    final window = _Window(input);
    final codes = <String>{};
    while (window.position < window.length) {
      final tag = _scanBody(window, _openRecord(window)).tag;
      if (isGeoCodeTag(tag, longest: maximumNamespacedGeoCodeLength)) {
        codes.add(tag.toLowerCase());
      }
    }
    return codes;
  } finally {
    input.closeSync();
  }
}

/// Appends to one `.dat` the records of several, each code renamed into the
/// namespace of its file, a buffer at a time.
class GeoMergeWriter {
  GeoMergeWriter(File destination)
    : _output = destination.openSync(mode: FileMode.write);

  /// The empty `cn` record, framed as the published lists write it. mihomo
  /// validates a geo file by loading that list.
  static final _emptyCn = Uint8List.fromList([
    _listField,
    4,
    _listField,
    2,
    ...[0x43, 0x4E],
  ]);

  final RandomAccessFile _output;
  late final _KeptWriter _kept = _KeptWriter(_output, hashed: false);
  final Set<String> _written = {};

  /// Adds the records of [source] whose code is in [wanted] (lower-cased), each
  /// as [prefix] and the code, upper-case: xray seeks the exact upper-case bytes
  /// of a code. A code an earlier source brought stands. The lower-cased names
  /// this file has in the merged one.
  ///
  /// Throws [GeoDatFailure] for a source that is not a well-formed list.
  Set<String> add(
    File source,
    Set<String> wanted, {
    required String prefix,
    required GeoTagKind kind,
  }) {
    final input = source.openSync();
    try {
      final window = _Window(input);
      final names = <String>{};
      while (window.position < window.length) {
        final end = _openRecord(window);
        final start = window.position;
        final (:tag, entries: _, :codes) = _scanBody(window, end);
        if (!isGeoCodeTag(tag) || !wanted.contains(tag.toLowerCase())) continue;
        final name = '$prefix$tag'.toLowerCase();
        names.add(name);
        if (_written.contains(name)) continue;
        window.position = start;
        _scanBody(window, end, check: kind);
        _copyRenamed(window, start, end, codes, name.toUpperCase());
        window.position = end;
      }
      _written.addAll(names);
      return names;
    } finally {
      input.closeSync();
    }
  }

  /// The record body `[start, end)` with [name] in place of its [codes].
  void _copyRenamed(
    _Window window,
    int start,
    int end,
    List<({int from, int to})> codes,
    String name,
  ) {
    final code = utf8.encode(name);
    final codeFrame = [_listField, ..._varint(code.length), ...code];
    var length = end - start + codeFrame.length;
    for (final old in codes) {
      length -= old.to - old.from;
    }
    _addBytes([_listField, ..._varint(length), ...codeFrame]);
    var from = start;
    for (final old in codes) {
      window.copy(from, old.from, _kept.add);
      from = old.to;
    }
    window.copy(from, end, _kept.add);
  }

  void _addBytes(List<int> bytes) =>
      _kept.add(Uint8List.fromList(bytes), 0, bytes.length);

  /// Ends the file with the empty `cn`.
  void finish() {
    _kept.add(_emptyCn, 0, _emptyCn.length);
    _kept.flush();
  }

  void close() => _output.closeSync();
}

/// Field #1, length-delimited: a record of the list, and the code of a record.
const _listField = 0x0A;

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

  GeoTagSpec toSpec(GeoTagKind kind, {required bool held}) => GeoTagSpec(
    kind: kind,
    tag: tag,
    entries: entries,
    bytes: bytes,
    held: held,
  );
}

/// Collects the kept records into one buffer and writes it, and with `hashed`
/// hashes it, a buffer at a time, since a file of millions of tiny records would
/// otherwise cost a write and a hash update for each.
class _KeptWriter {
  _KeptWriter(this._output, {required bool hashed})
    : _hasher = hashed ? ChunkedSha256() : null;

  final RandomAccessFile _output;
  final Uint8List _pending = Uint8List(_windowBytes);
  final ChunkedSha256? _hasher;
  int _used = 0;
  int written = 0;

  void add(Uint8List buffer, int from, int to) {
    var offset = from;
    while (offset < to) {
      if (_used == _pending.length) _writePending();
      final take = (to - offset).clamp(0, _pending.length - _used);
      _pending.setRange(_used, _used + take, buffer, offset);
      _used += take;
      offset += take;
    }
    written += to - from;
  }

  void flush() {
    _writePending();
    _output.flushSync();
  }

  /// Ends a hashed file and gives its digest.
  String finish() {
    flush();
    return _hasher!.close();
  }

  void _writePending() {
    if (_used == 0) return;
    _output.writeFromSync(_pending, 0, _used);
    _hasher?.add(Uint8List.sublistView(_pending, 0, _used));
    _used = 0;
  }
}

/// Passes the frame of the record [window] stands at and says where its body
/// ends. The top level admits nothing but records.
int _openRecord(_Window window) {
  final start = window.position;
  if (window.readVarint() != _listField) {
    throw GeoDatFailure('top-level field is not #1 length-delimited', start);
  }
  final length = window.readVarint();
  if (length < 0 || length > window.length - window.position) {
    throw GeoDatFailure('field runs past end', start);
  }
  return window.position + length;
}

/// Reads a record body up to [end]: its `country_code` (field #1), where the
/// frame of each such field lies, the last being the one that counts, and how
/// many field-#2 entries it holds, decoding them for [check]. A body with no
/// `country_code` is malformed.
({String tag, int entries, List<({int from, int to})> codes}) _scanBody(
  _Window window,
  int end, {
  GeoTagKind? check,
}) {
  final bodyStart = window.position;
  String? tag;
  var entries = 0;
  final codes = <({int from, int to})>[];

  while (window.position < end) {
    final fieldStart = window.position;
    final key = window.readKey();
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
          if (codes.length == _maximumRecordCodes) {
            throw GeoDatFailure('too many country codes', window.position);
          }
          tag = _decodeText(window.read(length), window.position);
          codes.add((from: fieldStart, to: window.position));
        } else {
          if (field == 2) entries++;
          if (field == 2 && check != null) {
            _checkEntry(window, window.endOf(length, end), check);
          } else {
            window.skip(length, end);
          }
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
  return (tag: tag, entries: entries, codes: codes);
}

/// Both engines read Domain (including its attributes) or CIDR. Singular
/// fields may come in any order and the last occurrence supplies the value.
void _checkEntry(_Window window, int end, GeoTagKind kind) {
  var type = 0;
  String? value = '';
  var addressBytes = 0;
  var prefix = 0;
  while (window.position < end) {
    final key = window.readKey();
    switch ((kind, key)) {
      case (GeoTagKind.ip, 10):
        addressBytes = window.readVarint();
        window.skip(addressBytes, end);
      case (GeoTagKind.ip, 16):
        prefix = window.readVarint();
      case (GeoTagKind.site, 8):
        type = window.readVarint();
      case (GeoTagKind.site, 18):
        value = _readText(window, end);
      case (GeoTagKind.site, 26):
        final attributeEnd = window.endOf(window.readVarint(), end);
        while (window.position < attributeEnd) {
          final field = window.readKey();
          if (field == 10) {
            _readText(window, attributeEnd);
          } else {
            _skipField(window, field, attributeEnd);
          }
        }
      default:
        _skipField(window, key, end);
    }
  }
  if (window.position != end) throw GeoDatFailure('entry overrun', end);
  if (kind == GeoTagKind.ip) {
    if ((addressBytes != 4 && addressBytes != 16) ||
        prefix < 0 ||
        prefix > addressBytes * 8) {
      throw GeoDatFailure('invalid CIDR', end);
    }
    return;
  }
  final valid = switch (type) {
    2 => value == null || _domainPattern('+.$value'),
    3 => value == null || _domainPattern(value),
    // Go accepts empty keywords and has its own regexp syntax. Both engines
    // skip unknown types.
    _ => true,
  };
  if (!valid) throw GeoDatFailure('invalid domain matcher', end);
}

// mihomo inserts root domains as +.name and full domains as written.
bool _domainPattern(String pattern) {
  if (pattern.isEmpty || pattern.trim() != pattern || pattern.endsWith('.')) {
    return false;
  }
  for (final (index, label) in pattern.split('.').indexed) {
    if (index > 0 && label.isEmpty ||
        label.contains('*') && label != '*' ||
        label.contains('+') && (index != 0 || label != '+' || pattern == '+')) {
      return false;
    }
  }
  return true;
}

void _skipField(_Window window, int key, int end) {
  switch (key & 7) {
    case 0:
      window.readVarint();
    case 1:
      window.skip(8, end);
    case 2:
      window.skip(window.readVarint(), end);
    case 5:
      window.skip(4, end);
    default:
      throw GeoDatFailure('invalid wire type', window.position);
  }
  if (window.position > end) throw GeoDatFailure('field overrun', end);
}

// Leave text larger than the reader window to the engine.
String? _readText(_Window window, int end) {
  final length = window.readVarint();
  window.endOf(length, end);
  if (length > _windowBytes) {
    window.skip(length, end);
    return null;
  }
  return _decodeText(window.read(length), window.position);
}

String _decodeText(Uint8List bytes, int at) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    throw GeoDatFailure('invalid UTF-8', at);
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
      if (shift == 63 && byte > 1) throw GeoDatFailure('varint overflow', from);
      value |= (byte & 0x7f) << shift;
      if (byte & 0x80 == 0) return value;
      shift += 7;
    }
  }

  int readKey() {
    final key = readVarint();
    if (key < 8 || key > 0xffffffff) {
      throw GeoDatFailure('invalid field number', position);
    }
    return key;
  }

  Uint8List read(int count) {
    final bytes = Uint8List(count);
    for (var i = 0; i < count; i++) {
      bytes[i] = readByte();
    }
    return bytes;
  }

  /// Moves past [count] bytes, which must end within [limit].
  void skip(int count, int limit) => position = endOf(count, limit);

  int endOf(int count, int limit) {
    if (count < 0 || count > limit - position) {
      throw GeoDatFailure('field runs past end', position);
    }
    return position + count;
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
