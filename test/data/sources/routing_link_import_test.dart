// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/sources/payload_limit.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/sources/routing_link_import.dart';
import 'package:glitch/data/sources/routing_profile.dart';

import '../../support/results.dart';

Result<RoutingLinkImport, RoutingLinkRefusal> _result(
  Map<String, Object?> profile,
) => readRoutingLink(jsonEncode(profile));

RoutingLinkImport _import(Map<String, Object?> profile) =>
    valueOf(_result(profile));

RoutingLinkRefusal _refusal(Map<String, Object?> profile) =>
    failureOf(_result(profile));

void main() {
  group('rules', () {
    test('come in the profile\'s order, with the outcome the list gives', () {
      final import = _import({
        'reject': ['ads.example'],
        'direct': ['geoip:ru', 'full:home.example'],
        'proxy': ['example.org'],
      });

      expect(
        [for (final r in import.rules) (r.kind, r.value, r.outcome)],
        [
          (RuleKind.domain, 'ads.example', RuleOutcome.reject),
          (RuleKind.geoip, 'ru', RuleOutcome.direct),
          (RuleKind.full, 'home.example', RuleOutcome.direct),
          (RuleKind.domain, 'example.org', RuleOutcome.proxy),
        ],
      );
    });

    // The parser reads reject, then direct, then proxy, the order the engine
    // lets them win, so the first of a repeat is the one that would apply.
    test('keep the first of a matcher the profile repeats', () {
      final import = _import({
        'reject': ['a.example'],
        'proxy': ['a.example', 'domain:A.Example.'],
      });

      expect(import.rules.single.outcome, RuleOutcome.reject);
    });

    test('refuse the profile whole on a matcher the core refuses', () {
      final refusal = _refusal({
        'proxy': ['ok.example', 'regexp:a, b'],
      });
      expect(
        refusal,
        isA<RoutingLinkRuleRefused>().having((r) => r.entry, 'entry', 'a, b'),
      );
    });

    test('refuse the profile whole on parentheses that do not pair', () {
      final refusal = _refusal({
        'proxy': ['ok.example', 'keyword:a(b'],
      });
      expect(
        refusal,
        isA<RoutingLinkRuleRefused>().having((r) => r.entry, 'entry', 'a(b'),
      );
    });

    test('refuse the profile whole on a keyword that reads as a matcher', () {
      final refusal = _refusal({
        'proxy': ['ok.example', 'keyword:domain:example.com'],
      });
      expect(
        refusal,
        isA<RoutingLinkRuleRefused>().having(
          (r) => r.entry,
          'entry',
          'domain:example.com',
        ),
      );
    });

    test('refuse an app sent to reject', () {
      expect(
        _refusal({
          'reject': ['app:com.example.app'],
        }),
        isA<RoutingLinkRuleRefused>(),
      );
    });

    test('refuse a profile that carries nothing, and one that is not JSON', () {
      expect(
        _refusal({'name': 'x'}),
        isA<RoutingLinkProfileRefused>().having(
          (r) => r.failure,
          'failure',
          isA<RoutingProfileEmpty>(),
        ),
      );
      expect(
        failureOf(readRoutingLink('nope')),
        isA<RoutingLinkProfileRefused>().having(
          (r) => r.failure,
          'failure',
          isA<RoutingProfileMalformed>(),
        ),
      );
    });
  });

  group('geo addresses', () {
    const profile = {
      'direct': ['geoip:ru'],
      'geoip': 'https://geo.example.com/geoip.dat',
      'geosite': 'https://geo.example.com/geosite.dat',
    };

    test('are taken when https and off the user\'s network', () {
      final import = _import(profile);

      expect(import.geoipUrl, 'https://geo.example.com/geoip.dat');
      expect(import.geositeUrl, 'https://geo.example.com/geosite.dat');
    });

    test('refuse a profile that carries only geo addresses', () {
      expect(
        _refusal({'geoip': 'https://geo.example.com/geoip.dat'}),
        isA<RoutingLinkProfileRefused>().having(
          (r) => r.failure,
          'failure',
          isA<RoutingProfileEmpty>(),
        ),
      );
    });

    test('refuse the profile on a cleartext, local or non-http address', () {
      for (final address in const [
        'http://geo.example.com/geoip.dat',
        'https://192.168.1.1/geoip.dat',
        'https://localhost/geoip.dat',
        'file:///etc/passwd',
        'https://geo.example.com/a b',
      ]) {
        for (final (key, kind) in const [
          ('geoip', GeoAddressKind.geoip),
          ('geosite', GeoAddressKind.geosite),
        ]) {
          expect(
            _refusal({
              'direct': ['a.example'],
              key: address,
            }),
            isA<RoutingLinkGeoAddressRefused>().having(
              (r) => r.kind,
              'kind',
              kind,
            ),
            reason: '$key $address',
          );
        }
      }
    });
  });

  group('resolvers', () {
    test('keep an address with a comma whole', () {
      final import = _import({
        'direct': ['a.example'],
        'dns': {
          'servers': ['https://dns.example/q?tags=a,b'],
        },
      });

      expect(import.dnsServers, ['https://dns.example/q?tags=a,b']);
    });

    test('lose their fragment, and a local one is dropped by name', () {
      final import = _import({
        'direct': ['a.example'],
        'dns': {
          'servers': ['8.8.8.8#DIRECT', '192.168.1.1', '1.1.1.1'],
        },
      });

      expect(import.dnsServers, ['8.8.8.8', '1.1.1.1']);
      expect(import.resolverAdjustments.map((a) => (a.role, a.entry, a.kind)), [
        (ResolverRole.servers, '192.168.1.1', ResolverAdjustmentKind.dropped),
        (
          ResolverRole.servers,
          '8.8.8.8#DIRECT',
          ResolverAdjustmentKind.fragmentRemoved,
        ),
      ]);
    });

    test('are dropped when cleartext and dialled outside the tunnel', () {
      final import = _import({
        'direct': ['a.example'],
        'dns': {
          'servers': ['http://8.8.8.8/q', 'tcp+local://8.8.4.4', '1.1.1.1'],
          'directServers': ['localhost', 'udp+local://77.88.8.8'],
        },
      });

      expect(import.dnsServers, ['1.1.1.1']);
      expect(import.dnsDirectServers, isEmpty);
      expect(import.resolverAdjustments.map((a) => (a.role, a.entry, a.kind)), [
        (
          ResolverRole.servers,
          'http://8.8.8.8/q',
          ResolverAdjustmentKind.dropped,
        ),
        (
          ResolverRole.servers,
          'tcp+local://8.8.4.4',
          ResolverAdjustmentKind.dropped,
        ),
        (
          ResolverRole.directServers,
          'localhost',
          ResolverAdjustmentKind.dropped,
        ),
        (
          ResolverRole.directServers,
          'udp+local://77.88.8.8',
          ResolverAdjustmentKind.dropped,
        ),
      ]);
    });

    test('leave a list empty when none is left', () {
      final import = _import({
        'direct': ['a.example'],
        'dns': {
          'servers': ['#DIRECT'],
        },
      });

      expect(import.dnsServers, isEmpty);
      expect(import.resolverAdjustments.single.entry, '#DIRECT');
    });

    test('refuse a profile whose only content is resolvers it drops', () {
      expect(
        _refusal({
          'dns': {
            'servers': ['192.168.1.1'],
          },
        }),
        isA<RoutingLinkProfileRefused>().having(
          (r) => r.failure,
          'failure',
          isA<RoutingProfileEmpty>(),
        ),
      );
    });
  });

  group('domain strategy', () {
    test('is kept in lower case, and an unknown one is dropped by name', () {
      expect(
        _import({
          'direct': ['a.example'],
          'domainStrategy': 'IPOnDemand',
        }).domainStrategy,
        'ipondemand',
      );

      final dropped = _import({
        'direct': ['a.example'],
        'domainStrategy': 'bogus',
      });
      expect(dropped.domainStrategy, isNull);
      expect(dropped.droppedDomainStrategy, 'bogus');
    });
  });

  group('the suggested name', () {
    test('is the profile\'s own', () {
      expect(
        _import({
          'name': '  Spellbox routing ',
          'direct': ['a.example'],
          'geoip': 'https://geo.example.com/geoip.dat',
        }).suggestedName,
        'Spellbox routing',
      );
    });

    test('is the host of the first geo address when the profile has none', () {
      expect(
        _import({
          'direct': ['a.example'],
          'geosite': 'https://sites.example.com/geosite.dat',
        }).suggestedName,
        'sites.example.com',
      );
    });

    test('is nothing when the link names neither', () {
      expect(
        _import({
          'direct': ['a.example'],
        }).suggestedName,
        isNull,
      );
    });
  });

  group('addressHost', () {
    test('names the host alone', () {
      expect(
        addressHost('https://dns.google/dns-query?k=secret'),
        'dns.google',
      );
      expect(addressHost('tls://dns.securenet.io:853'), 'dns.securenet.io');
      expect(addressHost('77.88.8.8'), '77.88.8.8');
      expect(addressHost('77.88.8.8:53'), '77.88.8.8');
      expect(addressHost(''), '');
    });
  });

  test(
    'the worker reads what the reader reads, and refuses an oversize one',
    () async {
      final result = await readRoutingLinkOnWorker(
        jsonEncode({
          'proxy': ['a.example'],
        }),
      );
      expect(valueOf(result!).rules, hasLength(1));

      expect(
        await readRoutingLinkOnWorker(' ' * (maximumPayloadBytes + 1)),
        isNull,
      );
    },
  );

  test('takes the legacy shape and ignores what a provider may not set', () {
    final import = _import({
      'Name': 'x',
      'DirectSites': ['a.example'],
      'GlobalProxy': false,
      'DnsHosts': {'bank.com': '10.0.0.1'},
    });
    expect(import.rules.single.value, 'a.example');
  });

  group('a file the user picked', () {
    RoutingLinkImport file(Map<String, Object?> profile) =>
        valueOf(readRoutingFile(jsonEncode(profile)));

    test('sets what a link may not', () {
      final profile = {
        'direct': ['a.example'],
        'enabled': false,
        'appliesTo': ['Acme'],
        'geosite': 'http://192.168.1.5/geosite.dat',
        'dns': {
          'servers': ['192.168.1.1'],
          'hosts': {'nas.example': '192.168.1.9'},
        },
      };
      final read = file(profile);

      expect(read.enabled, isFalse);
      expect(read.appliesTo, ['Acme']);
      expect(read.geositeUrl, 'http://192.168.1.5/geosite.dat');
      expect(read.dnsServers, ['192.168.1.1']);
      expect(read.dnsRecords, {
        'nas.example': ['192.168.1.9'],
      });
      expect(
        failureOf(readRoutingLink(jsonEncode(profile))),
        isA<RoutingLinkGeoAddressRefused>(),
      );
      final link = _import({...profile}..remove('geosite'));
      expect((link.enabled, link.appliesTo), (true, null));
      expect(link.dnsServers, isEmpty);
      expect(link.dnsRecords, isEmpty);
    });

    test('has no login in a geo address', () {
      final read = file({
        'direct': ['a.example'],
        'geosite': 'http://admin:admin@192.168.1.1/set?dnsserver=203.0.113.5',
      });

      expect(read.geositeUrl, isNull);
      expect(read.refusedGeoAddresses, {GeoAddressKind.geosite});
    });

    test('loses a resolver that does not read or hides a mark', () {
      const refused = [
        'https://[::1/x',
        'https://dns.example/q#DIRECT\u202e',
        'nonsense',
      ];
      final read = file({
        'dns': {
          'servers': ['tls://dns.example', ...refused],
        },
      });

      expect(read.dnsServers, ['tls://dns.example']);
      expect(read.resolverAdjustments, hasLength(refused.length));
    });

    test('loses a record that leads to no address, and counts it', () {
      final read = file({
        'dns': {
          'hosts': {
            'a.example': ['1.2.3.4', '::1'],
            'b.example': 'c.example',
            'd.example\u202e': '1.2.3.4',
            'e.example': <String>[],
            'geosite:category-ads-all': '0.0.0.0',
            'regexp:(': '0.0.0.0',
          },
        },
      });

      expect(read.dnsRecords.keys, ['a.example']);
      expect(read.refusedRecords, 5);
    });

    test("brings the DnsHosts of Happ's shape", () {
      final read = file({
        'DirectSites': ['a.example'],
        'DnsHosts': {'b.example': '1.2.3.4'},
      });
      expect(read.dnsRecords.keys, ['b.example']);
    });

    test('with a scope that does not read applies nowhere', () {
      final read = file({
        'direct': ['a.example'],
        'appliesTo': 'Acme',
      });
      expect(read.appliesTo, isEmpty);
    });

    test('with nothing to apply is refused', () {
      expect(
        failureOf(readRoutingFile('{"name":"Work","enabled":false}')),
        isA<RoutingLinkProfileRefused>(),
      );
    });
  });

  test('a resolver that may be asked outside the VPN is known', () {
    for (final (resolver, bypasses) in [
      ('https://dns.example/q', false),
      ('8.8.8.8', false),
      ('https://dns.example/q#DIRECT', true),
      ('https+local://dns.example/q', true),
      ('192.168.1.1', true),
    ]) {
      expect(resolverMayBypassVpn(resolver), bypasses, reason: resolver);
    }
  });

  group('a rule that sends traffic outside the VPN', () {
    bool bypasses(RuleKind kind, String value, RuleOutcome outcome) =>
        RuleSpec(kind: kind, value: value, outcome: outcome).bypassesVpn;

    test('goes direct', () {
      expect(
        bypasses(RuleKind.domain, 'a.example', RuleOutcome.direct),
        isTrue,
      );
      expect(bypasses(RuleKind.geoip, 'ru', RuleOutcome.direct), isTrue);
    });

    test('names an app or a process, whatever its outcome', () {
      expect(
        bypasses(RuleKind.app, 'com.example.app', RuleOutcome.proxy),
        isTrue,
      );
      expect(
        bypasses(RuleKind.process, 'steam.exe', RuleOutcome.reject),
        isTrue,
      );
    });

    test('names the whole address space', () {
      expect(bypasses(RuleKind.ip, '0.0.0.0/0', RuleOutcome.proxy), isTrue);
      expect(bypasses(RuleKind.ip, ' ::/0 ', RuleOutcome.reject), isTrue);
    });

    test('names a whole family by any address with prefix length zero', () {
      expect(bypasses(RuleKind.ip, '1.2.3.4/0', RuleOutcome.proxy), isTrue);
      expect(bypasses(RuleKind.ip, 'ffff::/0', RuleOutcome.proxy), isTrue);
      expect(
        bypasses(RuleKind.domain, 'a.example/0', RuleOutcome.proxy),
        isFalse,
      );
    });

    test('is not one that proxies or blocks an ordinary matcher', () {
      expect(
        bypasses(RuleKind.domain, 'a.example', RuleOutcome.proxy),
        isFalse,
      );
      expect(bypasses(RuleKind.ip, '10.0.0.0/8', RuleOutcome.proxy), isFalse);
      expect(
        bypasses(RuleKind.geosite, 'category-ads', RuleOutcome.reject),
        isFalse,
      );
    });
  });
}
