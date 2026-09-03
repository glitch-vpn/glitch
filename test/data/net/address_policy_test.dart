// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/net/address_policy.dart';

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

  group('the address a redirect points at', () {
    test('resolves a relative Location against the hop that answered', () {
      expect(
        redirectTarget(
          origin: _https(),
          from: _https('b.example.com'),
          location: '/moved/sub',
        ),
        Uri.parse('https://b.example.com/moved/sub'),
      );
    });

    test('is nothing when the response named none', () {
      expect(
        redirectTarget(origin: _https(), from: _https(), location: null),
        isNull,
      );
    });

    test('is nothing when it lowers the transport', () {
      expect(
        redirectTarget(
          origin: _https(),
          from: _https(),
          location: 'http://b.example.com/sub',
        ),
        isNull,
      );
    });

    test("is nothing when a public host names one inside the user's", () {
      expect(
        redirectTarget(
          origin: _http(),
          from: _http(),
          location: 'http://192.168.1.10/sub',
        ),
        isNull,
      );
    });

    test('is the local address when the subscription is served from there', () {
      expect(
        redirectTarget(
          origin: _http('192.168.1.10'),
          from: _http('192.168.1.10'),
          location: 'http://192.168.1.11/sub',
        ),
        Uri.parse('http://192.168.1.11/sub'),
      );
    });

    test(
      'is nothing once a local subscription has hopped out to a public host',
      () {
        expect(
          redirectTarget(
            origin: _http('192.168.1.10'),
            from: _http('mirror.example.com'),
            location: 'http://192.168.1.11/sub',
          ),
          isNull,
        );
      },
    );

    test(
      'is nothing when a public subscription has hopped to a local host',
      () {
        expect(
          redirectTarget(
            origin: _http(),
            from: _http('192.168.1.10'),
            location: 'http://192.168.1.11/sub',
          ),
          isNull,
        );
      },
    );
  });
}
