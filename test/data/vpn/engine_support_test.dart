// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fixtures.dart';
import '../../support/link_verdicts.dart';
import '../../support/results.dart';

const _all = {VpnEngine.xray, VpnEngine.mihomo};

void main() {
  group('resolver support', () {
    test('mihomo reads its schemes and plain addresses, not h3 or +local', () {
      for (final read in [
        '1.1.1.1',
        'udp://1.1.1.1',
        'TLS://1.1.1.1',
        'https://1.1.1.1/dns-query',
        'quic://1.1.1.1',
        'dhcp://system',
      ]) {
        expect(supportsResolver(VpnEngine.mihomo, read), isTrue, reason: read);
      }
      for (final refused in [
        'h3://1.1.1.1/dns-query',
        'https+local://1.1.1.1/dns-query',
        'tcp+local://1.1.1.1',
        'quic+local://1.1.1.1',
      ]) {
        expect(
          supportsResolver(VpnEngine.mihomo, refused),
          isFalse,
          reason: refused,
        );
      }
    });

    test('xray reads its schemes, not h3 or udp://', () {
      for (final read in [
        '1.1.1.1',
        'https://1.1.1.1/dns-query',
        'https+local://1.1.1.1/dns-query',
        'tcp+local://1.1.1.1',
        'quic://1.1.1.1',
      ]) {
        expect(supportsResolver(VpnEngine.xray, read), isTrue, reason: read);
      }
      expect(supportsResolver(VpnEngine.xray, 'h3://1.1.1.1'), isFalse);
      expect(supportsResolver(VpnEngine.xray, 'udp://1.1.1.1'), isFalse);
    });
  });

  group('auto selection', () {
    test('picks xray when both engines carry the pool', () {
      expect(
        selectEngine(available: _all, carriesAll: (_) => true),
        VpnEngine.xray,
      );
    });

    test('picks mihomo when only mihomo carries the pool', () {
      expect(
        selectEngine(
          available: _all,
          carriesAll: (engine) => engine == VpnEngine.mihomo,
        ),
        VpnEngine.mihomo,
      );
    });

    test('falls back to mihomo in a solo build without xray', () {
      expect(
        selectEngine(
          available: const {VpnEngine.mihomo},
          carriesAll: (_) => true,
        ),
        VpnEngine.mihomo,
      );
    });

    test('returns null when no linked engine carries the pool', () {
      expect(
        selectEngine(
          available: const {VpnEngine.xray},
          carriesAll: (engine) => engine == VpnEngine.mihomo,
        ),
        isNull,
      );
    });

    test('returns null for an empty group', () {
      expect(
        engineForServers(
          const [],
          _all,
          EngineMode.auto,
          verdicts: LinkVerdicts.empty,
        ),
        isNull,
      );
    });
  });

  group('the engine a mode names', () {
    test('auto names none', () {
      expect(engineFor(EngineMode.auto), isNull);
    });

    test('each pinned mode names its engine', () {
      expect(engineFor(EngineMode.xray), VpnEngine.xray);
      expect(engineFor(EngineMode.mihomo), VpnEngine.mihomo);
    });

    test('every engine is named by one mode', () {
      expect(
        {for (final mode in EngineMode.values) engineFor(mode)}.nonNulls,
        VpnEngine.values.toSet(),
      );
    });
  });

  group('manual override', () {
    test('honours the pinned engine even when it cannot carry everything', () {
      expect(
        selectEngine(
          available: _all,
          carriesAll: (_) => false,
          mode: EngineMode.xray,
        ),
        VpnEngine.xray,
      );
    });

    test('returns null when the pinned engine is not in the build', () {
      expect(
        selectEngine(
          available: const {VpnEngine.mihomo},
          carriesAll: (_) => true,
          mode: EngineMode.xray,
        ),
        isNull,
      );
    });
  });

  group('engine selection over core verdicts', () {
    // The plugin loads libglitchcore.dll by name from PATH.
    final hasCore =
        Platform.isWindows &&
        (Platform.environment['PATH'] ?? '')
            .split(';')
            .any(
              (directory) => File('$directory/libglitchcore.dll').existsSync(),
            );
    const cases = <(String, VpnEngine?)>[
      ('hy2://pw@192.0.2.1:443,20000-30000', VpnEngine.mihomo),
      ('hy2://pw@192.0.2.1?mport=20000-30000', VpnEngine.mihomo),
      ('hysteria://192.0.2.1:443?auth=pw&protocol=udp', VpnEngine.mihomo),
      ('hysteria://192.0.2.1:443?auth=pw&protocol=faketcp', null),
      (
        'ss://aes-256-gcm:pw@192.0.2.1:8388?plugin=obfs-local%3Bobfs%3Dhttp',
        VpnEngine.mihomo,
      ),
      ('ss://aes-256-gcm:pw@192.0.2.1:8388?plugin=unknown-plugin', null),
      (
        'ss://aes-256-gcm:pw@192.0.2.1:8388?plugin=v2ray-plugin%3Bmode%3Dwebsocket',
        VpnEngine.mihomo,
      ),
      (
        'mierus://alice:pw@192.0.2.1?profile=example&port=443&protocol=TCP',
        VpnEngine.mihomo,
      ),
      (
        'mieru://CikKB2V4YW1wbGUSCwoFYWxpY2USAnB3GhEKCTE5Mi4wLjIuMRoECDUQAhIHZXhhbXBsZSAF',
        VpnEngine.mihomo,
      ),
    ];
    for (final (link, expected) in cases) {
      test(
        'the native core and Auto select ${expected?.name ?? 'neither engine'} for $link',
        () async {
          final server = parsedServer(link);
          final result =
              (await GlitchVpnCore.checkLinks([server.rawLink])).single;
          expect(
            (xray: result.xray.carried, mihomo: result.mihomo.carried),
            (xray: false, mihomo: expected == VpnEngine.mihomo),
          );
          expect(
            engineForServers(
              [server],
              _all,
              EngineMode.auto,
              verdicts: verdictsForLinks({link: result}),
            ),
            expected,
          );
        },
        skip: hasCore ? false : 'Requires the Windows core on PATH',
      );
    }

    late final ParsedServer both;
    late final ParsedServer xrayOnly;
    late final ParsedServer mihomoOnly;
    late final ParsedServer neither;
    late final LinkVerdicts verdicts;

    setUpAll(() {
      both = parsedServer('vless://u@both.example.com:443?security=tls');
      xrayOnly = parsedServer('http://u:p@http.example.com:8080');
      mihomoOnly = parsedServer('hysteria2://p@hy.example.com:443');
      neither = parsedServer('trojan://p@bad.example.com:443?type=kcp');
      verdicts = verdictsForLinks({
        both.rawLink: linkVerdictResult(xray: true, mihomo: true),
        xrayOnly.rawLink: linkVerdictResult(
          xray: true,
          xrayLaterHop: false,
          mihomo: false,
        ),
        mihomoOnly.rawLink: linkVerdictResult(xray: false, mihomo: true),
        neither.rawLink: linkVerdictResult(xray: false, mihomo: false),
      });
    });

    test('runs a pool on the engine that carries every link, or null', () {
      expect(
        engineForServers([both], _all, EngineMode.auto, verdicts: verdicts),
        VpnEngine.xray,
      );
      expect(
        engineForServers(
          [both, xrayOnly],
          _all,
          EngineMode.auto,
          verdicts: verdicts,
        ),
        VpnEngine.xray,
      );
      expect(
        engineForServers(
          [both, mihomoOnly],
          _all,
          EngineMode.auto,
          verdicts: verdicts,
        ),
        VpnEngine.mihomo,
      );
      expect(
        engineForServers(
          [xrayOnly, mihomoOnly],
          _all,
          EngineMode.auto,
          verdicts: verdicts,
        ),
        isNull,
      );
      expect(
        engineForServers(
          [both, neither],
          _all,
          EngineMode.auto,
          verdicts: verdicts,
        ),
        isNull,
      );
    });

    test('reads carried and laterHop apart', () {
      final server = parsedServer('vless://u@hop.example.com:443?security=tls');
      final hopVerdicts = LinkVerdicts.of({
        (server.rawLink, 'chrome'): linkVerdictResult(
          xray: false,
          xrayLaterHop: true,
          mihomo: true,
          mihomoLaterHop: false,
        ),
        (server.rawLink, ''): linkVerdictResult(
          xray: true,
          xrayLaterHop: true,
          mihomo: true,
          mihomoLaterHop: false,
        ),
      });

      expect(
        engineCarries(
          VpnEngine.xray,
          server,
          hopVerdicts,
          fingerprint: 'chrome',
        ),
        isFalse,
      );
      expect(
        engineCarriesLaterHop(
          VpnEngine.xray,
          server,
          hopVerdicts,
          fingerprint: 'chrome',
        ),
        isTrue,
      );
      expect(
        engineCarries(
          VpnEngine.mihomo,
          server,
          hopVerdicts,
          fingerprint: 'chrome',
        ),
        isTrue,
      );
      expect(
        engineCarriesLaterHop(
          VpnEngine.mihomo,
          server,
          hopVerdicts,
          fingerprint: 'chrome',
        ),
        isFalse,
      );
    });

    test('applies a fingerprint only to engines that accept it', () {
      const mihomoOnlyFingerprint = 'chrome120';
      expect(
        effectiveFingerprintFor(VpnEngine.mihomo, mihomoOnlyFingerprint),
        mihomoOnlyFingerprint,
      );
      expect(
        effectiveFingerprintFor(VpnEngine.xray, mihomoOnlyFingerprint),
        '',
      );

      final server = parsedServer('vless://u@fp.example.com:443?security=tls');
      final perFingerprint = LinkVerdicts.of({
        (server.rawLink, ''): linkVerdictResult(xray: true, mihomo: true),
        (server.rawLink, mihomoOnlyFingerprint): linkVerdictResult(
          xray: false,
          mihomo: false,
        ),
      });

      expect(
        perFingerprint.carries(
          VpnEngine.xray,
          server.rawLink,
          fingerprint: mihomoOnlyFingerprint,
        ),
        isTrue,
      );
      expect(
        perFingerprint.carries(
          VpnEngine.mihomo,
          server.rawLink,
          fingerprint: mihomoOnlyFingerprint,
        ),
        isFalse,
      );
    });

    test('leaves verdict null until the core has answered for a link', () {
      final server = parsedServer('vless://u@new.example.com:443?security=tls');

      expect(
        LinkVerdicts.empty.verdictOf(VpnEngine.xray, server.rawLink),
        isNull,
      );
      expect(
        LinkVerdicts.empty.carries(VpnEngine.xray, server.rawLink),
        isNull,
      );
      expect(
        LinkVerdicts.empty.carriesLaterHop(VpnEngine.xray, server.rawLink),
        isNull,
      );
    });
  });

  group('verdict cache over GlitchVpnCore.checkLinks', () {
    tearDown(() => GlitchVpnCore.debugCheckLinksJsonProvider = null);

    test('batches uncached links per fingerprint and caches answers', () async {
      final requests = <(List<String>, String)>[];
      GlitchVpnCore.debugCheckLinksJsonProvider = (requestJson) async {
        final decoded = jsonDecode(requestJson) as Map<String, Object?>;
        final links = (decoded['links'] as List).cast<String>();
        final fingerprint = (decoded['fingerprint'] as String?) ?? '';
        requests.add((links, fingerprint));
        return checkLinksResponseJson([
          for (final link in links)
            linkVerdictResult(
              xray: !link.contains('no-xray') && fingerprint != 'safari',
              mihomo: true,
            ),
        ]);
      };

      final service = VpnService();
      const first = 'vless://u@one.example.com:443?security=tls';
      const second = 'vless://u@no-xray.example.com:443?security=tls';

      final initial = await service.ensureLinkVerdicts([first, second]);
      expect(initial, isA<Ok<LinkVerdicts, LinkCheckRefused>>());
      final verdicts = valueOf(initial);
      expect(verdicts.carries(VpnEngine.xray, first), isTrue);
      expect(verdicts.carries(VpnEngine.xray, second), isFalse);
      expect(requests, hasLength(1));
      expect(requests.single.$1, [first, second]);
      expect(requests.single.$2, '');

      // Repeating the same (link, fingerprint) asks the core nothing.
      await service.ensureLinkVerdicts([first, second]);
      expect(requests, hasLength(1));

      // A new fingerprint checks again under that fingerprint.
      final withFingerprint = await service.ensureLinkVerdicts(
        [first],
        fingerprints: const ['safari'],
      );
      expect(
        valueOf(
          withFingerprint,
        ).carries(VpnEngine.xray, first, fingerprint: 'safari'),
        isFalse,
      );
      expect(requests, hasLength(2));
      expect(requests.last.$1, [first]);
      expect(requests.last.$2, 'safari');
    });

    test('coalesces overlapping checks for the same pair', () async {
      var calls = 0;
      final gate = Completer<void>();
      GlitchVpnCore.debugCheckLinksJsonProvider = (requestJson) async {
        calls++;
        await gate.future;
        return stubCheckLinksJson((_, _) => linkVerdictResult())(requestJson);
      };

      final service = VpnService();
      const link = 'vless://u@one.example.com:443?security=tls';
      final first = service.ensureLinkVerdicts([link]);
      final second = service.ensureLinkVerdicts([link]);
      await pumpEventQueue();
      expect(calls, 1);

      gate.complete();
      expect(await first, isA<Ok<LinkVerdicts, LinkCheckRefused>>());
      expect(await second, isA<Ok<LinkVerdicts, LinkCheckRefused>>());
      expect(calls, 1);
    });

    test('does not cache a failed batch so a later check asks again', () async {
      var calls = 0;
      GlitchVpnCore.debugCheckLinksJsonProvider = (requestJson) async {
        calls++;
        if (calls == 1) {
          return jsonEncode({'error': 'core check failed'});
        }
        return stubCheckLinksJson((_, _) => linkVerdictResult())(requestJson);
      };

      final service = VpnService();
      const link = 'vless://u@one.example.com:443?security=tls';

      expect(
        await service.ensureLinkVerdicts([link]),
        isA<Err<LinkVerdicts, LinkCheckRefused>>(),
      );
      expect(service.linkVerdicts.carries(VpnEngine.xray, link), isNull);

      final retry = await service.ensureLinkVerdicts([link]);
      expect(retry, isA<Ok<LinkVerdicts, LinkCheckRefused>>());
      expect(valueOf(retry).carries(VpnEngine.xray, link), isTrue);
      expect(calls, 2);
    });

    test('a check that throws as it is called can be asked again', () async {
      var calls = 0;
      final cache = LinkVerdictCache((links, {String fingerprint = ''}) {
        calls++;
        if (calls == 1) throw StateError('check failed');
        return Future.value(Ok([for (final _ in links) linkVerdictResult()]));
      });
      const link = 'vless://u@one.example.com:443?security=tls';

      expect(
        await cache.ensure([link]),
        isA<Err<LinkVerdicts, LinkCheckRefused>>(),
      );
      expect(
        await cache.ensure([link]),
        isA<Ok<LinkVerdicts, LinkCheckRefused>>(),
      );
      expect(calls, 2);
    });

    test('refuses a response whose count differs from the input', () async {
      GlitchVpnCore.debugCheckLinksJsonProvider =
          (_) async => checkLinksResponseJson([linkVerdictResult()]);

      final service = VpnService();
      final result = await service.ensureLinkVerdicts(const [
        'vless://u@a.example.com:443',
        'vless://u@b.example.com:443',
      ]);
      expect(result, isA<Err<LinkVerdicts, LinkCheckRefused>>());
    });

    test('checks stored groups under active fingerprints', () async {
      final gate = Completer<void>();
      final checked = <String, Set<String>>{};
      GlitchVpnCore.debugCheckLinksJsonProvider = (requestJson) async {
        await gate.future;
        final decoded = jsonDecode(requestJson) as Map<String, Object?>;
        final links = (decoded['links'] as List).cast<String>();
        final fingerprint = (decoded['fingerprint'] as String?) ?? '';
        checked.putIfAbsent(fingerprint, () => <String>{}).addAll(links);
        return stubCheckLinksJson((link, _) => defaultStubVerdict(link))(
          requestJson,
        );
      };

      final service = VpnService();
      final server = savedServer(1, 'A', providerId: 2);
      final container = ProviderContainer(
        overrides: [
          vpnServiceProvider.overrideWithValue(service),
          configGroupsProvider.overrideWith(
            (ref) => Stream.value([
              ProviderWithServers(
                provider: subscriptionProvider(
                  2,
                  'Remote',
                ).copyWith(fingerprint: const Value('firefox')),
                servers: [server],
              ),
            ]),
          ),
          preferencesProvider.overrideWith(
            (ref) => Stream.value(preferences(tlsFingerprint: 'chrome')),
          ),
        ],
      );
      addTearDown(container.dispose);

      container.listen(linkVerdictsProvider, (_, _) {});
      await container.read(configGroupsProvider.future);
      await container.read(preferencesProvider.future);

      // Before the core answers, no verdict is claimed.
      expect(container.read(linkVerdictsProvider).value, isNull);

      gate.complete();
      final verdicts = await container.read(linkVerdictsProvider.future);
      expect(verdicts.carries(VpnEngine.xray, server.rawLink), isTrue);
      expect(
        verdicts.carries(
          VpnEngine.xray,
          server.rawLink,
          fingerprint: 'firefox',
        ),
        isTrue,
      );
      expect(
        verdicts.carries(VpnEngine.xray, server.rawLink, fingerprint: 'chrome'),
        isTrue,
      );
      expect(checked.keys, containsAll(['', 'firefox', 'chrome']));
    });
  });

  test('balancer strategies are ones the core actually accepts', () {
    for (final engine in VpnEngine.values) {
      expect(
        balancerStrategiesFor(engine),
        contains(balancerStrategyFor(engine)),
        reason: 'strategy for ${engine.name} must be supported by the core',
      );
    }
  });

  group('the strategy setting', () {
    test('lists the strategies of each engine', () {
      expect(balancerStrategyChoices(VpnEngine.xray), [
        null,
        ...balancerStrategiesFor(VpnEngine.xray),
      ]);
      expect(
        balancerStrategyChoices(VpnEngine.mihomo),
        balancerStrategiesFor(VpnEngine.mihomo),
      );
    });

    test('shows both engines under auto and the pinned one otherwise', () {
      expect(strategyEnginesShown(EngineMode.auto), [
        VpnEngine.xray,
        VpnEngine.mihomo,
      ]);
      expect(strategyEnginesShown(EngineMode.mihomo), [VpnEngine.mihomo]);
      expect(strategyEnginesShown(EngineMode.xray), [VpnEngine.xray]);
    });

    test('reads each engine’s own stored choice', () {
      expect(
        storedBalancerStrategy(
          VpnEngine.xray,
          xray: 'random',
          mihomo: 'fallback',
        ),
        'random',
      );
      expect(
        storedBalancerStrategy(
          VpnEngine.mihomo,
          xray: 'random',
          mihomo: 'fallback',
        ),
        'fallback',
      );
    });

    test('shows the engine’s own for a name its list lacks', () {
      expect(balancerStrategyInForce(VpnEngine.xray, 'random'), 'random');
      expect(balancerStrategyInForce(VpnEngine.xray, 'url-test'), isNull);
      expect(
        balancerStrategyInForce(VpnEngine.mihomo, 'random'),
        balancerStrategyFor(VpnEngine.mihomo),
      );
    });

    test('names the strategy a connect runs even when none is stored', () {
      expect(balancerStrategyRunning(VpnEngine.xray, null), 'leastping');
      expect(balancerStrategyRunning(VpnEngine.mihomo, null), 'url-test');
      expect(
        balancerStrategyRunning(VpnEngine.xray, 'roundrobin'),
        'roundrobin',
      );
    });
  });
}
