// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/vpn/server_relay.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/results.dart';

const _link = 'vless://uuid@h.example.com:443#server';
const _answer =
    '{"id":"r1","port":50123,"user":"relay-user","pass":"relay-secret",'
    '"engine":"xray"}';

void main() {
  setUp(() {
    GlitchVpnCore.debugCapabilitiesJsonProvider =
        () async => '{"engines":["xray"],"features":["linkRelay"]}';
    GlitchVpnCore.debugResetCapabilitiesCache();
  });

  tearDown(() {
    GlitchVpnCore.debugCapabilitiesJsonProvider = null;
    GlitchVpnCore.debugResetCapabilitiesCache();
    GlitchVpnCore.debugOpenLinkRelayJsonProvider = null;
    GlitchVpnCore.debugCloseLinkRelayProvider = null;
  });

  group('a relay', () {
    test(
      'opens through the link, on the pinned engine, with the idle time',
      () async {
        Map<String, dynamic>? request;
        GlitchVpnCore.debugOpenLinkRelayJsonProvider = (json) async {
          request = jsonDecode(json) as Map<String, dynamic>;
          return _answer;
        };

        final relay = valueOf(
          await VpnService().openRelay(_link, engine: VpnEngine.xray),
        );

        expect(request, {
          'link': _link,
          'engine': 'xray',
          'idleSec': ServerRelay.idle.inSeconds,
        });
        expect(
          relay.address,
          'socks5://relay-user:relay-secret@127.0.0.1:50123',
        );
      },
    );

    test('asks for a server stored as a config by the link a session holds '
        'for it', () async {
      const stored = '''
[Interface]
PrivateKey = AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=
Address = 10.8.0.2/32

[Peer]
PublicKey = IB8eHRwbGhkYFxYVFBMSERAPDg0MCwoJCAcGBQQDAgE=
Endpoint = h.example.com:51820
AllowedIPs = 0.0.0.0/0
''';
      Map<String, dynamic>? request;
      GlitchVpnCore.debugOpenLinkRelayJsonProvider = (json) async {
        request = jsonDecode(json) as Map<String, dynamic>;
        return _answer;
      };

      await VpnService().openRelay(stored);

      expect(request!['link'], startsWith('awg://'));
      expect(request!['link'], poolLinkOf(stored));
    });

    test('leaves the engine to the link when none is pinned', () async {
      Map<String, dynamic>? request;
      GlitchVpnCore.debugOpenLinkRelayJsonProvider = (json) async {
        request = jsonDecode(json) as Map<String, dynamic>;
        return _answer;
      };

      await VpnService().openRelay(_link);

      expect(request!.containsKey('engine'), isFalse);
    });

    test('closes by the id the core gave', () async {
      final closed = <String>[];
      GlitchVpnCore.debugOpenLinkRelayJsonProvider = (_) async => _answer;
      GlitchVpnCore.debugCloseLinkRelayProvider = (id) async => closed.add(id);

      await valueOf(await VpnService().openRelay(_link)).close();

      expect(closed, ['r1']);
    });

    test('is a failure, not a throw, when the core carries none', () async {
      GlitchVpnCore.debugCapabilitiesJsonProvider =
          () async => '{"engines":["xray"],"features":["routeTargets"]}';
      GlitchVpnCore.debugResetCapabilitiesCache();

      final run = await VpnService().openRelay(_link);

      expect(failureOf(run), isA<RelaysNotInBuild>());
    });

    test('is a failure, not a throw, when the core refuses the link', () async {
      GlitchVpnCore.debugOpenLinkRelayJsonProvider =
          (_) async => '{"error":"link not carried by the pinned engine"}';

      final run = await VpnService().openRelay(_link, engine: VpnEngine.mihomo);

      expect(failureOf(run), isA<RelayRefused>());
    });

    test('keeps its login out of toString', () async {
      GlitchVpnCore.debugOpenLinkRelayJsonProvider = (_) async => _answer;

      final relay = valueOf(await VpnService().openRelay(_link));

      expect(relay.toString(), isNot(contains('relay-secret')));
      expect(relay.toString(), isNot(contains('relay-user')));
    });

    test('does not hide a failure that is not the core refusing one', () async {
      GlitchVpnCore.debugOpenLinkRelayJsonProvider =
          (_) async => throw PlatformException(code: 'OTHER');

      await expectLater(
        VpnService().openRelay(_link),
        throwsA(isA<PlatformException>()),
      );
    });
  });
}
