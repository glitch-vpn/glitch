// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/vpn/session_records.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

VpnConnEvent _event(String outbound, {String status = 'accepted'}) =>
    VpnConnEvent(
      engine: 'xray',
      src: '',
      status: status,
      network: 'tcp',
      host: 'example.com',
      port: '443',
      inbound: 'tun',
      outbound: outbound,
      rule: '',
      at: DateTime.utc(2026),
    );

void main() {
  group('routeOutcomeOf', () {
    test('xray tags', () {
      expect(routeOutcomeOf(_event('proxy')), isA<ProxyOutcome>());
      expect(
        (routeOutcomeOf(_event('proxy')) as ProxyOutcome).poolIndex,
        isNull,
      );
      expect((routeOutcomeOf(_event('proxy-3')) as ProxyOutcome).poolIndex, 3);
      expect(routeOutcomeOf(_event('direct')), isA<DirectOutcome>());
      expect(routeOutcomeOf(_event('block')), isA<BlockOutcome>());
      expect(routeOutcomeOf(_event('exitecho')), isA<InternalOutcome>());
      expect(routeOutcomeOf(_event('dns-out')), isA<InternalOutcome>());
    });

    test('a named target comes back as the id resolveRoutes made', () {
      for (final (tag, id) in [
        ('rt-s12', 's12'),
        ('rb-g3', 'g3'),
        ('rg-g3-0', 'g3'),
        ('rc-c9', 'c9'),
        ('rb-n7', 'n7'),
      ]) {
        expect((routeOutcomeOf(_event(tag)) as NamedTargetOutcome).coreId, id);
      }
    });

    test('mihomo spellings', () {
      expect(routeOutcomeOf(_event('DIRECT')), isA<DirectOutcome>());
      expect(routeOutcomeOf(_event('REJECT')), isA<BlockOutcome>());
      expect(routeOutcomeOf(_event('PROXY[Frankfurt]')), isA<ProxyOutcome>());
      expect(
        (routeOutcomeOf(_event('g3[Frankfurt]')) as NamedTargetOutcome).coreId,
        'g3',
      );
    });

    test('a rejected row with no outbound is a block', () {
      expect(
        routeOutcomeOf(_event('', status: 'rejected')),
        isA<BlockOutcome>(),
      );
    });

    test('an unknown tag is internal', () {
      expect(
        (routeOutcomeOf(_event('mystery')) as InternalOutcome).tag,
        'mystery',
      );
    });
  });

  group('engineRefusalKindOf', () {
    test('every reason shape reads as its kind', () {
      for (final (reason, kind) in [
        ('EngineStart=-3', EngineRefusalKind.startFailed),
        ('prepareTunnel failed', EngineRefusalKind.tunnelNotPrepared),
        ('prepareTunnel error: TUN_ERROR', EngineRefusalKind.tunnelNotPrepared),
        ('core conflict', EngineRefusalKind.coreConflict),
        ('another core is running: conflict', EngineRefusalKind.coreConflict),
        ('invalid options: bad json', EngineRefusalKind.invalidOptions),
        ('Invalid config: no outbounds', EngineRefusalKind.invalidConfig),
        ('EngineStart failed: StateError', EngineRefusalKind.other),
        ('Admin rights are required', EngineRefusalKind.other),
      ]) {
        expect(engineRefusalKindOf(reason), kind, reason: reason);
      }
    });
  });
}
