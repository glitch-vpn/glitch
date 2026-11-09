// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/net/address_policy.dart';

Uri _http([String host = 'a.example.com']) => Uri.parse('http://$host/sub');

Uri _https([String host = 'a.example.com']) => Uri.parse('https://$host/sub');

void main() {
  group('the statuses followed as redirects', () {
    test('301, 302, 303, 307 and 308', () {
      for (final status in const [301, 302, 303, 307, 308]) {
        expect(isFollowedRedirect(status), isTrue, reason: '$status');
      }
    });

    test('not 300, 304, 305 or 306', () {
      for (final status in const [300, 304, 305, 306]) {
        expect(isFollowedRedirect(status), isFalse, reason: '$status');
      }
    });
  });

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

    test("is nothing when a public host names a LAN-only name", () {
      for (final target in [
        'http://nas:8080/sub',
        'http://box.lan/sub',
        'http://printer.home.arpa/sub',
        'http://svc.internal/sub',
      ]) {
        expect(
          redirectTarget(origin: _http(), from: _http(), location: target),
          isNull,
          reason: target,
        );
      }
    });

    test('is the LAN-only name when the subscription is served from one', () {
      expect(
        redirectTarget(
          origin: _http('nas'),
          from: _http('nas'),
          location: 'http://box.lan/sub',
        ),
        Uri.parse('http://box.lan/sub'),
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

  group('a host written outside ASCII', () {
    test('is refused as a target even under a local origin', () {
      for (final host in const [
        '①②⑦.0.0.1',
        '１２７.0.0.1',
        'ⓛⓞⓒⓐⓛⓗⓞⓢⓣ',
        '12%C2%AD7.0.0.1',
        '127.0.0.1%EF%B8%8F',
      ]) {
        final to = Uri.parse('https://$host/x');
        expect(
          localTargetAllowed(_https('192.168.1.5'), to),
          isFalse,
          reason: host,
        );
        expect(localTargetAllowed(_https(), to), isFalse, reason: host);
      }
    });

    test('is not a resolver the policy accepts', () {
      for (final entry in const ['①②⑦.0.0.1', 'https://１０.0.0.1/dns-query']) {
        expect(resolverAllowed(_https(), entry), isFalse, reason: entry);
      }
    });
  });

  group('what a response names, judged against the origin and the hops', () {
    NamingSource source(
      Uri origin, {
      bool everyHopOnUsersNetwork = true,
      bool anyHopHttps = false,
    }) => NamingSource(
      origin,
      everyHopOnUsersNetwork: everyHopOnUsersNetwork,
      anyHopHttps: anyHopHttps,
    );
    final local = Uri.parse('http://192.168.1.5/r');
    final cleartext = Uri.parse('http://rules.example.com/r');

    test('may name a local address when the whole fetch was local', () {
      expect(source(_http('192.168.1.5')).allowsAddress(local), isTrue);
      expect(source(_http('192.168.1.5')).allowsResolver('10.0.0.53'), isTrue);
    });

    test('may not once a hop left the user network', () {
      final out = source(_http('192.168.1.5'), everyHopOnUsersNetwork: false);
      expect(out.allowsAddress(local), isFalse);
      expect(out.allowsResolver('10.0.0.53'), isFalse);
      expect(out.allowsResolver('1.1.1.1'), isTrue);
    });

    test('may not name cleartext once a hop used https', () {
      expect(source(_http()).allowsAddress(cleartext), isTrue);
      final secured = source(_http(), anyHopHttps: true);
      expect(secured.allowsAddress(cleartext), isFalse);
      expect(
        secured.allowsAddress(Uri.parse('https://rules.example.com/r')),
        isTrue,
      );
      expect(secured.allowsResolver('http://dns.example.com/q'), isFalse);
      expect(
        source(_http()).allowsResolver('http://dns.example.com/q'),
        isTrue,
      );
    });

    test('are added up over every hop of a trail', () {
      final trail = HopTrail()..add(Uri.parse('http://192.168.1.5/a'));
      expect(trail.everyHopOnUsersNetwork, isTrue);
      expect(trail.anyHopHttps, isFalse);

      trail.add(Uri.parse('https://rules.example.com/b'));
      expect(trail.everyHopOnUsersNetwork, isFalse);
      expect(trail.anyHopHttps, isTrue);

      trail.add(Uri.parse('http://192.168.1.6/c'));
      expect(trail.everyHopOnUsersNetwork, isFalse);
      expect(trail.anyHopHttps, isTrue);
    });

    test('takes the strictest of two fetches', () {
      final twice = source(
        _http('192.168.1.5'),
      ).after(everyHopOnUsersNetwork: false, anyHopHttps: true);
      expect(twice.everyHopOnUsersNetwork, isFalse);
      expect(twice.anyHopHttps, isTrue);
      expect(
        twice
            .after(everyHopOnUsersNetwork: true, anyHopHttps: false)
            .onUsersNetwork,
        isFalse,
      );
    });
  });

  group('a resolver named by an https subscription', () {
    test('is refused when it is cleartext and dialled outside the tunnel', () {
      for (final entry in [
        'http://dns.example/q',
        'HTTP://dns.example/q',
        '  http://dns.example/q',
        'http:/dns.example',
        'http://[dns.example',
        'h2c:dns.example',
        'http+local://dns.example',
        'h2c://dns.example/q',
        'h2c+local://dns.example/q',
        'tcp+local://1.1.1.1',
        'udp+local://1.1.1.1',
        'UDP+local://1.1.1.1',
        'localhost',
        ' Localhost ',
      ]) {
        expect(resolverAllowed(_https(), entry), isFalse, reason: entry);
      }
    });

    test('is kept when its transport is encrypted or plain DNS', () {
      for (final entry in [
        '1.1.1.1',
        '8.8.8.8:53',
        '2606:4700:4700::1111',
        'https://1.1.1.1/dns-query',
        'https+local://1.1.1.1/dns-query',
        'tls://1.1.1.1',
        'quic://dns.adguard.com',
        'h3://dns.example',
        'tcp://1.1.1.1',
        'udp://1.1.1.1',
        'dns.google',
        'httpdns.example:53',
      ]) {
        expect(resolverAllowed(_https(), entry), isTrue, reason: entry);
      }
    });

    test('is not held to the transport by an http subscription', () {
      expect(resolverAllowed(_http(), 'http://dns.example/q'), isTrue);
    });
  });

  group('a resolver with no known origin', () {
    test('is judged as the strictest origin', () {
      expect(resolverAllowed(null, '1.1.1.1'), isTrue);
      expect(resolverAllowed(null, 'tls://dns.example'), isTrue);
      expect(resolverAllowed(null, 'http://dns.example/q'), isFalse);
      expect(resolverAllowed(null, '192.168.1.1'), isFalse);
      expect(resolverAllowed(null, 'localhost'), isFalse);
    });

    test('is refused where a local subscription would keep it', () {
      expect(resolverAllowed(_http('192.168.1.5'), '192.168.1.1'), isTrue);
      expect(resolverAllowed(null, '192.168.1.1'), isFalse);
    });
  });
}
