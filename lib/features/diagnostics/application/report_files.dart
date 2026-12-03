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
const _sharedReportsFolder = 'diagnostics';

typedef CacheDirectory = Future<Directory> Function();
typedef ShareSheet = Future<ShareResult> Function(ShareParams params);

Future<ShareResult> _shareThroughSystem(ShareParams params) =>
    SharePlus.instance.share(params);

/// The folder a shared report is written to: inside the app's own cache, never
/// the system's shared temp, which another program may own.
Future<Directory> _sharedReportsDirectory(
  CacheDirectory cacheDirectory,
) async =>
    Directory(p.join((await cacheDirectory()).path, _sharedReportsFolder));

/// Empties the folder a shared report is written to. A share target may read
/// the file after the sheet has returned, so this runs before the next share
/// and once at app start, never right after one. A folder that cannot be
/// emptied, a file held open by another program, is left for the next run.
Future<void> clearSharedReports({
  CacheDirectory cacheDirectory = getApplicationCacheDirectory,
}) async {
  try {
    final folder = await _sharedReportsDirectory(cacheDirectory);
    if (await folder.exists()) await folder.delete(recursive: true);
  } on Exception {
    return;
  }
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
  Future<bool> share(String name, Uint8List bytes) async {
    await clearSharedReports(cacheDirectory: _cacheDirectory);
    final folder = await _sharedReportsDirectory(_cacheDirectory);
    await folder.create(recursive: true);
    final file = File(p.join(folder.path, name));
    await file.writeAsBytes(bytes, flush: true);
    final result = await _shareSheet(
      ShareParams(files: [XFile(file.path, mimeType: _jsonMimeType)]),
    );
    return result.status != ShareResultStatus.dismissed;
  }
}

@Riverpod(keepAlive: true)
ReportFiles reportFiles(Ref ref) => const SystemReportFiles();
