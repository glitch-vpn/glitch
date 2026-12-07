// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/share_cache.dart';

part 'record_share_file.g.dart';

/// Logs, in the shared file's name (`glitch-logs-20261207T171100Z.txt`).
const logsShareFilePrefix = 'logs';

/// Routes, in the shared file's name (`glitch-routes-20261207T171100Z.txt`).
const routesShareFilePrefix = 'routes';

/// The most UTF-8 text Copy puts on the clipboard. The platform channel
/// carries that text as one binder transaction, which is cut near a megabyte
/// and mid-line, and a paste target may keep less. 64 KB stays inside what
/// arrives whole.
const clipboardCopyByteLimit = 64 * 1024;

typedef OffUiThread = Future<T> Function<T>(FutureOr<T> Function() computation);

/// [computation] on another isolate. A full log is hundreds of kilobytes, and
/// joining it on the UI thread freezes the sheet.
Future<T> runOffUiThread<T>(FutureOr<T> Function() computation) =>
    Isolate.run(computation);

/// The newest whole lines whose UTF-8 form fits [byteLimit], oldest first
/// inside what is kept. A line longer than the limit on its own is left out,
/// and a suffix of only empty lines is not text.
String newestWholeLines(List<String> lines, {required int byteLimit}) {
  var size = 0;
  var start = lines.length;
  var keptText = false;
  for (var index = lines.length - 1; index >= 0; index--) {
    final line = lines[index];
    final lineSize = utf8.encode(line).length;
    final added = start == lines.length ? lineSize : lineSize + 1;
    if (size + added > byteLimit) break;
    size += added;
    start = index;
    if (line.isNotEmpty) keptText = true;
  }
  if (!keptText) return '';
  return lines.sublist(start).join('\n');
}

/// True when Copy has a newest non-empty line that fits
/// [clipboardCopyByteLimit]. Older lines are not a reason to enable it:
/// Copy keeps a trailing run, and a newest line past the limit leaves that
/// run empty. Each empty line after it still costs its separator, as in
/// [newestWholeLines]. Three bytes is the most one code unit encodes, and one
/// byte is the least, so those two comparisons skip encoding the line.
bool newestLineFitsClipboard(List<String> lines) {
  var budget = clipboardCopyByteLimit;
  for (var index = lines.length - 1; index >= 0; index--) {
    final line = lines[index];
    if (line.isEmpty) {
      budget--;
      continue;
    }
    final units = line.length;
    if (units * 3 <= budget) return true;
    if (units > budget) return false;
    return utf8.encode(line).length <= budget;
  }
  return false;
}

/// `glitch-logs-20261207T171100Z.txt` at [at], in UTC.
String recordShareFileName(String prefix, DateTime at) {
  final utc = at.toUtc();
  String two(int value) => value.toString().padLeft(2, '0');
  return 'glitch-$prefix-'
      '${utc.year.toString().padLeft(4, '0')}'
      '${two(utc.month)}${two(utc.day)}'
      'T${two(utc.hour)}${two(utc.minute)}${two(utc.second)}Z.txt';
}

/// Share and Copy for logs and routes. Share builds the file off the UI
/// thread. Copy trims off the UI thread unless a bound of three bytes per
/// code unit already fits the clipboard limit, and trims that shorter list
/// on the caller so the clipboard is set in that turn.
/// Tests replace the cache, the sheet and the runner; the system's sheet
/// cannot be driven there.
class RecordShareTarget {
  RecordShareTarget({
    CacheDirectory? cacheDirectory,
    ShareSheet? shareSheet,
    DateTime Function()? clock,
    OffUiThread? offUiThread,
  }) : _cacheDirectory = cacheDirectory ?? getApplicationCacheDirectory,
       _shareSheet = shareSheet,
       _clock = clock ?? DateTime.now,
       _offUiThread = offUiThread ?? runOffUiThread;

  final CacheDirectory _cacheDirectory;
  final ShareSheet? _shareSheet;
  final DateTime Function() _clock;
  final OffUiThread _offUiThread;

  /// The share that is writing or handing over the records file. A second
  /// call would clear that folder out from under it.
  Future<bool>? _shareInFlight;

  /// Every line, as a UTF-8 file the share sheet receives. False when a
  /// share is already in flight: that one keeps the file.
  Future<bool> share({
    required String filePrefix,
    required List<String> lines,
  }) {
    final inFlight = _shareInFlight;
    if (inFlight != null) return Future<bool>.value(false);
    final run = _handOver(filePrefix: filePrefix, lines: lines);
    _shareInFlight = run;
    return run.whenComplete(() {
      if (identical(_shareInFlight, run)) _shareInFlight = null;
    });
  }

  Future<bool> _handOver({
    required String filePrefix,
    required List<String> lines,
  }) async {
    final bytes = await _offUiThread(
      () => Uint8List.fromList(utf8.encode(lines.join('\n'))),
    );
    return shareCachedFile(
      folderName: recordsShareFolder,
      name: recordShareFileName(filePrefix, _clock()),
      bytes: bytes,
      mimeType: textPlainMimeType,
      cacheDirectory: _cacheDirectory,
      shareSheet: _shareSheet,
    );
  }

  /// The newest whole lines that fit [clipboardCopyByteLimit].
  Future<void> copy(List<String> lines) async {
    final text =
        _shortEnoughToCopyHere(lines)
            ? newestWholeLines(lines, byteLimit: clipboardCopyByteLimit)
            : await _offUiThread(
              () => newestWholeLines(lines, byteLimit: clipboardCopyByteLimit),
            );
    if (text.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: text));
  }
}

/// UTF-8 encodes one code unit in at most three bytes. Under that bound the
/// trim stays on the caller; past it, the trim leaves the UI thread.
bool _shortEnoughToCopyHere(List<String> lines) {
  var bound = 0;
  for (final line in lines) {
    bound += 3 * line.length + 1;
    if (bound > clipboardCopyByteLimit) return false;
  }
  return true;
}

@Riverpod(keepAlive: true)
RecordShareTarget recordShareTarget(Ref ref) => RecordShareTarget();
