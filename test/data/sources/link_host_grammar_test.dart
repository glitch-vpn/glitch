// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/link_parser.dart';
import 'package:glitch_vpn/data/sources/link_syntax.dart';

// The tables are what Go 1.24's `url.Parse` answered for each link: every
// ASCII character and every `%00`–`%FF` escape in the host of
// `vless://u@h<c>h:443`, in a bracketed host `[a<c>b]:443`, and in a zone id
// `[fe80::1%25<c>]:443`. A range is inclusive. An escape counts as taken only
// when the host Go reports from it is valid UTF-8, which is the one place the
// app refuses what Go takes (`isHostPartReadableByCore`).

const _plainHostChars = [
  (33, 36),
  (38, 91),
  (93, 93),
  (95, 95),
  (97, 122),
  (126, 126),
];

const _bracketedHostChars = [
  (33, 34),
  (36, 36),
  (38, 46),
  (48, 62),
  (65, 91),
  (93, 93),
  (95, 95),
  (97, 122),
  (126, 126),
];

const _plainHostEscapes = [(37, 37)];

const _zoneEscapes = [
  (32, 34),
  (36, 46),
  (48, 62),
  (65, 91),
  (93, 93),
  (95, 95),
  (97, 122),
  (126, 126),
];

bool _inRanges(List<(int, int)> ranges, int value) =>
    ranges.any((range) => value >= range.$1 && value <= range.$2);

String _escape(int byte) =>
    '%${byte.toRadixString(16).toUpperCase().padLeft(2, '0')}';

void main() {
  group('hasWellFormedAuthority against Go url.Parse', () {
    test('takes the ASCII characters Go takes in a host, and no other', () {
      for (var unit = 0; unit < 128; unit++) {
        final link = 'vless://u@h${String.fromCharCode(unit)}h:443';
        expect(
          hasWellFormedAuthority(link),
          _inRanges(_plainHostChars, unit),
          reason: 'U+${unit.toRadixString(16)} in a host',
        );
      }
    });

    test('takes the ASCII characters Go takes in a bracketed host', () {
      for (var unit = 0; unit < 128; unit++) {
        final link = 'vless://u@[a${String.fromCharCode(unit)}b]:443';
        expect(
          hasWellFormedAuthority(link),
          _inRanges(_bracketedHostChars, unit),
          reason: 'U+${unit.toRadixString(16)} in brackets',
        );
      }
    });

    test('takes the ASCII characters Go takes in a zone id', () {
      for (var unit = 0; unit < 128; unit++) {
        final link = 'vless://u@[fe80::1%25${String.fromCharCode(unit)}]:443';
        expect(
          hasWellFormedAuthority(link),
          _inRanges(_bracketedHostChars, unit),
          reason: 'U+${unit.toRadixString(16)} in a zone',
        );
      }
    });

    test('takes an escape in a host only when it is %25', () {
      for (var byte = 0; byte < 256; byte++) {
        expect(
          hasWellFormedAuthority('vless://u@h${_escape(byte)}h:443'),
          _inRanges(_plainHostEscapes, byte),
          reason: _escape(byte),
        );
      }
    });

    test('takes an escape in a zone id as Go does', () {
      for (var byte = 0; byte < 256; byte++) {
        expect(
          hasWellFormedAuthority('vless://u@[fe80::1%25${_escape(byte)}]:443'),
          _inRanges(_zoneEscapes, byte),
          reason: _escape(byte),
        );
      }
    });

    test('takes an escaped host only when its bytes are UTF-8', () {
      const goTakes = {
        '%C3%A9': true,
        '%c3%a9': true,
        '%D0%BF%D1%80': true,
        '%E2%82%AC': true,
        '%F0%9F%98%80': true,
        '%25': true,
        'é': true,
        '%C3': false,
        '%E2%82': false,
        '%C0%80': false,
        '%ED%A0%80': false,
        '%F4%90%80%80': false,
        '%80%80': false,
        '%C3é': false,
        '%2': false,
        '%G0': false,
        '%': false,
      };
      goTakes.forEach((host, isTaken) {
        expect(
          hasWellFormedAuthority('vless://u@h${host}h:443'),
          isTaken,
          reason: host,
        );
      });
    });

    test('refuses what Go refuses in a userinfo', () {
      expect(hasWellFormedAuthority('vless://a^b@host:443'), isFalse);
      expect(hasWellFormedAuthority('vless://a[b@host:443'), isFalse);
      expect(hasWellFormedAuthority('vless://пароль@host:443'), isFalse);
      expect(hasWellFormedAuthority('vless://a%41-_.~:!\$&@host:443'), isTrue);
    });

    test('refuses a bracketed host Go cannot read', () {
      expect(hasWellFormedAuthority('vless://u@[::1:443'), isFalse);
      expect(hasWellFormedAuthority('vless://u@[::1]x:443'), isFalse);
      expect(hasWellFormedAuthority('vless://u@[::1]:443'), isTrue);
    });
  });

  group('a Shadowsocks link host', () {
    test('is refused for every ASCII character Go refuses in a host', () {
      for (var unit = 0; unit < 128; unit++) {
        if (_inRanges(_plainHostChars, unit)) continue;
        final link = 'ss://m:p@h${String.fromCharCode(unit)}h:443';
        expect(
          parseLink(link),
          isA<LinkFailed>(),
          reason: 'U+${unit.toRadixString(16)}',
        );
      }
    });

    test('is refused for an escape of bytes that are not UTF-8', () {
      expect(parseLink('ss://m:p@h%80h:443'), isA<LinkFailed>());
      expect(parseLink('ss://m:p@h%C3%A9h:443'), isA<LinkParsed>());
    });
  });
}
