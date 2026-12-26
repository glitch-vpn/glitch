// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import '../support/engines_host.dart';
import '../support/xray_server.dart';

const _users = {
  'clients': [
    {'id': madeUpUser},
  ],
};
const _password = 'made-up';

Map<String, Object?> _vlessInbound(Map<String, Object?> stream) => {
  'protocol': 'vless',
  'settings': {..._users, 'decryption': 'none'},
  'streamSettings': stream,
};

/// What a panel answers for one server in Xray's own JSON.
String _xrayJson(XrayServer server, List<Map<String, Object?>> outbounds) =>
    jsonEncode({
      'remarks': server.name,
      'outbounds': [
        ...outbounds,
        {'tag': 'direct', 'protocol': 'freedom'},
      ],
    });

Map<String, Object?> _vless(
  XrayServer server,
  Map<String, Object?> stream, {
  Map<String, Object?> more = const {},
}) => {
  'tag': 'proxy',
  'protocol': 'vless',
  'settings': {
    'vnext': [
      {
        'address': server.host,
        'port': server.port,
        'users': [
          {'id': madeUpUser, 'encryption': 'none'},
        ],
      },
    ],
  },
  'streamSettings': stream,
  ...more,
};

String _clash(XrayServer server, Map<String, Object?> options) {
  final entry = {
    'name': server.name,
    'server': server.host,
    'port': server.port,
    ...options,
  };
  return 'proxies: [${jsonEncode(entry)}]';
}

/// The subscription has to come in as one server, connect and open a site.
Future<void> _opens(
  Glitch glitch,
  XrayServer server,
  String body, {
  Duration patience = Glitch.pagePatience,
}) async {
  expect(await glitch.addSubscription([body]), 1);
  await glitch.choose(server);
  await glitch.connect();
  expect(await glitch.open('news.example', patience: patience), server.page);
}

void main() {
  const onXray = [VpnEngine.xray];
  const onMihomo = [VpnEngine.mihomo];

  for (final (kind, stream, more)
      in <(String, Map<String, Object?>, Map<String, Object?>)>[
        ('as it is', {'network': 'tcp'}, {}),
        (
          'over WebSocket with a header of its own',
          {
            'network': 'ws',
            'wsSettings': {
              'path': '/p?ed=2048',
              'headers': {'User-Agent': 'made up'},
            },
          },
          {},
        ),
        (
          'over XHTTP with padding',
          {
            'network': 'xhttp',
            'xhttpSettings': {
              'path': '/p',
              'mode': 'auto',
              'extra': {'xPaddingBytes': '100-200'},
            },
          },
          {},
        ),
        (
          'over gRPC with timers',
          {
            'network': 'grpc',
            'grpcSettings': {'serviceName': 's', 'idle_timeout': 60},
          },
          {},
        ),
        (
          'with mux',
          {'network': 'tcp'},
          {
            'mux': {'enabled': true, 'concurrency': 8},
          },
        ),
      ]) {
    onEachEngine('runs an Xray JSON server $kind', engines: onXray, (
      glitch,
    ) async {
      final server = await XrayServer.start(
        'Harbor 01',
        inbound: _vlessInbound(stream),
      );
      await _opens(
        glitch,
        server,
        _xrayJson(server, [_vless(server, stream, more: more)]),
      );
    });
  }

  onEachEngine(
    'runs an Xray JSON server whose packets are cut',
    engines: onXray,
    (glitch) async {
      final server = await XrayServer.start('Harbor 01');
      await _opens(
        glitch,
        server,
        _xrayJson(server, [
          _vless(server, {
            'network': 'tcp',
            'sockopt': {'dialerProxy': 'cut'},
          }),
          {
            'tag': 'cut',
            'protocol': 'freedom',
            'settings': {
              'fragment': {
                'packets': '1-3',
                'length': '10-20',
                'interval': '1',
              },
            },
          },
        ]),
      );
    },
  );

  onEachEngine(
    'runs an Xray JSON server with a pinned certificate',
    engines: onXray,
    (glitch) async {
      final certificate = await makeCertificate('exit.test');
      final server = await XrayServer.start(
        'Harbor 01',
        inbound: {
          'protocol': 'trojan',
          'settings': {
            'clients': [
              {'password': _password},
            ],
          },
          'streamSettings': {
            'security': 'tls',
            'tlsSettings': {
              'certificates': [certificate.settings],
            },
          },
        },
      );
      await _opens(
        glitch,
        server,
        _xrayJson(server, [
          {
            'protocol': 'trojan',
            'settings': {
              'servers': [
                {
                  'address': server.host,
                  'port': server.port,
                  'password': _password,
                },
              ],
            },
            'streamSettings': {
              'security': 'tls',
              'tlsSettings': {
                'serverName': 'exit.test',
                'pinnedPeerCertSha256': certificate.pin,
              },
            },
          },
        ]),
      );
    },
  );

  onEachEngine('runs an Xray JSON server with REALITY', engines: onXray, (
    glitch,
  ) async {
    final certificate = await makeCertificate('site.test');
    final site = await XrayServer.start(
      'Site',
      inbound: _vlessInbound({
        'security': 'tls',
        'tlsSettings': {
          'certificates': [certificate.settings],
        },
      }),
    );
    // Made up for this test.
    const privateKey = 'sA8GQE_9_VrXvNxRSjS74AvVC8sHn1K-DZeBTIkOl1M';
    const publicKey = 'e7O8doTzR04-ghUaM8okusLJAR0MPwvmTeezclXPmh4';
    final server = await XrayServer.start(
      'Harbor 01',
      inbound: _vlessInbound({
        'security': 'reality',
        'realitySettings': {
          'target': '${site.host}:${site.port}',
          'serverNames': ['site.test'],
          'privateKey': privateKey,
          'shortIds': ['ab12'],
        },
      }),
    );
    await _opens(
      glitch,
      server,
      _xrayJson(server, [
        _vless(server, {
          'network': 'tcp',
          'security': 'reality',
          'realitySettings': {
            'serverName': 'site.test',
            'publicKey': publicKey,
            'shortId': 'ab12',
            'fingerprint': 'chrome',
            'spiderX': '/',
          },
        }),
      ]),
      // A REALITY server tries its target first, and until it has the answer
      // holds a client for five seconds at a time.
      patience: const Duration(seconds: 15),
    );
  });

  onEachEngine('runs a Hysteria2 server of an Xray JSON answer', (
    glitch,
  ) async {
    final certificate = await makeCertificate('exit.test');
    Map<String, Object?> stream(Map<String, Object?> tls) => {
      'network': 'hysteria',
      'security': 'tls',
      'hysteriaSettings': {'version': 2, 'auth': _password},
      'tlsSettings': {
        'alpn': ['h3'],
        ...tls,
      },
      'finalmask': {
        'udp': [
          {
            'type': 'salamander',
            'settings': {'password': _password},
          },
        ],
      },
    };
    final server = await XrayServer.start(
      'Harbor 01',
      inbound: {
        'protocol': 'hysteria',
        'settings': {
          'version': 2,
          'clients': [
            {'auth': _password},
          ],
        },
        'streamSettings': stream({
          'certificates': [certificate.settings],
        }),
      },
    );
    await _opens(
      glitch,
      server,
      _xrayJson(server, [
        {
          'protocol': 'hysteria',
          'settings': {
            'version': 2,
            'address': server.host,
            'port': server.port,
          },
          'streamSettings': stream({
            'serverName': 'exit.test',
            'pinnedPeerCertSha256': certificate.pin,
          }),
        },
      ]),
    );
  });

  onEachEngine(
    'reaches an Xray JSON server through another one',
    engines: onXray,
    (glitch) async {
      final server = await XrayServer.start('Harbor 01');
      final relay = await XrayServer.start('Relay', isRelay: true);
      await _opens(
        glitch,
        server,
        _xrayJson(server, [
          _vless(server, {
            'sockopt': {'dialerProxy': 'relay'},
          }),
          {..._vless(relay, {}), 'tag': 'relay'},
        ]),
      );
      expect(await relay.asked(), contains(server.host));
    },
  );

  onEachEngine(
    'reaches a Clash server through another one',
    engines: onMihomo,
    (glitch) async {
      final server = await XrayServer.start('Harbor 01');
      final relay = await XrayServer.start('Relay', isRelay: true);
      Map<String, Object?> entry(XrayServer server) => {
        'name': server.name,
        'type': 'vless',
        'server': server.host,
        'port': server.port,
        'uuid': madeUpUser,
      };
      final proxies = [
        {...entry(server), 'dialer-proxy': relay.name},
        entry(relay),
      ];
      expect(
        await glitch.addSubscription(['proxies: ${jsonEncode(proxies)}']),
        2,
      );
      await glitch.choose(server);
      await glitch.connect();
      expect(await glitch.open('news.example'), server.page);
      expect(await relay.asked(), contains(server.host));
    },
  );

  for (final (kind, stream, options)
      in <(String, Map<String, Object?>, Map<String, Object?>)>[
        ('with fast open', {'network': 'tcp'}, {'tfo': true}),
        (
          'over WebSocket with a header of its own',
          {
            'network': 'ws',
            'wsSettings': {'path': '/p'},
          },
          {
            'network': 'ws',
            'ws-opts': {
              'path': '/p',
              'headers': {'X-Made-Up': 'y'},
            },
          },
        ),
        (
          'over XHTTP',
          {
            'network': 'xhttp',
            'xhttpSettings': {'path': '/p'},
          },
          {
            'network': 'xhttp',
            'xhttp-opts': {'path': '/p', 'mode': 'packet-up'},
          },
        ),
      ]) {
    // Fast open is this device's own, and keeps the server on both engines.
    onEachEngine(
      'runs a Clash server $kind',
      engines: options.containsKey('tfo') ? VpnEngine.values : onMihomo,
      (glitch) async {
        final server = await XrayServer.start(
          'Harbor 01',
          inbound: _vlessInbound(stream),
        );
        await _opens(
          glitch,
          server,
          _clash(server, {'type': 'vless', 'uuid': madeUpUser, ...options}),
        );
      },
    );
  }

  for (final (kind, masks, options)
      in <(String, List<Object?>, Map<String, Object?>)>[
        (
          'a seed and a header',
          [
            {
              'type': 'mkcp-legacy',
              'settings': {'header': '', 'value': _password},
            },
            {
              'type': 'mkcp-legacy',
              'settings': {'header': 'srtp', 'value': ''},
            },
          ],
          {'seed': _password, 'header': 'srtp', 'mtu': 1200},
        ),
        (
          'neither',
          [
            {
              'type': 'mkcp-legacy',
              'settings': {'header': '', 'value': ''},
            },
          ],
          {'mtu': 1200},
        ),
      ]) {
    onEachEngine(
      'runs a Clash VMess server over mKCP with $kind',
      engines: onXray,
      (glitch) async {
        final server = await XrayServer.start(
          'Harbor 01',
          inbound: {
            'protocol': 'vmess',
            'settings': _users,
            'streamSettings': {
              'network': 'kcp',
              'finalmask': {'udp': masks},
            },
          },
        );
        await _opens(
          glitch,
          server,
          _clash(server, {
            'type': 'vmess',
            'uuid': madeUpUser,
            'alterId': 0,
            'cipher': 'auto',
            'network': 'mkcp',
            'mkcp-opts': options,
          }),
        );
      },
    );
  }
}
