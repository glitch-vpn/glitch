// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

const _chunkBytes = 64 * 1024;

/// Writes the gzip [packed] unpacked to [destination] on a worker isolate, a
/// piece at a time, so memory holds the packed bytes and never the whole file.
///
/// Throws a [FormatException] for bytes that are damaged, which the checksum
/// inside and the [bytes] the file has unpacked tell, and a [FileSystemException]
/// when the disk does not take the file. A partly written [destination] is left
/// for the caller to delete.
Future<void> unpackGeoFile(
  ByteData packed,
  File destination, {
  required int bytes,
}) {
  final transferred = TransferableTypedData.fromList([packed]);
  final destinationPath = destination.path;
  return Isolate.run(() {
    final content = transferred.materialize().asUint8List();
    final written = _writeConverted(
      gzip.decoder,
      Iterable.generate(
        (content.length / _chunkBytes).ceil(),
        (index) => Uint8List.sublistView(
          content,
          index * _chunkBytes,
          ((index + 1) * _chunkBytes).clamp(0, content.length),
        ),
      ),
      destinationPath,
    );
    if (written != bytes) throw const FormatException('another length');
  });
}

/// Writes [source] as gzip to [destination] on a worker isolate, a piece at a
/// time, through to the disk.
Future<void> packGeoFile(File source, File destination) {
  final sourcePath = source.path;
  final destinationPath = destination.path;
  return Isolate.run(() {
    final input = File(sourcePath).openSync();
    try {
      _writeConverted(
        gzip.encoder,
        _chunksOf(input),
        destinationPath,
        flush: true,
      );
    } finally {
      input.closeSync();
    }
  });
}

Iterable<List<int>> _chunksOf(RandomAccessFile input) sync* {
  while (true) {
    final chunk = input.readSync(_chunkBytes);
    if (chunk.isEmpty) return;
    yield chunk;
  }
}

/// How many bytes [converter] made of [chunks].
int _writeConverted(
  Converter<List<int>, List<int>> converter,
  Iterable<List<int>> chunks,
  String destinationPath, {
  bool flush = false,
}) {
  final output = File(destinationPath).openSync(mode: FileMode.write);
  try {
    final conversion = converter.startChunkedConversion(_FileSink(output));
    chunks.forEach(conversion.add);
    conversion.close();
    if (flush) output.flushSync();
    return output.lengthSync();
  } finally {
    output.closeSync();
  }
}

class _FileSink implements Sink<List<int>> {
  _FileSink(this._file);

  final RandomAccessFile _file;

  @override
  void add(List<int> chunk) => _file.writeFromSync(chunk);

  @override
  void close() {}
}
