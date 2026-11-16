// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/database_key.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _SupportDirectory extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _SupportDirectory(this.path);

  final String path;

  @override
  Future<String?> getApplicationSupportPath() async => path;
}

/// A keystore that answers after [delay], as a first read on a slow device
/// does.
class _SlowStorage extends Fake implements FlutterSecureStorage {
  _SlowStorage(this.delay);

  final Duration delay;
  final values = <String, String>{};

  @override
  Future<String?> read({
    required String key,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    await Future<void>.delayed(delay);
    return values[key];
  }

  @override
  Future<void> write({
    required String key,
    required String? value,
    IOSOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    MacOsOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    values[key] = value!;
  }
}

void main() {
  late Directory dir;
  late PathProviderPlatform originalPlatform;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('glitch_slow_keystore');
    originalPlatform = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _SupportDirectory(dir.path);
  });

  tearDown(() {
    PathProviderPlatform.instance = originalPlatform;
    try {
      dir.deleteSync(recursive: true);
    } catch (_) {}
  });

  /// Runs the first query against a store whose keystore answers after
  /// [keystoreDelay] and returns what it failed with, or null.
  Object? firstQueryFailure(Duration keystoreDelay) {
    Object? failure;
    var settled = false;
    fakeAsync((async) {
      final db = AppDatabase(
        openEncryptedDatabase(storage: _SlowStorage(keystoreDelay)),
      );
      db
          .select(db.providers)
          .get()
          .then<void>((_) {}, onError: (Object error) => failure = error)
          .whenComplete(() => settled = true);
      async.elapse(keystoreDelay + const Duration(seconds: 1));
      async.flushMicrotasks();
    });
    expect(settled, isTrue);
    return failure;
  }

  test('a keystore slower than 10 s still opens the store', () {
    expect(firstQueryFailure(const Duration(seconds: 15)), isNull);
  });

  test('a keystore that never answers ends in DatabaseKeyUnavailable', () {
    expect(
      firstQueryFailure(databaseKeyReadTimeout * 2),
      isA<DatabaseKeyUnavailable>(),
    );
  });
}
