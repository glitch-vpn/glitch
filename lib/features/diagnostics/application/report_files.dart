// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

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
  const SystemReportFiles({bool? savesThroughSystemDocuments})
    : _savesThroughSystemDocuments = savesThroughSystemDocuments;

  static const _documents = MethodChannel('app.glitch.vpn/documents');

  /// Null reads the platform: Android saves through its document picker.
  final bool? _savesThroughSystemDocuments;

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
    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: _jsonMimeType, name: name)],
        fileNameOverrides: [name],
      ),
    );
    return result.status != ShareResultStatus.dismissed;
  }
}

@Riverpod(keepAlive: true)
ReportFiles reportFiles(Ref ref) => const SystemReportFiles();
