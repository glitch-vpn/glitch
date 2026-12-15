// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _SystemFolders extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _SystemFolders(this.root);

  final Directory root;

  @override
  Future<String?> getApplicationSupportPath() async =>
      p.join(root.path, 'support');

  @override
  Future<String?> getApplicationCachePath() async => p.join(root.path, 'cache');
}

void main() {
  late Directory root;

  setUp(() {
    root = Directory.systemTemp.createTempSync('glitch_app_folders');
    addTearDown(() => root.deleteSync(recursive: true));
  });

  test('only a marker file beside the executable makes the copy portable', () {
    final executable = p.join(root.path, 'glitch.exe');
    final marker = p.join(root.path, 'portable');
    expect(portableDataDirectoryBeside(executable), isNull);

    Directory(marker).createSync();
    expect(portableDataDirectoryBeside(executable), isNull);
    Directory(marker).deleteSync();

    File(marker).createSync();
    expect(
      portableDataDirectoryBeside(executable)?.path,
      p.join(root.path, 'userdata'),
    );
  });

  test('installed copies use the platform support and cache folders', () async {
    final originalPlatform = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _SystemFolders(root);
    addTearDown(() => PathProviderPlatform.instance = originalPlatform);
    final container = ProviderContainer.test(
      overrides: [portableDataDirectoryProvider.overrideWithValue(null)],
    );
    final folders = container.read(appFoldersProvider);

    expect(
      (await folders.supportDirectory()).path,
      p.join(root.path, 'support'),
    );
    expect((await folders.cacheDirectory()).path, p.join(root.path, 'cache'));
  });

  test(
    'portable copies create support and cache beside the executable',
    () async {
      final marker = File(p.join(root.path, 'portable'))..createSync();
      final container = ProviderContainer.test(
        overrides: [
          portableDataDirectoryProvider.overrideWith(
            (ref) =>
                portableDataDirectoryBeside(p.join(root.path, 'glitch.exe')),
          ),
        ],
      );
      final folders = container.read(appFoldersProvider);
      marker.deleteSync();

      final support = await folders.supportDirectory();
      final cache = await folders.cacheDirectory();
      expect(support.path, p.join(root.path, 'userdata'));
      expect(cache.path, p.join(support.path, 'cache'));
      expect(support.existsSync(), isTrue);
      expect(cache.existsSync(), isTrue);
    },
  );
}
