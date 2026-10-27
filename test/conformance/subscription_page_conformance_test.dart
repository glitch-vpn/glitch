// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

// Conformance with docs/providers/subscription.md in glitch-vpn/docs, section
// by section. Group names are the page's headings and test names quote or
// paraphrase its sentences. What subscription_conformance_test.dart already
// holds — the response codes, User-Agent and Accept, x-hwid on and off, the
// header metadata landing on the row and a header beating a body line — is not
// repeated here.
//
// The page is the specification: a test the app fails keeps asserting the page
// and is skipped with the card that tracks the difference.

import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/net/address_policy.dart';
import 'package:glitch_vpn/data/net/refresh_scheduler.dart';
import 'package:glitch_vpn/data/net/subscription_move.dart';
import 'package:glitch_vpn/data/net/subscription_refresher.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/rule_repository.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/sources/parse_failure.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/sources/subscription_body.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../support/fake_transport.dart';
import '../support/results.dart';
import '../support/routing_fixtures.dart';
import '../support/scripted_server.dart';
import '../support/subscription_harness.dart';

const _vless =
    'vless://11111111-1111-1111-1111-111111111111@one.example.com:443#One';
const _trojan = 'trojan://made-up-password@trojan.example.com:443#Trojan';
const _hysteria2 = 'hysteria2://made-up-password@hy.example.com:443#Hy2';
const _hy2 = 'hy2://made-up-password@hy-short.example.com:443#Hy2 short';

final _shadowsocks =
    'ss://${base64.encode(utf8.encode('aes-256-gcm:made-up-password'))}'
    '@ss.example.com:8388#SS';

/// Made-up keys in the shape of a WireGuard config.
String _wireguardConf({String obfuscation = ''}) => '''
[Interface]
PrivateKey = AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=
Address = 10.0.0.2/32
$obfuscation
[Peer]
PublicKey = BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB=
AllowedIPs = 0.0.0.0/0
Endpoint = wg.example.com:51820
''';

String _awgLinkOf(String conf, String name) =>
    'awg://${base64.encode(utf8.encode(conf))}#$name';

final _awgLink = _awgLinkOf(_wireguardConf(obfuscation: 'Jc = 4'), 'AWG');

const _providerProfile =
    '{"name": "provider-rules", "direct": ["geosite:category-ru"]}';

const _everyEngine = {VpnEngine.xray, VpnEngine.mihomo, VpnEngine.awg};

void main() {
  final harness = SubscriptionHarness();

  Future<RefreshOutcome> serve(
    int id,
    String body, {
    Map<String, String> headers = const {},
  }) async {
    harness.server.script(ScriptedResponse.text(200, body, headers: headers));
    return valueOf(await harness.refresher().refresh(id));
  }

  Future<Map<String, ServerProtocol>> protocolsOf(int id) async => {
    for (final saved in await harness.serversOf(id)) saved.host: saved.protocol,
  };

  Future<RuleGroupWithRules?> providerGroupOf(int id) async {
    for (final group in await harness.rules.loadGroups()) {
      if (group.group.providerId == id) return group;
    }
    return null;
  }

  group('Supported protocols', () {
    test('vless, trojan, ss, hysteria2 and hy2 links each load as their '
        'protocol', () async {
      final id = await harness.create();
      await serve(
        id,
        [_vless, _trojan, _shadowsocks, _hysteria2, _hy2].join('\n'),
      );

      expect(await protocolsOf(id), {
        'one.example.com': ServerProtocol.vless,
        'trojan.example.com': ServerProtocol.trojan,
        'ss.example.com': ServerProtocol.shadowsocks,
        'hy.example.com': ServerProtocol.hysteria2,
        'hy-short.example.com': ServerProtocol.hysteria2,
      });
    });

    test('an awg:// link loads as AmneziaWG', () async {
      final id = await harness.create();
      await serve(id, _awgLink);

      expect(await protocolsOf(id), {
        'wg.example.com': ServerProtocol.amneziaWg,
      });
    });

    test('a raw .conf body with no obfuscation parameters loads as '
        'WireGuard', () async {
      final id = await harness.create();
      await serve(id, _wireguardConf());

      expect(await protocolsOf(id), {
        'wg.example.com': ServerProtocol.wireguard,
      });
    });

    test('the engines carry exactly what the table says', () {
      const carriedBy = {
        ServerProtocol.vless: {VpnEngine.xray, VpnEngine.mihomo},
        ServerProtocol.trojan: {VpnEngine.xray, VpnEngine.mihomo},
        ServerProtocol.vmess: {VpnEngine.xray, VpnEngine.mihomo},
        ServerProtocol.shadowsocks: {VpnEngine.xray, VpnEngine.mihomo},
        ServerProtocol.hysteria2: {VpnEngine.mihomo},
        ServerProtocol.tuic: {VpnEngine.mihomo},
        ServerProtocol.anytls: {VpnEngine.mihomo},
        ServerProtocol.amneziaWg: {VpnEngine.awg, VpnEngine.mihomo},
        ServerProtocol.wireguard: {VpnEngine.awg, VpnEngine.mihomo},
      };

      for (final protocol in ServerProtocol.values) {
        expect(
          {
            for (final engine in VpnEngine.values)
              if (supportsProtocol(engine, protocol)) engine,
          },
          carriedBy[protocol],
          reason: protocol.name,
        );
      }
    });

    test('every unsupported scheme is a skipped entry and the rest of the '
        'subscription loads normally', () async {
      const unsupported = [
        'socks://user:pass@socks.example.com:1080#Socks',
        'socks5://user:pass@socks5.example.com:1080#Socks5',
        'http://user:pass@proxy.example.com:8080#Http',
        'ssr://c3NyLmV4YW1wbGUuY29tOjQ0Mw',
        'hysteria://hy1.example.com:443?auth=made-up#Hy1',
        'wireguard://made-up@wg-link.example.com:51820#WgLink',
      ];
      final id = await harness.create();
      final outcome = await serve(id, [...unsupported, _vless].join('\n'));

      expect(outcome.refused, hasLength(unsupported.length));
      expect(await protocolsOf(id), {'one.example.com': ServerProtocol.vless});
      expect(
        parseSubscriptionBody(unsupported.join('\n')).failures,
        everyElement(isA<UnsupportedScheme>()),
      );
    });
  });

  group('What you mix decides which engine runs the whole subscription', () {
    VpnEngine? engineOf(Set<ServerProtocol> protocols, [EngineMode? mode]) =>
        selectEngine(
          protocols: protocols,
          available: _everyEngine,
          mode: mode ?? EngineMode.auto,
        );

    test('only VLESS, Trojan and Shadowsocks run on xray', () {
      expect(
        engineOf({
          ServerProtocol.vless,
          ServerProtocol.trojan,
          ServerProtocol.shadowsocks,
        }),
        VpnEngine.xray,
      );
    });

    test('a single Hysteria2, WireGuard or AmneziaWG entry moves all the '
        'servers to mihomo', () {
      for (final other in const [
        ServerProtocol.hysteria2,
        ServerProtocol.wireguard,
        ServerProtocol.amneziaWg,
      ]) {
        expect(
          engineOf({
            ServerProtocol.vless,
            ServerProtocol.trojan,
            ServerProtocol.shadowsocks,
            other,
          }),
          VpnEngine.mihomo,
          reason: other.name,
        );
      }
    });

    test('the available balancer strategies differ between xray and '
        'mihomo', () {
      expect(
        balancerStrategiesFor(VpnEngine.xray).toSet(),
        isNot(balancerStrategiesFor(VpnEngine.mihomo).toSet()),
      );
    });
  });

  group('The awg engine is chosen only if the user asks for it', () {
    const wireguardOnly = {ServerProtocol.wireguard, ServerProtocol.amneziaWg};

    test('the client picks mihomo for WireGuard and AmneziaWG', () {
      expect(
        selectEngine(protocols: wireguardOnly, available: _everyEngine),
        VpnEngine.mihomo,
      );
    });

    test(
      'the user can pin the awg engine in settings',
      () async {
        await (harness.settings as dynamic).setEngineMode(EngineMode.awg);

        expect((await harness.settings.read()).engineMode, EngineMode.awg);
      },
      skip: 'B-0059: nothing writes the engine mode, so it cannot be pinned',
    );

    test('a pinned awg engine runs a WireGuard and AmneziaWG group', () {
      expect(
        selectEngine(
          protocols: wireguardOnly,
          available: _everyEngine,
          mode: EngineMode.awg,
        ),
        VpnEngine.awg,
      );
    });

    test('nothing a subscription sends changes the engine switch', () async {
      final id = await harness.create();
      await serve(
        id,
        _wireguardConf(),
        headers: const {'engine': 'awg', 'engine-mode': 'awg'},
      );

      expect((await harness.settings.read()).engineMode, EngineMode.auto);
    });

    test('nothing a subscription sends turns a pinned awg off', () async {
      // No setter writes the engine mode, so the row is written directly.
      await harness.db
          .update(harness.db.appSettings)
          .write(const AppSettingsCompanion(engineMode: Value(EngineMode.awg)));
      final id = await harness.create();
      await serve(
        id,
        '$_vless\n$_hysteria2',
        headers: const {'engine': 'auto', 'engine-mode': 'mihomo'},
      );

      expect((await harness.settings.read()).engineMode, EngineMode.awg);
    });
  });

  group('Body formats', () {
    test('base64: the whole body decodes to one link per line, URL-safe '
        'and without padding', () async {
      // The trailing name is chosen so the encoding carries `-` or `_`.
      final plain = '$_vless\n$_trojan\n$_hysteria2#?>>?';
      final encoded = base64Url.encode(utf8.encode(plain)).replaceAll('=', '');
      expect(encoded, matches(RegExp('[-_]')));
      expect(plain.length % 3, isNot(0), reason: 'needs dropped padding');

      final id = await harness.create();
      await serve(id, encoded);

      expect((await protocolsOf(id)).keys, {
        'one.example.com',
        'trojan.example.com',
        'hy.example.com',
      });
    });

    test('plain text: one link per line, blank lines ignored', () async {
      final id = await harness.create();
      final outcome = await serve(id, '\n\n$_vless\n\n\n$_trojan\n\n');

      expect(outcome.refused, isEmpty);
      expect((await protocolsOf(id)).keys, {
        'one.example.com',
        'trojan.example.com',
      });
    });

    test('Clash / mihomo YAML: a proxies: document is read for its server '
        'list, and rules: and proxy-groups: are not translated', () async {
      const document = '''
proxies:
  - name: "Clash One"
    type: vless
    server: clash.example.com
    port: 443
    uuid: 44444444-4444-4444-4444-444444444444
    tls: true
proxy-groups:
  - name: Auto
    type: select
    proxies: ["Clash One"]
rules:
  - DOMAIN-SUFFIX,example.org,DIRECT
  - MATCH,Auto
''';
      final id = await harness.create();
      await serve(id, document);

      expect(await protocolsOf(id), {
        'clash.example.com': ServerProtocol.vless,
      });
      final delivered = await providerGroupOf(id);
      expect(delivered?.rules ?? const [], isEmpty);
    });

    const obfuscationKeys = [
      'Jc', 'Jmin', 'Jmax', //
      'S1', 'S2', 'S3', 'S4',
      'H1', 'H2', 'H3', 'H4',
      'I1', 'I2', 'I3', 'I4', 'I5',
    ];
    for (final key in obfuscationKeys) {
      test('a raw .conf is recognised as AmneziaWG by $key', () async {
        final id = await harness.create();
        await serve(id, _wireguardConf(obfuscation: '$key = 1'));

        expect(await protocolsOf(id), {
          'wg.example.com': ServerProtocol.amneziaWg,
        });
      });
    }

    test(
      'several AmneziaWG locations load from one awg:// line each',
      () async {
        final second = _wireguardConf(
          obfuscation: 'Jc = 4',
        ).replaceFirst('wg.example.com', 'wg-two.example.com');
        final id = await harness.create();
        await serve(id, '$_awgLink\n${_awgLinkOf(second, 'AWG two')}');

        expect(await protocolsOf(id), {
          'wg.example.com': ServerProtocol.amneziaWg,
          'wg-two.example.com': ServerProtocol.amneziaWg,
        });
      },
    );

    test('a body containing [Interface] anywhere is read entirely as one '
        '.conf, so links beside it do not load', () async {
      final id = await harness.create();
      await serve(id, '$_vless\n$_trojan\n${_wireguardConf()}');

      expect(await protocolsOf(id), {
        'wg.example.com': ServerProtocol.wireguard,
      });
    });
  });

  group('Server names', () {
    Future<SavedServer> named(String fragment) async {
      final id = await harness.create();
      await serve(
        id,
        'vless://11111111-1111-1111-1111-111111111111@n.example.com:443'
        '#$fragment',
      );
      return (await harness.serversOf(id)).single;
    }

    test('#🇩🇪 Germany and #%F0%9F%87%A9%F0%9F%87%AA%20Germany both arrive '
        'correctly', () async {
      for (final fragment in const [
        '🇩🇪 Germany',
        '%F0%9F%87%A9%F0%9F%87%AA%20Germany',
      ]) {
        final saved = await named(fragment);
        expect(saved.name, 'Germany', reason: fragment);
        expect(saved.countryCode, 'de', reason: fragment);
      }
    });

    test('the first flag anywhere in the name selects the country and is '
        'removed from the name', () async {
      final saved = await named('Fast 🇩🇪 Germany');

      expect(saved.countryCode, 'de');
      expect(saved.name, 'Fast Germany');
    });

    test('a second flag and every other emoji stay as text', () async {
      final saved = await named('🇩🇪 Germany 🇫🇷 🔥');

      expect(saved.countryCode, 'de');
      expect(saved.name, 'Germany 🇫🇷 🔥');
    });

    test('a two-letter prefix is not a flag: US inside RUSSIA', () async {
      final saved = await named('RUSSIA');

      expect(saved.countryCode, isNull);
      expect(saved.name, 'RUSSIA');
    });

    test('nothing is fetched to render a subscription', () async {
      final iconHost = await harness.extraServer();
      final id = await harness.create();
      await serve(
        id,
        _vless,
        headers: {
          'profile-icon': iconHost.url('/icon.png').toString(),
          'profile-icon-url': iconHost.url('/icon.png').toString(),
          'icon-url': iconHost.url('/icon.png').toString(),
          'support-url': iconHost.url('/support').toString(),
          'profile-web-page-url': iconHost.url('/account').toString(),
        },
      );

      expect(harness.server.requests, hasLength(1));
      expect(iconHost.requests, isEmpty);
    });
  });

  group('Metadata', () {
    test('the documented in-body example: # lines are read and never appear '
        'in the server list', () async {
      const body =
          '#profile-title: My VPN\n'
          '#subscription-userinfo: upload=0; download=2153701362; total=0; '
          'expire=1790951622\n'
          'vless://uuid@server1.example.com:443#🇩🇪 Germany';
      final id = await harness.create();
      final outcome = await serve(id, body);

      final saved = (await harness.serversOf(id)).single;
      expect(saved.host, 'server1.example.com');
      expect(saved.name, 'Germany');
      expect(outcome.refused, isEmpty);
      expect(await harness.nameOf(id), 'My VPN');
      final row = await harness.rowOf(id);
      expect(row.trafficDown, 2153701362);
      expect(row.trafficTotal, isNull);
    });

    test('profile-title: subscriptions cannot be renamed', () async {
      final id = await harness.create();
      await serve(id, _vless, headers: const {'profile-title': 'Provider'});

      final renamed = await harness.configs.renameProvider(id, 'Mine');

      expect(renamed, isA<Err<void, RepositoryFailure>>());
      expect(await harness.nameOf(id), 'Provider');
    });

    test('profile-title: base64: values are decoded as UTF-8', () async {
      final id = await harness.create();
      await serve(
        id,
        _vless,
        headers: {
          'profile-title': 'base64:${base64.encode(utf8.encode('Мой VPN 🚀'))}',
        },
      );

      expect(await harness.nameOf(id), 'Мой VPN 🚀');
    });

    test('profile-title: a base64: value that fails to decode is used '
        'verbatim', () async {
      final id = await harness.create();
      await serve(
        id,
        _vless,
        headers: const {'profile-title': 'base64:not*base64'},
      );

      expect(await harness.nameOf(id), 'base64:not*base64');
    });

    test('subscription-name and content-disposition are accepted as '
        'fallbacks for profile-title', () async {
      final named = await harness.create();
      await serve(
        named,
        _vless,
        headers: const {'subscription-name': 'From Name'},
      );
      expect(await harness.nameOf(named), 'From Name');

      final disposed = await harness.create(harness.server.url('/disposed'));
      await serve(
        disposed,
        _vless,
        headers: const {
          'content-disposition': 'attachment; filename="From File.txt"',
        },
      );
      expect(await harness.nameOf(disposed), 'From File');
    });

    test(
      'homepage is accepted as a fallback for profile-web-page-url',
      () async {
        final id = await harness.create();
        await serve(
          id,
          _vless,
          headers: const {'homepage': 'https://panel.example.com/home'},
        );

        expect(
          (await harness.rowOf(id)).webPageUrl,
          'https://panel.example.com/home',
        );
      },
    );

    test('profile-update-interval: out-of-range values fall back to the '
        "client's own interval", () async {
      for (final value in const ['0', '-3', '1.5', 'soon']) {
        final id = await harness.create(harness.server.url('/interval-$value'));
        await serve(id, _vless, headers: {'profile-update-interval': value});
        final row = await harness.rowOf(id);

        expect(row.updateIntervalHours, isNull, reason: value);
        final fetched = row.lastFetchAt!;
        expect(
          refreshDue(
            row,
            fetched.add(defaultRefreshInterval - const Duration(minutes: 1)),
            fallbackInterval: defaultRefreshInterval,
          ),
          isFalse,
          reason: value,
        );
        expect(
          refreshDue(
            row,
            fetched.add(defaultRefreshInterval),
            fallbackInterval: defaultRefreshInterval,
          ),
          isTrue,
          reason: value,
        );
      }
    });

    test(
      'profile-update-interval: whole hours set how often to re-fetch',
      () async {
        final id = await harness.create();
        await serve(
          id,
          _vless,
          headers: const {'profile-update-interval': '3'},
        );
        final row = await harness.rowOf(id);
        final fetched = row.lastFetchAt!;

        expect(
          refreshDue(
            row,
            fetched.add(const Duration(hours: 2)),
            fallbackInterval: defaultRefreshInterval,
          ),
          isFalse,
        );
        expect(
          refreshDue(
            row,
            fetched.add(const Duration(hours: 3)),
            fallbackInterval: defaultRefreshInterval,
          ),
          isTrue,
        );
      },
    );

    test('support-url and profile-web-page-url: an invalid URL hides the '
        'button', () async {
      for (final invalid in const [
        'not a url',
        'javascript:alert(1)',
        'file:///etc/passwd',
      ]) {
        final id = await harness.create(harness.server.url('/invalid'));
        await serve(
          id,
          _vless,
          headers: {'support-url': invalid, 'profile-web-page-url': invalid},
        );
        final row = await harness.rowOf(id);

        expect(row.supportUrl, isNull, reason: invalid);
        expect(row.webPageUrl, isNull, reason: invalid);
      }
    });

    group('routing', () {
      Future<int> withDeliveredGroup() async {
        final id = await harness.create();
        await serve(id, _vless, headers: {'routing': nativeRoutingBase64});
        expect((await providerGroupOf(id))!.rules, isNotEmpty);
        return id;
      }

      test('the profile, base64 of it, or a link each deliver the provider '
          'group', () async {
        for (final carrier in [
          _providerProfile,
          routingProfile(_providerProfile),
          'glitchvpn://routing/add/${routingProfile(_providerProfile)}',
        ]) {
          final id = await harness.create(harness.server.url('/routing'));
          await serve(id, _vless, headers: {'routing': carrier});

          final delivered = await providerGroupOf(id);
          expect(delivered, isNotNull, reason: carrier);
          expect(delivered!.rules.map((rule) => rule.value), [
            'category-ru',
          ], reason: carrier);
        }
      });

      test('off withdraws the rules', () async {
        final id = await withDeliveredGroup();
        await serve(id, _vless, headers: const {'routing': 'off'});

        expect((await providerGroupOf(id))!.rules, isEmpty);
      });

      for (final spelling in const ['0', 'off', 'false']) {
        test('routing-enable: $spelling withdraws the rules, the same as '
            'routing: off', () async {
          final id = await withDeliveredGroup();
          await serve(id, _vless, headers: {'routing-enable': spelling});

          expect((await providerGroupOf(id))!.rules, isEmpty);
        });
      }

      test('routing-enable: any other value leaves the field unset', () async {
        final id = await withDeliveredGroup();
        await serve(id, _vless, headers: const {'routing-enable': 'maybe'});

        expect((await providerGroupOf(id))!.rules, isNotEmpty);
      });
    });

    test('subscription-refill-date: Unix seconds, and it survives '
        'subscription-userinfo: 0', () async {
      final id = await harness.create();
      await serve(
        id,
        _vless,
        headers: const {
          'subscription-userinfo': '0',
          'subscription-refill-date': '1790951622',
        },
      );
      final row = await harness.rowOf(id);

      expect(row.hideTraffic, isTrue);
      expect(
        row.refillAt!.isAtSameMomentAs(
          DateTime.fromMillisecondsSinceEpoch(1790951622 * 1000, isUtc: true),
        ),
        isTrue,
      );
    });

    // A move is offered only over a fetch held to https, so these run against a
    // public https address that a scripted transport answers.
    Future<MoveProposal> offerOver(int id, Map<String, String> headers) async {
      final transport = FakeSubscriptionTransport([
        fetchResponse(
          200,
          body: _vless,
          headers: headers,
          everyHopOnUsersNetwork: false,
        ),
      ]);
      valueOf(await harness.refresher(over: transport).refresh(id));
      return harness.moveOffers.next!.proposal;
    }

    test('new-url: the subscription has moved, and the stored URL changes once '
        'the user confirms', () async {
      final id = await harness.create(
        Uri.parse('https://panel.example.com/sub/token'),
      );
      final proposal = await offerOver(id, {
        'new-url': 'https://moved.example.com/moved',
      });

      valueOf(await harness.subscriptions.applyMove(id, proposal));

      expect((await harness.rowOf(id)).url, 'https://moved.example.com/moved');
    });

    test('new-domain: once the user confirms, only the host of the stored URL '
        'is replaced', () async {
      final stored = Uri.parse('https://panel.example.com/sub/token');
      final id = await harness.create(stored);
      final proposal = await offerOver(id, {'new-domain': 'moved.example.com'});

      valueOf(await harness.subscriptions.applyMove(id, proposal));

      expect(
        (await harness.rowOf(id)).url,
        stored.replace(host: 'moved.example.com').toString(),
      );
    });

    test('new-url: the move is surfaced and the stored URL is '
        'unchanged', () async {
      final moved = await harness.extraServer();
      final stored = harness.server.url();
      final id = await harness.create(stored);
      final outcome = await serve(
        id,
        _vless,
        headers: {'new-url': moved.url('/moved').toString()},
      );

      expect(outcome.move?.newUrl, moved.url('/moved').toString());
      expect((await harness.rowOf(id)).url, stored.toString());
      expect(moved.requests, isEmpty);
    });

    test('new-domain: the move is surfaced and the stored URL is '
        'unchanged', () async {
      final stored = harness.server.url();
      final id = await harness.create(stored);
      final outcome = await serve(
        id,
        _vless,
        headers: const {'new-domain': 'moved.example.com'},
      );

      expect(outcome.move?.newDomain, 'moved.example.com');
      expect((await harness.rowOf(id)).url, stored.toString());
    });

    test('fallback-url: kept from the response, and never replaces the '
        'subscription\'s address', () async {
      final fallback = await harness.extraServer();
      final stored = harness.server.url();
      final id = await harness.create(stored);
      await serve(
        id,
        _vless,
        headers: {'fallback-url': fallback.url().toString()},
      );

      final row = await harness.rowOf(id);
      expect(row.fallbackUrl, fallback.url().toString());
      expect(row.url, stored.toString());
    });

    test('fallback-url: a fallback that answers does not replace the stored '
        'URL and asks for no confirmation', () async {
      final fallback = await harness.extraServer();
      final stored = harness.server.url();
      final id = await harness.create(stored);
      await serve(
        id,
        _vless,
        headers: {'fallback-url': fallback.url().toString()},
      );

      harness.server.script(ScriptedResponse.empty(503));
      fallback.script(ScriptedResponse.text(200, _trojan));
      final outcome = valueOf(await harness.refresher().refresh(id));

      expect(fallback.requests, hasLength(1));
      expect(outcome.move, isNull);
      expect((await harness.rowOf(id)).url, stored.toString());
    });
  });

  group('Traffic and expiry', () {
    test('expire: a value above 32000000000 is read as milliseconds', () async {
      final id = await harness.create();
      await serve(
        id,
        _vless,
        headers: const {
          'subscription-userinfo':
              'upload=1; download=2; total=3; expire=1790951622000',
        },
      );

      expect(
        (await harness.rowOf(id)).expiresAt!.isAtSameMomentAs(
          DateTime.fromMillisecondsSinceEpoch(1790951622 * 1000, isUtc: true),
        ),
        isTrue,
      );
    });

    test('total: 0 is unlimited, not a hidden block', () async {
      final id = await harness.create();
      await serve(
        id,
        _vless,
        headers: const {
          'subscription-userinfo': 'upload=5; download=7; total=0',
        },
      );
      final row = await harness.rowOf(id);

      expect(row.hideTraffic, isFalse);
      expect(row.trafficTotal, isNull);
      expect(row.trafficUp, 5);
      expect(row.trafficDown, 7);
    });

    test('used traffic at or over total and an expire in the past stop '
        'nothing: the servers stay usable', () async {
      for (final usage in const [
        'upload=40; download=60; total=100',
        'upload=60; download=60; total=100',
      ]) {
        final id = await harness.create(harness.server.url('/$usage'));
        await serve(
          id,
          '$_vless\n$_trojan',
          headers: {'subscription-userinfo': '$usage; expire=946684800'},
        );

        expect(await harness.serversOf(id), hasLength(2), reason: usage);
        expect(
          (await harness.rowOf(id)).state,
          SubscriptionState.ok,
          reason: usage,
        );
      }
    });

    test('subscription-userinfo: 0 hides the traffic block entirely', () async {
      final id = await harness.create();
      await serve(id, _vless, headers: const {'subscription-userinfo': '0'});
      final row = await harness.rowOf(id);

      expect(row.hideTraffic, isTrue);
      expect(row.trafficUp, isNull);
      expect(row.trafficDown, isNull);
      expect(row.trafficTotal, isNull);
      expect(row.expiresAt, isNull);
    });
  });

  group('The request the client makes', () {
    test('no header beyond the documented request and what HTTP itself '
        'needs', () async {
      final id = await harness.create();
      await serve(id, _vless);

      const documented = {'user-agent', 'accept', 'x-hwid'};
      const transportOwn = {'host', 'accept-encoding', 'content-length'};
      expect(
        harness.server.requests.single.headers.keys.toSet(),
        everyElement(isIn({...documented, ...transportOwn})),
      );
    });

    test(
      'x-hwid is a random UUID that stays the same across fetches',
      () async {
        final id = await harness.create();
        await serve(id, _vless);
        await serve(id, _vless);

        final sent =
            harness.server.requests.map((r) => r.header('x-hwid')).toSet();
        expect(sent, hasLength(1));
        expect(
          sent.single,
          matches(
            RegExp(
              r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
              r'[0-9a-f]{12}$',
            ),
          ),
        );
      },
    );

    test('reinstalling produces a new identifier, and two installs are two '
        'identifiers', () async {
      final other = AppDatabase.inMemory();
      addTearDown(other.close);

      expect(
        await SettingsRepository(other).hwid(),
        isNot(await harness.settings.hwid()),
      );
    });

    test('a subscription cannot switch x-hwid on', () async {
      await harness.settings.setShareHwid(false);
      final id = await harness.create();
      await serve(
        id,
        _vless,
        headers: const {'x-hwid': 'on', 'share-hwid': '1', 'hwid': 'required'},
      );
      await serve(id, _vless);

      expect(
        harness.server.requests.map((r) => r.header('x-hwid')),
        everyElement(isNull),
      );
      expect((await harness.settings.read()).shareHwid, isFalse);
    });

    test('a plain http URL still works, and the subscription is marked '
        'insecure', () async {
      final plain = await harness.create();
      await serve(plain, _vless);
      final secure = await harness.create(
        Uri.parse('https://sub.example.com/token'),
      );

      expect(await harness.serversOf(plain), hasLength(1));
      final marks = {
        for (final row in await harness.subscriptions.watchAll().first)
          row.providerId: row.insecure,
      };
      expect(marks[plain], isTrue);
      expect(marks[secure], isFalse);
    });

    test('an https URL that redirects to http is refused rather than '
        'followed down', () {
      final origin = Uri.parse('https://sub.example.com/token');

      expect(
        redirectTarget(
          origin: origin,
          from: origin,
          location: 'http://sub.example.com/token',
        ),
        isNull,
      );
      expect(
        redirectTarget(
          origin: origin,
          from: origin,
          location: 'https://mirror.example.com/token',
        ),
        Uri.parse('https://mirror.example.com/token'),
      );
    });
  });

  group('Failure behaviour', () {
    const unsupported = 'ssr://c3NyLmV4YW1wbGUuY29tOjQ0Mw';
    const noPort =
        'vless://11111111-1111-1111-1111-111111111111@noport.example.com#P';
    const undecodable = 'ss://%%%not-base64%%%#Broken';
    final body = [unsupported, _vless, noPort, undecodable, _trojan].join('\n');

    test(
      'each unparseable line is reported individually with the reason',
      () async {
        final id = await harness.create();
        final outcome = await serve(id, body);

        expect(outcome.refused, [
          isA<UnsupportedScheme>()
              .having((f) => f.scheme, 'scheme', 'ssr')
              .having((f) => f.entry, 'entry', startsWith('ssr://')),
          isA<MissingEndpoint>().having((f) => f.entry, 'entry', 'vless://…'),
          isA<MalformedLink>().having(
            (f) => f.entry,
            'entry',
            startsWith('ss://'),
          ),
        ]);
      },
    );

    test('one bad entry never discards the batch: every valid server still '
        'loads, and the refresh hands on the rest with each reason', () async {
      final id = await harness.create();
      final outcome = await serve(id, body);

      expect(outcome.refused, hasLength(3));
      expect((await protocolsOf(id)).keys, {
        'one.example.com',
        'trojan.example.com',
      });
      expect(parseSubscriptionBody(body).failures, [
        isA<UnsupportedScheme>().having((f) => f.scheme, 'scheme', 'ssr'),
        isA<MissingEndpoint>(),
        isA<MalformedLink>(),
      ]);
    });

    test('a failed fetch keeps the previous server list and the last '
        'successful update', () async {
      final id = await harness.create();
      await serve(id, '$_vless\n$_trojan');
      final succeeded = (await harness.rowOf(id)).lastSuccessAt!;

      harness.now = DateTime.utc(2026, 8, 8, 18);
      harness.server.script(ScriptedResponse.empty(503));
      await harness.refresher().refresh(id);

      expect(await harness.serversOf(id), hasLength(2));
      final row = await harness.rowOf(id);
      expect(row.state, SubscriptionState.transient);
      expect(row.lastSuccessAt!.isAtSameMomentAs(succeeded), isTrue);
    });
  });
}
