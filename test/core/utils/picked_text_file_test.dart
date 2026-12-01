// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/utils/picked_text_file.dart';
import 'package:glitch_vpn/core/utils/platform_channels.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('on Android', () {
    Object? Function(MethodCall call)? answer;
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      answer = null;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(documentsChannel, (call) async {
            calls.add(call);
            return answer!(call);
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(documentsChannel, null),
      );
    });

    Future<PickedTextFile> pick({int maximumBytes = 1024}) =>
        pickTextFile(maximumBytes: maximumBytes, android: true);

    test(
      'a text file is read, with the limit handed to the platform',
      () async {
        answer = (_) => {'bytes': Uint8List.fromList('vless://a'.codeUnits)};

        final picked = await pick();

        expect(
          picked,
          isA<PickedText>().having((p) => p.text, 'text', 'vless://a'),
        );
        expect(calls.single.method, 'openDocument');
        expect(calls.single.arguments, {'maximumBytes': 1024});
      },
    );

    test('a file the platform refuses as too large is unreadable', () async {
      answer = (_) => throw PlatformException(code: 'TOO_LARGE');

      expect(await pick(), isA<PickedUnreadable>());
    });

    test(
      'bytes over the limit are unreadable, and bytes at it are read',
      () async {
        answer = (_) => {'bytes': Uint8List(1025)};
        expect(await pick(), isA<PickedUnreadable>());

        answer = (_) => {'bytes': Uint8List.fromList(List.filled(1024, 0x61))};
        expect(await pick(), isA<PickedText>());
      },
    );

    test('a file that is not UTF-8 is unreadable', () async {
      answer =
          (_) => {
            'bytes': Uint8List.fromList(const [0xff, 0xfe, 0x00, 0x80]),
          };

      expect(await pick(), isA<PickedUnreadable>());
    });

    test('a document that fails to open is unreadable', () async {
      answer = (_) => throw PlatformException(code: 'READ_FAILED');

      expect(await pick(), isA<PickedUnreadable>());
    });

    test('a closed dialog picks nothing', () async {
      answer = (_) => null;

      expect(await pick(), isA<NothingPicked>());
    });

    test('a device with no picker picks nothing', () async {
      answer = (_) => throw PlatformException(code: 'NO_PICKER');

      expect(await pick(), isA<NothingPicked>());
    });
  });

  group('on Windows', () {
    late Directory folder;

    setUp(() {
      folder = Directory.systemTemp.createTempSync('picked_text_file_test');
      addTearDown(() => folder.deleteSync(recursive: true));
    });

    Future<PickedTextFile> pick(
      List<int> bytes, {
      List<XTypeGroup>? offered,
      bool create = true,
    }) {
      final file = File('${folder.path}/config.txt');
      if (create) file.writeAsBytesSync(bytes);
      return pickTextFile(
        maximumBytes: 1024,
        android: false,
        open: ({acceptedTypeGroups = const []}) async {
          offered?.addAll(acceptedTypeGroups);
          return XFile(file.path);
        },
      );
    }

    test('a text file is read, and left where it is', () async {
      final picked = await pick('vless://a'.codeUnits);

      expect(picked, isA<PickedText>());
      expect(File('${folder.path}/config.txt').existsSync(), isTrue);
    });

    test('a file over the limit is unreadable', () async {
      expect(await pick(List.filled(1025, 0x61)), isA<PickedUnreadable>());
    });

    test('a file that is not UTF-8 is unreadable', () async {
      expect(
        await pick(const [0xff, 0xfe, 0x00, 0x80]),
        isA<PickedUnreadable>(),
      );
    });

    test('an empty file reads as empty text', () async {
      final picked = await pick(const []);

      expect(picked, isA<PickedText>().having((p) => p.text, 'text', ''));
    });

    test('a file of exactly the limit is read, one byte more is not', () async {
      expect(await pick(List.filled(1024, 0x61)), isA<PickedText>());
      expect(await pick(List.filled(1025, 0x61)), isA<PickedUnreadable>());
    });

    test('a file that cannot be opened is unreadable', () async {
      expect(await pick(const [], create: false), isA<PickedUnreadable>());
    });

    test('text types only are offered', () async {
      final offered = <XTypeGroup>[];
      await pick('x'.codeUnits, offered: offered);

      expect(offered, hasLength(1));
      expect(offered.single.extensions, containsAll(['txt', 'conf', 'json']));
    });

    test('a closed dialog picks nothing', () async {
      final picked = await pickTextFile(
        maximumBytes: 1024,
        android: false,
        open: ({acceptedTypeGroups = const []}) async => null,
      );

      expect(picked, isA<NothingPicked>());
    });

    test('any exception from the picker picks nothing', () async {
      final picked = await pickTextFile(
        maximumBytes: 1024,
        android: false,
        open:
            ({acceptedTypeGroups = const []}) =>
                throw const FormatException('native'),
      );

      expect(picked, isA<NothingPicked>());
    });
  });

  group('readAtMost', () {
    test('collects a file handed over in short reads', () async {
      final handle = _ChunkedHandle(List.filled(100, 0x61), chunk: 7);

      final bytes = await readAtMost(handle, 40);

      expect(bytes, hasLength(40));
      expect(handle.reads, greaterThan(1));
    });

    test('stops at the end of a file shorter than asked', () async {
      final bytes = await readAtMost(
        _ChunkedHandle(List.filled(10, 0x61), chunk: 3),
        40,
      );

      expect(bytes, hasLength(10));
    });
  });
}

class _ChunkedHandle implements RandomAccessFile {
  _ChunkedHandle(this._content, {required this.chunk});

  final List<int> _content;
  final int chunk;
  int _position = 0;
  int reads = 0;

  @override
  Future<Uint8List> read(int count) async {
    reads++;
    final end = (_position + (count < chunk ? count : chunk)).clamp(
      0,
      _content.length,
    );
    final part = Uint8List.fromList(_content.sublist(_position, end));
    _position = end;
    return part;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
