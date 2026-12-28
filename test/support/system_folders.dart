// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

/// The app's folders under [root], made when they are asked for as the system
/// makes them.
class SystemFolders extends PathProviderPlatform {
  SystemFolders(this.root);

  final Directory root;

  Future<String> _folder(String name) async =>
      (await Directory(p.join(root.path, name)).create(recursive: true)).path;

  @override
  Future<String?> getApplicationSupportPath() => _folder('support');

  @override
  Future<String?> getApplicationCachePath() => _folder('cache');

  @override
  Future<String?> getTemporaryPath() => _folder('temporary');
}
