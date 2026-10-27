// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/link_syntax.dart';

/// What Go's `unicode.IsSpace` takes.
const _goSpace = <int>{
  0x09,
  0x0a,
  0x0b,
  0x0c,
  0x0d,
  0x20,
  0x85,
  0xa0,
  0x1680,
  0x2000,
  0x2001,
  0x2002,
  0x2003,
  0x2004,
  0x2005,
  0x2006,
  0x2007,
  0x2008,
  0x2009,
  0x200a,
  0x2028,
  0x2029,
  0x202f,
  0x205f,
  0x3000,
};

void main() {
  group('hostAndPort', () {
    test('brackets an IPv6 literal and leaves a name alone', () {
      expect(hostAndPort('::1', 443), '[::1]:443');
      expect(
        hostAndPort('host.example.invalid', 443),
        'host.example.invalid:443',
      );
      expect(hostAndPort('::1', null), '[::1]');
    });
  });

  group('trimLikeGo', () {
    test('strips exactly the code points Go calls space, at either edge', () {
      for (var unit = 0; unit <= 0xffff; unit++) {
        final character = String.fromCharCode(unit);
        final expected = _goSpace.contains(unit);
        expect(
          trimLikeGo('${character}x$character'),
          expected ? 'x' : '${character}x$character',
          reason: 'U+${unit.toRadixString(16)}',
        );
      }
    });

    test('leaves the byte order mark that String.trim strips', () {
      expect(trimLikeGo('﻿x'), '﻿x');
    });

    test('leaves whitespace between words alone', () {
      expect(trimLikeGo('  a  b \t'), 'a  b');
      expect(trimLikeGo('   '), '');
      expect(trimLikeGo(''), '');
    });

    test('reads a long run of interior whitespace in linear time', () {
      final watch = Stopwatch()..start();
      for (final length in const [10000, 80000, 400000]) {
        expect(trimLikeGo('x${' ' * length}x'), 'x${' ' * length}x');
      }
      expect(watch.elapsed, lessThan(const Duration(seconds: 2)));
    });
  });
}
