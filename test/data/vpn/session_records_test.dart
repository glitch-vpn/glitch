// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/db/tables.dart' show GeoTagKind;
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

VpnConnEvent _event(
  String outbound, {
  String status = 'accepted',
  String engine = 'xray',
}) => VpnConnEvent(
  engine: engine,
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

RouteOutcome _outcome(VpnConnEvent event, {Set<String> names = const {}}) =>
    routeOutcomeOf(event, poolNames: names);

void main() {
  group('routeOutcomeOf', () {
    test('xray tags', () {
      expect(_outcome(_event('proxy')), isA<ProxyOutcome>());
      expect((_outcome(_event('proxy')) as ProxyOutcome).poolIndex, isNull);
      expect((_outcome(_event('proxy-3')) as ProxyOutcome).poolIndex, 3);
      expect(_outcome(_event('direct')), isA<DirectOutcome>());
      expect(_outcome(_event('block')), isA<BlockOutcome>());
      expect(_outcome(_event('exitecho')), isA<InternalOutcome>());
      expect(_outcome(_event('dns-out')), isA<InternalOutcome>());
    });

    test('a named target comes back as the id resolveRoutes made', () {
      for (final (tag, id) in [
        ('rt-s12', 's12'),
        ('rb-g3', 'g3'),
        ('rg-g3-0', 'g3'),
        ('rc-c9', 'c9'),
        ('rb-n7', 'n7'),
      ]) {
        expect((_outcome(_event(tag)) as NamedTargetOutcome).coreId, id);
      }
    });

    test('mihomo spellings', () {
      expect(_outcome(_event('DIRECT')), isA<DirectOutcome>());
      expect(_outcome(_event('REJECT')), isA<BlockOutcome>());
      expect(_outcome(_event('PROXY[Frankfurt]')), isA<ProxyOutcome>());
      expect(
        (_outcome(_event('g3[Frankfurt]')) as NamedTargetOutcome).coreId,
        'g3',
      );
    });

    test('a rejected row with no outbound is a block', () {
      expect(_outcome(_event('', status: 'rejected')), isA<BlockOutcome>());
    });

    test('a proxy named by its link remark is the pool, whatever it says', () {
      const names = {
        'Direct',
        'reject',
        'proxy-3',
        's5',
        '🇩🇪 Frankfurt Premium',
      };
      for (final remark in names) {
        final event = VpnConnEvent(
          engine: 'mihomo',
          src: '',
          status: 'accepted',
          network: 'tcp',
          host: 'example.com',
          port: '443',
          inbound: 'tun',
          outbound: remark,
          rule: '',
          at: DateTime.utc(2026),
        );
        expect(
          _outcome(event, names: names),
          isA<ProxyOutcome>(),
          reason: remark,
        );
        expect(
          (_outcome(event, names: names) as ProxyOutcome).poolIndex,
          isNull,
          reason: remark,
        );
      }
      expect(
        _outcome(
          _event('vpn[DE [Premium] #1]', engine: 'mihomo'),
          names: {'DE [Premium] #1'},
        ),
        isA<ProxyOutcome>(),
      );
    });

    test('a name steers nothing on xray, whose tags carry no remarks', () {
      expect(
        _outcome(_event('direct'), names: {'direct'}),
        isA<DirectOutcome>(),
      );
    });

    test('a named group of mihomo reads as its target', () {
      expect(
        (_outcome(_event('rb-g3[rg-g3-0]')) as NamedTargetOutcome).coreId,
        'g3',
      );
    });

    test('an unknown tag is internal', () {
      expect((_outcome(_event('mystery')) as InternalOutcome).tag, 'mystery');
    });
  });

  test('the quoted rule identifies a refused domain matcher', () {
    const name = 'g0123456789abcdef0123456789abcdef_';
    const reason =
        '[Mihomo] Failed to start: rules[0] [GEOSITE,${name}ads,DIRECT] load GeoSite data error, error parsing regexp: missing closing )';
    expect(engineRefusalKindOf(reason), EngineRefusalKind.geoFile);
    expect(refusedGeoFile(reason), (kind: GeoTagKind.site, namespace: name));
  });

  test('an unread geo file is not an engine refusal of its contents', () {
    for (final cause in [
      'failed to open geoip.dat',
      'failed to load code G_RU from geoip.dat: permission denied',
      'rules[1] [GEOSITE,G_ADS,DIRECT] load GeoSite data error, open geosite.dat: file not found',
    ]) {
      expect(
        engineRefusalKindOf('[Xray] Failed to start: $cause'),
        EngineRefusalKind.startFailed,
      );
    }
  });

  group('engineRefusalKindOf', () {
    test('a lost tunnel is a loss only of a session that was up', () {
      const reason = '[Xray] Tunnel lost: its routes are gone';
      expect(engineRefusalKindOf(reason), EngineRefusalKind.tunnelLost);
      expect(
        engineRefusalKindOf(reason, sessionWasUp: false),
        EngineRefusalKind.other,
      );
      expect(
        engineRefusalKindOf('invalid config', sessionWasUp: false),
        EngineRefusalKind.invalidConfig,
      );
    });

    test('every reason shape reads as its kind', () {
      for (final (reason, kind) in [
        (
          'prepareTunnel error: ANOTHER_VPN_ACTIVE',
          EngineRefusalKind.anotherVpnActive,
        ),
        // The core: `[<engine>] <message>` on an engine error or a conflict.
        (
          '[Xray] Start rejected: another engine is running',
          EngineRefusalKind.coreConflict,
        ),
        (
          '[mihomo] Start rejected: another engine is running',
          EngineRefusalKind.coreConflict,
        ),
        (
          '[Xray] invalid opts: geoAssetsDir must be absolute',
          EngineRefusalKind.invalidOptions,
        ),
        (
          '[mihomo] invalid opts: bad dns mode',
          EngineRefusalKind.invalidOptions,
        ),
        (
          '[mihomo] invalid config: no proxies',
          EngineRefusalKind.invalidConfig,
        ),
        (
          '[Xray] Failed to start: the config is not valid',
          EngineRefusalKind.startFailed,
        ),
        (
          '[xray] Failed to start: invalid config conflict',
          EngineRefusalKind.startFailed,
        ),
        (
          '[Xray] Failed to start: quoted error "adapter held"',
          EngineRefusalKind.startFailed,
        ),
        (
          '[Xray] Adapter held: open tun: the Glitch VPN adapter is held by another process',
          EngineRefusalKind.adapterHeld,
        ),
        ('[Xray] Failed to stop: timed out', EngineRefusalKind.other),
        // The plugin.
        ('core conflict', EngineRefusalKind.coreConflict),
        ('EngineStart=-3', EngineRefusalKind.startFailed),
        ('prepareTunnel failed', EngineRefusalKind.tunnelNotPrepared),
        ('prepareTunnel error: TUN_ERROR', EngineRefusalKind.tunnelNotPrepared),
        ('EngineStart failed: StateError', EngineRefusalKind.other),
        (
          'Admin rights are required',
          EngineRefusalKind.administratorRightsNeeded,
        ),
        (
          '[Xray] Admin rights are required: the prompt was declined',
          EngineRefusalKind.administratorRightsNeeded,
        ),
        ('needs admin rights are required', EngineRefusalKind.other),
        (
          'Engine "awg" is not in this build (available: xray)',
          EngineRefusalKind.other,
        ),
        (
          'geoAssetsDir "geo" must be an absolute path',
          EngineRefusalKind.other,
        ),
      ]) {
        expect(engineRefusalKindOf(reason), kind, reason: reason);
      }
    });
  });
}
