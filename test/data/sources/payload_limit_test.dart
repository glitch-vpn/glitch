// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/payload_limit.dart';

int _length(String text) => text.length;

String _text(String text) => text;

int _throws(String text) => throw StateError('the parser choked');

int _spins(String text) {
  while (true) {}
}

void main() {
  group('exceedsPayloadLimit', () {
    test('counts bytes, not characters', () {
      final underInCharacters = 'я' * (maximumPayloadBytes ~/ 2 + 1);

      expect(underInCharacters.length, lessThan(maximumPayloadBytes));
      expect(exceedsPayloadLimit(underInCharacters), isTrue);
      expect(exceedsPayloadLimit('a' * maximumPayloadBytes), isFalse);
      expect(exceedsPayloadLimit('a' * (maximumPayloadBytes + 1)), isTrue);
    });
  });

  group('parseOnWorker', () {
    test('answers what the parser answered', () async {
      expect(await parseOnWorker('abc', _length), 3);
    });

    test('answers null over the limit', () async {
      expect(
        await parseOnWorker('a' * (maximumPayloadBytes + 1), _length),
        isNull,
      );
    });

    test('answers null once the worker outlasts the deadline', () async {
      final watch = Stopwatch()..start();

      final result = await parseOnWorker(
        'abc',
        _spins,
        deadline: const Duration(milliseconds: 300),
      );

      expect(result, isNull);
      expect(watch.elapsed, lessThan(const Duration(seconds: 5)));
    });

    test('answers a parse that finishes inside the deadline', () async {
      expect(
        await parseOnWorker(
          'abc',
          _length,
          deadline: const Duration(seconds: 30),
        ),
        3,
      );
    });

    test('answers null when the parser throws', () async {
      expect(await parseOnWorker('abc', _throws), isNull);
    });
  });

  group('parseBytesOnWorker', () {
    test('decodes only the supplied view of the bytes', () async {
      final bytes = utf8.encode('before你好after');
      expect(
        await parseBytesOnWorker(Uint8List.sublistView(bytes, 6, 12), _text),
        '你好',
      );
    });

    test('accepts the byte limit and refuses one byte over it', () async {
      final bytes = Uint8List(maximumPayloadBytes + 1)
        ..fillRange(0, maximumPayloadBytes + 1, 0x61);
      expect(
        await parseBytesOnWorker(Uint8List.sublistView(bytes, 1), _length),
        maximumPayloadBytes,
      );
      expect(await parseBytesOnWorker(bytes, _length), isNull);
    });

    test(
      'strict decoding refuses malformed text and lenient decoding replaces it',
      () async {
        final bytes = Uint8List.fromList([0xff, 0x61]);
        expect(await parseBytesOnWorker(bytes, _text), isNull);
        expect(
          await parseBytesOnWorker(bytes, _text, allowMalformed: true),
          '\uFFFDa',
        );
      },
    );

    test(
      'refuses text that exceeds the limit after replacing malformed bytes',
      () async {
        final length = maximumPayloadBytes ~/ 3 + 1;
        final bytes = Uint8List(length)..fillRange(0, length, 0xff);

        expect(
          await parseBytesOnWorker(bytes, _length, allowMalformed: true),
          isNull,
        );
      },
    );
  });
}
