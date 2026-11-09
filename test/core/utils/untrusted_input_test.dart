// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/utils/untrusted_input.dart';

void main() {
  group('an address the app would dial', () {
    test('is http or https with a host behind it', () {
      expect(isFetchableUrl('https://panel.example.com/sub/token'), isTrue);
      expect(isFetchableUrl('http://panel.example.com'), isTrue);
      expect(isFetchableUrl('  https://panel.example.com  '), isTrue);
      expect(isFetchableUrl('https://panel.example.com/a%20b'), isTrue);
    });

    test('is nothing else', () {
      for (final address in const [
        'file:///etc/passwd',
        'data:text/plain;base64,dmxlc3M6Ly8=',
        'javascript:fetch("http://evil.example")',
        'ftp://panel.example.com/sub',
        'HTTPS ://panel.example.com',
        'https:///sub',
        'panel.example.com/sub',
        'not a url',
        '',
        'https://panel.example.com/a b',
      ]) {
        expect(isFetchableUrl(address), isFalse, reason: address);
      }
    });

    test('is never one that carries an invisible or direction character', () {
      // A zero-width or direction mark reorders or hides part of an address on
      // a screen that shows it, so none of them is part of one.
      for (final mark in [
        0x061c,
        0x200b,
        0x200c,
        0x200d,
        0x200e,
        0x200f,
        0x202a,
        0x202e,
        0x2060,
        0x2064,
        0x2066,
        0x2069,
      ]) {
        final address =
            'https://panel.example.com/a${String.fromCharCode(mark)}b';
        expect(isFetchableUrl(address), isFalse, reason: '$mark');
      }
    });

    test('is never one that hides a second token behind whitespace', () {
      // `Uri.parse` folds an interior space, tab or control byte into the path
      // rather than rejecting it, so a config pasted after the URL on one line
      // would ride along to the host. Percent-encoding is the only legal way in.
      for (final gap in [0x09, 0x0d, 0x00, 0xa0, 0x2028]) {
        final address =
            'https://panel.example.com/a${String.fromCharCode(gap)}b';
        expect(
          isFetchableUrl(address),
          isFalse,
          reason: '0x${gap.toRadixString(16)}',
        );
      }
    });
  });

  group("an address inside the user's own network", () {
    bool local(String url) => isLocalHost(Uri.parse(url).host);

    test('is any address that never leaves the machine or the LAN', () {
      for (final url in const [
        'http://127.0.0.1/x',
        'http://127.13.9.1/x',
        'https://10.0.0.1/x',
        'https://172.16.4.9/x',
        'https://172.31.255.255/x',
        'https://192.168.1.1/setup',
        'https://169.254.1.1/x',
        'https://100.64.0.1/x',
        'https://100.127.255.254/x',
        'http://198.18.0.1/x',
        'http://198.19.255.254/x',
        'http://[::ffff:198.18.0.1]/x',
        'http://3323068417/x',
        'http://0.0.0.0/x',
        'http://0.1.2.3/x',
        'http://[::1]/x',
        'http://[::]/x',
        'http://[fe80::1]/x',
        'http://[febf::1]/x',
        'http://[fc00::1]/x',
        'http://[fd00::1]/x',
        'http://localhost:9090/x',
        'http://panel.localhost/x',
        'https://printer.local/x',
      ]) {
        expect(local(url), isTrue, reason: url);
      }
    });

    test('is one written the way inet_aton reads it', () {
      for (final url in const [
        'http://2130706433/x',
        'http://0x7f000001/x',
        'http://0177.0.0.1/x',
        'http://127.1/x',
        'http://0x7f.1/x',
      ]) {
        expect(local(url), isTrue, reason: url);
      }
    });

    test('is one under every spelling the same IPv6 address takes', () {
      for (final url in const [
        'http://[0:0:0:0:0:0:0:1]/x',
        'http://[0::1]/x',
        'http://[0:0:0:0:0:0:0:0]/x',
        'http://[fe80:0000:0000:0000:0000:0000:0000:0001]/x',
        'http://[fe80::1%25eth0]/x',
      ]) {
        expect(local(url), isTrue, reason: url);
      }
    });

    test('is one when IPv6 carries a local IPv4 address inside it', () {
      for (final url in const [
        'http://[::ffff:127.0.0.1]/x',
        'http://[::ffff:7f00:1]/x',
        'http://[::ffff:192.168.0.1]/x',
        'http://[::ffff:10.1.2.3]/x',
        'http://[::127.0.0.1]/x',
        'http://[::0.0.0.0]/x',
      ]) {
        expect(local(url), isTrue, reason: url);
      }
    });

    test('is one when NAT64 or site-local space leads to the user network', () {
      for (final url in const [
        'http://[64:ff9b::7f00:1]/x',
        'http://[64:ff9b::192.168.1.1]/x',
        'http://[64:ff9b::a00:1]/x',
        'http://[64:ff9b::c612:1]/x',
        'http://[64:ff9b:1::1]/x',
        'http://[64:ff9b:1:2:3:4:5:6]/x',
        'http://[fec0::1]/x',
        'http://[feff::1]/x',
      ]) {
        expect(local(url), isTrue, reason: url);
      }
      for (final url in const [
        'http://[64:ff9b::808:808]/x',
        'http://[64:ff9b:2::1]/x',
        'http://[64:ff9c::7f00:1]/x',
        'http://[64:ff9b::1:7f00:1]/x',
        'http://[ff02::1]/x',
      ]) {
        expect(local(url), isFalse, reason: url);
      }
    });

    test('is one with the root dot left on the name', () {
      for (final url in const [
        'http://localhost./x',
        'https://printer.local./x',
      ]) {
        expect(local(url), isTrue, reason: url);
      }
    });

    test('is a name that only means something on a LAN', () {
      for (final url in const [
        'http://nas:2096/x',
        'http://NAS/x',
        'http://nas./x',
        'http://router/x',
        'http://box.lan/x',
        'http://box.LAN./x',
        'http://printer.home.arpa/x',
        'http://home.arpa/x',
        'http://svc.internal/x',
        'http://pc.localdomain/x',
        'http://wiki.intranet/x',
        'http://erp.corp/x',
        'http://files.private/x',
        'http://tv.home/x',
        'http://printer.local/x',
        'http://panel.localhost/x',
      ]) {
        expect(local(url), isTrue, reason: url);
      }
    });

    test('is one with an IPv6 zone id left on it', () {
      for (final url in const [
        'http://[fe80::1%25eth0]/x',
        'http://[fe80::1%25en0]:8080/x',
      ]) {
        expect(local(url), isTrue, reason: url);
      }
      expect(isLocalHost('fe80::1%eth0'), isTrue);
    });

    test('is not a public name that merely contains a LAN word', () {
      for (final url in const [
        'https://lan.example.com/x',
        'https://internal.example.com/x',
        'https://corp.example.com/x',
        'https://notlan.com/x',
        'https://home.example.org/x',
        'https://arpa.example.com/x',
        'https://panel.example.com/sub',
        'https://134744072/x',
      ]) {
        expect(local(url), isFalse, reason: url);
      }
      expect(isLocalHost('.'), isFalse);
      expect(isLocalHost(''), isFalse);
    });

    test('is not a public one, however it is spelled', () {
      for (final url in const [
        'https://panel.example.com/sub',
        'https://172.15.0.1/x',
        'https://172.32.0.1/x',
        'https://192.169.1.1/x',
        'https://100.63.0.1/x',
        'https://100.128.0.1/x',
        'https://198.17.255.255/x',
        'https://198.20.0.0/x',
        'https://11.0.0.1/x',
        'https://8.8.8.8/x',
        'http://[2001:db8::1]/x',
        'http://[::ffff:8.8.8.8]/x',
        'https://localhost.example.com/x',
        'https://sub.localhostish.com/x',
      ]) {
        expect(local(url), isFalse, reason: url);
      }
    });
  });

  group('a DNS resolver read off a list the app did not write', () {
    test('names this machine or the network around it', () {
      // A port cannot be left on the string and handed to `Uri`:
      // `dns://[127.0.0.1:53]` does not parse, so a loopback resolver written
      // the way every engine documents it would read as a public one.
      for (final entry in const [
        '127.0.0.1',
        '127.0.0.1:53',
        '192.168.1.1:53',
        '10.0.0.1:53',
        '169.254.169.254:53',
        'localhost:53',
        '2130706433:53',
        '0177.0.0.1:53',
        '[::1]',
        '[::1]:53',
        '::1',
        'fe80::1',
        'fe80::1%eth0',
        'https://127.0.0.1/dns-query',
        'tls://10.0.0.53:853',
        'https://user@192.168.1.1/x',
        '100.64.0.1',
        '198.18.0.1:53',
        'https://198.19.0.7/dns-query',
        '[::ffff:127.0.0.1]:53',
      ]) {
        expect(resolverIsLocal(entry), isTrue, reason: "'$entry'");
      }
    });

    test('is judged rather than thrown out of, whatever the escape', () {
      for (var byte = 0; byte < 256; byte++) {
        final hex = byte.toRadixString(16).padLeft(2, '0').toUpperCase();
        for (final entry in [
          '192.168.1.1%$hex',
          '%$hex.example',
          'https://%$hex.example/x',
          'fe80::1%$hex',
        ]) {
          expect(() => resolverIsLocal(entry), returnsNormally, reason: entry);
        }
      }
      for (final entry in const ['%', '%z', '%2', '%C0%AF', '%ED%A0%80']) {
        expect(() => resolverIsLocal(entry), returnsNormally, reason: entry);
      }
    });

    test('is unreadable when the host is written outside ASCII', () {
      // The engines map these to the digits and letters of an address before
      // they dial, and this reads none of them.
      for (final entry in const [
        '①②⑦.0.0.1',
        '１９２.１６８.１.１',
        '１２７.０.０.１',
        'ⓛⓞⓒⓐⓛⓗⓞⓢⓣ',
        '12\u{AD}7.0.0.1',
        '127\u{FE0F}.0.0.1',
        '127。0。0。1',
        '%E2%91%A0.0.0.1',
        '%C2%AD127.0.0.1',
        'https://①②⑦.0.0.1/dns-query',
        'https://%E2%91%A0.example/dns-query',
        'tls://１０.0.0.1:853',
        '[１::1]:53',
        'dns.example:5３',
      ]) {
        expect(resolverIsLocal(entry), isNull, reason: "'$entry'");
      }
    });

    test('is unreadable for every non-ASCII code point inside a host', () {
      for (var unit = 0x80; unit <= 0xffff; unit++) {
        if (unit >= 0xd800 && unit <= 0xdfff) continue;
        final character = String.fromCharCode(unit);
        for (final entry in [
          '1${character}27.0.0.1',
          '10.0$character.0.1',
          'a${character}b',
        ]) {
          expect(
            resolverIsLocal(entry),
            isNull,
            reason: 'U+${unit.toRadixString(16)} in $entry',
          );
        }
      }
    });

    test('names a host outside it', () {
      for (final entry in const [
        '1.1.1.1:53#en0',
        'udp://1.1.1.1:53#en0',
        'user@dns.example:53',
        'system.example.com',
        'https://xn--e1afmkfd.xn--p1ai/dns-query',
        'tls://dns.google:853#Proxy',
        'https://dns.google/dns-query?x=1',
        '8.8.8.8#DIRECT',
        '1.2.3.4/24',
        '1.1.1.1',
        '1.1.1.1:53',
        'https://cloudflare-dns.com/dns-query',
        'tls://dns.example',
        'quic://dns.example:853',
        '8.8.8.8',
        '[2001:db8::1]:53',
        '2001:db8::1',
        'dns.example:53',
      ]) {
        expect(resolverIsLocal(entry), isFalse, reason: "'$entry'");
      }
    });

    test('is unjudged when the shape is one no engine takes', () {
      for (final entry in const [
        'tls:127.0.0.1:853',
        '10.0.0.1:',
        '//127.0.0.1',
        '',
        '   ',
        '[::1',
        '1.1.1.1:abc',
        'https://',
        'host name',
        '1.1.1.1:99999999',
      ]) {
        expect(resolverIsLocal(entry), isNull, reason: "'$entry'");
      }
    });
  });

  group('text the app did not write', () {
    test('loses what reorders the words beside it', () {
      expect(clampedForDisplay('Free\u202eVPN\u202c', maximum: 64), 'FreeVPN');
      expect(clampedForDisplay('a\u2066b\u2069c', maximum: 64), 'abc');
      expect(clampedForDisplay('a\u200eb\u200fc\u061cd', maximum: 64), 'abcd');
    });

    test('loses every format character, and only those', () {
      final format = RegExp(r'^\p{Cf}$', unicode: true);
      final control = RegExp(r'^\p{Cc}$', unicode: true);
      for (var rune = 0; rune <= 0x10ffff; rune++) {
        if (rune >= 0xd800 && rune <= 0xdfff) continue;
        final character = String.fromCharCode(rune);
        if (format.hasMatch(character)) {
          expect(
            clampedForDisplay('a${character}b', maximum: 64),
            'ab',
            reason: 'U+${rune.toRadixString(16)}',
          );
        } else if (!control.hasMatch(character) &&
            character.trim().isNotEmpty) {
          expect(
            clampedForDisplay('a${character}b', maximum: 64),
            'a${character}b',
            reason: 'U+${rune.toRadixString(16)}',
          );
        }
      }
    });

    test('loses zero-width characters and tag characters', () {
      expect(
        clampedForDisplay('a\u200bb\u200cc\u200dd\u2060e\ufeff', maximum: 64),
        'abcde',
      );
      expect(clampedForDisplay('a\u{e0041}\u{e007f}b', maximum: 64), 'ab');
    });

    test('comes back as one line', () {
      expect(
        clampedForDisplay('one\ntwo\r\n\tthree\u0000four', maximum: 64),
        'one two three four',
      );
      expect(clampedForDisplay('  padded  ', maximum: 64), 'padded');
    });

    test('is cut to the length asked for, ellipsis included', () {
      final clamped = clampedForDisplay('a' * 200, maximum: 64);

      expect(clamped, hasLength(64));
      expect(clamped, endsWith('…'));
      expect(clamped.substring(0, 63), 'a' * 63);
    });

    test('is left alone when it already fits', () {
      expect(clampedForDisplay('category-ads', maximum: 64), 'category-ads');
      expect(clampedForDisplay('a' * 64, maximum: 64), 'a' * 64);
    });

    test('is cut by code units, and never through a surrogate pair', () {
      final clamped = clampedForDisplay('\u{1f600}' * 64, maximum: 64);

      expect(clamped.length, lessThanOrEqualTo(64));
      expect(clamped, endsWith('…'));
      expect(clamped.runes.every((rune) => rune != 0xfffd), isTrue);
      expect(clamped.substring(0, clamped.length - 1).length.isEven, isTrue);
    });

    test('can come back empty, which the caller decides what to do with', () {
      expect(clampedForDisplay('\u202a \u0007 ', maximum: 64), isEmpty);
    });
  });

  group('announceLinkIsLive', () {
    bool live(String link, {String scheme = 'https'}) => announceLinkIsLive(
      link,
      subscriptionScheme: scheme,
      subscriptionHost: 'Panel.example.com',
      supportUrl: 'https://t.me/provider_support',
      webPageUrl: 'https://example.com/account/',
    );

    test('opens a link on the subscription host, whatever its case', () {
      expect(live('https://panel.example.com/status'), isTrue);
      expect(live('HTTPS://PANEL.example.com/'), isTrue);
    });

    test('does not open an http link from an https subscription', () {
      expect(live('http://panel.example.com/'), isFalse);
      expect(live('http://panel.example.com/', scheme: 'http'), isTrue);
    });

    test('refuses a link that carries credentials', () {
      expect(live('https://user:pass@panel.example.com/'), isFalse);
      expect(live('https://panel.example.com@evil.test/'), isFalse);
      expect(live('https://user@t.me/provider_support'), isFalse);
    });

    test('opens the support address and the web page address themselves', () {
      expect(live('https://t.me/provider_support'), isTrue);
      expect(live('https://example.com/account'), isTrue);
    });

    test('shows any other address as text', () {
      expect(live('https://t.me/other_channel'), isFalse);
      expect(live('https://example.com/'), isFalse);
      expect(live('https://panel.example.com.evil.test/'), isFalse);
      expect(live('https://evil.test/panel.example.com'), isFalse);
    });

    test('opens nothing that is not http or https', () {
      expect(live('javascript://panel.example.com/%0Aalert(1)'), isFalse);
      expect(live('tg://resolve?domain=provider_support'), isFalse);
      expect(live('not a link'), isFalse);
    });

    test('has no host to match when the subscription has none', () {
      expect(
        announceLinkIsLive(
          'https:///x',
          subscriptionScheme: 'https',
          subscriptionHost: '',
        ),
        isFalse,
      );
    });
  });
}
