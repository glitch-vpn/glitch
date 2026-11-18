// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart' show PlatformException;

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
/// text. On [pickedFileIsCopy] that folder is deleted once the file is read,
/// whatever the read came to.
Future<PickedTextFile> pickTextFile({
  required int maximumBytes,
  Future<XFile?> Function({List<XTypeGroup> acceptedTypeGroups}) open =
      openFile,
  bool? pickedFileIsCopy,
}) async {
  final XFile? file;
  try {
    file = await open(acceptedTypeGroups: const [textTypeGroup]);
  } on PlatformException {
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
    if (pickedFileIsCopy ?? Platform.isAndroid) await _deleteCopy(file.path);
  }
}

Future<void> _deleteCopy(String path) async {
  try {
    await File(path).parent.delete(recursive: true);
  } on FileSystemException {
    // Nothing is left to delete, or the system keeps it from the app.
  }
}
