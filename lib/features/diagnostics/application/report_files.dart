// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/platform_channels.dart';
import '../../../core/utils/share_cache.dart';
import '../../../data/app_folders.dart';

part 'report_files.g.dart';

const _jsonMimeType = 'application/json';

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
    required CacheDirectory cacheDirectory,
    ShareSheet shareSheet = systemShareSheet,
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
        {
          'name': await exportFileName(name),
          'mimeType': _jsonMimeType,
          'bytes': bytes,
        },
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
ReportFiles reportFiles(Ref ref) => SystemReportFiles(
  cacheDirectory: ref.watch(appFoldersProvider).cacheDirectory,
);
