// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/net/redirect_policy.dart';

Uri _http([String host = 'a.example.com']) => Uri.parse('http://$host/sub');

Uri _https([String host = 'a.example.com']) => Uri.parse('https://$host/sub');

void main() {
  group('a redirect that keeps or raises the transport', () {
    test('http to another http host is allowed', () {
      expect(redirectAllowed(_http(), _http('b.example.com')), isTrue);
    });

    test('http to https is allowed', () {
      expect(redirectAllowed(_http(), _https()), isTrue);
    });

    test('https to another https host is allowed', () {
      expect(redirectAllowed(_https(), _https('b.example.com')), isTrue);
    });
  });

  group('a redirect that lowers it', () {
    test('https to http is refused', () {
      expect(redirectAllowed(_https(), _http()), isFalse);
    });
  });

  group('a redirect off http(s) entirely', () {
    test('is refused whichever scheme the app was on', () {
      for (final target in const [
        'ftp://example.com/servers.txt',
        'file:///etc/passwd',
        'data:text/plain,vless://x',
        'javascript:fetch("http://evil.example")',
      ]) {
        final to = Uri.parse(target);
        expect(redirectAllowed(_http(), to), isFalse, reason: target);
        expect(redirectAllowed(_https(), to), isFalse, reason: target);
      }
    });
  });
}
