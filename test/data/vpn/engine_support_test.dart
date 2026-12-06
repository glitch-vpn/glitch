// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/sources/parsed_server.dart';
import 'package:glitch_vpn/data/vpn/engine_support.dart';
import 'package:glitch_vpn/data/vpn/xray_xhttp_extra.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';

import '../../support/fixtures.dart';
import '../../support/vmess_json_link.dart';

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

  group('protocol support', () {
    test('xray carries vless, shadowsocks, trojan and vmess only', () {
      expect(supportsProtocol(VpnEngine.xray, ServerProtocol.vless), isTrue);
      expect(
        supportsProtocol(VpnEngine.xray, ServerProtocol.shadowsocks),
        isTrue,
      );
      expect(supportsProtocol(VpnEngine.xray, ServerProtocol.trojan), isTrue);
      expect(supportsProtocol(VpnEngine.xray, ServerProtocol.vmess), isTrue);
      expect(
        supportsProtocol(VpnEngine.xray, ServerProtocol.hysteria2),
        isFalse,
      );
      expect(
        supportsProtocol(VpnEngine.xray, ServerProtocol.amneziaWg),
        isFalse,
      );
      expect(
        supportsProtocol(VpnEngine.xray, ServerProtocol.wireguard),
        isFalse,
      );
    });

    test('tuic is carried by mihomo alone', () {
      expect(supportsProtocol(VpnEngine.mihomo, ServerProtocol.tuic), isTrue);
      expect(supportsProtocol(VpnEngine.xray, ServerProtocol.tuic), isFalse);
      expect(
        selectEngine(
          protocols: const [ServerProtocol.vless, ServerProtocol.tuic],
          available: _all,
        ),
        VpnEngine.mihomo,
      );
    });

    test('anytls is carried by mihomo alone', () {
      expect(supportsProtocol(VpnEngine.mihomo, ServerProtocol.anytls), isTrue);
      expect(supportsProtocol(VpnEngine.xray, ServerProtocol.anytls), isFalse);
      expect(
        selectEngine(
          protocols: const [ServerProtocol.trojan, ServerProtocol.anytls],
          available: _all,
        ),
        VpnEngine.mihomo,
      );
    });

    test('mihomo carries everything the app can parse but http proxies', () {
      for (final protocol in ServerProtocol.values) {
        expect(
          supportsProtocol(VpnEngine.mihomo, protocol),
          protocol != ServerProtocol.http,
          reason: 'mihomo and ${protocol.label}',
        );
      }
    });
  });

  group('auto selection', () {
    test('picks xray when every link is vless / ss / trojan', () {
      expect(
        selectEngine(
          protocols: const [ServerProtocol.vless, ServerProtocol.shadowsocks],
          available: _all,
        ),
        VpnEngine.xray,
      );
    });

    test('picks mihomo as soon as hysteria2 is present', () {
      expect(
        selectEngine(
          protocols: const [ServerProtocol.vless, ServerProtocol.hysteria2],
          available: _all,
        ),
        VpnEngine.mihomo,
      );
    });

    test('picks mihomo for an AmneziaWG-only group', () {
      expect(
        selectEngine(
          protocols: const [ServerProtocol.amneziaWg],
          available: _all,
        ),
        VpnEngine.mihomo,
      );
    });

    test('keeps mixed wireguard and vless groups whole under mihomo', () {
      expect(
        selectEngine(
          protocols: const [ServerProtocol.vless, ServerProtocol.amneziaWg],
          available: _all,
        ),
        VpnEngine.mihomo,
      );
    });

    test('falls back to mihomo in a solo build without xray', () {
      expect(
        selectEngine(
          protocols: const [ServerProtocol.vless],
          available: const {VpnEngine.mihomo},
        ),
        VpnEngine.mihomo,
      );
    });

    test('returns null when no linked engine covers the group', () {
      expect(
        selectEngine(
          protocols: const [ServerProtocol.hysteria2],
          available: const {VpnEngine.xray},
        ),
        isNull,
      );
    });

    test('returns null for an empty group', () {
      expect(selectEngine(protocols: const [], available: _all), isNull);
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
          protocols: const [ServerProtocol.vless, ServerProtocol.amneziaWg],
          available: _all,
          mode: EngineMode.xray,
        ),
        VpnEngine.xray,
      );
    });

    test('returns null when the pinned engine is not in the build', () {
      expect(
        selectEngine(
          protocols: const [ServerProtocol.vless],
          available: const {VpnEngine.mihomo},
          mode: EngineMode.xray,
        ),
        isNull,
      );
    });
  });

  group('what xray refuses', () {
    test('takes the transports and securities it maps', () {
      for (final raw in const [
        'vless://u@h.example.com:443?type=ws&security=tls',
        'vless://u@h.example.com:443?type=grpc&security=reality',
        'vless://u@nas.local:443?type=tcp&security=none',
        'vless://u@nas.local:443?type=raw&headerType=none',
        'vless://u@nas.local:443?type=websocket',
        'vless://u@nas.local:443?type=splithttp',
        'vless://u@nas.local:443?type=xhttp',
        'vless://u@nas.local:443?type=httpupgrade',
        'trojan://p@h.example.com:443',
        'vless://u@h.example.com:443?allowInsecure=0&security=tls',
      ]) {
        expect(xrayCarries(parsedServer(raw)), isTrue, reason: raw);
      }
    });

    test('turns away skipped verification in any spelling', () {
      for (final key in const ['allowInsecure', 'allow_insecure', 'insecure']) {
        expect(
          xrayCarries(
            parsedServer('vless://u@h.example.com:443?security=tls&$key=1'),
          ),
          isFalse,
          reason: key,
        );
      }
      expect(
        xrayCarries(
          parsedServer('trojan://p@h.example.com:443?allowInsecure=true'),
        ),
        isFalse,
      );
    });

    test('does not read a spelling the core does not', () {
      expect(
        xrayCarries(
          parsedServer(
            'vless://u@h.example.com:443?security=tls&skip-cert-verify=1',
          ),
        ),
        isTrue,
      );
    });

    test('turns away transports and securities it has no mapping for', () {
      for (final raw in const [
        'vless://u@h.example.com:443?type=kcp',
        'vless://u@h.example.com:443?type=quic',
        'vless://u@h.example.com:443?type=http',
        'vless://u@h.example.com:443?type=tcp&headerType=http',
        'vless://u@h.example.com:443?type=tcp&headerType=srtp',
        'vless://u@h.example.com:443?security=xtls',
      ]) {
        expect(xrayCarries(parsedServer(raw)), isFalse, reason: raw);
      }
    });

    test('turns away a group holding one link it refuses', () {
      final group = [
        parsedServer('vless://u@h.example.com:443?security=tls'),
        parsedServer(
          'vless://u@h.example.com:443?security=tls&allowInsecure=1',
        ),
      ];
      expect(engineCarriesAll(VpnEngine.xray, group), isFalse);
      expect(engineCarriesAll(VpnEngine.xray, group.take(1)), isTrue);
    });
  });

  group('XHTTP extra', () {
    const vless = 'vless://u@h.example.com:443?security=tls';
    const endpoint = '"address":"dl.example.test","port":443,"network":"xhttp"';
    const nested = '"downloadSettings":{"address":"env:TEST_HOST"}';

    ParsedServer withExtra(String extra) => parsedServer(
      '$vless&type=xhttp&extra=${Uri.encodeQueryComponent(extra)}',
    );

    test('xray accepts absent, once-encoded and twice-encoded objects', () {
      const extra = '{"headers":{"X-Literal":"a+b=c; 100%"}}';
      for (final query in [
        '',
        '&extra=+',
        '&extra=null',
        '&extra=${Uri.encodeQueryComponent(extra)}',
        '&extra=${Uri.encodeQueryComponent(Uri.encodeQueryComponent(extra))}',
        '&extra={"headers":{"X-Literal":"raw+plus; 100%"}}',
      ]) {
        expect(xrayCarries(parsedServer('$vless&type=xhttp$query')), isTrue);
      }
    });

    test('xray rejects invalid extra and mihomo ignores it on VLESS', () {
      for (final extra in ['not-json', '{"truncated":', '%ZZnotjson', '[]']) {
        final server = withExtra(extra);
        expect(xrayCarries(server), isFalse, reason: extra);
        expect(mihomoCarries(server), isTrue, reason: extra);
      }
      for (final extra in ['{"a":"50%off', '%ZZnotjson', 'bad;extra']) {
        expect(
          xrayCarries(parsedServer('$vless&type=xhttp&extra=$extra&extra={}')),
          isFalse,
          reason: extra,
        );
      }
      expect(xrayCarries(parsedServer('$vless&type=ws&extra=bad')), isTrue);
    });

    test(
      'xray requires the download endpoint and prefers method to network',
      () {
        for (final settings in [
          '{"network":"xhttp","port":443}',
          '{$endpoint,"Address":null}',
          '{"address":"dl.test","network":"xhttp"}',
          '{$endpoint,"port":0}',
          '{$endpoint,"port":65536}',
          '{$endpoint,"port":443.0}',
          '{"port":-0,$endpoint}',
          '{"address":"dl.test","port":443}',
          '{$endpoint,"Network":null}',
          '{$endpoint,"method":"tcp"}',
          '{$endpoint,"method":" xhttp "}',
        ]) {
          final server = withExtra('{"DownloadSettings":$settings}');
          expect(xrayCarries(server), isFalse, reason: settings);
          expect(mihomoCarries(server), isTrue, reason: settings);
        }
        for (final settings in [
          '{$endpoint}',
          '{$endpoint,"method":"SplitHTTP","network":"tcp"}',
          '{$endpoint,"method":null}',
          '{$endpoint,"Port":null}',
        ]) {
          expect(
            xrayCarries(withExtra('{"DownloadSettings":$settings}')),
            isTrue,
            reason: settings,
          );
        }
      },
    );

    test('xray folds long s and Kelvin sign in JSON member names', () {
      expect(
        xrayCarries(
          withExtra(
            r'{"download\u017fettings":{"addre\u017fs":"dl.example.test",'
            r'"port":443,"networ\u212a":"xhttp"}}',
          ),
        ),
        isTrue,
      );
      expect(
        xrayCarries(withExtra(r'{"download\u017fettings":{"port":443}}')),
        isFalse,
      );
    });

    ParsedServer withQuicParams(String params) => withExtra(
      '{"downloadSettings":{$endpoint,"finalmask":{"quicParams":$params}}}',
    );

    test('xray requires an object or null for QUIC parameters', () {
      expect(xrayCarries(withQuicParams('5')), isFalse);
      expect(mihomoCarries(withQuicParams('5')), isTrue);
      expect(xrayCarries(withQuicParams('null')), isTrue);
    });

    test('xray checks the types of known QUIC parameters', () {
      const byInvalidValue = {
        '"yes"': [
          'debug',
          'brutalDisableLossCompensation',
          'disablePathMTUDiscovery',
          'disableChromeParrot',
          'disableGSO',
          'disableStatelessReset',
        ],
        '5': ['congestion', 'bbrProfile', 'brutalUp', 'brutalDown'],
        '1.0': [
          'initStreamReceiveWindow',
          'maxStreamReceiveWindow',
          'initConnectionReceiveWindow',
          'maxConnectionReceiveWindow',
          'maxIdleTimeout',
          'keepAlivePeriod',
          'maxIncomingStreams',
        ],
      };
      for (final entry in byInvalidValue.entries) {
        for (final name in entry.value) {
          final params = '{"$name":${entry.key}}';
          expect(xrayCarries(withQuicParams(params)), isFalse, reason: params);
        }
      }
      const overwritten = '{"DEBUG":"yes","debug":false}';
      expect(xrayCarries(withQuicParams(overwritten)), isFalse);
      expect(mihomoCarries(withQuicParams(overwritten)), isTrue);
      expect(
        xrayCarries(
          withQuicParams(
            '{"congestion":"bbr","brutalUp":"10mbps","debug":false,'
            '"disableGSO":null,"": "ignored","unknown":5}',
          ),
        ),
        isTrue,
      );
    });

    test('xray enforces signed and unsigned 64-bit QUIC integer bounds', () {
      for (final (name, literal, carried) in [
        ('maxIdleTimeout', '-9223372036854775808', true),
        ('maxIdleTimeout', '9223372036854775807', true),
        ('maxIdleTimeout', '-9223372036854775809', false),
        ('maxIdleTimeout', '9223372036854775808', false),
        ('maxIdleTimeout', '-0', true),
        ('maxStreamReceiveWindow', '9223372036854775808', true),
        ('maxStreamReceiveWindow', '18446744073709551615', true),
        ('maxStreamReceiveWindow', '18446744073709551616', false),
        ('maxStreamReceiveWindow', '-1', false),
        ('maxStreamReceiveWindow', '-0', false),
        ('maxStreamReceiveWindow', '1e0', false),
      ]) {
        final params = '{"$name":$literal}';
        expect(xrayCarries(withQuicParams(params)), carried, reason: params);
      }
    });

    test('xray reads deeply nested typed download settings', () {
      // The full chain exceeds the share-link import size limit.
      String downloadChain(int levels, String leaf) =>
          '{"downloadSettings":{$endpoint,"xhttpSettings":'
          '${'{"downloadSettings":{"xhttpSettings":' * (levels - 1)}'
          '$leaf${'}}' * levels}';

      expect(xrayTakesXhttpExtra(downloadChain(3000, '{}')), isTrue);
      expect(
        xrayTakesXhttpExtra(downloadChain(4999, '{"downloadSettings":{}}')),
        isTrue,
      );
      expect(
        xrayTakesXhttpExtra(
          downloadChain(4999, '{"downloadSettings":{"port":"443"}}'),
        ),
        isFalse,
      );
    });

    test('xray accepts exactly 10000 nested JSON containers', () {
      String withArray(int levels, String leaf) =>
          '{"ignored":${'[' * levels}$leaf${']' * levels}}';

      const escapedQuote = r'\"';
      final bracketText = '"$escapedQuote${'[' * 10001}"';
      expect(xrayTakesXhttpExtra(withArray(9999, bracketText)), isTrue);
      expect(xrayTakesXhttpExtra(withArray(9999, '0')), isTrue);
      final tooDeep = withArray(10000, '0');
      final server = withExtra(tooDeep);
      expect(xrayCarries(server), isFalse);
      expect(mihomoCarries(server), isTrue);
      expect(xrayTakesXhttpExtra(Uri.encodeQueryComponent(tooDeep)), isFalse);
    });

    test('xray refuses env references only where the core expands them', () {
      for (final settings in [
        '{$endpoint,"address":"env:TEST_HOST"}',
        '{$endpoint,"Address":${r'"\u0065nv:TEST_HOST"'}}',
        '{"address":"env:TEST_HOST",$endpoint}',
        '{$endpoint,"xhttpSettings":{$nested}}',
        '{$endpoint,"SPLITHTTPSettings":{$nested}}',
        '{$endpoint,"xhttpSettings":{"extra":{$nested}}}',
        '{$endpoint,"finalmask":{"udp":[{"type":"UDPHop",'
            '"settings":{"remotePorts":"443, env:TEST_PORT"}}]}}',
        '{$endpoint,"finalmask":{"udp":[{"type":"udphop",'
            '"settings":{"remotePorts":"env:TEST_PORT"}}],"UDP":[null]}}',
      ]) {
        final server = withExtra('{"DownloadSettings":$settings}');
        expect(xrayCarries(server), isFalse, reason: settings);
        expect(mihomoCarries(server), isTrue, reason: settings);
      }
      expect(
        xrayCarries(
          withExtra(
            '{"headers":{"X-Literal":"env:example"},'
            '"downloadSettings":{$endpoint,"path":"env:example"}}',
          ),
        ),
        isTrue,
      );
    });

    test('mihomo refuses XHTTP on Trojan and both VMess link forms', () {
      for (final scheme in ['trojan', 'vmess']) {
        for (final type in ['xhttp', 'splithttp']) {
          final link = '$scheme://u@h.example.com:443?type=$type';
          expect(xrayCarries(parsedServer(link)), isTrue);
          expect(mihomoCarries(parsedServer(link)), isFalse);
          expect(xrayCarries(parsedServer('$link&extra=invalid')), isFalse);
        }
      }
      final shared = parsedServer(
        vmessJsonLink({
          'add': 'vm.example.com',
          'port': '443',
          'id': 'u',
          'net': 'xhttp',
          'extra': 'invalid',
        }),
      );
      expect(xrayCarries(shared), isTrue);
      expect(mihomoCarries(shared), isFalse);
    });

    test('Auto switches the whole group only when mihomo can carry it', () {
      final refused = withExtra('{"downloadSettings":{"port":443}}');
      final ordinary = parsedServer('$vless&type=ws&path=/a;b');
      expect(
        engineForServers([ordinary, refused], _all, EngineMode.auto),
        VpnEngine.mihomo,
      );
      expect(
        engineForServers(
          [ordinary, refused],
          {VpnEngine.xray},
          EngineMode.auto,
        ),
        isNull,
      );
    });
  });

  group('what xray refuses of a vless link without tls', () {
    test('turns away a public host in the clear', () {
      for (final raw in const [
        'vless://u@198.51.101.7:443?type=tcp&security=none',
        'vless://u@198.51.101.7:443',
        'vless://u@198.51.101.7:443?security=NONE',
        'vless://u@vpn.example.org:443?type=ws',
        'vless://u@[2001:4860::8888]:443',
      ]) {
        expect(xrayCarries(parsedServer(raw)), isFalse, reason: raw);
      }
    });

    for (final (addressClass, host) in const [
      ('10/8', '10.0.0.5'),
      ('172.16/12', '172.31.255.1'),
      ('192.168/16', '192.168.1.10'),
      ('IPv4 loopback', '127.255.255.254'),
      ('IPv4 link-local unicast', '169.254.1.1'),
      ('unique local IPv6', '[fc00::1]'),
      ('unique local IPv6 at the upper edge', '[fdff::1]'),
      ('IPv6 loopback', '[::1]'),
      ('IPv6 link-local unicast', '[febf::1]'),
      ('IPv4-mapped private IPv6', '[::ffff:192.168.1.10]'),
      ('IPv4-mapped loopback', '[::ffff:7f00:1]'),
      ('IPv4-mapped link-local unicast', '[::ffff:a9fe:101]'),
    ]) {
      test('takes $addressClass', () {
        expect(xrayCarries(parsedServer('vless://u@$host:443')), isTrue);
      });
    }

    for (final (addressClass, host) in const [
      ('unspecified IPv4', '0.0.0.0'),
      ('the rest of 0/8', '0.1.2.3'),
      ('shared address space', '100.64.0.9'),
      ('IETF protocol assignments', '192.0.0.8'),
      ('TEST-NET-1', '192.0.2.10'),
      ('TEST-NET-2', '198.51.100.10'),
      ('TEST-NET-3', '203.0.113.10'),
      ('benchmarking space', '198.19.0.1'),
      ('192.88.99/24', '192.88.99.2'),
      ('IPv4 multicast', '224.0.0.1'),
      ('IPv4 limited broadcast', '255.255.255.255'),
      ('unspecified IPv6', '[::]'),
      ('IPv6 multicast', '[ff00::1]'),
      ('IPv6 link-local with a zone', '[fe80::1%253]'),
      ('IPv4-mapped shared address space', '[::ffff:100.64.0.9]'),
      ('IPv4-compatible address without the mapped prefix', '[::a00:1]'),
    ]) {
      test('turns away $addressClass', () {
        expect(xrayCarries(parsedServer('vless://u@$host:443')), isFalse);
      });
    }

    test('turns away a saved address with an embedded NUL', () {
      final server = vlessServer(
        'vless://u@10.0.0.1%00invalid:443',
        host: '10.0.0.1\u0000invalid',
      );
      expect(xrayCarries(server), isFalse);
    });

    test('turns away a saved IPv4-mapped literal with a leading zero', () {
      final server = vlessServer(
        'vless://u@[::ffff:10.00.0.1]:443',
        host: '::ffff:10.00.0.1',
      );
      expect(xrayCarries(server), isFalse);
    });

    test('takes names on the private domain list and dotless names', () {
      for (final raw in const [
        'vless://u@nas.local:443',
        'vless://u@host.example.invalid:443',
        'vless://u@router:443',
      ]) {
        expect(xrayCarries(parsedServer(raw)), isTrue, reason: raw);
      }
    });

    test('keeps the edges of a private range apart from public hosts', () {
      for (final raw in const [
        'vless://u@172.15.255.255:443',
        'vless://u@172.32.0.1:443',
        'vless://u@11.0.0.1:443',
        'vless://u@[fe7f::1]:443',
        'vless://u@[fec0::1]:443',
        'vless://u@localhost.example.org:443',
      ]) {
        expect(xrayCarries(parsedServer(raw)), isFalse, reason: raw);
      }
    });

    test('under Auto keeps link-local addresses on xray and CGNAT off it', () {
      final linkLocal = parsedServer('vless://u@169.254.1.1:443?security=none');
      final sharedAddress = parsedServer(
        'vless://u@100.64.0.9:443?security=none',
      );
      expect(
        engineForServers([linkLocal], _all, EngineMode.auto),
        VpnEngine.xray,
      );
      expect(
        engineForServers([linkLocal, sharedAddress], _all, EngineMode.auto),
        VpnEngine.mihomo,
      );
    });

    test('takes a public host with tls or reality, and trojan', () {
      for (final raw in const [
        'vless://u@198.51.101.7:443?security=tls',
        'vless://u@vpn.example.org:443?security=reality',
        'trojan://p@198.51.101.7:443',
      ]) {
        expect(xrayCarries(parsedServer(raw)), isTrue, reason: raw);
      }
    });
  });

  group('what xray refuses of a shadowsocks link', () {
    test('takes the AEAD and 2022 methods under any case', () {
      for (final method in const [
        'aes-128-gcm',
        'AES-256-GCM',
        'chacha20-ietf-poly1305',
        'xchacha20-poly1305',
        'AEAD_AES_128_GCM',
        '2022-blake3-aes-256-gcm',
      ]) {
        final encoded = base64.encode(utf8.encode('$method:pw'));
        for (final raw in [
          'ss://$method:pw@192.0.2.1:8388',
          'ss://$encoded@192.0.2.1:8388',
          'ss://${base64.encode(utf8.encode('$method:pw@192.0.2.1:8388'))}',
        ]) {
          expect(xrayCarries(parsedServer(raw)), isTrue, reason: raw);
        }
      }
    });

    test('turns away the methods xray dropped in each link form', () {
      for (final method in const [
        'none',
        'plain',
        'rc4-md5',
        'aes-256-cfb',
        'chacha20',
      ]) {
        final encoded = base64.encode(utf8.encode('$method:pw'));
        for (final raw in [
          'ss://$method:pw@192.0.2.1:8388',
          'ss://$encoded@192.0.2.1:8388',
          'ss://${base64.encode(utf8.encode('$method:pw@192.0.2.1:8388'))}',
        ]) {
          expect(xrayCarries(parsedServer(raw)), isFalse, reason: raw);
        }
      }
    });
  });

  group('what xray refuses of a vmess link', () {
    String json(Map<String, Object?> fields) => vmessJsonLink({
      'add': 'vm.example.com',
      'port': '443',
      'id': 'u',
      ...fields,
    });

    test('takes the ciphers, transports and securities it maps', () {
      for (final raw in [
        'vmess://u@vm.example.com:443?type=ws&security=tls&encryption=auto',
        'vmess://u@vm.example.com:443?type=grpc&encryption=chacha20-poly1305',
        'vmess://u@vm.example.com:443?type=xhttp&encryption=AES-128-GCM',
        'vmess://u@vm.example.com:443?type=httpupgrade',
        'vmess://u@vm.example.com:443',
        json({'net': 'ws', 'tls': 'tls', 'aid': '0', 'scy': 'aes-128-gcm'}),
        json({'net': 'tcp', 'type': 'none', 'aid': 0}),
      ]) {
        expect(xrayCarries(parsedServer(raw)), isTrue, reason: raw);
      }
    });

    test('turns away what only mihomo carries', () {
      for (final raw in [
        json({'aid': '2'}),
        json({'net': 'h2'}),
        json({'net': 'tcp', 'type': 'http'}),
        json({'tls': 'tls', 'insecure': '1'}),
        json({'scy': 'aes-128-cfb'}),
        json({'scy': 'none'}),
        json({'scy': 'zero'}),
        'vmess://u@vm.example.com:443?encryption=none',
        'vmess://u@vm.example.com:443?encryption=zero',
        'vmess://u@vm.example.com:443?type=http',
        'vmess://u@vm.example.com:443?type=tcp&headerType=http',
        'vmess://u@vm.example.com:443?security=tls&allowInsecure=1',
        'vmess://u@vm.example.com:443?encryption=aes-128-cfb',
        'vmess://u@vm.example.com:443?security=reality',
        'vmess://u@vm.example.com:443?security=tls&ech=1',
        'vmess://u@vm.example.com:443?security=tls&ech=%20True',
      ]) {
        expect(xrayCarries(parsedServer(raw)), isFalse, reason: raw);
      }
    });

    test('sends a group holding such a link to mihomo under auto', () {
      final group = [
        parsedServer('vmess://u@vm.example.com:443?type=ws'),
        parsedServer(json({'aid': '1'})),
      ];

      expect(engineCarriesAll(VpnEngine.xray, group.take(1)), isTrue);
      expect(engineCarriesAll(VpnEngine.xray, group), isFalse);
      expect(
        selectEngine(
          protocols: group.map((server) => server.protocol),
          available: _all.difference({VpnEngine.xray}),
        ),
        VpnEngine.mihomo,
      );
    });

    test('takes an ech config list, and a switch only without tls', () {
      for (final raw in const [
        'vmess://u@vm.example.com:443?security=tls&ech=AEX%2BDQBB',
        'vmess://u@vm.example.com:443?security=tls&ech=0',
        'vmess://u@vm.example.com:443?ech=1',
      ]) {
        expect(xrayCarries(parsedServer(raw)), isTrue, reason: raw);
      }
    });
  });

  group('which value of a repeated key the core reads', () {
    test('takes the first value of an exact-case key', () {
      for (final (raw, carried) in const [
        ('vless://u@h.example.com:443?type=h2&type=tcp', false),
        ('vless://u@nas.local:443?type=tcp&type=h2', true),
        ('vless://u@h.example.com:443?type=h2&TYPE=tcp', false),
        ('vless://u@nas.local:443?TYPE=h2&type=tcp', true),
        (
          'vless://u@h.example.com:443?security=tls&allowInsecure=1&allowInsecure=0',
          false,
        ),
        (
          'vless://u@h.example.com:443?security=tls&allowInsecure=0&allowInsecure=1',
          true,
        ),
        ('vmess://u@vm.example.com:443?type=h2&type=tcp', false),
        ('vmess://u@vm.example.com:443?type=tcp&type=h2', true),
      ]) {
        expect(xrayCarries(parsedServer(raw)), carried, reason: raw);
      }
    });
  });

  group('what each engine carries of a link with REALITY or a transport', () {
    final realityPublicKey = 'A' * 43;

    void expectCarried(String raw, {required bool xray, required bool mihomo}) {
      final server = parsedServer(raw);
      expect(xrayCarries(server), xray, reason: 'xray: $raw');
      expect(mihomoCarries(server), mihomo, reason: 'mihomo: $raw');
    }

    test('runs a trojan link on both over tcp, ws, httpupgrade and grpc', () {
      for (final raw in const [
        'trojan://p@h.example.com:443',
        'trojan://p@h.example.com:443?type=tcp&headerType=none',
        'trojan://p@h.example.com:443?type=RAW',
        'trojan://p@h.example.com:443?type=ws&path=/a',
        'trojan://p@h.example.com:443?type=websocket',
        'trojan://p@h.example.com:443?type=httpupgrade',
        'trojan://p@h.example.com:443?type=grpc&serviceName=s',
      ]) {
        expectCarried(raw, xray: true, mihomo: true);
      }
    });

    test(
      'keeps a trojan link off both for a transport mihomo lacks, xhttp on xray alone',
      () {
        for (final raw in const [
          'trojan://p@h.example.com:443?type=h2',
          'trojan://p@h.example.com:443?type=kcp',
          'trojan://p@h.example.com:443?type=quic',
          'trojan://p@h.example.com:443?type=tcp&headerType=http',
        ]) {
          expectCarried(raw, xray: false, mihomo: false);
        }
        expectCarried(
          'trojan://p@h.example.com:443?type=xhttp',
          xray: true,
          mihomo: false,
        );
      },
    );

    test('runs trojan REALITY over tcp and grpc on both', () {
      for (final raw in [
        'trojan://p@h.example.com:443?security=reality&pbk=$realityPublicKey&sid=01',
        'trojan://p@h.example.com:443?security=reality&pbk=$realityPublicKey&type=grpc',
        'trojan://p@h.example.com:443?security=Reality&pbk=$realityPublicKey&type=raw',
      ]) {
        expectCarried(raw, xray: true, mihomo: true);
      }
    });

    test('keeps trojan REALITY off both over ws and httpupgrade', () {
      for (final type in const [
        'ws',
        'websocket',
        'httpupgrade',
        'HTTPUpgrade',
      ]) {
        expectCarried(
          'trojan://p@h.example.com:443?security=reality&pbk=$realityPublicKey&type=$type',
          xray: false,
          mihomo: false,
        );
      }
    });

    test('keeps trojan REALITY off mihomo without a key or with spx', () {
      expectCarried(
        'trojan://p@h.example.com:443?security=reality',
        xray: true,
        mihomo: false,
      );
      expectCarried(
        'trojan://p@h.example.com:443?security=reality&pbk=$realityPublicKey&spx=%2F',
        xray: true,
        mihomo: false,
      );
    });

    test('keeps trojan REALITY over xhttp on xray alone', () {
      expectCarried(
        'trojan://p@h.example.com:443?security=reality&pbk=$realityPublicKey&type=xhttp',
        xray: true,
        mihomo: false,
      );
    });

    test('runs vless REALITY over tcp, grpc and xhttp', () {
      for (final raw in [
        'vless://u@h.example.com:443?security=reality&pbk=$realityPublicKey',
        'vless://u@h.example.com:443?security=reality&pbk=$realityPublicKey&type=tcp',
        'vless://u@h.example.com:443?security=reality&pbk=$realityPublicKey&type=grpc',
        'vless://u@h.example.com:443?security=reality&pbk=$realityPublicKey&type=xhttp',
      ]) {
        expectCarried(raw, xray: true, mihomo: true);
      }
    });

    test('keeps vless REALITY off both over ws and httpupgrade', () {
      for (final type in const ['ws', 'httpupgrade']) {
        expectCarried(
          'vless://u@h.example.com:443?security=reality&pbk=$realityPublicKey&type=$type',
          xray: false,
          mihomo: false,
        );
      }
    });

    test('reads security and type of a vless link trimmed and lower-cased', () {
      for (final raw in [
        'vless://u@h.example.com:443?security=Reality&pbk=$realityPublicKey&type=WS',
        'vless://u@h.example.com:443?security=%20reality&pbk=$realityPublicKey&type=ws',
        'vless://u@h.example.com:443?security=REALITY&pbk=$realityPublicKey&type=%20HTTPUpgrade',
      ]) {
        expectCarried(raw, xray: false, mihomo: false);
      }
      for (final raw in [
        'vless://u@h.example.com:443?security=Reality&pbk=$realityPublicKey&type=GRPC',
        'vless://u@h.example.com:443?security=%20reality&pbk=$realityPublicKey',
      ]) {
        expectCarried(raw, xray: true, mihomo: true);
      }
    });

    test('keeps a vless link of an unknown security off both', () {
      for (final security in const ['xtls', 'ssl', 'tls1']) {
        expectCarried(
          'vless://u@nas.local:443?security=$security',
          xray: false,
          mihomo: false,
        );
      }
    });

    test('runs a vless link of a known security, trimmed and lower-cased', () {
      for (final raw in const [
        'vless://u@nas.local:443?security=%20TLS%20',
        'vless://u@nas.local:443?security=none',
        'vless://u@nas.local:443?security=',
        'vless://u@nas.local:443',
      ]) {
        expectCarried(raw, xray: true, mihomo: true);
      }
    });

    test('runs vless over ws and httpupgrade with tls on both', () {
      for (final type in const ['ws', 'httpupgrade']) {
        expectCarried(
          'vless://u@h.example.com:443?security=tls&type=$type',
          xray: true,
          mihomo: true,
        );
      }
    });

    test(
      'runs a pool on the one engine that carries every link, and on none when none does',
      () {
        final trojanXhttp = parsedServer(
          'trojan://p@h.example.com:443?type=xhttp',
        );
        final trojanKcp = parsedServer('trojan://p@h.example.com:443?type=kcp');
        final hysteria = parsedServer('hysteria2://p@h.example.com:443');
        final plain = parsedServer('trojan://p@h.example.com:443');

        expect(
          engineForServers([plain], _all, EngineMode.auto),
          VpnEngine.xray,
        );
        expect(
          engineForServers([trojanXhttp], _all, EngineMode.auto),
          VpnEngine.xray,
        );
        expect(
          engineForServers([plain, hysteria], _all, EngineMode.auto),
          VpnEngine.mihomo,
        );
        expect(engineForServers([trojanKcp], _all, EngineMode.auto), isNull);
        expect(
          engineForServers([plain, trojanKcp], _all, EngineMode.auto),
          isNull,
        );
      },
    );
  });

  group('what mihomo refuses of a link with certificate options', () {
    const echList = 'AEX+DQBBAAAgACB5';
    const tlsLinks = [
      'trojan://p@h.example.com:443?',
      'vless://u@h.example.com:443?security=tls&',
      'vmess://u@vm.example.com:443?security=tls&',
      'anytls://p@h.example.com:443?',
      'tuic://u:p@h.example.com:443?',
    ];

    void expectMihomo(String query, {required bool carried}) {
      for (final prefix in tlsLinks) {
        final raw = '$prefix$query';
        expect(mihomoCarries(parsedServer(raw)), carried, reason: raw);
      }
    }

    test('refuses more than one pcs pin', () {
      expectMihomo('pcs=aa,bb', carried: false);
    });

    test('refuses more than one hpkp pin, read when pcs is empty', () {
      expectMihomo('hpkp=aa,bb', carried: false);
      expectMihomo('pcs=&hpkp=aa,bb', carried: false);
      expectMihomo('pcs=aa&hpkp=bb,cc', carried: true);
    });

    test('refuses more than one vcn name', () {
      expectMihomo('vcn=a.example.com,b.example.com', carried: false);
    });

    test('refuses an ech that is neither a switch nor base64', () {
      expectMihomo(
        'ech=example.com%2Bhttps%3A%2F%2Fdns.example',
        carried: false,
      );
      expectMihomo('ech=AEX', carried: false);
      expectMihomo('ech=AEX-', carried: false);
    });

    test('runs one pin, one name and a valid ech', () {
      expectMihomo('pcs=aa&vcn=a.example.com', carried: true);
      expectMihomo('hpkp=aa', carried: true);
      expectMihomo('ech=${Uri.encodeQueryComponent(echList)}', carried: true);
      for (final value in const ['', '0', 'false', '1', 'true', ' TRUE ']) {
        expectMihomo('ech=${Uri.encodeQueryComponent(value)}', carried: true);
      }
    });

    test('reads the options of a vless or vmess link only under tls', () {
      for (final raw in const [
        'vless://u@nas.local:443?pcs=aa,bb',
        'vless://u@nas.local:443?security=none&vcn=a,b',
        'vmess://u@vm.example.com:443?pcs=aa,bb',
      ]) {
        expect(mihomoCarries(parsedServer(raw)), isTrue, reason: raw);
      }
    });

    test('leaves the options of a hysteria2 or shadowsocks link unread', () {
      for (final raw in const [
        'hysteria2://p@h.example.com:443?pcs=aa,bb&ech=%21',
        'ss://YWVzLTI1Ni1nY206cGFzcw@h.example.com:8388?pcs=aa,bb',
      ]) {
        expect(mihomoCarries(parsedServer(raw)), isTrue, reason: raw);
      }
    });

    test('reads the options of a vmess link in its JSON form', () {
      final raw = vmessJsonLink({
        'add': 'vm.example.com',
        'port': '443',
        'id': 'u',
        'net': 'tcp',
        'tls': 'tls',
        'pcs': 'aa,bb',
      });
      expect(mihomoCarries(parsedServer(raw)), isFalse);
    });

    test('leaves xray carrying the links mihomo refuses', () {
      for (final raw in const [
        'trojan://p@h.example.com:443?pcs=aa,bb',
        'vless://u@h.example.com:443?security=tls&vcn=a,b',
        'trojan://p@h.example.com:443?ech=%21',
      ]) {
        final server = parsedServer(raw);
        expect(mihomoCarries(server), isFalse, reason: raw);
        expect(xrayCarries(server), isTrue, reason: raw);
        expect(
          engineForServers([server], _all, EngineMode.auto),
          VpnEngine.xray,
          reason: raw,
        );
      }
    });

    test('leaves a tuic and an anytls link out when xray cannot take it', () {
      for (final raw in const [
        'tuic://u:p@h.example.com:443?pcs=aa,bb',
        'anytls://p@h.example.com:443?vcn=a,b',
      ]) {
        expect(
          engineForServers([parsedServer(raw)], _all, EngineMode.auto),
          isNull,
          reason: raw,
        );
      }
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

  group('socks, http and WireGuard URI links', () {
    late final ParsedServer http;
    late final ParsedServer socks;
    late final ParsedServer vless;
    late final ParsedServer hysteria;
    setUpAll(() {
      http = parsedServer('http://u:p@h.example.com:8080');
      socks = parsedServer('socks5://u:p@s.example.com:1080');
      vless = parsedServer('vless://uuid@v.example.com:443?security=tls');
      hysteria = parsedServer('hysteria2://p@h.example.com:443');
    });

    test('xray carries socks and http, mihomo socks only', () {
      expect(xrayCarries(http), isTrue);
      expect(xrayCarries(socks), isTrue);
      expect(mihomoCarries(socks), isTrue);
      expect(mihomoCarries(http), isFalse);
    });

    test('xray refuses an https proxy whose pin is not a SHA-256 hash', () {
      final hash = 'ab' * 32;
      final colons = List.filled(32, 'ab').join(':');

      for (final (pin, isCarried) in [
        (hash, true),
        (colons, true),
        ('$hash,$colons', true),
        ('$hash,', true),
        ('', true),
        ('ab12', false),
        ('zz' * 32, false),
        ('${'ab' * 31}a', false),
        ('$hash,ab12', false),
      ]) {
        final server = parsedServer(
          'https://u:p@h.example.com:8443?sni=h.example.com&pcs=$pin',
        );

        expect(xrayCarries(server), isCarried, reason: pin);
      }
    });

    test('a group of http and vless runs on xray', () {
      expect(
        selectEngine(
          protocols: [http.protocol, vless.protocol],
          available: {VpnEngine.xray, VpnEngine.mihomo},
        ),
        VpnEngine.xray,
      );
      expect(
        engineForServers([http, vless], _all, EngineMode.auto),
        VpnEngine.xray,
      );
    });

    test('a group of http and hysteria2 runs on neither', () {
      expect(
        selectEngine(
          protocols: [http.protocol, hysteria.protocol],
          available: {VpnEngine.xray, VpnEngine.mihomo},
        ),
        isNull,
      );
      expect(engineForServers([http, hysteria], _all, EngineMode.auto), isNull);
    });

    test('a group of socks and hysteria2 runs on mihomo', () {
      expect(
        engineForServers([socks, hysteria], _all, EngineMode.auto),
        VpnEngine.mihomo,
      );
    });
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
