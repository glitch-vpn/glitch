// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';

import 'platform_channels.dart';

/// A log or a route list handed to the share sheet.
const textPlainMimeType = 'text/plain';

/// Diagnostics reports, under the app's cache.
const diagnosticsShareFolder = 'diagnostics';

/// Logs and route lists, under the app's cache, apart from diagnostics so one
/// share does not remove a file the other kind's target is still reading.
const recordsShareFolder = 'records';

/// The copy `share_plus` makes of a shared file on Android, under the app's
/// cache. The plugin empties it only before its next share.
const _pluginCopyFolder = 'share_plus';

const _launchClearedFolders = <String>[
  diagnosticsShareFolder,
  recordsShareFolder,
  _pluginCopyFolder,
];

typedef CacheDirectory = Future<Directory> Function();
typedef ShareSheet = Future<ShareResult> Function(ShareParams params);

Future<ShareResult> systemShareSheet(ShareParams params) =>
    SharePlus.instance.share(params);

/// Only app-generated exports have this prefix. A routing profile keeps the
/// name its owner chose.
Future<String> exportFileName(String name) async {
  const prefix = 'glitch-';
  if (defaultTargetPlatform != TargetPlatform.android ||
      !name.startsWith(prefix)) {
    return name;
  }
  try {
    if (await launcherChannel.invokeMethod<bool>('isDisguised') == false) {
      return name;
    }
  } on MissingPluginException {
    // No launcher channel to confirm the installed name is in use.
  } on PlatformException {
    // An unreadable identity must not reveal the installed name.
  }
  return name.substring(prefix.length);
}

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
  required CacheDirectory cacheDirectory,
}) async {
  try {
    final folder = await _shareDirectory(cacheDirectory, folderName);
    if (await folder.exists()) await folder.delete(recursive: true);
  } on Exception {
    return;
  }
}

/// Empties every folder a share writes, the plugin's copies included. Launch
/// calls this; a share itself clears only the folder it is about to write.
Future<void> clearSharedCache({required CacheDirectory cacheDirectory}) async {
  for (final folderName in _launchClearedFolders) {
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
  required CacheDirectory cacheDirectory,
  ShareSheet? shareSheet,
}) async {
  await clearCachedShareFolder(
    folderName: folderName,
    cacheDirectory: cacheDirectory,
  );
  final folder = await _shareDirectory(cacheDirectory, folderName);
  await folder.create(recursive: true);
  final fileName = await exportFileName(name);
  final file = File(p.join(folder.path, fileName));
  await file.writeAsBytes(bytes, flush: true);
  final result = await (shareSheet ?? systemShareSheet)(
    ShareParams(
      // Windows offers no app for a share without a title.
      title: fileName,
      files: [XFile(file.path, mimeType: mimeType)],
    ),
  );
  return result.status != ShareResultStatus.dismissed;
}
