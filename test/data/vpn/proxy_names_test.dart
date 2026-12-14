// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/vpn/session_records.dart';

typedef _Link = ({String name, String rawLink});

_Link _link(String rawLink, {String name = 'stored name'}) => (
  name: name,
  rawLink: rawLink,
);

String _vmessJson(String ps) =>
    'vmess://${base64.encode(utf8.encode(jsonEncode({'v': '2', 'ps': ps, 'add': 'vm.example.com', 'port': '443', 'id': '11111111-2222-3333-4444-555555555555'})))}';

void main() {
  group('mihomoProxyNames', () {
    test('reads the remark as the core does: decoded, commas and plus out', () {
      final names = mihomoProxyNames([
        _link(
          'vless://u@h.example.com:443#%F0%9F%87%A9%F0%9F%87%AA+Frankfurt,%20Premium',
        ),
      ]);
      expect(names, contains('🇩🇪 Frankfurt  Premium'));
    });

    test('keeps the raw remark and the stored name too', () {
      final names = mihomoProxyNames([
        _link('vless://u@h.example.com:443#Raw%20Remark', name: 'Shown name'),
      ]);
      expect(names, containsAll(['Raw Remark', 'Raw%20Remark', 'Shown name']));
    });

    test('names a duplicate the way the core does, with a counter', () {
      final names = mihomoProxyNames([
        _link('vless://u@a.example.com:443#Twin'),
        _link('vless://u@b.example.com:443#Twin'),
        _link('vless://u@c.example.com:443#Twin'),
      ]);
      expect(names, containsAll(['Twin', 'Twin (2)', 'Twin (3)']));
    });

    test('a link with no remark adds nothing but the stored name', () {
      final names = mihomoProxyNames([
        _link('vless://u@h.example.com:443', name: 'h.example.com'),
      ]);
      expect(names, {'h.example.com'});
    });
    test('a remark that is not valid percent-encoding is used as written', () {
      for (final remark in [
        '%E0%A4%A',
        '%zz',
        '%',
        '%FF',
        'a%2',
        '%E0%A4%25A',
      ]) {
        final names = mihomoProxyNames([
          _link('vless://u@h.example.com:443#$remark', name: 'stored'),
        ]);
        expect(names, containsAll([remark, 'stored']), reason: remark);
      }
    });

    test('one undecodable remark keeps the other names in the set', () {
      final names = mihomoProxyNames([
        _link('vless://u@a.example.com:443#%zz'),
        _link('vless://u@b.example.com:443#Good%20Name'),
      ]);
      expect(names, contains('Good Name'));
    });
  });

  group('mihomoProxyNames, as the core reads a remark', () {
    test('never holds a reserved name: the core never uses one', () {
      final names = mihomoProxyNames([
        _link('vless://u@a.example.com:443#DIRECT', name: 'DIRECT'),
        _link('vless://u@b.example.com:443#REJECT', name: 'Other'),
      ]);
      expect(names, containsAll(['DIRECT (2)', 'REJECT (2)', 'Other']));
      expect(names, isNot(contains('DIRECT')));
      expect(names, isNot(contains('REJECT')));
    });

    test('decodes bytes that are not UTF-8 to U+FFFD, as Go does', () {
      final link = _link('vless://u@h.example.com:443#Berlin%FFNode');
      expect(mihomoProxyNames([link]), contains('Berlin\u{FFFD}Node'));
      expect(mihomoPoolNames([link]), {'Berlin\u{FFFD}Node'});
    });
  });

  group('mihomoPoolNames', () {
    test('keeps the core order when numbered remarks occupy suffixes', () {
      final remarks = [
        'Twin (2)',
        for (var index = 0; index < 800; index++) ...[
          if (index % 3 == 0) 'Twin (${index + 5})',
          if (index % 5 == 0) 'Twin (2)',
          'Twin',
        ],
      ];
      final taken = <String>{};
      final expected = <String>[];
      for (final remark in remarks) {
        var candidate = remark;
        for (var counter = 2; taken.contains(candidate); counter++) {
          candidate = '$remark ($counter)';
        }
        taken.add(candidate);
        expected.add(candidate);
      }

      final links = [
        for (final (index, remark) in remarks.indexed)
          _link(
            'vless://u@$index.example.com:443#${Uri.encodeComponent(remark)}',
          ),
      ];
      expect(mihomoPoolNames(links).toList(), expected);
    });

    test('names the pool as the core does, with a counter on a repeat', () {
      final names = mihomoPoolNames([
        _link('vless://u@a.example.com:443#Twin'),
        _link('vless://u@b.example.com:443#Twin'),
        _link('vless://u@c.example.com:443#Other'),
      ]);
      expect(names, {'Twin', 'Twin (2)', 'Other'});
    });

    test('a remark that is a reserved name is renamed, never the name', () {
      for (final reserved in [
        'DIRECT',
        'REJECT',
        'REJECT-DROP',
        'PASS',
        'PASS-RULE',
        'COMPATIBLE',
        'GLOBAL',
        'vpn',
      ]) {
        final names = mihomoPoolNames([
          _link('vless://u@h.example.com:443#$reserved'),
        ]);
        expect(names, {'$reserved (2)'}, reason: reserved);
      }
    });

    test('a link with no readable remark gets no name of its own', () {
      final names = mihomoPoolNames([
        _link('vless://u@a.example.com:443'),
        _link('vless://u@b.example.com:443#%zz'),
        _link('vless://u@c.example.com:443#Named'),
      ]);
      expect(names, {'Named'});
    });

    test('a link with no remark takes proxy-N, which a remark of that name '
        'then moves aside', () {
      final names = mihomoPoolNames([
        _link('vless://u@a.example.com:443#proxy-1'),
        _link('vless://u@b.example.com:443'),
        _link('vless://u@c.example.com:443#proxy-1'),
      ]);
      expect(names, {'proxy-1', 'proxy-1 (3)'});
    });

    test('reads a vmess JSON link by its ps, written as is', () {
      final names = mihomoPoolNames([
        _link(_vmessJson('🇩🇪 Office, Berlin+1')),
      ]);
      expect(names, {'🇩🇪 Office  Berlin+1'});
    });

    test('reads a vmess URI link by its fragment', () {
      final names = mihomoPoolNames([
        _link('vmess://uuid@h.example.com:443?type=ws#Work+Box%20One'),
      ]);
      expect(names, {'Work Box One'});
    });
  });

  group('mihomoProxyNames for vmess', () {
    test('a link that cannot be read names nothing and throws nothing', () {
      for (final broken in [
        'vmess://',
        'vmess://%%%',
        'vmess://@#%zz',
        'vmess://e30=',
        'vmess://uuid@h:99999999999?x=%#%E0%A4%A',
        'VMESS://not base64 at all',
      ]) {
        expect(
          () => mihomoProxyNames([_link(broken)]),
          returnsNormally,
          reason: broken,
        );
        expect(
          () => mihomoPoolNames([_link(broken)]),
          returnsNormally,
          reason: broken,
        );
      }
    });

    test('a JSON link is named by its ps, flag and all', () {
      final names = mihomoProxyNames([
        _link(_vmessJson('🇩🇪 Office, Berlin'), name: 'Renamed'),
      ]);
      expect(names, containsAll(['🇩🇪 Office  Berlin', 'Renamed']));
    });
  });
}
