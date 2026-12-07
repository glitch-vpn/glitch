// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/platform_channels.dart';

part 'report_files.g.dart';

const _jsonMimeType = 'application/json';

/// A log or a route list handed to the share sheet.
const textPlainMimeType = 'text/plain';

/// Diagnostics reports, under the app's cache.
const diagnosticsShareFolder = 'diagnostics';

/// Logs and route lists, under the app's cache, apart from diagnostics so one
/// share does not remove a file the other kind's target is still reading.
const recordsShareFolder = 'records';

const shareCacheFolders = <String>[diagnosticsShareFolder, recordsShareFolder];

typedef CacheDirectory = Future<Directory> Function();
typedef ShareSheet = Future<ShareResult> Function(ShareParams params);

Future<ShareResult> _shareThroughSystem(ShareParams params) =>
    SharePlus.instance.share(params);

/// A share folder under the app's own cache, never the system's shared temp,
/// which another program may own.
Future<Directory> _shareDirectory(
  CacheDirectory cacheDirectory,
  String folderName,
) async => Directory(p.join((await cacheDirectory()).path, folderName));

/// Empties [folderName] under the app cache. A share target may read the file
/// after the sheet has returned, so a share clears its own folder before it
/// writes, and [clearSharedCache] clears every share folder at launch. A
/// folder that cannot be emptied, a file held open by another program, is
/// left for the next run.
Future<void> clearCachedShareFolder({
  required String folderName,
  CacheDirectory cacheDirectory = getApplicationCacheDirectory,
}) async {
  try {
    final folder = await _shareDirectory(cacheDirectory, folderName);
    if (await folder.exists()) await folder.delete(recursive: true);
  } on Exception {
    return;
  }
}

/// Empties every folder a share writes. Launch calls this; a share itself
/// clears only the folder it is about to write.
Future<void> clearSharedCache({
  CacheDirectory cacheDirectory = getApplicationCacheDirectory,
}) async {
  for (final folderName in shareCacheFolders) {
    await clearCachedShareFolder(
      folderName: folderName,
      cacheDirectory: cacheDirectory,
    );
  }
}

/// Writes [bytes] into [folderName] under the app cache, clearing that folder
/// first, and hands the file to the share sheet. True when the system says a
/// target took it, or cannot say.
Future<bool> shareCachedFile({
  required String folderName,
  required String name,
  required Uint8List bytes,
  required String mimeType,
  CacheDirectory cacheDirectory = getApplicationCacheDirectory,
  ShareSheet? shareSheet,
}) async {
  await clearCachedShareFolder(
    folderName: folderName,
    cacheDirectory: cacheDirectory,
  );
  final folder = await _shareDirectory(cacheDirectory, folderName);
  await folder.create(recursive: true);
  final file = File(p.join(folder.path, name));
  await file.writeAsBytes(bytes, flush: true);
  final result = await (shareSheet ?? _shareThroughSystem)(
    ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
  );
  return result.status != ShareResultStatus.dismissed;
}

/// Where a diagnostics report leaves the app: a file the user picks or the
/// system's share sheet. The bytes stay in memory until then. It is the seam a
/// test overrides, as the system's dialogs cannot be driven there.
abstract interface class ReportFiles {
  /// True when the file was written; false when the user closed the dialog.
  Future<bool> save(String name, Uint8List bytes);

  /// True when the system says it was handed to a target, or cannot say.
  Future<bool> share(String name, Uint8List bytes);
}

class SystemReportFiles implements ReportFiles {
  const SystemReportFiles({
    bool? savesThroughSystemDocuments,
    CacheDirectory cacheDirectory = getApplicationCacheDirectory,
    ShareSheet shareSheet = _shareThroughSystem,
  }) : _savesThroughSystemDocuments = savesThroughSystemDocuments,
       _cacheDirectory = cacheDirectory,
       _shareSheet = shareSheet;

  /// Null reads the platform: Android saves through its document picker.
  final bool? _savesThroughSystemDocuments;
  final CacheDirectory _cacheDirectory;
  final ShareSheet _shareSheet;

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    if (_savesThroughSystemDocuments ?? Platform.isAndroid) {
      final written = await documentsChannel.invokeMethod<bool>(
        'createDocument',
        {'name': name, 'mimeType': _jsonMimeType, 'bytes': bytes},
      );
      return written ?? false;
    }
    final location = await getSaveLocation(
      suggestedName: name,
      acceptedTypeGroups: const [
        XTypeGroup(
          label: 'JSON',
          extensions: ['json'],
          mimeTypes: [_jsonMimeType],
        ),
      ],
    );
    if (location == null) return false;
    await XFile.fromData(
      bytes,
      mimeType: _jsonMimeType,
      name: name,
    ).saveTo(location.path);
    return true;
  }

  @override
  Future<bool> share(String name, Uint8List bytes) => shareCachedFile(
    folderName: diagnosticsShareFolder,
    name: name,
    bytes: bytes,
    mimeType: _jsonMimeType,
    cacheDirectory: _cacheDirectory,
    shareSheet: _shareSheet,
  );
}

@Riverpod(keepAlive: true)
ReportFiles reportFiles(Ref ref) => const SystemReportFiles();
