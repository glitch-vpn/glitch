// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_folders.g.dart';

@Riverpod(keepAlive: true)
Directory? portableDataDirectory(Ref ref) =>
    Platform.isWindows
        ? portableDataDirectoryBeside(Platform.resolvedExecutable)
        : null;

Directory? portableDataDirectoryBeside(String executable) {
  final folder = p.dirname(executable);
  // Same names as windows/runner/utils.cpp, .github/workflows/release.yml,
  // and installer/inno/glitch_vpn.iss.
  if (!File(p.join(folder, 'portable')).existsSync()) return null;
  return Directory(p.join(folder, 'userdata'));
}

@Riverpod(keepAlive: true)
AppFolders appFolders(Ref ref) =>
    AppFolders(portableDataDirectory: ref.watch(portableDataDirectoryProvider));

class AppFolders {
  const AppFolders({this.portableDataDirectory});

  final Directory? portableDataDirectory;

  Future<Directory> supportDirectory() async {
    final portable = portableDataDirectory;
    if (portable == null) return getApplicationSupportDirectory();
    return portable.create(recursive: true);
  }

  Future<Directory> cacheDirectory() async {
    final portable = portableDataDirectory;
    if (portable == null) return getApplicationCacheDirectory();
    return Directory(p.join(portable.path, 'cache')).create(recursive: true);
  }
}
