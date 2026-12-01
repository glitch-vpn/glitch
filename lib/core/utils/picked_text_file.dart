// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';

import 'platform_channels.dart';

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

/// Reads a text file the user picks, refusing one over [maximumBytes] before it
/// is read into memory.
///
/// Android reads through `MainActivity` and Windows checks the picked path's
/// length first (`docs/map/platform.md`, *Pickers and plugins*).
Future<PickedTextFile> pickTextFile({
  required int maximumBytes,
  Future<XFile?> Function({List<XTypeGroup> acceptedTypeGroups}) open =
      openFile,
  bool? android,
}) async {
  if (android ?? Platform.isAndroid) {
    return _pickOnAndroid(maximumBytes);
  }
  final XFile? file;
  try {
    file = await open(acceptedTypeGroups: const [textTypeGroup]);
  } on Exception {
    // A machine with no file dialog, or one the plugin refuses to raise.
    return const NothingPicked();
  }
  if (file == null) return const NothingPicked();

  try {
    if (await file.length() > maximumBytes) return const PickedUnreadable();
    return _decode(await file.readAsBytes());
  } on FileSystemException {
    return const PickedUnreadable();
  }
}

Future<PickedTextFile> _pickOnAndroid(int maximumBytes) async {
  final Map<Object?, Object?>? answer;
  try {
    answer = await documentsChannel.invokeMapMethod<Object?, Object?>(
      'openDocument',
      {'maximumBytes': maximumBytes},
    );
  } on PlatformException catch (error) {
    // No document picker, or one the system refuses to raise, picks nothing;
    // a document that could not be read is unreadable.
    return error.code == 'READ_FAILED'
        ? const PickedUnreadable()
        : const NothingPicked();
  } on MissingPluginException {
    return const NothingPicked();
  }
  if (answer == null) return const NothingPicked();
  final bytes = answer['bytes'];
  if (bytes is! Uint8List || bytes.length > maximumBytes) {
    return const PickedUnreadable();
  }
  return _decode(bytes);
}

PickedTextFile _decode(Uint8List bytes) {
  try {
    return PickedText(utf8.decode(bytes));
  } on FormatException {
    return const PickedUnreadable();
  }
}
