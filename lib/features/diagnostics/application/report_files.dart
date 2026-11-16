// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'report_files.g.dart';

const _jsonMimeType = 'application/json';
const _sharedReportsFolder = 'diagnostics';

typedef TemporaryDirectory = Future<Directory> Function();
typedef ShareSheet = Future<ShareResult> Function(ShareParams params);

Future<ShareResult> _shareThroughSystem(ShareParams params) =>
    SharePlus.instance.share(params);

/// Empties the folder a shared report is written to. A share target may read
/// the file after the sheet has returned, so this runs before the next share
/// and once at app start, never right after one.
Future<void> clearSharedReports({
  TemporaryDirectory temporaryDirectory = getTemporaryDirectory,
}) async {
  final folder = Directory(
    p.join((await temporaryDirectory()).path, _sharedReportsFolder),
  );
  if (await folder.exists()) await folder.delete(recursive: true);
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
    TemporaryDirectory temporaryDirectory = getTemporaryDirectory,
    ShareSheet shareSheet = _shareThroughSystem,
  }) : _savesThroughSystemDocuments = savesThroughSystemDocuments,
       _temporaryDirectory = temporaryDirectory,
       _shareSheet = shareSheet;

  // The same name is `DOCUMENTS_CHANNEL` in `MainActivity.kt`.
  static const _documents = MethodChannel('io.github.glitchvpn/documents');

  /// Null reads the platform: Android saves through its document picker.
  final bool? _savesThroughSystemDocuments;
  final TemporaryDirectory _temporaryDirectory;
  final ShareSheet _shareSheet;

  @override
  Future<bool> save(String name, Uint8List bytes) async {
    if (_savesThroughSystemDocuments ?? Platform.isAndroid) {
      final written = await _documents.invokeMethod<bool>('createDocument', {
        'name': name,
        'mimeType': _jsonMimeType,
        'bytes': bytes,
      });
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
    await clearSharedReports(temporaryDirectory: _temporaryDirectory);
    final folder = Directory(
      p.join((await _temporaryDirectory()).path, _sharedReportsFolder),
    );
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
