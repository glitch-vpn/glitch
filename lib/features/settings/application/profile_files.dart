// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/utils/picked_text_file.dart';

part 'profile_files.g.dart';

/// The longest routing profile file the app reads: a profile is a few kilobytes
/// of rules, so anything larger is not one.
const maximumProfileFileBytes = 1024 * 1024;

/// Where a routing profile leaves the app and comes back in: a file the user
/// picks or saves. It is the seam a test overrides, as the system's dialogs
/// cannot be driven there.
abstract interface class ProfileFiles {
  /// Hands [text] to the user as a file called [name]: a save dialog on the
  /// desktop, the system's share sheet on the phone. A dialog the user closes
  /// writes nothing.
  Future<void> save(String name, String text);

  /// The text of the file the user picks, or null when none was picked or the
  /// file is too large to be a profile.
  Future<String?> pick();
}

class SystemProfileFiles implements ProfileFiles {
  const SystemProfileFiles();

  @override
  Future<void> save(String name, String text) async {
    final file = XFile.fromData(
      utf8.encode(text),
      mimeType: 'application/json',
      name: name,
    );
    if (Platform.isAndroid || Platform.isIOS) {
      await SharePlus.instance.share(
        ShareParams(files: [file], fileNameOverrides: [name]),
      );
      return;
    }
    final location = await getSaveLocation(suggestedName: name);
    if (location == null) return;
    await file.saveTo(location.path);
  }

  @override
  Future<String?> pick() async => switch (await pickTextFile(
    maximumBytes: maximumProfileFileBytes,
  )) {
    PickedText(:final text) => text,
    NothingPicked() || PickedUnreadable() => null,
  };
}

@Riverpod(keepAlive: true)
ProfileFiles profileFiles(Ref ref) => const SystemProfileFiles();

/// A file name for a group's profile: its name with what a file system refuses
/// made into a hyphen.
String profileFileName(String groupName) {
  final stem = groupName
      .trim()
      .replaceAll(RegExp(r'[\\/:*?"<>|\s]+'), '-')
      .replaceAll(RegExp(r'^[-.]+|[-.]+$'), '');
  return '${stem.isEmpty ? 'routing' : stem}.json';
}
