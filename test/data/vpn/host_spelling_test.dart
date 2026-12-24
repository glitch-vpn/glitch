// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/host_spelling.dart';

void main() {
  for (final (written, ascii) in [
    ('Node.Example.COM', 'node.example.com'),
    ('пример.рф', 'xn--e1afmkfd.xn--p1ai'),
    (
      '%D0%BF%D1%80%D0%B8%D0%BC%D0%B5%D1%80.%D1%80%D1%84',
      'xn--e1afmkfd.xn--p1ai',
    ),
    ('Bücher.example', 'xn--bcher-kva.example'),
    ('例え.jp', 'xn--r8jz45g.jp'),
    ('💩.la', 'xn--ls8h.la'),
    ('FE80::1%Eth0', 'fe80::1%eth0'),
    ('bad%zz.example', 'bad%zz.example'),
  ]) {
    test('$written is spelled $ascii', () {
      expect(asciiHost(written), ascii);
    });
  }

  test('a label too long for DNS stays as written', () {
    final label = 'п' * 100000;
    expect(asciiHost('$label.example'), '$label.example');
  });
}
