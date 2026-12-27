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
