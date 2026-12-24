// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// The forms a share link's own format allows. The core reads each of them the
// same way (its `internal/linkcheck/link_forms_test.go`), so a row changed
// here is changed there.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/sources/link_parser.dart';

void main() {
  String? read(String link) => switch (parseLink(link)) {
    LinkParsed(:final server) => '${server.host} ${server.port}',
    LinkFailed() => null,
  };

  test('takes a Trojan or Hysteria2 link without a port as 443', () {
    for (final link in [
      'trojan://pw@192.0.2.1?sni=example.com',
      'trojan://pw@192.0.2.1:',
      'hysteria2://pw@192.0.2.1?sni=example.com',
      'hy2://pw@192.0.2.1/',
      'anytls://pw@192.0.2.1',
    ]) {
      expect(read(link), '192.0.2.1 443', reason: link);
    }
    expect(read('trojan://pw@[2001:db8::1]/#n'), '2001:db8::1 443');
    expect(read('trojan://pw@192.0.2.1:0'), isNull);
    expect(
      read('vless://00000000-0000-4000-8000-000000000000@192.0.2.1'),
      isNull,
    );
  });

  test('refuses a Trojan or VLESS link with no credential', () {
    for (final link in [
      'trojan://192.0.2.1:443',
      'trojan://192.0.2.1',
      'trojan://@192.0.2.1:443',
      'trojan://:pw@192.0.2.1:443',
      'vless://192.0.2.1:443',
      'vless://@192.0.2.1:443',
    ]) {
      expect(read(link), isNull, reason: link);
    }
    // Hysteria2 may go without a password.
    expect(read('hy2://192.0.2.1'), '192.0.2.1 443');
  });
}
