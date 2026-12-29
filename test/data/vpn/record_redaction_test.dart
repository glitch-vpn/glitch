// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/repositories/proxy_settings.dart'
    show ProxyCredentials;
import 'package:glitch/data/sources/link_parser.dart' show awgLinkFor;
import 'package:glitch/data/vpn/record_redaction.dart';
import 'package:glitch/data/vpn/server_names.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_logs_channel.dart';

final _redactor = RecordRedactor(
  serverHosts: {'node1.vpn-example.net', '198.51.100.7'},
  subscriptionHosts: {'sub.provider-example.org'},
  proxyNames: {'🇩🇪 Frankfurt Premium', 'DE [Premium] #1', 'Direct', 's5'},
  poolProxyNames: {'🇩🇪 Frankfurt Premium', 'DE [Premium] #1', 'Direct', 's5'},
);

/// Stored remarks of servers the live session does not use.
final _storedOnly = RecordRedactor(
  serverHosts: {},
  subscriptionHosts: {},
  proxyNames: {'DIRECT', 'REJECT', 'rt-s5', 'Stored Node'},
  poolProxyNames: {},
);

VpnLog _line(String message, {String component = 'core'}) => VpnLog(
  at: DateTime.utc(2026, 11, 11, 10, 20, 30),
  level: VpnLogLevel.info,
  component: component,
  message: message,
);

String _message(String raw) => _redactor.log(_line(raw)).message.value;

VpnConnEvent _connection({
  String engine = 'xray',
  String src = '192.0.2.44:51234',
  String host = 'example.com',
  String outbound = 'proxy',
  String rule = '',
  String status = 'accepted',
}) => VpnConnEvent(
  engine: engine,
  src: src,
  status: status,
  network: 'tcp',
  host: host,
  port: '443',
  inbound: 'tun',
  outbound: outbound,
  rule: rule,
  at: DateTime.utc(2026, 11, 11),
);

void main() {
  test('stored documents disappear with the entire escaped name', () {
    for (final scheme in ['MIHOMO', 'xray']) {
      expect(
        _message("before $scheme://W3t9XQ#O'Neil%20Berlin after"),
        'before <link> after',
      );
    }
  });
  final peers = [
    '[Interface]',
    for (var index = 0; index < 34; index++)
      '[Peer]\nEndpoint = peer$index.example.net:51820',
    '[Peer]\nEndpoint = one.test:51820\nAllowedIPs = 0.0.0.0/0',
  ].join('\n');
  for (final (kind, link, host) in [
    ('WireGuard', peers, 'peer33.example.net'),
    (
      'AmneziaWG',
      awgLinkFor(
        peers.replaceFirst('[Interface]', '[Interface]\nJc = 4'),
        name: 'Work',
      ),
      'peer33.example.net',
    ),
    (
      'TUIC',
      'tuic://u:p@one.test:443?ip=other.example.net',
      'other.example.net',
    ),
    for (final option in ['host', 'obfs-host'])
      (
        'Shadowsocks $option',
        'ss://YWVzLTI1Ni1nY206cHc=@one.test:443?plugin=obfs-local%3B$option%3Dmask.example.net',
        'mask.example.net',
      ),
  ]) {
    test('a shared log masks the $kind endpoint', () {
      final names = ServerHostsAndPaths()..add(host: 'one.test', rawLink: link);
      final redactor = RecordRedactor(
        serverHosts: names.hosts,
        subscriptionHosts: {},
        proxyNames: {},
        poolProxyNames: {},
      );
      expect(
        redactor.log(_line('resolve $host')).message.value,
        'resolve <server>',
      );
    });
  }

  test('a stored mieru profile masks every endpoint in shared logs', () {
    final names =
        ServerHostsAndPaths()..add(
          host: 'one.example.com',
          rawLink:
              'mieru://CkQKA09uZRILCgVhbGljZRICcHcaFxIPb25lLmV4YW1wbGUuY29tGgQINRACGhcSD3R3by5leGFtcGxlLmNvbRoECDUQAhIDT25lIAU=',
        );
    final redactor = RecordRedactor(
      serverHosts: names.hosts,
      subscriptionHosts: {},
      proxyNames: {},
      poolProxyNames: {},
    );
    final text =
        redactor
            .log(_line('dial one.example.com:53 then two.example.com:53'))
            .message
            .value;
    expect(text, isNot(contains('example.com')));
    expect(text, contains('then'));
  });

  group('report log lines', () {
    const keep = {'check.example.net', 'node9.vpn-example.net'};
    String reported(String raw, {String component = 'core'}) =>
        _redactor
            .reportLog(_line(raw, component: component), keepHosts: keep)
            .message
            .value;

    test('an xray line masks the hosts other apps visited', () {
      final out = reported(
        'from 203.0.*.*:51234 accepted tcp:bank.foreign-example.com:443 [tun >> proxy]',
      );
      expect(out, isNot(contains('foreign-example')));
      expect(out, contains('tcp:<host>:443'));
    });

    test('an xray DNS and detour line masks the host', () {
      expect(
        reported('app/dns: domain mail.foreign-example.org will use DNS'),
        'app/dns: domain <host> will use DNS',
      );
      expect(
        reported('taking detour [proxy] for [tcp:cdn.foreign-example.org:443]'),
        'taking detour [proxy] for [tcp:<host>:443]',
      );
    });

    test('a mihomo line masks both the destination and the matched domain', () {
      final out = reported(
        '[TCP] 192.0.2.44:51234(app.exe) --> www.foreign-example.com:443 '
        'match DomainSuffix(foreign-example.com) using PROXY',
      );
      expect(out, isNot(contains('foreign-example')));
      expect(out, contains('<host>:443'));
    });

    test('the hosts the run asked for stay, in any case', () {
      expect(
        reported('dial tcp:Check.Example.NET:443 and node9.vpn-example.net'),
        'dial tcp:Check.Example.NET:443 and node9.vpn-example.net',
      );
    });

    test('file names, component paths and versions are not hosts', () {
      const line =
          'app/dns: loaded geoip.dat geosite.dat country.mmdb from '
          'proxy/vless, xray 25.10.15';
      expect(reported(line), line);
    });

    test('the component is masked too', () {
      final out =
          _redactor
              .reportLog(
                _line('x', component: 'dial.foreign-example.com'),
                keepHosts: keep,
              )
              .component
              .value;
      expect(out, '<host>');
    });
  });

  group('log lines', () {
    test('an xray line has its half-masked addresses and ids removed', () {
      final out = _message(
        'from 203.0.*.*:51234 accepted tcp:node1.vpn-example.net:443 '
        '[tun >> proxy] email: 11111111-2222-3333-4444-555555555555',
      );
      expect(out, isNot(contains('203.0')));
      expect(out, isNot(contains('node1.vpn-example.net')));
      expect(out, isNot(contains('11111111')));
      expect(out, contains('<server>:443'));
      expect(out, contains('[tun >> proxy]'));
    });

    test('a mihomo line has its addresses masked and its leaf name cut', () {
      final out = _message(
        '[TCP] 192.0.2.44:51234(app.exe) --> www.example.com:443 '
        'match Domain(example.com) using PROXY[Frankfurt node 3]',
      );
      expect(out, isNot(contains('192.0.2.44')));
      expect(out, isNot(contains('Frankfurt')));
      expect(out, contains('www.example.com:443'));
      expect(out, contains('match Domain(example.com) using PROXY'));
    });

    test('an AWG line has its unmasked endpoint and IPv6 masked', () {
      final out = _message(
        'peer(abcd…wxyz) - Received handshake response from '
        '198.51.100.7:51820 and [2001:db8:1::5]:51820, '
        'key=dGVzdGtleXRlc3RrZXl0ZXN0a2V5dGVzdGtleTEyMw==',
      );
      expect(out, isNot(contains('198.51.100.7')));
      expect(out, isNot(contains('2001:db8')));
      expect(out, isNot(contains('dGVzdGtl')));
      expect(out, contains('<server>:51820'));
      expect(out, contains('<ip>'));
    });

    test('a time of day is not an address', () {
      expect(_message('at 10:20:30 started'), 'at 10:20:30 started');
    });

    test('a URL keeps only its scheme, host and port', () {
      final out = _message(
        'fetch https://user:pw@api.example.org:8443/path/secret?token=abc#frag '
        'and vless://11111111-2222-3333-4444-555555555555@node1.vpn-example.net:443'
        '?pbk=AAAA&sid=1234#My%20Server failed',
      );
      expect(out, contains('https://api.example.org:8443 and'));
      expect(out, contains('and <link> failed'));
      for (final leaked in ['user', 'pw', 'secret', 'abc', 'frag', 'pbk']) {
        expect(out, isNot(contains(leaked)));
      }
    });

    test('a subscription host is a server', () {
      expect(
        _message('GET sub.provider-example.org failed'),
        'GET <server> failed',
      );
      expect(
        _message('GET SUB.PROVIDER-EXAMPLE.ORG failed'),
        'GET <server> failed',
      );
    });

    test('keys, passwords and long tokens are removed', () {
      final out = _message(
        'private_key: aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa '
        'password=hunter2 Authorization: Bearer abc.def '
        'blob 0123456789abcdef0123456789abcdef0123',
      );
      expect(out, isNot(contains('aaaaaa')));
      expect(out, isNot(contains('hunter2')));
      expect(out, isNot(contains('abc.def')));
      expect(out, isNot(contains('0123456789abcdef')));
    });
  });

  group('second-layer masking', () {
    test('an IPv6 address after a colon or a hex letter is masked', () {
      final out = _message(
        'dial tcp:2001:db8::1 and addr2001:db8:0:0:0:0:0:5 and fe80::1:',
      );
      expect(out, isNot(contains('2001')));
      expect(out, isNot(contains('fe80')));
      expect(out, contains('tcp:<ip>'));
    });

    test('userinfo ends at the last at-sign before the path', () {
      final out = _message('GET https://user:p@w@api.example.org:8443/x ok');
      expect(out, 'GET https://api.example.org:8443 ok');
    });

    test('a share link is dropped whole', () {
      for (final link in [
        'ss://YWJjOnBhc3M@203.0.113.9:8388#name',
        'vless://u@h.example.com:443?x=1#name',
        'vmess://eyJhZGQiOiJ4In0=',
        'trojan://pw@h.example.com:443',
        'hysteria2://pw@h.example.com:443',
        'hy2://pw@h.example.com:443,8000-8010?mport=9000#private',
        'hysteria://h.example.com:443?auth=private',
        'mieru://shortopaque#private',
        'mierus://alice:pw@h.example.com?profile=private&port=443&protocol=TCP',
        'masque://token@h.example.com:443',
        'tuic://u:p@h.example.com:443',
        'anytls://pw@h.example.com:443',
        'awg://abc',
        'vpn://abc#private',
        'amneziawg://abc#private',
        'wireguard://abc',
      ]) {
        expect(_message('bad link $link end'), 'bad link <link> end');
      }
    });

    test('quoted secret values and bearer headers are masked', () {
      final out = _message(
        '{"password": "hunter two", \'token\': \'abc def\'} auth: Bearer xyz '
        'Authorization: Basic dXNlcjpwdw',
      );
      for (final leaked in ['hunter', 'abc def', 'xyz', 'dXNlcjpwdw']) {
        expect(out, isNot(contains(leaked)));
      }
      expect(out, contains('"password": <redacted>'));
    });

    test('a server name inside a link does not keep the rest of it', () {
      final redactor = RecordRedactor(
        serverHosts: {},
        subscriptionHosts: {},
        proxyNames: {'DE', '443', 'vless', 'News https://news.example.org/a'},
        poolProxyNames: {},
      );
      String message(String raw) => redactor.log(_line(raw)).message.value;

      expect(
        message('GET https://sub.example.org/DE/made-up-path ok'),
        'GET https://sub.example.org ok',
      );
      expect(
        message('bad trojan://pw@h.example.org:443?sid=ab end'),
        'bad <link> end',
      );
      expect(
        message('bad vless://id@h.example.org:80?sid=ab end'),
        'bad <link> end',
      );
      expect(
        message('dial News https://news.example.org/a now'),
        'dial <proxy> now',
      );
    });

    test('a server name that spells a part of a link leaves none of it', () {
      for (final name in [
        'https://sub.example.org',
        'https:',
        '//sub.example.org',
        'org/made',
      ]) {
        final redactor = RecordRedactor(
          serverHosts: {},
          subscriptionHosts: {},
          proxyNames: {name},
          poolProxyNames: {},
        );
        final out =
            redactor
                .log(_line('GET https://sub.example.org/made/up-path?a=b ok'))
                .message
                .value;
        for (final leaked in ['up-path', 'a=b']) {
          expect(out, isNot(contains(leaked)), reason: name);
        }
        expect(out, allOf(startsWith('GET '), endsWith(' ok')), reason: name);
      }
    });

    test('an at-sign after the first slash, ? or # keeps no host', () {
      for (final link in [
        'https://a.example.org/x?user=ada@made-up',
        'https://ada:p?w@a.example.org/x',
        'https://ada:p/w@a.example.org:8443/x',
        'https://a.example.org/users/ada@made-up/feed',
        'https://a.example.org/@ada/feed',
        'https://ada:pw@a.example.org/@made-up',
        'https://a.example.org#ada@made-up',
      ]) {
        expect(_message('GET $link ok'), 'GET https://<host> ok', reason: link);
      }
    });

    test('a leaf that is a link goes with its brackets', () {
      expect(
        _message('match using GROUP[https://a.example.org/x] ok'),
        'match using GROUP ok',
      );
    });

    test('a secret in escaped JSON is masked', () {
      final out = _message(r'body {\"password\":\"hunter two\",\"port\":1}');
      expect(out, isNot(contains('hunter')));
      expect(out, isNot(contains('two')));
      expect(out, contains('port'));
    });

    test('a secret cut off before its closing quote goes to the end', () {
      for (final (line, masked) in [
        (r'body {\"password\":\"hunter two', r'body {\"password\":<redacted>'),
        (r'body {\"password\":\"hunter\', r'body {\"password\":<redacted>'),
        ('body {"password":"hunter, two', 'body {"password":<redacted>'),
        ("token: 'hunter two", 'token: <redacted>'),
        (
          r'{"body":"{\"password\":\"hunter two","port":1}',
          r'{"body":"{\"password\":<redacted>,"port":1}',
        ),
      ]) {
        expect(_message(line), masked);
      }
    });

    test('a secret with an escaped quote inside goes whole', () {
      for (final (line, masked) in [
        (
          r'{"password":"ab\"cd, ef","port":1}',
          '{"password":<redacted>,"port":1}',
        ),
        (
          r'{\"password\":\"ab\\\"cd, ef\",\"port\":1}',
          r'{\"password\":<redacted>,\"port\":1}',
        ),
        (r"'token': 'ab\'cd ef', 'port': 1", "'token': <redacted>, 'port': 1"),
        (
          r'{"password":"see https://a.example.org/x\" ab","port":1}',
          '{"password":<redacted>,"port":1}',
        ),
      ]) {
        expect(_message(line), masked);
      }
    });

    test('the account name in a path is masked', () {
      for (final (path, masked) in [
        (
          r'no geo file in C:\Users\Ada Example\AppData\Local\geo',
          r'no geo file in C:\Users\<user>\AppData\Local\geo',
        ),
        (
          r'open "C:\\Users\\ada\\AppData\\geo": denied',
          r'open "C:\\Users\\<user>\\AppData\\geo": denied',
        ),
        (
          'GET https://a.example.org/users/ada/made-up',
          'GET https://a.example.org',
        ),
        ('stat C:/Users/ada/geo.dat', 'stat C:/Users/<user>/geo.dat'),
        (r'stat c:\users\ada: denied', r'stat c:\users\<user>: denied'),
        (r'no folder C:\Users\Ada Example', r'no folder C:\Users\<user>'),
      ]) {
        expect(_message(path), masked);
      }
      final shared = _redactor.connection(
        _connection(rule: r'ProcessPath C:\Users\ada\app.exe'),
        hideAppNames: false,
      );
      expect(shared.rule.value, r'ProcessPath C:\Users\<user>\app.exe');
    });

    test(
      'a server name that spells a part of a path leaves the account out',
      () {
        for (final name in [
          'Users',
          'Ada',
          'C',
          'Example',
          r'Users\Ada',
          r'C:\Users',
        ]) {
          final redactor = RecordRedactor(
            serverHosts: {},
            subscriptionHosts: {},
            proxyNames: {name},
            poolProxyNames: {},
          );
          final out =
              redactor
                  .log(_line(r'open C:\Users\Ada Example\AppData\geo'))
                  .message
                  .value;
          expect(out, isNot(contains('Ada')), reason: name);
          expect(out, isNot(contains('Example')), reason: name);
          expect(out, endsWith(r'\AppData\geo'), reason: name);
        }
      },
    );

    test('the app behind a connection is masked in logs and rules', () {
      final out = _message(
        '[TCP] 192.0.2.44:51234(com.android.chrome) --> a.example.com:443 '
        'match ProcessName(chrome.exe) process: firefox',
      );
      expect(out, isNot(contains('chrome')));
      expect(out, isNot(contains('firefox')));
      final shared = _redactor.connection(
        _connection(engine: 'mihomo', rule: 'ProcessName(chrome.exe)'),
      );
      expect(shared.rule.value, 'ProcessName(<app>)');
    });

    test('every spelling of a process rule is masked', () {
      for (final (rule, masked) in [
        ('ProcessName chrome.exe', 'ProcessName <app>'),
        ('ProcessPath C:/Apps/chrome.exe', 'ProcessPath <app>'),
        ('PackageName com.android.chrome', 'PackageName <app>'),
        ('ProcessNameRegex(.*chrome.*)', 'ProcessNameRegex(<app>)'),
        (r'ProcessPathRegex(^/opt/(a|b)/x$)', 'ProcessPathRegex(<app>)'),
        ('ProcessNameWildcard(chrome*)', 'ProcessNameWildcard(<app>)'),
        ('ProcessPathWildcard C:/Apps/*', 'ProcessPathWildcard <app>'),
        ('Uid(10234)', 'Uid(<app>)'),
        ('ProcessName/chrome.exe', 'ProcessName/<app>'),
        ('ProcessNameRegex/.*chrome.*', 'ProcessNameRegex/<app>'),
        ('PackageName/com.android.chrome', 'PackageName/<app>'),
      ]) {
        final shared = _redactor.connection(
          _connection(engine: 'mihomo', rule: rule),
        );
        expect(shared.rule.value, masked, reason: rule);
        expect(
          _message('match $rule using DIRECT'),
          'match $masked using DIRECT',
          reason: rule,
        );
      }
    });

    test('the mihomo dial warning masks the rule payload and the process', () {
      for (final (rule, payload) in [
        ('ProcessName', 'chrome.exe'),
        ('ProcessName', 'Google Chrome Helper'),
        ('ProcessPath', 'C:/Program Files/Chrome/chrome.exe'),
        ('ProcessNameRegex', r'^chrome(\.exe)?$'),
        ('ProcessPathWildcard', 'C:/Apps/*'),
        ('Uid', '10234'),
      ]) {
        final out = _message(
          '[TCP] dial vpn (match $rule/$payload) 192.0.2.44:51234(chrome.exe, '
          'uid=10234) --> a.example.com:443 error: i/o timeout',
        );
        expect(
          out,
          '[TCP] dial vpn (match $rule/<app>) <ip>:51234(<app>) '
          '--> a.example.com:443 error: i/o timeout',
          reason: '$rule/$payload',
        );
      }
    });

    test('a source with only a uid keeps no uid', () {
      expect(
        _message('[UDP] 192.0.2.44:51234(uid=10234) --> a.example.com:53'),
        '[UDP] <ip>:51234(<app>) --> a.example.com:53',
      );
    });

    test('a dial warning with no app keeps its text', () {
      expect(
        _message(
          '[TCP] dial DIRECT (match Domain/a.example.com) 192.0.2.44:51234 '
          '--> a.example.com:443 error: connect failed',
        ),
        '[TCP] dial DIRECT (match Domain/a.example.com) <ip>:51234 '
        '--> a.example.com:443 error: connect failed',
      );
      expect(
        _message('[TCP] dial DIRECT (match Match/) 192.0.2.44:51234 --> x'),
        '[TCP] dial DIRECT (match Match/) <ip>:51234 --> x',
      );
    });

    group('with app names kept', () {
      String keptMessage(String raw) =>
          _redactor.log(_line(raw), hideAppNames: false).message.value;

      test('every app form leaves as the screen shows it', () {
        for (final rule in [
          'ProcessName chrome.exe',
          'ProcessPath C:/Apps/chrome.exe',
          'PackageName com.android.chrome',
          'ProcessNameRegex(.*chrome.*)',
          r'ProcessPathRegex(^/opt/(a|b)/x$)',
          'ProcessNameWildcard(chrome*)',
          'ProcessPathWildcard C:/Apps/*',
          'Uid(10234)',
          'ProcessName/chrome.exe',
          'PackageName/com.android.chrome',
        ]) {
          final shared = _redactor.connection(
            _connection(engine: 'mihomo', rule: rule),
            hideAppNames: false,
          );
          expect(shared.rule.value, rule, reason: rule);
          expect(
            keptMessage('match $rule using DIRECT'),
            'match $rule using DIRECT',
          );
        }
      });

      test('the dial warning keeps its app and still masks the address', () {
        expect(
          keptMessage(
            '[TCP] dial vpn (match ProcessName/chrome.exe) 192.0.2.44:51234'
            '(chrome.exe, uid=10234) --> a.example.com:443 error: i/o timeout',
          ),
          '[TCP] dial vpn (match ProcessName/chrome.exe) <ip>:51234'
          '(chrome.exe, uid=10234) --> a.example.com:443 error: i/o timeout',
        );
        expect(
          keptMessage('process: firefox app_name=Mail'),
          'process: firefox app_name=Mail',
        );
      });

      test('hosts, links, keys and the share text still go through', () {
        expect(
          keptMessage(
            'match ProcessName(chrome.exe) 198.51.100.7 '
            'vless://11111111-2222-3333-4444-555555555555@h.example.net:443 '
            'password: hunter2 https://x.example.org/a?token=1',
          ),
          'match ProcessName(chrome.exe) <server> <link> '
          'password: <redacted> https://x.example.org',
        );
        final connection = _redactor.connection(
          _connection(engine: 'mihomo', rule: 'ProcessName(chrome.exe)'),
          hideAppNames: false,
        );
        expect(connection.outbound.value, 'proxy');
        expect(
          routesShareText([connection]),
          contains('[ProcessName(chrome.exe)]'),
        );
        expect(
          routesShareText([
            _redactor.connection(
              _connection(engine: 'mihomo', rule: 'ProcessName(chrome.exe)'),
            ),
          ]),
          contains('[ProcessName(<app>)]'),
        );
      });
    });

    test('a word after Process in prose is left alone', () {
      expect(_message('Process terminated'), 'Process terminated');
    });
  });

  group('a proxy named by its link remark', () {
    test('is not in a log line, bare or in brackets', () {
      final out = _message(
        '[TCP] example.com:443 using 🇩🇪 Frankfurt Premium, '
        'then vpn[DE [Premium] #1] and rb-g3[rg-g3-0] and X[Other node]',
      );
      expect(out, isNot(contains('Frankfurt')));
      expect(out, isNot(contains('Premium')));
      expect(out, isNot(contains('Other node')));
      expect(out, contains('example.com:443'));
    });

    test('goes out as the pool placeholder, whatever it spells', () {
      for (final remark in ['🇩🇪 Frankfurt Premium', 'Direct', 's5']) {
        final shared = _redactor.connection(
          _connection(engine: 'mihomo', outbound: remark),
        );
        expect(shared.outbound.value, 'proxy', reason: remark);
      }
    });

    test('a stored remark outside the live pool never steers the verdict', () {
      String outbound(String name) =>
          _storedOnly
              .connection(_connection(engine: 'mihomo', outbound: name))
              .outbound
              .value;
      expect(outbound('DIRECT'), 'direct');
      expect(outbound('REJECT'), 'block');
      expect(outbound('rt-s5'), 'rt-s5');
      expect(outbound('Stored Node'), '<other>');
    });

    test('a stored remark outside the live pool is still cut from text', () {
      final out =
          _storedOnly
              .log(_line('dial Stored Node and rt-s5 then DIRECT'))
              .message
              .value;
      expect(out, isNot(contains('Stored Node')));
      expect(out, isNot(contains('rt-s5')));
    });

    test('an outbound that is no known tag goes out as a placeholder', () {
      final shared = _redactor.connection(
        _connection(engine: 'mihomo', outbound: '🇫🇷 Paris Secret'),
      );
      expect(shared.outbound.value, '<other>');
    });

    test('a named group of mihomo goes out as its id', () {
      final shared = _redactor.connection(
        _connection(engine: 'mihomo', outbound: 'rb-g3[rg-g3-0]'),
      );
      expect(shared.outbound.value, 'g3');
    });
  });

  group('connections', () {
    test('the source is not a field of the shared record', () {
      final shared = _redactor.connection(_connection());
      expect(jsonEncode(shared.toJson()), isNot(contains('192.0.2.44')));
      expect(shared.toJson().keys, isNot(contains('src')));
    });

    test('the destination host and the rule stay', () {
      final shared = _redactor.connection(
        _connection(
          engine: 'mihomo',
          host: 'www.example.com',
          outbound: 'PROXY[Frankfurt node 3]',
          rule: 'DomainSuffix(example.com)',
        ),
      );
      expect(shared.host.value, 'www.example.com');
      expect(shared.rule.value, 'DomainSuffix(example.com)');
    });

    test('a stored server as the destination is hidden', () {
      expect(
        _redactor
            .connection(_connection(host: 'node1.vpn-example.net'))
            .host
            .value,
        '<server>',
      );
    });

    test('an outbound goes out as its tag, never a resolved name', () {
      String tag(String engine, String outbound) =>
          _redactor
              .connection(_connection(engine: engine, outbound: outbound))
              .outbound
              .value;
      expect(tag('xray', 'rt-s12'), 'rt-s12');
      expect(tag('xray', 'rg-g3-1'), 'rg-g3-1');
      expect(tag('xray', 'proxy-2'), 'proxy-2');
      expect(tag('xray', 'exitecho'), 'exitecho');
      expect(tag('mihomo', 'g3[Frankfurt node 3]'), 'g3');
      expect(tag('mihomo', 'PROXY[Frankfurt node 3]'), 'proxy');
      expect(tag('mihomo', 'DIRECT'), 'direct');
      expect(tag('mihomo', 'REJECT'), 'block');
    });
  });

  test('a string cannot be cast into redacted text', () {
    final Object plain = 'raw 198.51.100.9';
    expect(() => plain as RedactedText, throwsA(isA<TypeError>()));
  });

  group('what leaves', () {
    test('share text and JSON hold the redacted record', () {
      final line = _redactor.log(_line('dial 198.51.100.7:443'));
      expect(
        shareText([line]),
        '2026-11-11T10:20:30.000Z info core: dial <server>:443',
      );
      expect(
        jsonDecode(copyJson(line)),
        containsPair('message', 'dial <server>:443'),
      );
      final connection = _redactor.connection(_connection(rule: 'MATCH'));
      expect(
        routesShareText([connection]),
        '2026-11-11T00:00:00.000Z accepted xray tcp example.com:443 (tun) '
        '-> proxy [MATCH]',
      );
      expect(jsonDecode(copyJson([connection, connection])), hasLength(2));
    });

    test('copy JSON refuses anything that is not a shared record', () {
      expect(() => copyJson(_line('x')), throwsArgumentError);
      expect(() => copyJson('plain'), throwsArgumentError);
    });
  });

  group("the plugin's file logging is never turned on", () {
    // A `configureLogging(` call that sets the ring is allowed; one that names
    // `toFile`, or any `fileLogging`, is not.
    final forbidden = RegExp(r'configureLogging\([^)]*\btoFile\b|fileLogging');

    test('lib holds no such call', () {
      final offenders = [
        for (final entity in Directory('lib').listSync(recursive: true))
          if (entity is File &&
              entity.path.endsWith('.dart') &&
              forbidden.hasMatch(entity.readAsStringSync()))
            entity.path,
      ];
      expect(offenders, isEmpty);
    });

    test(
      'a call that sets the ring passes and one that sets the file fails',
      () {
        expect(
          forbidden.hasMatch('c.configureLogging(maxLogLines: 2000)'),
          isFalse,
        );
        expect(
          forbidden.hasMatch(
            r'c.configureLogging(maxLogLines: 1, toFile: true)',
          ),
          isTrue,
        );
        expect(
          forbidden.hasMatch(
            'c.configureLogging(\n maxLogLines: 1,\n toFile: true)',
          ),
          isTrue,
        );
        expect(forbidden.hasMatch('c.configureLogging(toFile: false)'), isTrue);
        expect(forbidden.hasMatch('var fileLogging = true;'), isTrue);
      },
    );
  });

  test('one very long line is read in time that follows its length', () {
    final redactor = RecordRedactor(
      serverHosts: {'node1.vpn-example.net'},
      subscriptionHosts: {},
      proxyNames: {'DE Node'},
      poolProxyNames: {},
      serverPaths: {'acme-ws'},
    );
    for (final piece in [
      '/',
      '/a.',
      '/a?',
      '/,.;',
      'п',
      'п.',
      '%D0.',
      'certificate is valid for ',
      'service name: `',
      'a',
      'a.',
      'ab ',
      r'\Users\',
      r'C:\Users\ada ',
      'https://a.example.org/x ',
      'https://',
      'x[',
      'https://a@b/',
      r'https://\\',
      'password="ab',
      r'\"password\":\"ab\\\"',
      r'key:\',
      "token: 'a\\",
    ]) {
      final watch = Stopwatch()..start();
      redactor.log(_line(piece * (100000 ~/ piece.length)));
      expect(
        watch.elapsed,
        lessThan(const Duration(seconds: 5)),
        reason: piece,
      );
    }
  });

  test('scale: 4000 servers with prefix hosts and names over 2x2000 lines', () {
    const prefixes = [
      'ams',
      'fra',
      'nyc',
      'sfo',
      'sin',
      'tyo',
      'lon',
      'par',
      'mad',
      'waw',
      'hel',
      'sto',
      'zrh',
      'vie',
      'prg',
      'bud',
      'sof',
      'ath',
      'ist',
      'dxb',
    ];
    final serverHosts = <String>{
      for (var i = 0; i < 4000; i++)
        '${prefixes[i % prefixes.length]}$i.vpn-example.net',
      'edge.vpn-example.net',
      'edge.vpn-example.net.cdn.example.org',
      '198.51.100.7',
      '[2001:db8:9::1]',
    };
    final subscriptionHosts = <String>{
      for (var i = 0; i < 10; i++) 'sub$i.provider-example.org',
    };
    final proxyNames = <String>{
      for (var i = 0; i < 4000; i++)
        '${prefixes[i % prefixes.length].toUpperCase()} Node $i',
      'DE Node',
      'DE Node Premium',
      'DE Node Premium Plus',
      'Alpha',
      'Alpha-1',
    };
    final redactor = RecordRedactor(
      serverHosts: serverHosts,
      subscriptionHosts: subscriptionHosts,
      proxyNames: proxyNames,
      poolProxyNames: const {'DE Node'},
    );

    // Prefix matching: longest match must win, never leaving a tail.
    expect(
      redactor
          .log(
            _line(
              'using DE Node Premium Plus and DE Node Premium and DE Node '
              'and Alpha-1 and Alpha',
            ),
          )
          .message
          .value,
      'using <proxy> and <proxy> and <proxy> and <proxy> and <proxy>',
    );
    expect(
      redactor
          .log(
            _line(
              'dial edge.vpn-example.net.cdn.example.org and edge.vpn-example.net '
              'and sub.edge.vpn-example.net and my-edge.vpn-example.net '
              'and edge.vpn-example.net.other.org and [2001:DB8:9::1]:443',
            ),
          )
          .message
          .value,
      'dial <server> and <server> and sub.<server> and my-edge.vpn-example.net '
      'and edge.vpn-example.net.other.org and [<server>]:443',
    );

    // Detached copy produces identical output.
    final detached = redactor.detached();
    expect(
      detached
          .log(_line('using DE Node Premium on edge.vpn-example.net'))
          .message
          .value,
      'using <proxy> on <server>',
    );

    final lines = [
      for (var i = 0; i < 2000; i++)
        _line(
          i.isEven
              ? '[TCP] 192.0.2.44:51234(chrome.exe) --> www.example.com:443 '
                  'match ProcessName(chrome.exe) using ${prefixes[i % prefixes.length].toUpperCase()} Node ${i % 4000}'
              : 'from 203.0.*.*:51234 accepted tcp:${prefixes[i % prefixes.length]}${i % 4000}.vpn-example.net:443 '
                  '[tun >> proxy] email: 11111111-2222-3333-4444-555555555555',
          component: i.isEven ? 'mihomo' : 'xray',
        ),
    ];

    final shown = [
      for (final line in lines) redactor.log(line, hideAppNames: false),
    ];
    final hidden = [
      for (final line in lines) redactor.log(line, hideAppNames: true),
    ];

    expect(shown.first.message.value, isNot(contains('Node 0')));
    expect(shown.first.message.value, contains('(chrome.exe)'));
    expect(hidden.first.message.value, isNot(contains('chrome')));
    expect(shown[1].message.value, contains('<server>:443'));
    expect(shown[1].message.value, isNot(contains('fra1.vpn-example.net')));
  });

  group('non-plain and colon stored hosts', () {
    test(
      'non-ASCII hosts are masked regardless of case in logs, report and inspector',
      () {
        final redactor = RecordRedactor(
          serverHosts: {'Пример.рф', 'über.example.de'},
          subscriptionHosts: {'Подписка.пример.рф'},
          proxyNames: const {},
          poolProxyNames: const {},
        );
        expect(
          redactor
              .log(_line('dial Пример.рф and ПРИМЕР.РФ and ÜBER.EXAMPLE.DE'))
              .message
              .value,
          'dial <server> and <server> and <server>',
        );
        expect(
          redactor
              .reportLog(
                _line('fetch Подписка.пример.рф and пример.рф'),
                keepHosts: const {},
              )
              .message
              .value,
          'fetch <server> and <server>',
        );
        final shared = redactor.connection(
          _connection(host: 'Пример.рф', rule: 'Domain(ПРИМЕР.РФ)'),
        );
        expect(shared.host.value, '<server>');
        expect(shared.rule.value, 'Domain(<server>)');
      },
    );

    test('a non-plain host is masked whole when its suffix is also stored', () {
      final redactor = RecordRedactor(
        serverHosts: {'*.wild.example.com', 'example.com'},
        subscriptionHosts: const {},
        proxyNames: const {},
        poolProxyNames: const {},
      );
      expect(
        redactor
            .log(_line('match *.wild.example.com and example.com'))
            .message
            .value,
        'match <server> and <server>',
      );
      final shared = redactor.connection(
        _connection(
          host: '*.wild.example.com',
          rule: 'Domain(*.WILD.EXAMPLE.COM)',
        ),
      );
      expect(shared.host.value, '<server>');
      expect(shared.rule.value, 'Domain(<server>)');
    });

    test(
      'colon hosts, zone ids and host:port are masked in inspector fields',
      () {
        final redactor = RecordRedactor(
          serverHosts: {'2001:db8::1', 'fe80::1%eth0', 'edge.example.org:8443'},
          subscriptionHosts: const {},
          proxyNames: const {},
          poolProxyNames: const {},
        );
        expect(
          redactor.connection(_connection(host: '2001:db8::1:443')).host.value,
          '<server>:443',
        );
        expect(
          redactor
              .connection(
                _connection(
                  host: 'fe80::1%eth0',
                  rule: 'IP(FE80::1%ETH0) and dial:2001:DB8::1',
                ),
              )
              .host
              .value,
          '<server>',
        );
        expect(
          redactor
              .connection(
                _connection(
                  host: 'edge.example.org:8443',
                  rule: 'IP(FE80::1%ETH0) and dial:2001:DB8::1',
                ),
              )
              .rule
              .value,
          'IP(<server>) and dial:<server>',
        );
        expect(
          redactor
              .connection(_connection(host: 'edge.example.org:8443'))
              .host
              .value,
          '<server>',
        );
      },
    );
  });

  group('the proxy modes\' login and password', () {
    const login = 'k7m2q9x4tn3a';
    const password = 'hq8w2e5rt7y3u4pz';

    RecordRedactor redactorFor(Iterable<ProxyCredentials> credentials) =>
        RecordRedactor(
          serverHosts: {},
          subscriptionHosts: {},
          proxyNames: {},
          poolProxyNames: {},
          proxyCredentials: credentials,
        );

    final redactor = redactorFor([
      ProxyCredentials(login: login, password: password),
    ]);

    String cut(String raw) => redactor.log(_line(raw)).message.value;

    test('are cut as given', () {
      expect(cut('auth $login failed with $password'), isNot(contains(login)));
      expect(
        cut('auth $login failed with $password'),
        isNot(contains(password)),
      );
      expect(cut('socks: user $login'), 'socks: user <redacted>');
    });

    test('are cut as login:password in base64, with and without padding', () {
      for (final pair in [
        ProxyCredentials(login: login, password: password),
        ProxyCredentials(login: 'ab1', password: 'cd'),
        ProxyCredentials(login: 'ab12', password: 'c'),
      ]) {
        final padded = base64.encode(
          utf8.encode('${pair.login}:${pair.password}'),
        );
        final unpadded = padded.replaceAll('=', '');
        final named = redactorFor([pair]);

        expect(
          named.text('Authorization: Basic $padded').value,
          isNot(contains(unpadded)),
          reason: padded,
        );
        expect(
          named.text('credentials=$unpadded;').value,
          isNot(contains(unpadded)),
          reason: unpadded,
        );
      }
    });

    test('are cut from a report and a rule', () {
      expect(
        redactor.reportLog(_line('user $login'), keepHosts: {}).message.value,
        isNot(contains(login)),
      );
      final connection = redactor.connection(
        _connection(rule: 'Domain($password)'),
      );
      expect(connection.rule.value, isNot(contains(password)));
    });

    test('are cut when the pairs of two sessions are both given', () {
      final both = redactorFor([
        ProxyCredentials(login: login, password: password),
        ProxyCredentials(login: 'z9y8x7w6v5u4', password: 'older0password99'),
      ]);

      final out = both.text('$login z9y8x7w6v5u4 older0password99').value;
      expect(out, '<redacted> <redacted> <redacted>');
    });

    test('a login that spells a scheme leaves the address\'s path cut', () {
      final scheme = redactorFor([
        ProxyCredentials(login: 'https', password: 'pw1x2y3z'),
      ]);

      expect(
        scheme.text('GET https://sub.example.org/feed/token').value,
        'GET <redacted>://sub.example.org',
      );
    });

    test('a login that is a word cuts it only where it stands alone', () {
      final word = redactorFor([
        ProxyCredentials(login: 'on', password: 'pw1x2y3z'),
      ]);

      expect(
        word.text('Connection on port').value,
        'Connection <redacted> port',
      );
    });

    test('a login that spells a mark cuts no mark', () {
      final marks = redactorFor([
        ProxyCredentials(login: 'ip', password: 'secret'),
      ]);

      expect(
        marks.text('peer 203.0.113.9 key=abc').value,
        'peer <ip> key=<redacted>',
      );
    });

    test('login:password@ loses both', () {
      expect(
        cut('dial $login:$password@host'),
        'dial <redacted>:<redacted>@host',
      );
    });

    test('a rule keeps the destination host whole', () {
      final plain = redactorFor([
        ProxyCredentials(login: 'example', password: 'pw1x2y3z'),
      ]);

      final connection = plain.connection(
        _connection(host: 'example.com', rule: 'Domain(example)'),
      );
      expect(connection.host.value, 'example.com');
      expect(connection.rule.value, 'Domain(<redacted>)');
    });

    test('a report cuts the login only after the host pass', () {
      final bank = redactorFor([
        const ProxyCredentials(login: 'com', password: 'pw1x2y3z'),
      ]);

      expect(
        bank
            .reportLog(_line('dial private-bank.com done'), keepHosts: {})
            .message
            .value,
        'dial <host> done',
      );
    });

    test('leave a record alone when none is given', () {
      expect(_redactor.text('plain $login').value, 'plain $login');
    });

    test('are cut while the store is pending, as everything is', () {
      expect(RecordRedactor.pendingStore.text(login).value, '<server>');
    });
  });
}
