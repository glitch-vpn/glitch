// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

sealed class PickedTextFile {
  const PickedTextFile();
}

/// No file: the dialog was closed, or the device has no document picker.
final class NothingPicked extends PickedTextFile {
  const NothingPicked();
}

/// A file that is no text the app reads: larger than the limit, not UTF-8, or
/// one that could not be opened.
final class PickedUnreadable extends PickedTextFile {
  const PickedUnreadable();
}

final class PickedText extends PickedTextFile {
  const PickedText(this.text);

  final String text;
}

const textTypeGroup = XTypeGroup(
  label: 'text',
  extensions: ['txt', 'conf', 'json', 'yaml', 'yml'],
  mimeTypes: [
    'text/plain',
    'application/json',
    'application/yaml',
    'application/x-yaml',
    'text/yaml',
  ],
);

/// Android's picker copies the file into the app's cache, in a folder of its
/// own, and never removes it, so a config with keys would stay there in plain
/// text. On [android] that folder is deleted once the file is read, whatever
/// the read came to, when it is a folder of the cache and nothing else.
///
/// Android's dialog filters by MIME type, which hides a WireGuard or AmneziaWG
/// `.conf` the system gives no type, so it offers every file; Windows filters
/// by extension.
Future<PickedTextFile> pickTextFile({
  required int maximumBytes,
  Future<XFile?> Function({List<XTypeGroup> acceptedTypeGroups}) open =
      openFile,
  bool? android,
  Future<Directory> Function() cacheDirectory = getTemporaryDirectory,
}) async {
  final isAndroid = android ?? Platform.isAndroid;
  final XFile? file;
  try {
    file = await open(
      acceptedTypeGroups: isAndroid ? const [] : const [textTypeGroup],
    );
  } on Exception {
    // A device with no document picker, or one the plugin refuses to raise.
    return const NothingPicked();
  }
  if (file == null) return const NothingPicked();

  try {
    if (await file.length() > maximumBytes) return const PickedUnreadable();
    return PickedText(utf8.decode(await file.readAsBytes()));
  } on FormatException {
    return const PickedUnreadable();
  } on FileSystemException {
    return const PickedUnreadable();
  } finally {
    if (isAndroid) await _deleteCopy(file.path, cacheDirectory);
  }
}

Future<void> _deleteCopy(
  String path,
  Future<Directory> Function() cacheDirectory,
) async {
  try {
    final folder = File(path).parent;
    final cache = await cacheDirectory();
    if (p.equals(folder.parent.path, cache.path)) {
      await folder.delete(recursive: true);
    }
  } on Exception {
    // Nothing is left to delete, or the system keeps it from the app.
  }
}
