// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/payload_limit.dart';

int _length(String text) => text.length;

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
}
