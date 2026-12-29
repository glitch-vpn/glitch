// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/sources/rule_content.dart';
import 'package:glitch/data/sources/routing_profile.dart';

import '../../support/results.dart';

/// The "Format" example of `docs/providers/routing.md`, plus the `hosts` block
/// the page names as dropped rather than printing.
const _native = '''
{
  "name": "example-rules",
  "geoip": "https://example.com/geo/geoip.dat",
  "geosite": "https://example.com/geo/geosite.dat",
  "domainStrategy": "ipifnonmatch",
  "dns": {
    "servers": ["https://cloudflare-dns.com/dns-query"],
    "directServers": ["77.88.8.8"],
    "hosts": { "cloudflare-dns.com": ["1.1.1.1"] }
  },
  "reject": ["geosite:category-ads-all"],
  "direct": ["geosite:category-ru", "geoip:ru", "app:com.my.bank"],
  "proxy": ["example.com", "process:Discord.exe"]
}
''';

/// The "Other formats accepted" example of `docs/providers/routing.md`,
/// verbatim, with every read-and-ignore field present.
const _legacy = '''
{
  "Name": "example-rules",
  "Geoipurl": "https://example.com/geo/geoip.dat",
  "Geositeurl": "https://example.com/geo/geosite.dat",
  "DomainStrategy": "IPIfNonMatch",
  "RemoteDNSDomain": "https://cloudflare-dns.com/dns-query",
  "RemoteDNSIP": "1.1.1.1",
  "DomesticDNSIP": "77.88.8.8",
  "DnsHosts": { "cloudflare-dns.com": "1.1.1.1" },
  "BlockSites": ["geosite:category-ads-all"],
  "BlockIp": [],
  "DirectSites": ["geosite:category-ru"],
  "DirectIp": ["geoip:ru"],
  "ProxySites": ["example.com"],
  "ProxyIp": [],
  "GlobalProxy": "true",
  "RemoteDNSType": "DoH",
  "DomesticDNSType": "DoH",
  "FakeDNS": "false",
  "LastUpdated": "1790951622"
}
''';

List<(RuleKind, String, RuleOutcome)> _specs(RuleGroupContent content) => [
  for (final rule in content.rules) (rule.kind, rule.value, rule.outcome),
];

void main() {
  group('native profile', () {
    final content = valueOf(parseRoutingProfile(_native));

    test('reads the name, geo urls and lowercased strategy', () {
      expect(content.name, 'example-rules');
      expect(content.geoipUrl, 'https://example.com/geo/geoip.dat');
      expect(content.geositeUrl, 'https://example.com/geo/geosite.dat');
      expect(content.domainStrategy, 'ipifnonmatch');
    });

    test('classifies every prefix, including app and process', () {
      expect(_specs(content), [
        (RuleKind.geosite, 'category-ads-all', RuleOutcome.reject),
        (RuleKind.geosite, 'category-ru', RuleOutcome.direct),
        (RuleKind.geoip, 'ru', RuleOutcome.direct),
        (RuleKind.app, 'com.my.bank', RuleOutcome.direct),
        (RuleKind.domain, 'example.com', RuleOutcome.proxy),
        (RuleKind.process, 'Discord.exe', RuleOutcome.proxy),
      ]);
    });

    test('carries the dns servers and directServers, dropping hosts', () {
      expect(jsonDecode(content.dnsServers!), [
        'https://cloudflare-dns.com/dns-query',
      ]);
      expect(jsonDecode(content.dnsDirectServers!), ['77.88.8.8']);
    });
  });

  group('legacy profile', () {
    final content = valueOf(parseRoutingProfile(_legacy));

    test('reads the PascalCase name, geo urls and lowercased strategy', () {
      expect(content.name, 'example-rules');
      expect(content.geoipUrl, 'https://example.com/geo/geoip.dat');
      expect(content.geositeUrl, 'https://example.com/geo/geosite.dat');
      expect(content.domainStrategy, 'ipifnonmatch');
    });

    test('maps the block/direct/proxy lists to outcomes', () {
      expect(_specs(content), [
        (RuleKind.geosite, 'category-ads-all', RuleOutcome.reject),
        (RuleKind.geosite, 'category-ru', RuleOutcome.direct),
        (RuleKind.geoip, 'ru', RuleOutcome.direct),
        (RuleKind.domain, 'example.com', RuleOutcome.proxy),
      ]);
    });

    test('gathers the split dns fields, dropping hosts', () {
      expect(jsonDecode(content.dnsServers!), [
        'https://cloudflare-dns.com/dns-query',
        '1.1.1.1',
      ]);
      expect(jsonDecode(content.dnsDirectServers!), ['77.88.8.8']);
    });

    test('reads and ignores GlobalProxy, the DNS types, FakeDNS and '
        'LastUpdated — GlobalProxy false flips nothing', () {
      final withoutGlobalProxy = valueOf(
        parseRoutingProfile('''
{
  "Name": "example-rules",
  "ProxySites": ["example.com"],
  "GlobalProxy": "false"
}
'''),
      );
      expect(_specs(withoutGlobalProxy), [
        (RuleKind.domain, 'example.com', RuleOutcome.proxy),
      ]);
    });
  });

  group('bare, no-prefix entries', () {
    test('an IP or CIDR becomes an ip rule, a host becomes a domain rule', () {
      final content = valueOf(
        parseRoutingProfile('''
{
  "name": "bare",
  "proxy": ["10.0.0.0/8", "255.255.255.255", "2001:db8::/32", "sub.example.com"]
}
'''),
      );
      expect(_specs(content), [
        (RuleKind.ip, '10.0.0.0/8', RuleOutcome.proxy),
        (RuleKind.ip, '255.255.255.255', RuleOutcome.proxy),
        (RuleKind.ip, '2001:db8::/32', RuleOutcome.proxy),
        (RuleKind.domain, 'sub.example.com', RuleOutcome.proxy),
      ]);
    });
  });

  // A provider-delivered host pin (`bank.com -> attacker.ip`) is a redirect,
  // so `hosts` is dropped from a provider profile even when well-formed;
  // servers and directServers survive.
  group('providers cannot pin hosts', () {
    test('a native profile including dns.hosts parses, drops hosts, keeps '
        'all else', () {
      final content = valueOf(parseRoutingProfile(_native));
      expect(content.name, 'example-rules');
      expect(content.geoipUrl, 'https://example.com/geo/geoip.dat');
      expect(content.geositeUrl, 'https://example.com/geo/geosite.dat');
      expect(content.domainStrategy, 'ipifnonmatch');
      expect(jsonDecode(content.dnsServers!), [
        'https://cloudflare-dns.com/dns-query',
      ]);
      expect(jsonDecode(content.dnsDirectServers!), ['77.88.8.8']);
      expect(_specs(content), [
        (RuleKind.geosite, 'category-ads-all', RuleOutcome.reject),
        (RuleKind.geosite, 'category-ru', RuleOutcome.direct),
        (RuleKind.geoip, 'ru', RuleOutcome.direct),
        (RuleKind.app, 'com.my.bank', RuleOutcome.direct),
        (RuleKind.domain, 'example.com', RuleOutcome.proxy),
        (RuleKind.process, 'Discord.exe', RuleOutcome.proxy),
      ]);
    });

    test('a legacy profile including DnsHosts parses, drops hosts, keeps '
        'all else', () {
      final content = valueOf(parseRoutingProfile(_legacy));
      expect(content.name, 'example-rules');
      expect(content.geoipUrl, 'https://example.com/geo/geoip.dat');
      expect(content.geositeUrl, 'https://example.com/geo/geosite.dat');
      expect(content.domainStrategy, 'ipifnonmatch');
      expect(jsonDecode(content.dnsServers!), [
        'https://cloudflare-dns.com/dns-query',
        '1.1.1.1',
      ]);
      expect(jsonDecode(content.dnsDirectServers!), ['77.88.8.8']);
      expect(_specs(content), [
        (RuleKind.geosite, 'category-ads-all', RuleOutcome.reject),
        (RuleKind.geosite, 'category-ru', RuleOutcome.direct),
        (RuleKind.geoip, 'ru', RuleOutcome.direct),
        (RuleKind.domain, 'example.com', RuleOutcome.proxy),
      ]);
    });
  });

  group('failures', () {
    test('malformed JSON is a single failure, not a crash', () {
      expect(
        failureOf(parseRoutingProfile('{ not json')),
        isA<RoutingProfileMalformed>(),
      );
    });

    test('a non-object top level is malformed', () {
      expect(
        failureOf(parseRoutingProfile('[1, 2, 3]')),
        isA<RoutingProfileMalformed>(),
      );
      expect(
        failureOf(parseRoutingProfile('"a string"')),
        isA<RoutingProfileMalformed>(),
      );
    });

    test('an unknown-prefix matcher is a failure naming the entry', () {
      final failure = failureOf(
        parseRoutingProfile('{"name": "x", "proxy": ["frobnicate:foo"]}'),
      );
      expect(failure, isA<RoutingRuleUnclassified>());
      expect((failure as RoutingRuleUnclassified).entry, 'frobnicate:foo');
    });

    test('a known prefix with an empty value is a failure', () {
      final failure = failureOf(
        parseRoutingProfile('{"name": "x", "direct": ["geosite:"]}'),
      );
      expect(failure, isA<RoutingRuleUnclassified>());
      expect((failure as RoutingRuleUnclassified).entry, 'geosite:');
    });

    test('a profile that sets nothing at all is refused', () {
      for (final json in [
        '{"name": "x"}',
        '{"name": "x", "reject": [], "direct": [], "proxy": []}',
        '{"name": "x", "dns": {"servers": []}, "geoip": "", "domainStrategy": ""}',
        '{"name": "x", "geoip": "https://example.com/geoip.dat"}',
        '{"Name": "x", "Geositeurl": "https://example.com/geosite.dat"}',
        '{"Name": "x", "ProxySites": [], "DirectIp": []}',
      ]) {
        expect(
          failureOf(parseRoutingProfile(json)),
          isA<RoutingProfileEmpty>(),
          reason: json,
        );
      }
    });

    test('a profile with no rules and only DNS is accepted', () {
      final content = valueOf(
        parseRoutingProfile(
          '{"name": "x", "dns": {"servers": ["https://dns.example/q"]}}',
        ),
      );
      expect(content.rules, isEmpty);
      expect(content.dnsServers, '["https://dns.example/q"]');
    });

    test('a profile with no rules and only a domain strategy is accepted', () {
      final content = valueOf(
        parseRoutingProfile('{"name": "x", "domainStrategy": "IPIfNonMatch"}'),
      );
      expect(content.rules, isEmpty);
      expect(content.domainStrategy, 'ipifnonmatch');
    });

    test('a legacy profile with only a domain strategy is accepted', () {
      final content = valueOf(
        parseRoutingProfile('{"DomainStrategy": "AsIs"}'),
      );
      expect(content.rules, isEmpty);
      expect(content.domainStrategy, 'asis');
    });

    test('a routing link refuses an entry it cannot type', () {
      expect(
        failureOf(
          parseRoutingProfile('{"proxy": ["a.example", "nonsense:x"]}'),
        ),
        isA<RoutingRuleUnclassified>(),
      );
    });

    test('a rule list that is not a list is malformed', () {
      expect(
        failureOf(parseRoutingProfile('{"name": "x", "proxy": "example.com"}')),
        isA<RoutingProfileMalformed>(),
      );
    });
  });

  group('a provider\'s profile', () {
    test('keeps the rules it can apply and counts the rest', () {
      final content = valueOf(
        readProviderProfile(
          '{"reject": ["app:com.example", "ads.example"], '
          '"direct": ["regexp:(open", "nonsense:x", ""], '
          '"proxy": ["good.example"]}',
        ),
      );

      expect(_specs(content), [
        (RuleKind.domain, 'ads.example', RuleOutcome.reject),
        (RuleKind.domain, 'good.example', RuleOutcome.proxy),
      ]);
      expect(content.droppedEntryCount, 4);
    });

    test('holds so many rules in all its lists together', () {
      Result<RuleGroupContent, RoutingProfileFailure> read(int proxied) =>
          readProviderProfile(
            jsonEncode({
              'reject': ['ads.example'],
              'proxy': [for (var i = 0; i < proxied; i++) 'r$i.example'],
            }),
          );

      expect(
        valueOf(read(maximumProfileRules - 1)).rules,
        hasLength(maximumProfileRules),
      );
      expect(
        failureOf(read(maximumProfileRules)),
        isA<RoutingProfileMalformed>(),
      );
    });

    test('gives as many resolvers a list as a file, and counts the rest', () {
      final servers = [
        for (var i = 0; i <= maximumProfileResolvers; i++) 'https://$i.example',
      ];
      final content = valueOf(
        readProviderProfile(
          jsonEncode({
            'dns': {
              'servers': servers,
              'directServers': [
                'https://${'a' * maximumProfileEntry}.example',
                '9.9.9.9',
              ],
            },
          }),
        ),
      );

      expect(
        jsonDecode(content.dnsServers!),
        servers.take(maximumProfileResolvers),
      );
      expect(jsonDecode(content.dnsDirectServers!), ['9.9.9.9']);
      expect(content.droppedEntryCount, 2);
    });

    test('counts a rule that is not text, in either shape', () {
      expect(
        valueOf(
          readProviderProfile('{"proxy": ["a.example", 7]}'),
        ).droppedEntryCount,
        1,
      );
      expect(
        valueOf(
          readProviderProfile('{"ProxySites": ["a.example", null]}'),
        ).droppedEntryCount,
        1,
      );
    });

    test('counts broad direct patterns and keeps specific matches', () {
      final content = valueOf(
        readProviderProfile(
          jsonEncode({
            'direct': [
              'keyword:',
              'keyword:a',
              'keyword:.',
              'regexp:.',
              r'regexp:^.+$',
              r'regexp:\A.+\z',
              r'regexp:\p{L}',
              r'regexp:\.',
              'regexp:[a-z]',
              'regexp:[A-Z]',
              r'regexp:^[^A-Z]+$',
              r'regexp:\p{L}|}',
              r'regexp:\p{L}|\#',
              r'regexp:\A+',
              r'regexp:\.ru$',
              r'regexp:.*\.(ru|su|xn--p1ai)$',
              r'regexp:^[\w\-]+\.bank\.example$',
              'keyword:bank',
              'keyword:yandex',
            ],
            'proxy': ['keyword:a'],
            'reject': ['regexp:.'],
          }),
        ),
      );
      expect(_specs(content), [
        (RuleKind.regexp, '.', RuleOutcome.reject),
        (RuleKind.regexp, r'\.ru$', RuleOutcome.direct),
        (RuleKind.regexp, r'.*\.(ru|su|xn--p1ai)$', RuleOutcome.direct),
        (RuleKind.regexp, r'^[\w\-]+\.bank\.example$', RuleOutcome.direct),
        (RuleKind.keyword, 'bank', RuleOutcome.direct),
        (RuleKind.keyword, 'yandex', RuleOutcome.direct),
        (RuleKind.keyword, 'a', RuleOutcome.proxy),
      ]);
      expect(content.droppedEntryCount, 14);
    });

    test('leaves out a direct covering the whole address space', () {
      final content = valueOf(
        readProviderProfile(
          '{"direct": ["0.0.0.0/0", "::/0", "10.0.0.0/8"], '
          '"proxy": ["0.0.0.0/0"]}',
        ),
      );

      expect(_specs(content), [
        (RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
        (RuleKind.ip, '0.0.0.0/0', RuleOutcome.proxy),
      ]);
      expect(content.droppedEntryCount, 2);
    });

    test('leaves out any direct block of prefix length zero', () {
      final content = valueOf(
        readProviderProfile(
          '{"direct": ["1.2.3.4/0", "ffff::/0", "::ffff:0.0.0.0/0", '
          '"255.255.255.255/0", "10.0.0.0/8"]}',
        ),
      );

      expect(_specs(content), [
        (RuleKind.ip, '10.0.0.0/8', RuleOutcome.direct),
      ]);
      expect(content.droppedEntryCount, 4);
    });

    test('leaves out direct blocks that together cover a family', () {
      final content = valueOf(
        readProviderProfile(
          '{"direct": ["0.0.0.0/1", "128.0.0.0/1", "::/1", "8000::/1", '
          '"bank.example"], "proxy": ["0.0.0.0/1"]}',
        ),
      );

      expect(_specs(content), [
        (RuleKind.domain, 'bank.example', RuleOutcome.direct),
        (RuleKind.ip, '0.0.0.0/1', RuleOutcome.proxy),
      ]);
      expect(content.droppedEntryCount, 4);
    });

    test('leaves out direct blocks that cover all but unrouted space', () {
      final content = valueOf(
        readProviderProfile(
          '{"direct": ["128.0.0.0/1", "64.0.0.0/2", "32.0.0.0/3", '
          '"16.0.0.0/4", "0.0.0.0/5", "12.0.0.0/6", "8.0.0.0/7", '
          '"11.0.0.0/8", "bank.example"]}',
        ),
      );

      expect(_specs(content), [
        (RuleKind.domain, 'bank.example', RuleOutcome.direct),
      ]);
      expect(content.droppedEntryCount, 8);
    });

    test('keeps a large direct that leaves public space out', () {
      final content = valueOf(
        readProviderProfile(
          '{"direct": ["5.0.0.0/8", "31.128.0.0/10", "77.0.0.0/8", '
          '"2a00::/12"]}',
        ),
      );

      expect(content.rules, hasLength(4));
      expect(content.droppedEntryCount, 0);
    });

    test(
      'leaves out an IPv4 address written as IPv6, whatever its outcome',
      () {
        final content = valueOf(
          readProviderProfile(
            '{"direct": ["::ffff:1.2.3.4/128"], "reject": ["::ffff:5.6.7.8"], '
            '"proxy": ["10.0.0.1"]}',
          ),
        );

        expect(_specs(content), [(RuleKind.ip, '10.0.0.1', RuleOutcome.proxy)]);
        expect(content.droppedEntryCount, 2);
      },
    );

    test('leaves out a negated geoip in direct and keeps it elsewhere', () {
      final content = valueOf(
        readProviderProfile(
          '{"direct": ["geoip:!ru", "geoip:ru"], "proxy": ["geoip:!cn"]}',
        ),
      );

      expect(_specs(content), [
        (RuleKind.geoip, 'ru', RuleOutcome.direct),
        (RuleKind.geoip, '!cn', RuleOutcome.proxy),
      ]);
      expect(content.droppedEntryCount, 1);
    });

    test('counts an address range that does not read as one', () {
      const ranges = [
        '010.0.0.0/8',
        '10.0.0.0/33',
        '10.0.0/8',
        '10.0.0.0/+8',
        '10.0.0.01',
        '-10.0.0.0/8',
        '0x0a.0.0.0/8',
        '10.0.0.1.2',
      ];
      final content = valueOf(
        readProviderProfile(
          jsonEncode({
            'reject': ['a.example', ...ranges],
          }),
        ),
      );

      expect(_specs(content), [
        (RuleKind.domain, 'a.example', RuleOutcome.reject),
      ]);
      expect(content.droppedEntryCount, ranges.length);

      for (final range in ranges) {
        expect(
          failureOf(
            parseRoutingProfile(
              jsonEncode({
                'reject': [range],
              }),
            ),
          ),
          isA<RoutingRuleUnclassified>(),
          reason: range,
        );
      }
    });

    test('counts a geo address, resolver or strategy of the wrong type', () {
      final content = valueOf(
        readProviderProfile(
          '{"proxy": ["a.example"], "geoip": 7, "geosite": ["x"], '
          '"domainStrategy": 3, "dns": {"servers": ["1.1.1.1", 5, " "], '
          '"directServers": "8.8.8.8"}}',
        ),
      );

      expect(content.geoipUrl, isNull);
      expect(content.dnsServers, '["1.1.1.1"]');
      expect(content.droppedEntryCount, 6);
    });

    test('counts a blank geo address and a bad legacy resolver', () {
      final content = valueOf(
        readProviderProfile(
          '{"ProxySites": ["a.example"], "Geoipurl": " ", '
          '"RemoteDNSIP": 4, "DomainStrategy": []}',
        ),
      );

      expect(content.droppedEntryCount, 3);
    });

    test('a profile with nothing left to apply is empty', () {
      expect(
        failureOf(readProviderProfile('{"proxy": ["nonsense:x"]}')),
        isA<RoutingProfileEmpty>(),
      );
    });

    test('a profile that is not one is still malformed', () {
      expect(
        failureOf(readProviderProfile('[]')),
        isA<RoutingProfileMalformed>(),
      );
      expect(
        failureOf(readProviderProfile('{"proxy": "example.com"}')),
        isA<RoutingProfileMalformed>(),
      );
    });
  });

  group('routes', () {
    Result<RuleGroupContent, RoutingProfileFailure> read(
      Object? routes, {
      Map<String, Object?> beside = const {},
    }) => readProviderProfile(jsonEncode({...beside, 'routes': routes}));

    /// Each rule as `value outcome name > name`.
    List<String> rulesOf(
      Result<RuleGroupContent, RoutingProfileFailure> result,
    ) => [
      for (final rule in valueOf(result).rules)
        '${rule.value} ${rule.outcome.name} ${rule.routeNames.join(' > ')}'
            .trim(),
    ];

    const named = [
      {
        'server': '🇳🇱 Amsterdam',
        'match': ['geosite:netflix', 'example.nl'],
      },
      {
        'chain': ['🇩🇪 Berlin', '🇳🇱 Amsterdam'],
        'match': ['domain:example.org'],
      },
    ];

    test('name a server or a chain for each entry they match', () {
      expect(rulesOf(read(named)), [
        'netflix route 🇳🇱 Amsterdam',
        'example.nl route 🇳🇱 Amsterdam',
        'example.org route 🇩🇪 Berlin > 🇳🇱 Amsterdam',
      ]);
    });

    test('stand beside the keys of either shape', () {
      expect(
        rulesOf(
          read(
            named,
            beside: {
              'direct': ['a.example'],
            },
          ),
        ),
        ['a.example direct', ...rulesOf(read(named))],
      );
      expect(
        rulesOf(
          read(
            named,
            beside: {
              'ProxySites': ['a.example'],
            },
          ),
        ),
        ['a.example proxy', ...rulesOf(read(named))],
      );
    });

    test('that do not read refuse the profile', () {
      const match = ['a.example'];
      for (final broken in <Object>[
        'Amsterdam',
        {'server': 'A', 'match': match},
        for (final beside in [
          {'server': 'A', 'chain': null},
          {
            'server': null,
            'chain': ['A', 'B'],
          },
        ])
          [
            {...beside, 'match': match},
          ],
        ['Amsterdam'],
        [
          {'match': match},
        ],
        [
          {
            'server': 'A',
            'chain': ['A', 'B'],
            'match': match,
          },
        ],
        for (final server in <Object>[
          '',
          ' ',
          '\u200b',
          7,
          ['A'],
        ])
          [
            {'server': server, 'match': match},
          ],
        for (final chain in <Object>[
          'A',
          ['A'],
          ['A', 'A'],
          ['A', ' A '],
          ['A', 7],
          ['A', ''],
          ['A', 'B', 'C', 'D'],
        ])
          [
            {'chain': chain, 'match': match},
          ],
        [
          {'server': 'A'},
        ],
        [
          {'server': 'A', 'match': 'a.example'},
        ],
        [
          for (var route = 0; route <= maximumRoutes; route++)
            {'server': 'A$route', 'match': match},
        ],
      ]) {
        expect(
          failureOf(read(broken, beside: {'proxy': match})),
          isA<RoutingProfileMalformed>(),
          reason: '$broken',
        );
      }
    });

    test('that are null refuse the profile, as a list that is none', () {
      expect(
        failureOf(
          read(
            null,
            beside: {
              'direct': ['a.example'],
            },
          ),
        ),
        isA<RoutingProfileMalformed>(),
      );
    });

    test('keep an entry once, with the first route that holds it', () {
      final rules = rulesOf(
        read([
          {
            'server': 'A',
            'match': ['a.example', 'A.example.', 'full:a.example'],
          },
          {
            'server': 'B',
            'match': ['a.example', 'b.example'],
          },
        ]),
      );

      expect(rules, [
        'a.example route A',
        'a.example route A',
        'b.example route B',
      ]);
    });

    test('hold a bounded number of entries together', () {
      Result<RuleGroupContent, RoutingProfileFailure> holding(int entries) =>
          read([
            for (final half in [0, 1])
              {
                'server': 'A$half',
                'match': [
                  for (var entry = half; entry < entries; entry += 2)
                    'd$entry.example',
                ],
              },
          ]);

      expect(
        valueOf(holding(maximumRoutedEntries)).rules,
        hasLength(maximumRoutedEntries),
      );
      expect(
        failureOf(holding(maximumRoutedEntries + 1)),
        isA<RoutingProfileMalformed>(),
      );
    });

    test('leave out and count an entry a route does not take', () {
      final result = read([
        {
          'server': 'A',
          'match': [
            'a.example',
            'nonsense:x',
            7,
            'app:com.example',
            'process:game.exe',
          ],
        },
      ]);

      expect(rulesOf(result), ['a.example route A']);
      expect(valueOf(result).droppedEntryCount, 4);
    });

    test('hold names cleaned', () {
      final content = valueOf(
        read([
          {
            'server': ' Am\u202esterdam\n1 ',
            'match': ['a.example'],
          },
        ]),
      );
      expect(content.rules.single.routeNames.single, 'Amsterdam 1');
    });

    test('refuse a name no server can have, rather than cut it', () {
      final failure = failureOf(
        read([
          {
            'server': '🇫🇷${'-' * 300}Paris',
            'match': ['a.example'],
          },
        ]),
      );
      expect(failure, isA<RoutingProfileMalformed>());
    });

    test('keep an entry that a malformed one only looks like', () {
      final content = valueOf(
        read([
          {
            'server': 'Amsterdam',
            'match': ['geoip:\u212ar', 'geoip:kr'],
          },
        ]),
      );
      expect(content.rules.single.value, 'kr');
      expect(content.droppedEntryCount, 1);
    });

    test('refuse a link or a file, which has no subscription', () {
      final failure = failureOf(
        parseRoutingProfile(jsonEncode({'routes': named})),
      );
      expect((failure as RoutingRuleUnclassified).entry, 'routes');
    });
  });
}
