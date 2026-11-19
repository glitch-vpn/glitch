// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/utils/picked_text_file.dart';

// The picked file's read: what it returns for a text file, one too large, one
// that is not UTF-8 and a device with no picker, and that the copy the
// Android picker leaves in its cache is gone on every one of those paths.

void main() {
  late Directory cache;

  setUp(() {
    cache = Directory.systemTemp.createTempSync('picked_text_file_test');
    addTearDown(() => cache.deleteSync(recursive: true));
  });

  /// A file in a `<uuid>` folder of [cache], as the Android picker names its
  /// copy.
  File copyOf(List<int> bytes, {String name = 'config.txt'}) {
    final folder = Directory('${cache.path}/3f2c9a')..createSync();
    return File('${folder.path}/$name')..writeAsBytesSync(bytes);
  }

  Future<PickedTextFile> pickCopy(File file, {int maximumBytes = 1024}) =>
      pickTextFile(
        maximumBytes: maximumBytes,
        open: ({acceptedTypeGroups = const []}) async => XFile(file.path),
        onAndroid: true,
        cacheDirectory: () async => cache,
      );

  test('a text file is read, and its copy is deleted', () async {
    final file = copyOf('vless://a'.codeUnits);

    final picked = await pickCopy(file);

    expect(
      picked,
      isA<PickedText>().having((p) => p.text, 'text', 'vless://a'),
    );
    expect(file.parent.existsSync(), isFalse);
  });

  test(
    'a file over the limit is unreadable, and its copy is deleted',
    () async {
      final file = copyOf(List.filled(2048, 0x61));

      final picked = await pickCopy(file);

      expect(picked, isA<PickedUnreadable>());
      expect(file.parent.existsSync(), isFalse);
    },
  );

  test(
    'a file that is not UTF-8 is unreadable, and its copy is deleted',
    () async {
      final file = copyOf(const [0xff, 0xfe, 0x00, 0x80]);

      final picked = await pickCopy(file);

      expect(picked, isA<PickedUnreadable>());
      expect(file.parent.existsSync(), isFalse);
    },
  );

  test(
    'a file that cannot be opened is unreadable, and its folder is deleted',
    () async {
      final file = copyOf('x'.codeUnits)..deleteSync();

      final picked = await pickCopy(file);

      expect(picked, isA<PickedUnreadable>());
      expect(file.parent.existsSync(), isFalse);
    },
  );

  test('a file that is not a copy is left where it is', () async {
    final file = copyOf('vless://a'.codeUnits);

    final picked = await pickTextFile(
      maximumBytes: 1024,
      open: ({acceptedTypeGroups = const []}) async => XFile(file.path),
      onAndroid: false,
      cacheDirectory: () async => cache,
    );

    expect(picked, isA<PickedText>());
    expect(file.existsSync(), isTrue);
  });

  test('a closed dialog picks nothing', () async {
    final picked = await pickTextFile(
      maximumBytes: 1024,
      open: ({acceptedTypeGroups = const []}) async => null,
      onAndroid: true,
      cacheDirectory: () async => cache,
    );

    expect(picked, isA<NothingPicked>());
  });

  test('a device with no picker picks nothing', () async {
    final picked = await pickTextFile(
      maximumBytes: 1024,
      open:
          ({acceptedTypeGroups = const []}) =>
              throw PlatformException(code: 'no_activity'),
      onAndroid: true,
      cacheDirectory: () async => cache,
    );

    expect(picked, isA<NothingPicked>());
  });

  test('Windows offers text types only', () async {
    List<XTypeGroup>? offered;
    await pickTextFile(
      maximumBytes: 1024,
      open: ({acceptedTypeGroups = const []}) async {
        offered = acceptedTypeGroups;
        return null;
      },
      onAndroid: false,
      cacheDirectory: () async => cache,
    );

    expect(offered, hasLength(1));
    expect(offered!.single.extensions, containsAll(['txt', 'conf', 'json']));
  });

  test('Android offers every file, as a MIME filter hides .conf', () async {
    List<XTypeGroup>? offered;
    await pickTextFile(
      maximumBytes: 1024,
      open: ({acceptedTypeGroups = const []}) async {
        offered = acceptedTypeGroups;
        return null;
      },
      onAndroid: true,
      cacheDirectory: () async => cache,
    );

    expect(offered, isEmpty);
  });

  test(
    'a file the picker did not copy into the cache is never deleted',
    () async {
      final elsewhere = Directory.systemTemp.createTempSync('picked_elsewhere');
      addTearDown(() => elsewhere.deleteSync(recursive: true));
      final folder = Directory('${elsewhere.path}/documents')..createSync();
      final file = File('${folder.path}/config.txt')
        ..writeAsStringSync('vless://a');

      final picked = await pickCopy(file);

      expect(picked, isA<PickedText>());
      expect(file.existsSync(), isTrue);
    },
  );

  test('a file directly in the cache is not deleted with the cache', () async {
    final file = File('${cache.path}/config.txt')
      ..writeAsStringSync('vless://a');

    await pickCopy(file);

    expect(file.existsSync(), isTrue);
  });

  test('any exception from the picker picks nothing', () async {
    final picked = await pickTextFile(
      maximumBytes: 1024,
      open:
          ({acceptedTypeGroups = const []}) =>
              throw const FormatException('native'),
      onAndroid: true,
      cacheDirectory: () async => cache,
    );

    expect(picked, isA<NothingPicked>());
  });
}
