// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/net/device_link/link_direction.dart';
import 'package:glitch_vpn/data/net/device_link/link_invitation.dart';

void main() {
  group('the QR and the typed address', () {
    final invitation = (
      address: InternetAddress('192.168.1.24'),
      port: 41873,
      code: 'K7QM2X',
      direction: LinkDirection.toListener,
    );

    test('an invitation is written and read back', () {
      final text = writeLinkInvitation(invitation);
      expect(text, 'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X');
      final read = readLinkInvitation(text)!;
      expect(read.address.address, '192.168.1.24');
      expect(read.port, 41873);
      expect(read.code, 'K7QM2X');
      expect(read.direction, LinkDirection.toListener);
    });

    test('the other direction round-trips', () {
      final text = writeLinkInvitation((
        address: invitation.address,
        port: 1024,
        code: 'K7QM2X',
        direction: LinkDirection.fromListener,
      ));
      expect(readLinkInvitation(text)!.direction, LinkDirection.fromListener);
    });

    test('a code read from an invitation is normalised', () {
      final read = readLinkInvitation(
        'glitchvpn://link/to-listener/192.168.1.24:41873/k7qm2x',
      );
      expect(read!.code, 'K7QM2X');
    });

    test('what is not an invitation is null', () {
      for (final text in [
        '',
        'vless://made-up@example.invalid:443',
        'glitch-link:1:to-listener:192.168.1.24:41873:K7QM2X',
        'glitchvpn://import/to-listener/192.168.1.24:41873/K7QM2X',
        'glitchvpn://link/sideways/192.168.1.24:41873/K7QM2X',
        'glitchvpn://link/to-listener/192.168.1.24:0/K7QM2X',
        'glitchvpn://link/to-listener/192.168.1.24:65536/K7QM2X',
        'glitchvpn://link/to-listener/[::1]:41873/K7QM2X',
        'glitchvpn://link/to-listener/example.invalid:41873/K7QM2X',
        'glitchvpn://link/to-listener/192.168.01.24:41873/K7QM2X',
        'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2',
        'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X/extra',
        'glitchvpn://link/to-listener/192.168.1.24/K7QM2X',
        'glitchvpn://link/to-listener/192.168.1.24%3A41873/K7QM2X',
        'glitchvpn://link/to-listener/192.168.1.24:41873/K7Q-M2X',
        'glitchvpn://link/to-listener/192.168.1.24:041873/K7QM2X',
        'glitchvpn://link/to-listener/192.168.1.24:00080/K7QM2X',
      ]) {
        expect(readLinkInvitation(text), isNull, reason: text);
      }
    });

    test('a character outside printable ASCII or a stray space is refused', () {
      const base = 'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2X';
      String code(String insert) =>
          'glitchvpn://link/to-listener/192.168.1.24:41873/K7Q${insert}M2X';
      final refused = [
        code('\n'),
        code('\r'),
        code('\u00A0'),
        code('\u2028'),
        code('\uFEFF'),
        code(' '),
        'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2\u0131',
        'glitchvpn://link/to-listener/192.168.1.24:41873/K7QM2\u017F',
        'glitchvpn://link/to-listener/192.168.1.24\n:41873/K7QM2X',
        'glitchvpn://link/to-listener/ 192.168.1.24:41873/K7QM2X',
        'glitchvpn://link/to-listener/192.168.1.24 :41873/K7QM2X',
        'glitchvpn://link/to-listener/192.168.1.24:\t41873/K7QM2X',
        ' $base',
        '$base\n',
        '$base ',
        'glitchvpn://l\u212Ank/to-listener/192.168.1.24:41873/K7QM2X',
        '\u0130${base.substring(1)}',
        'glitchvpn://LIN\u212A/to-listener/192.168.1.24:41873/K7QM2X',
      ];
      for (final text in refused) {
        expect(readLinkInvitation(text), isNull, reason: '${text.codeUnits}');
      }
    });

    test('text after a NUL in an address never reaches the screen', () {
      final nul = String.fromCharCode(0);
      final read = readLinkInvitation(
        'glitchvpn://link/from-listener/10.0.0.1$nul Living Room TV (verified)'
        ':41873/K7QM2X',
      );
      expect(read, isNull);
      expect(readLinkEndpoint('192.168.1.24${nul}junk:41873'), isNull);
    });

    test('the scheme and path are read in any ASCII case', () {
      final read = readLinkInvitation(
        'GlitchVPN://Link/to-listener/192.168.1.24:41873/K7QM2X',
      );
      expect(read!.port, 41873);
    });

    test('an address is rebuilt from its four numbers', () {
      final read = readLinkEndpoint('192.168.1.24:41873')!;
      expect(read.address.address, '192.168.1.24');
      expect(read.address.rawAddress, [192, 168, 1, 24]);
    });

    test('an address is typed as host and port', () {
      final endpoint = readLinkEndpoint(' 192.168.1.24:41873 ')!;
      expect(endpoint.address.address, '192.168.1.24');
      expect(endpoint.port, 41873);
      expect(writeLinkEndpoint(endpoint), '192.168.1.24:41873');
    });

    test('what is not an address and a port is null', () {
      for (final text in [
        '',
        '192.168.1.24',
        '192.168.1.24:',
        '192.168.1.24:0',
        '192.168.1.24:70000',
        '192.168.1.24:80:80',
        '192.168.1:80',
        'tv.local:80',
        '[::1]:80',
        '192.168.1.24:-5',
      ]) {
        expect(readLinkEndpoint(text), isNull, reason: text);
      }
    });
  });
}
