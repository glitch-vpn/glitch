// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:math';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/sources/config_blob.dart';
import 'package:glitch/data/sources/link_parser.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/process_end.dart';
import 'package:glitch/data/vpn/link_verdicts.dart';
import 'package:glitch/data/vpn/session_routing.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart'
    show RoutingPlatform;
import 'package:glitch/data/vpn/routing_plan.dart'
    show EveryProviderServers, ProviderServers;
import 'package:glitch_vpn_core/glitch_vpn_core.dart'
    show VpnEngine, VpnSessionKind;
import 'package:glitch_vpn_core/vpn_server_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:process_end/process_end.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/gated_settings.dart';
import '../../support/link_verdicts.dart';
import '../../support/results.dart';

List<ProviderWithServers> _groups(List<SavedServer> servers) => [
  ProviderWithServers(provider: manualProvider, servers: servers),
];

/// A failed ping has an alive flag and no delay in the repository.
SavedServer _pinged(
  int id,
  int? milliseconds, {
  int providerId = 1,
  ServerProtocol protocol = ServerProtocol.vless,
}) {
  final server = savedServer(
    id,
    's$id',
    providerId: providerId,
    protocol: protocol,
  );
  return milliseconds == null ? server : _withPing(server, milliseconds);
}

SavedServer _withPing(SavedServer server, int milliseconds) => server.copyWith(
  alive: Value(milliseconds >= 0),
  lastPingMs: Value(milliseconds >= 0 ? milliseconds : null),
);

ConnectPool _session(
  ServerSelection selection,
  List<ProviderWithServers> groups, {
  Set<VpnEngine> available = const {},
  EngineMode mode = EngineMode.auto,
  LinkVerdicts verdicts = LinkVerdicts.empty,
  String? globalFingerprint,
}) =>
    sessionPoolFor(
      selection,
      groups,
      available: available,
      mode: mode,
      verdicts: verdicts,
      globalFingerprint: globalFingerprint,
    )!;

/// The connect's own sequence: [connectPoolFor], then [poolHandedOver].
ConnectPool _connectHands(
  ServerSelection selection,
  List<ProviderWithServers> groups, {
  Set<VpnEngine> available = const {},
  EngineMode mode = EngineMode.auto,
  LinkVerdicts verdicts = LinkVerdicts.empty,
  String? globalFingerprint,
  String? xrayBalancerStrategy,
  String? mihomoBalancerStrategy,
  bool asked = false,
}) {
  final pool =
      connectPoolFor(
        selection,
        groups,
        xrayBalancerStrategy: xrayBalancerStrategy,
        mihomoBalancerStrategy: mihomoBalancerStrategy,
      )!;
  return poolHandedOver(
    pool,
    selection,
    available: available,
    mode: mode,
    verdicts: verdicts,
    fingerprint: pool.fingerprint ?? globalFingerprint,
    asked: asked,
  )!;
}

/// The engines that carry every server of [pool], the only ones a session on it
/// can run on.
Set<VpnEngine> _enginesFor(ConnectPool pool, LinkVerdicts verdicts) => {
  for (final engine in VpnEngine.values)
    if (engineCarriesAll(
      engine,
      [for (final pooled in pool.servers) pooled.parsed],
      verdicts,
      fingerprint: pool.fingerprint,
    ))
      engine,
};

/// Servers only xray carries, ids from 1, then [mihomoOnly] ones only mihomo
/// does.
({List<SavedServer> servers, LinkVerdicts verdicts}) _splitProvider({
  required int xrayOnly,
  required int mihomoOnly,
}) {
  final servers = [
    for (var id = 1; id <= xrayOnly + mihomoOnly; id++)
      _pinged(
        id,
        null,
        protocol:
            id <= xrayOnly ? ServerProtocol.vless : ServerProtocol.hysteria2,
      ),
  ];
  return (
    servers: servers,
    verdicts: stubLinkVerdicts(
      [for (final server in servers) server.rawLink],
      overrides: {
        for (final server in servers.take(xrayOnly))
          server.rawLink: linkVerdictResult(mihomo: false),
      },
    ),
  );
}

SavedServer _onSharedEndpoint(int id, String name) => savedServer(
  id,
  name,
).copyWith(host: 'shared.example.com', rawLink: _sharedLink(name));

String _sharedLink(String name) => 'vless://$name@shared.example.com:443#$name';

/// The core's account of the pool it was handed, entry by entry, with [picked]
/// as its balancer's pick.
VpnServerSelection _reportOf(ConnectPool pool, {required int picked}) {
  final servers = [
    for (final (index, pooled) in pool.servers.indexed)
      VpnServerInfo(
        index: index,
        name: pooled.saved.name,
        host: pooled.saved.host,
        port: pooled.saved.port,
        protocol: pooled.parsed.protocol.label,
      ),
  ];
  return reportedPool(servers: servers, selected: servers[picked]);
}

/// A process over the same store, with the core's replay as [vpn] holds it.
Future<ActiveConnection> relaunch(
  SettingsRepository settings,
  FakeVpnService vpn, {
  PreviousProcessEnd? processEnd,
}) async {
  final active = ActiveConnection(vpn, settings, processEnd: processEnd);
  await active.restored;
  return active;
}

class _FixedEnd implements PreviousProcessEnd {
  const _FixedEnd(this.facts, {this.beforeRead});

  final PreviousProcessFacts facts;
  final Future<void> Function()? beforeRead;

  @override
  Future<void> rememberBoot() async {}

  @override
  Future<PreviousProcessFacts> read() async {
    await beforeRead?.call();
    return facts;
  }
}

class _UnreadableSession extends SettingsRepository {
  _UnreadableSession(super.db);

  @override
  Future<ConnectedSession?> readConnectedSession() async =>
      throw const StoreUnreadable();
}

class _UnreadablePreferences extends SettingsRepository {
  _UnreadablePreferences(super.db);

  @override
  Future<AppPreferences> read() async => throw const StoreUnreadable();
}

void main() {
  test(
    'a document no engine carries enters no pool, and one not judged yet does',
    () {
      final link =
          parseConfigBlob(
            'proxies: [{type: vless, uuid: user, server: node.test, port: 443, packet-addr: true}]',
          ).servers.single.rawLink;
      final other = savedServer(2, 'Other');
      final groups = _groups([
        savedServer(1, 'Doc').copyWith(rawLink: link),
        other,
      ]);
      for (final supported in [null, false, true]) {
        final verdicts = LinkVerdicts.of({
          if (supported != null)
            (link, ''): linkVerdictResult(xray: false, mihomo: supported),
          (other.rawLink, ''): linkVerdictResult(),
        });
        ConnectPool? pool(ServerSelection selection) => sessionPoolFor(
          selection,
          groups,
          available: const {},
          mode: EngineMode.auto,
          verdicts: verdicts,
        );
        // The core judges a pinned one, as it does a pinned link.
        expect(pool(const SelectedServer(1))!.serverIds, [1]);
        expect(
          pool(SelectedBalancer.ofProvider(manualProvider.id))?.serverIds,
          supported == false ? [2] : [1, 2],
        );
      }
    },
  );
  for (final platform in RoutingPlatform.values) {
    test(
      'a relaunch restores proxy metadata only over an Android session ($platform)',
      () async {
        final database = AppDatabase.inMemory();
        addTearDown(database.close);
        final settings = SettingsRepository(database);
        const proxy = SessionProxy(mode: ConnectionMode.proxy, port: 15808);
        await settings.setConnectedServerIds([42], proxy: proxy);
        final replay = Completer<void>();
        final service = FakeVpnService(platform: platform);
        final session = ActiveConnection(
          service,
          settings,
          replayed: replay.future,
        );
        expect(session.proxy, isNull);
        service.emit(VpnStatus.connected);
        replay.complete();
        await session.restored;

        if (platform == RoutingPlatform.android) {
          expect(session.proxy, proxy);
          expect(session.handedOver, [42]);
          await session.started([43]);
          expect(session.proxy, isNull);
          expect(await settings.readConnectedProxy(), isNull);
        } else {
          expect(session.proxy, isNull);
          expect(await settings.readConnectedServerIds(), isNull);
        }
      },
    );
  }

  test(
    'the plugin kind wins over a stored proxy, and the port is the stored one',
    () async {
      final database = AppDatabase.inMemory();
      addTearDown(database.close);
      final settings = SettingsRepository(database);
      const stored = SessionProxy(
        mode: ConnectionMode.systemProxy,
        port: 15808,
      );
      await settings.setConnectedServerIds([42], proxy: stored);

      final tunnel =
          FakeVpnService(platform: RoutingPlatform.android)
            ..reportedSessionKind = VpnSessionKind.tunnel
            ..emit(VpnStatus.connected);
      final asTunnel = await relaunch(settings, tunnel);
      expect(asTunnel.heldSession, HeldSession.tunnel);
      expect(asTunnel.proxy, isNull);
      expect(await settings.readConnectedProxy(), isNull);
      expect(await settings.readConnectedServerIds(), [42]);

      await settings.setConnectedServerIds([42], proxy: stored);
      final proxy =
          FakeVpnService(platform: RoutingPlatform.android)
            ..reportedSessionKind = VpnSessionKind.proxy
            ..emit(VpnStatus.connected);
      final asProxy = await relaunch(settings, proxy);
      expect(asProxy.heldSession, HeldSession.proxy);
      expect(
        asProxy.proxy,
        const SessionProxy(mode: ConnectionMode.proxy, port: 15808),
      );

      await settings.setConnectedServerIds([42]);
      final missing =
          FakeVpnService(platform: RoutingPlatform.android)
            ..reportedSessionKind = VpnSessionKind.proxy
            ..emit(VpnStatus.connected);
      final withoutPort = await relaunch(settings, missing);
      expect(withoutPort.heldSession, HeldSession.proxy);
      expect(withoutPort.proxy?.port, isNull);
      expect(withoutPort.proxy?.mode, ConnectionMode.proxy);
      expect(await settings.readConnectedProxy(), isNull);
      expect(await settings.readConnectedServerIds(), [42]);

      await settings.setConnectedServerIds([42]);
      final unknown = FakeVpnService(platform: RoutingPlatform.android)
        ..emit(VpnStatus.connected);
      final unanswered = await relaunch(settings, unknown);
      expect(unanswered.heldSession, HeldSession.unknown);
      expect(unanswered.proxy, isNull);
      expect(unanswered.handedOver, [42]);
    },
  );

  test('a new Android process knows the login of the proxy it finds', () async {
    final database = AppDatabase.inMemory();
    addTearDown(database.close);
    final settings = SettingsRepository(database);
    await settings.setConnectionMode(ConnectionMode.proxy);
    final credentials = (await settings.read()).proxy.credentials!;
    FakeVpnService service() =>
        FakeVpnService(platform: RoutingPlatform.android)
          ..reportedSessionKind = VpnSessionKind.proxy
          ..emit(VpnStatus.connected);

    final first = await relaunch(
      settings,
      service()..proxyCredentials = credentials,
    );
    await first.started([
      42,
    ], proxy: const SessionProxy(mode: ConnectionMode.proxy, port: 10808));
    first.settled();
    await first.recorded;

    final reopened = await relaunch(settings, service());
    expect(reopened.proxy?.credentials, credentials);
    expect(reopened.proxy?.canCopyUrl, isTrue);

    // The listener keeps the login it started with.
    await settings.setProxyCredentials(
      login: credentials.login,
      password: 'another-password',
    );
    final afterChange = await relaunch(settings, service());
    expect(afterChange.proxy?.port, 10808);
    expect(afterChange.proxy?.credentials, isNull);
    expect(afterChange.proxy?.canCopyUrl, isFalse);
  });

  test(
    'a proxy that a system proxy replaces is named until it stops',
    () async {
      final database = AppDatabase.inMemory();
      addTearDown(database.close);
      final service = FakeVpnService();
      final active = await relaunch(SettingsRepository(database), service);
      await active.started([
        42,
      ], proxy: const SessionProxy(mode: ConnectionMode.proxy, port: 10808));
      service.emit(VpnStatus.connected);
      active.settled();
      expect(active.replacedMode, isNull);

      await active.started(
        [42],
        proxy: const SessionProxy(
          mode: ConnectionMode.systemProxy,
          port: 10808,
        ),
        replacing: true,
      );
      expect(active.replacedMode, ConnectionMode.proxy);

      service
        ..emit(VpnStatus.connecting)
        ..emit(VpnStatus.connected);
      expect(active.replacedMode, isNull);
      active.settled();
      expect(active.replacedMode, isNull);
    },
  );

  test('a system proxy whose setting was taken is named a proxy, before and '
      'while another takes its place', () async {
    final database = AppDatabase.inMemory();
    addTearDown(database.close);
    final service = FakeVpnService();
    final active = await relaunch(SettingsRepository(database), service);
    const systemProxy = SessionProxy(
      mode: ConnectionMode.systemProxy,
      port: 10808,
    );
    await active.started([42], proxy: systemProxy);
    service.emit(VpnStatus.connected);
    active.settled();
    service.takeSystemProxy();
    expect(active.namedProxy?.mode, ConnectionMode.proxy);
    expect(active.namedProxy?.port, 10808);
    expect(active.proxy?.mode, ConnectionMode.systemProxy);

    await active.started([43], proxy: systemProxy, replacing: true);
    expect(active.replacedMode, ConnectionMode.proxy);
  });

  test('unreadable preferences cost a proxy only its login', () async {
    final database = AppDatabase.inMemory();
    addTearDown(database.close);
    final settings = SettingsRepository(database);
    await settings.setConnectionMode(ConnectionMode.proxy);
    final credentials = (await settings.read()).proxy.credentials!;
    await settings.setConnectedServerIds(
      [42],
      selection: const SelectedServer(42),
      proxy: SessionProxy.withReportedLogin(
        mode: ConnectionMode.proxy,
        port: 15808,
        credentials: credentials,
      ),
    );
    FakeVpnService service() =>
        FakeVpnService(platform: RoutingPlatform.android)
          ..reportedSessionKind = VpnSessionKind.proxy
          ..emit(VpnStatus.connected);

    final active = await relaunch(_UnreadablePreferences(database), service());

    expect(active.proxy?.port, 15808);
    expect(active.proxy?.credentials, isNull);
    expect(active.proxy?.canCopyUrl, isFalse);
    expect(active.handedOver, [42]);
    expect(active.selection, const SelectedServer(42));

    // The next process, whose read answers, finds the login again.
    final reopened = await relaunch(settings, service());
    expect(reopened.proxy?.credentials, credentials);
  });

  test('an unreadable session cannot supply the port on Android', () async {
    final database = AppDatabase.inMemory();
    addTearDown(database.close);
    final service =
        FakeVpnService(platform: RoutingPlatform.android)
          ..reportedSessionKind = VpnSessionKind.proxy
          ..emit(VpnStatus.connected);

    final active = await relaunch(_UnreadableSession(database), service);

    expect(active.heldSession, HeldSession.proxy);
    expect(active.proxy?.mode, ConnectionMode.proxy);
    expect(active.proxy?.port, isNull);
    expect(await SettingsRepository(database).readConnectedProxy(), isNull);
  });

  group('which node the tunnel is on', () {
    test('is the saved row at the position the core names', () {
      final servers = [
        savedServer(1, 'A', countryCode: 'nl'),
        savedServer(2, 'B'),
      ];

      final live = resolveLiveConnection(
        reportedPool(
          servers: [liveServer('A'), liveServer('B', index: 1)],
          selected: liveServer('B', index: 1),
        ),
        [1, 2],
        _groups(servers),
      );

      expect(
        live,
        isA<LiveSavedServer>()
            .having((l) => l.server.id, 'server', 2)
            .having((l) => l.provider.id, 'provider', manualProvider.id),
      );
    });

    /// Two links of one provider may share a host, a port and a protocol and
    /// differ only in their credentials, so the endpoint names neither.
    test('tells apart two links on one endpoint', () {
      final servers = [_onSharedEndpoint(1, 'A'), _onSharedEndpoint(2, 'B')];
      final second = liveServer('B', host: 'shared.example.com', index: 1);

      final live = resolveLiveConnection(
        reportedPool(
          servers: [liveServer('A', host: 'shared.example.com'), second],
          selected: second,
        ),
        [1, 2],
        _groups(servers),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 2));
    });

    /// A scheme read through `Uri.parse` saves its host lowercased; the core
    /// reports it as the link wrote it.
    test('reads a host the link wrote in capitals as the saved row', () {
      final picked = liveServer('A', host: 'A.Example.COM');

      final live = resolveLiveConnection(
        reportedPool(servers: [picked], selected: picked),
        [1],
        _groups([savedServer(1, 'a')]),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 1));
    });

    test(
      'matches a saved escaped IDN or bracketed IPv6 host to the plain one',
      () {
        final rows = [
          savedServer(
            1,
            'idn',
          ).copyWith(host: '%D0%BF%D1%80%D0%B8%D0%BC%D0%B5%D1%80.%D1%80%D1%84'),
          savedServer(2, 'v6').copyWith(host: '[2001:db8::1]'),
        ];

        for (final (row, host) in [
          (rows[0], 'пример.рф'),
          (rows[1], '2001:db8::1'),
        ]) {
          final picked = liveServer(row.name, host: host);
          final live = resolveLiveConnection(
            reportedPool(servers: [picked], selected: picked),
            [row.id],
            _groups(rows),
          );

          expect(
            live,
            isA<LiveSavedServer>().having((l) => l.server.id, 'row', row.id),
            reason: host,
          );
        }
      },
    );

    test('matches a host with an escape the core reports as written', () {
      final row = savedServer(1, 'a').copyWith(host: 'a%2Eexample.com');
      final picked = liveServer('A', host: 'a%2Eexample.com');

      final live = resolveLiveConnection(
        reportedPool(servers: [picked], selected: picked),
        [1],
        _groups([row]),
      );

      expect(live, isA<LiveSavedServer>());
    });

    test('does not decode the host the core reports', () {
      final picked = liveServer('A', host: '%2531.example');

      final live = resolveLiveConnection(
        reportedPool(servers: [picked], selected: picked),
        [1],
        _groups([savedServer(1, 'a').copyWith(host: '1.example')]),
      );

      expect(live, isA<LiveUnsavedServer>());
    });

    /// The connect leaves out a link that does not parse, so the core counts
    /// positions without it, and the record does too.
    test('counts positions without a link the connect left out', () {
      final servers = [
        savedServer(1, 'X').copyWith(rawLink: 'ssr://unsupported'),
        savedServer(2, 'A'),
        savedServer(3, 'B'),
      ];
      final pool =
          connectPoolFor(SelectedBalancer.ofProvider(manualProvider.id), [
            ProviderWithServers(provider: manualProvider, servers: servers),
          ])!;

      final live = resolveLiveConnection(
        reportedPool(
          servers: [liveServer('A'), liveServer('B', index: 1)],
          selected: liveServer('B', index: 1),
        ),
        pool.serverIds,
        _groups(servers),
      );

      expect(pool.serverIds, [2, 3]);
      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 3));
    });

    /// The record is the order the connect handed over, whatever order the rows
    /// have since been stored in.
    test('follows the order the connect handed over, not the stored one', () {
      final live = resolveLiveConnection(
        reportedPool(
          servers: [liveServer('B'), liveServer('A', index: 1)],
          selected: liveServer('A', index: 1),
        ),
        [2, 1],
        _groups([savedServer(1, 'A'), savedServer(2, 'B')]),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 1));
    });

    /// A record that belongs to another session names a row whose endpoint is
    /// not the core's, and naming it would name the wrong node.
    test('carries the core’s own name when the recorded row is elsewhere', () {
      final live = resolveLiveConnection(
        reportedPool(
          servers: [liveServer('A'), liveServer('C', index: 1)],
          selected: liveServer('C', index: 1),
        ),
        [1, 2],
        _groups([savedServer(1, 'A'), savedServer(2, 'B')]),
      );

      expect(live, isA<LiveUnsavedServer>().having((l) => l.name, 'name', 'C'));
    });

    /// The core names the protocol it carries the link as, so a WireGuard paste
    /// is reported as awg and comparing the labels directly would never match.
    test('matches a wireguard row against the awg protocol the core names', () {
      final row = savedServer(
        3,
        'W',
        protocol: ServerProtocol.wireguard,
      ).copyWith(
        rawLink:
            '[Interface]\nPrivateKey = key\n'
            '[Peer]\nEndpoint = W.example.com:443',
      );

      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('W', protocol: 'awg')]),
        [3],
        _groups([row]),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 3));
    });

    test('carries the core’s own name when no row matches it', () {
      final live = resolveLiveConnection(
        reportedPool(
          servers: [
            liveServer('DE-02', host: 'gone.example.com', protocol: 'ss'),
          ],
        ),
        [1],
        _groups([savedServer(1, 'A')]),
      );

      expect(
        live,
        isA<LiveUnsavedServer>()
            .having((l) => l.name, 'name', 'DE-02')
            .having((l) => l.protocol, 'protocol', ServerProtocol.shadowsocks),
      );
    });

    test('carries the core’s own name when the recorded row is gone', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('A')]),
        [9],
        _groups([savedServer(1, 'A')]),
      );

      expect(live, isA<LiveUnsavedServer>().having((l) => l.name, 'name', 'A'));
    });

    test('carries the core’s own name with no record of the connect', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('A')]),
        null,
        _groups([savedServer(1, 'A')]),
      );

      expect(live, isA<LiveUnsavedServer>().having((l) => l.name, 'name', 'A'));
    });

    test('takes the country off a name that carries its flag', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('\u{1F1F3}\u{1F1F1} | Amsterdam')]),
        null,
        _groups([savedServer(1, 'A')]),
      );

      expect(
        live,
        isA<LiveUnsavedServer>()
            .having((l) => l.name, 'name', 'Amsterdam')
            .having((l) => l.countryCode, 'countryCode', 'nl'),
      );
    });

    test('names a server whose name is only a flag by its address', () {
      final live = resolveLiveConnection(
        reportedPool(
          servers: [
            liveServer(
              '\u{1F1F3}\u{1F1F1}',
              host: 'nl.example.com',
              port: 8443,
            ),
          ],
        ),
        null,
        _groups([savedServer(1, 'A')]),
      );

      expect(
        live,
        isA<LiveUnsavedServer>()
            .having((l) => l.name, 'name', 'nl.example.com:8443')
            .having((l) => l.countryCode, 'countryCode', 'nl'),
      );
    });

    test('is the single entry of a pool of one, picked or not', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('A')]),
        [1],
        _groups([savedServer(1, 'A')]),
      );

      expect(live, isA<LiveSavedServer>().having((l) => l.server.id, 'row', 1));
    });

    /// A strategy dispatching per connection reports the pool and no pick, so
    /// naming any one of them would be a guess.
    test('is the whole pool when the strategy names no pick', () {
      final live = resolveLiveConnection(
        reportedPool(servers: [liveServer('A'), liveServer('B', index: 1)]),
        [1, 2],
        _groups([savedServer(1, 'A'), savedServer(2, 'B')]),
      );

      expect(live, isA<LiveBalancedPool>().having((l) => l.count, 'count', 2));
    });

    test('names the provider of the pool it counts, or none when it mixes', () {
      ConfigProvider? providerOf(List<ProviderWithServers> groups) {
        final live = resolveLiveConnection(
          reportedPool(servers: [liveServer('A'), liveServer('B', index: 1)]),
          [1, 2],
          groups,
        );
        return (live as LiveBalancedPool).provider;
      }

      final one = _groups([savedServer(1, 'A'), savedServer(2, 'B')]);
      expect(providerOf(one), one.single.provider);
      expect(
        providerOf([
          ProviderWithServers(
            provider: subscriptionProvider(1, 'One'),
            servers: [savedServer(1, 'A')],
          ),
          ProviderWithServers(
            provider: subscriptionProvider(2, 'Two'),
            servers: [savedServer(2, 'B', providerId: 2)],
          ),
        ]),
        isNull,
      );
    });

    test('is unreported before the session’s first report lands', () {
      expect(
        resolveLiveConnection(null, [1], _groups([savedServer(1, 'A')])),
        isA<LiveUnreported>(),
      );
      expect(
        resolveLiveConnection(reportedPool(servers: []), [
          1,
        ], _groups([savedServer(1, 'A')])),
        isA<LiveUnreported>(),
      );
    });
  });

  /// A process that dies under a live tunnel keeps nothing in memory; the core
  /// replays its report and the record the connect stored is what it is read
  /// against.
  group('a reattach after the process died', () {
    test('names the row the connect handed over at that position', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final settings = SettingsRepository(db);
      final connecting = ActiveConnection(FakeVpnService(), settings);
      final configs = ConfigRepository(db, connecting);
      await configs.addConfigs(
        [
          _sharedLink('First'),
          _sharedLink('Second'),
          'trojan://pass@other.example.com:443#Other',
        ].join('\n'),
      );
      final selection = SelectedBalancer.ofProvider(
        await configs.manualProviderId(),
      );
      final connected =
          connectPoolFor(selection, await configs.loadProviders())!;
      await connecting.started(connected.serverIds);
      final report = _reportOf(connected, picked: 1);

      final restarted = ConfigRepository(
        db,
        ActiveConnection(FakeVpnService(), settings),
      );
      final live = resolveLiveConnection(
        report,
        await settings.readConnectedServerIds(),
        await restarted.loadProviders(),
      );

      expect(
        live,
        isA<LiveSavedServer>()
            .having((l) => l.server.name, 'name', 'Second')
            .having((l) => l.server.id, 'row', connected.servers[1].saved.id),
      );
    });
  });

  /// Several links on one endpoint, so the endpoint check cannot tell them
  /// apart and only the record the connect stored can.
  group('a pool whose rows moved under the live tunnel', () {
    late AppDatabase db;
    late SettingsRepository settings;
    late ActiveConnection connecting;
    late ConfigRepository configs;
    late int providerId;
    late ConnectPool connected;

    setUp(() async {
      db = AppDatabase.inMemory();
      addTearDown(db.close);
      settings = SettingsRepository(db);
      connecting = ActiveConnection(FakeVpnService(), settings);
      configs = ConfigRepository(db, connecting);
      await configs.addConfigs(
        [_sharedLink('X'), _sharedLink('A'), _sharedLink('B')].join('\n'),
      );
      providerId = await configs.manualProviderId();
      connected =
          connectPoolFor(
            SelectedBalancer.ofProvider(providerId),
            await configs.loadProviders(),
          )!;
    });

    Future<SavedServer> rowNamed(String name) async =>
        (await configs.loadProviders()).single.servers.firstWhere(
          (server) => server.name == name,
        );

    ParsedServer parsed(String name) => parsedServer(_sharedLink(name));

    /// A relaunch over a tunnel the core has replayed, with [report] as the
    /// pool it pushed or not yet.
    Future<(ActiveConnection, ConfigRepository)> relaunchOverTunnel({
      VpnServerSelection? report,
    }) async {
      final active = await relaunch(
        settings,
        FakeVpnService()
          ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected)
          ..reportedSelection = report,
      );
      return (active, ConfigRepository(db, active));
    }

    test('a restored row does not move the core’s pick', () async {
      final removed = valueOf(
        await configs.deleteServer((await rowNamed('X')).id),
      );
      final withoutX =
          connectPoolFor(
            SelectedBalancer.ofProvider(providerId),
            await configs.loadProviders(),
          )!;
      await connecting.started(withoutX.serverIds);
      await configs.restoreServer(removed);

      final live = resolveLiveConnection(
        _reportOf(withoutX, picked: 1),
        connecting.handedOver,
        await configs.loadProviders(),
      );

      expect(
        live,
        isA<LiveSavedServer>().having((l) => l.server.name, 'name', 'B'),
      );
    });

    test(
      'a refresh before the core replays keeps the live rows and names the pick',
      () async {
        await connecting.started(connected.serverIds);
        final (relaunched, relaunchedConfigs) = await relaunchOverTunnel();

        await relaunchedConfigs.refreshServers(providerId, [
          parsed('X'),
        ], isConnected: relaunched.carries);

        final groups = await configs.loadProviders();
        final rows = groups.single.servers;
        expect(rows.map((row) => row.name), containsAll(['X', 'A', 'B']));
        expect(rows.where((row) => row.pendingRemoval), hasLength(2));
        expect(
          resolveLiveConnection(
            _reportOf(connected, picked: 2),
            relaunched.handedOver,
            groups,
          ),
          isA<LiveSavedServer>().having((l) => l.server.name, 'name', 'B'),
        );
      },
    );

    /// The core spells the host with a trailing dot, which the endpoint check
    /// does not read as the saved host, so the pick is shown under the core's own
    /// name.
    test('a refresh after the replay keeps a row the core spells otherwise, '
        'without naming it', () async {
      await connecting.started(connected.serverIds);
      final spelledOtherwise = reportedPool(
        servers: [
          liveServer('X', host: 'shared.example.com.'),
          liveServer('A', host: 'shared.example.com.', index: 1),
          liveServer('B', host: 'shared.example.com.', index: 2),
        ],
        selected: liveServer('B', host: 'shared.example.com.', index: 2),
      );
      final (relaunched, relaunchedConfigs) = await relaunchOverTunnel(
        report: spelledOtherwise,
      );

      await relaunchedConfigs.refreshServers(providerId, [
        parsed('X'),
        parsed('A'),
      ], isConnected: relaunched.carries);

      final groups = await configs.loadProviders();
      expect(groups.single.servers.map((row) => row.name), contains('B'));
      expect(
        resolveLiveConnection(spelledOtherwise, relaunched.handedOver, groups),
        isA<LiveUnsavedServer>().having((l) => l.name, 'name', 'B'),
      );
    });
  });

  group('the record of the servers the connect handed over', () {
    late AppDatabase db;
    late SettingsRepository settings;
    late ActiveConnection connecting;
    late int providerId;
    late ConfigRepository configs;
    late ConnectPool connected;

    setUp(() async {
      db = AppDatabase.inMemory();
      addTearDown(db.close);
      settings = SettingsRepository(db);
      connecting = ActiveConnection(FakeVpnService(), settings);
      configs = ConfigRepository(db, connecting);
      await configs.addConfigs([_sharedLink('A'), _sharedLink('B')].join('\n'));
      providerId = await configs.manualProviderId();
      connected =
          connectPoolFor(
            SelectedBalancer.ofProvider(providerId),
            await configs.loadProviders(),
          )!;
      await connecting.started(connected.serverIds);
    });

    group('what the session took of the routing', () {
      const took = SessionRouting(scope: ProviderServers(1), digest: 'took');
      const next = SessionRouting(scope: ProviderServers(2), digest: 'next');
      late FakeVpnService service;
      late ActiveConnection active;

      setUp(() async {
        service = FakeVpnService()..emit(VpnStatus.connected);
        active = ActiveConnection(service, settings);
        await active.restored;
        await active.started(connected.serverIds, routing: took);
        active.settled();
      });

      test('is confirmed once the core has it up, and that is told', () async {
        expect(active.confirmed, isTrue);
        await active.started([1], routing: next, replacing: true);
        expect(active.confirmed, isFalse);
        final told = <SessionRouting?>[];
        final changes = active.changes.listen((_) => told.add(active.routing));
        addTearDown(changes.cancel);

        active.settled();

        expect(told, [next]);
        expect(active.confirmed, isTrue);
        service.emit(VpnStatus.connecting);
        expect(active.confirmed, isFalse);
      });

      test('comes back with a switch the core refuses', () async {
        await active.started([1], routing: next, replacing: true);
        expect(active.routing, next);

        active.replaceRefused();

        expect(active.routing, took);
        await active.recorded;
        expect(
          (await settings.readConnectedSession())?.routing?.digest,
          'took',
        );
      });

      for (final switched in [true, false]) {
        test('follows a switch the core settles later '
            '(${switched ? 'done' : 'rolled back'})', () async {
          await active.started([1], routing: next, replacing: true);
          active.switchUnconfirmed('change');
          expect(active.routing, isNull);

          active.reconcileSwitch('change', switched: switched);

          expect(active.routing, switched ? next : took);
        });
      }

      test('stays when a proxy\'s login joins its record', () async {
        const proxy = SessionProxy(mode: ConnectionMode.proxy, port: 10808);
        await active.started([1], proxy: proxy, routing: next, replacing: true);

        active.settled();
        await active.recorded;

        expect(active.routing, next);
        expect(
          (await settings.readConnectedSession())?.routing?.digest,
          'next',
        );
      });

      test('is read back over the session a relaunch finds', () async {
        await active.recorded;

        final relaunched = await relaunch(settings, service);

        expect(relaunched.routing?.digest, 'took');
      });
    });

    test(
      'names neither kind until a change between a tunnel and a proxy settles',
      () async {
        final service =
            FakeVpnService()
              ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);
        final active = ActiveConnection(service, settings);
        await active.restored;
        await active.started(connected.serverIds);
        active.settled();
        expect(active.heldSession, HeldSession.tunnel);

        await active.started(connected.serverIds, replacing: true);
        expect(active.heldSession, HeldSession.tunnel);
        active.settled();

        const proxy = SessionProxy(mode: ConnectionMode.proxy, port: 10808);
        await active.started(
          connected.serverIds,
          proxy: proxy,
          replacing: true,
        );
        expect(active.heldSession, HeldSession.unknown);
        expect(active.proxy, isNull);
        active.replaceRefused();
        expect(active.heldSession, HeldSession.tunnel);
        expect(active.proxy, isNull);

        await active.started(
          connected.serverIds,
          proxy: proxy,
          replacing: true,
        );
        final told = <HeldSession>[];
        final changes = active.changes.listen(
          (_) => told.add(active.heldSession),
        );
        addTearDown(changes.cancel);
        active.settled();
        expect(told, [HeldSession.proxy]);
        expect(active.proxy?.mode, proxy.mode);
        expect(active.proxy?.port, proxy.port);
        await active.recorded;
      },
    );

    test(
      'does not name a tunnel over a session of unknown kind until it settles',
      () async {
        final active = await relaunch(
          settings,
          FakeVpnService(platform: RoutingPlatform.android)
            ..emit(VpnStatus.connected),
        );
        expect(active.heldSession, HeldSession.unknown);

        await active.started(connected.serverIds, replacing: true);
        expect(active.heldSession, HeldSession.unknown);
        active.settled();
        expect(active.heldSession, HeldSession.tunnel);

        active.ended();
        expect(active.heldSession, HeldSession.unknown);
        await active.recorded;
      },
    );

    test('stands again when a replacement is cancelled as it clears', () async {
      final active = await relaunch(
        settings,
        FakeVpnService()
          ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected),
      );

      final cancelled = await active.started(
        const [99],
        replacing: true,
        stillCurrent: () => false,
      );
      await active.recorded;

      expect((cancelled as Ok).value, ConnectionStartRecord.cancelled);
      expect(active.handedOver, connected.serverIds);
      expect(await settings.readConnectedServerIds(), connected.serverIds);
    });

    test('is read back while the core reports a session', () async {
      final relaunched = await relaunch(
        settings,
        FakeVpnService()
          ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected),
      );

      expect(relaunched.handedOver, connected.serverIds);
    });

    test('is read back while the core is still connecting', () async {
      final relaunched = await relaunch(
        settings,
        FakeVpnService()
          ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connecting),
      );

      expect(relaunched.handedOver, connected.serverIds);
    });

    test('is read back when the core reports only a pool', () async {
      final relaunched = await relaunch(
        settings,
        FakeVpnService()
          ..reportedSelection = reportedPool(servers: [liveServer('A')]),
      );

      expect(relaunched.handedOver, connected.serverIds);
    });

    /// The core says nothing at launch when it has no tunnel, so a record whose
    /// tunnel died with the process would otherwise refuse every delete.
    test(
      'is dropped, and cleared from the store, when no tunnel is up',
      () async {
        final relaunched = await relaunch(settings, FakeVpnService());

        expect(relaunched.handedOver, isNull);
        expect(await settings.readConnectedServerIds(), isNull);
        expect(await relaunched.systemStoppedTheTunnel, isFalse);
        expect(relaunched.disconnectedByHand, isFalse);
        expect(
          relaunched.carries(connected.servers.first.saved),
          isFalse,
          reason: 'so a delete of it is not refused',
        );
      },
    );

    test('a system kill is told apart from a reboot and an update', () async {
      const kill = PreviousProcessFacts(
        available: true,
        recordedBootCount: 4,
        currentBootCount: 4,
        recordedProcessId: 10,
        currentProcessId: 11,
        exits: [RecordedProcessExit(processId: 10, reason: processExitOther)],
      );
      final killed = await relaunch(
        settings,
        FakeVpnService(),
        processEnd: const _FixedEnd(kill),
      );
      expect(await killed.systemStoppedTheTunnel, isTrue);

      await connecting.started(connected.serverIds);
      final rebooted = await relaunch(
        settings,
        FakeVpnService(),
        processEnd: const _FixedEnd(
          PreviousProcessFacts(
            available: true,
            recordedBootCount: 4,
            currentBootCount: 5,
            recordedProcessId: 10,
            currentProcessId: 11,
            exits: [
              RecordedProcessExit(processId: 10, reason: processExitLowMemory),
            ],
          ),
        ),
      );
      expect(await rebooted.systemStoppedTheTunnel, isFalse);

      await connecting.started(connected.serverIds);
      final updated = await relaunch(
        settings,
        FakeVpnService(),
        processEnd: const _FixedEnd(
          PreviousProcessFacts(
            available: true,
            recordedBootCount: 4,
            currentBootCount: 4,
            recordedProcessId: 10,
            currentProcessId: 11,
            exits: [RecordedProcessExit(processId: 10, reason: 16)],
          ),
        ),
      );
      expect(await updated.systemStoppedTheTunnel, isFalse);
    });

    test('is dropped when the core reports a session that has ended', () async {
      for (final status in [VpnStatus.disconnected, VpnStatus.error]) {
        final relaunched = await relaunch(
          settings,
          FakeVpnService()..reportedStatus = VpnStatusUpdate.now(status),
        );

        expect(relaunched.handedOver, isNull, reason: '$status');
      }
    });

    test('waits for the core to replay before it decides', () async {
      final replay = Completer<void>();
      final vpn = FakeVpnService();
      final relaunched = ActiveConnection(
        vpn,
        settings,
        replayed: replay.future,
      );

      expect(await answeredByNow(relaunched.restored), isFalse);

      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);
      replay.complete();
      await relaunched.restored;
      expect(relaunched.handedOver, connected.serverIds);
    });

    test('a start during relaunch keeps its record', () async {
      final checkingExit = Completer<void>();
      final checkedExit = Completer<void>();
      final relaunched = ActiveConnection(
        FakeVpnService(),
        settings,
        processEnd: _FixedEnd(
          PreviousProcessFacts.unavailable,
          beforeRead: () {
            checkingExit.complete();
            return checkedExit.future;
          },
        ),
      );
      await checkingExit.future;
      final started = SelectedServer(connected.serverIds.last);
      await relaunched.started([started.serverId], selection: started);
      checkedExit.complete();
      await relaunched.restored;

      expect((await settings.readConnectedSession())?.selection, started);
    });

    test('that ended is not read back', () async {
      connecting
        ..settled()
        ..dropped();
      await pumpEventQueue();

      final relaunched = await relaunch(
        settings,
        FakeVpnService()
          ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected),
      );

      expect(relaunched.handedOver, isNull);
      expect(await settings.readConnectedServerIds(), isNull);
    });

    /// The core answers a failed handshake through the status stream, and that
    /// can land while `connect()` is still awaited, where it is ignored.
    test('does not outlive a handshake that failed', () async {
      final vpn = FakeVpnService();
      final failing = ActiveConnection(vpn, settings);
      await failing.restored;
      await failing.started(connected.serverIds);
      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.error);
      failing.dropped();
      expect(failing.handedOver, connected.serverIds);

      failing.settled();
      await pumpEventQueue();

      expect(failing.handedOver, isNull);
      expect(await settings.readConnectedServerIds(), isNull);
    });
  });

  group('the guard over a server the tunnel carries', () {
    late FakeVpnService vpn;
    late ActiveConnection active;

    setUp(() {
      vpn = FakeVpnService();
      final db = AppDatabase.inMemory();
      active = ActiveConnection(vpn, SettingsRepository(db));
      addTearDown(() async {
        await active.recorded;
        await db.close();
      });
    });

    /// The core tears the previous tunnel down from inside its own `connect()`,
    /// so that teardown's `disconnected` lands with the new session already
    /// recorded. Reading it as the new session dropping is what leaves a live
    /// server deletable.
    test(
      'holds through the handshake against a drop it did not cause',
      () async {
        await active.started([2]);

        active.dropped();

        expect(active.carries(savedServer(2, 'B')), isTrue);
      },
    );

    test('lifts once the settled session drops', () async {
      await active.started([2]);
      active
        ..settled()
        ..dropped();

      expect(active.carries(savedServer(2, 'B')), isFalse);
    });

    test('lifts when the start settles with nothing running', () async {
      await active.started([2]);
      vpn.emit(VpnStatus.disconnected);
      active
        ..dropped()
        ..settled();

      expect(active.carries(savedServer(2, 'B')), isFalse);
    });

    test('lifts when the handshake never stood', () async {
      await active.started([2]);
      active.ended();

      expect(active.carries(savedServer(2, 'B')), isFalse);
      active.dropped();
      expect(active.carries(savedServer(2, 'B')), isFalse);
    });

    test('covers the session being prepared beside the running one', () async {
      await active.started([1]);
      vpn.emit(VpnStatus.connected);
      active
        ..settled()
        ..preparing([2]);

      expect(active.handedOver, [1]);
      expect(active.carries(savedServer(1, 'A')), isTrue);
      expect(active.carries(savedServer(2, 'B')), isTrue);

      active.dropped();
      expect(active.handedOver, isNull);
      expect(active.carries(savedServer(2, 'B')), isTrue);

      active.ended();
      expect(active.carries(savedServer(2, 'B')), isFalse);
    });

    test('goes back to the running session when a replace is refused, and '
        'keeps what a later start prepares', () async {
      await active.started([1]);
      vpn.emit(VpnStatus.connected);
      active.settled();
      await active.started([2]);
      active
        ..preparing([3])
        ..replaceRefused();

      expect(active.handedOver, [1]);
      expect(active.carries(savedServer(2, 'B')), isFalse);
      expect(active.carries(savedServer(3, 'C')), isTrue);
    });

    /// A balancer hands the whole group over, so the record names every row of
    /// it, and only those: a row a refresh added since is not in the tunnel.
    test('covers the rows handed over and no others', () async {
      await active.started([1, 2]);

      expect(active.carries(savedServer(1, 'A')), isTrue);
      expect(active.carries(savedServer(2, 'B')), isTrue);
      expect(active.carries(savedServer(3, 'C')), isFalse);
    });

    test(
      'still covers by address the unrecorded session a start is to replace',
      () async {
        vpn
          ..emit(VpnStatus.connected)
          ..reportedSelection = reportedPool(servers: [liveServer('A')]);

        await active.started([2]);

        expect(active.carries(savedServer(1, 'A')), isTrue);
        active.settled();
        expect(active.carries(savedServer(1, 'A')), isFalse);
        expect(active.carries(savedServer(2, 'B')), isTrue);
      },
    );

    test('covers by address where the core runs another session than the one '
        'on record', () async {
      await active.started(
        [2],
        routing: const SessionRouting(
          scope: ProviderServers(1),
          digest: 'took',
        ),
      );
      vpn
        ..emit(VpnStatus.connected)
        ..reportedSelection = reportedPool(servers: [liveServer('A')])
        ..markSession();
      active
        ..settled()
        ..markTold();
      expect(active.carries(savedServer(1, 'A')), isFalse);

      vpn.markSession();

      expect(active.carries(savedServer(1, 'A')), isTrue);
    });

    /// With no record stored, the core's replayed pool is what answers for a
    /// tunnel this process did not start.
    test('follows the core’s pool with no record of its own', () {
      vpn.reportedSelection = reportedPool(servers: [liveServer('A')]);

      expect(active.handedOver, isNull);
      expect(active.carries(savedServer(1, 'A')), isTrue);
      expect(active.carries(savedServer(2, 'B')), isFalse);
    });
  });
  group('the pool of auto across providers', () {
    final subscription = subscriptionProvider(2, 'Mug VPN');
    final plain = savedServer(1, 'own', providerId: 1);
    final vless = savedServer(2, 'vl', providerId: 2);
    final hysteria = savedServer(
      3,
      'hy',
      protocol: ServerProtocol.hysteria2,
      providerId: 2,
    );
    final groups = [
      ProviderWithServers(provider: manualProvider, servers: [plain]),
      ProviderWithServers(provider: subscription, servers: [vless, hysteria]),
    ];
    final verdicts = stubLinkVerdicts([
      plain.rawLink,
      vless.rawLink,
      hysteria.rawLink,
    ]);

    ConnectPool poolOf([String? strategy]) =>
        connectPoolFor(
          const SelectedAllProviders(),
          groups,
          xrayBalancerStrategy: strategy,
          mihomoBalancerStrategy: 'fallback',
        )!;

    test('holds every provider’s servers and the user’s own, in order', () {
      final pool = poolOf('random');

      expect(pool.serverIds, [1, 2, 3]);
      expect(pool.providers.map((provider) => provider.id), [1, 2]);
      expect(pool.xrayBalancerStrategy, 'random');
      expect(pool.mihomoBalancerStrategy, 'fallback');
    });

    test('the session pool is the connect’s, narrowed to the engine', () {
      final pool =
          sessionPoolFor(
            const SelectedAllProviders(),
            groups,
            available: {VpnEngine.xray},
            mode: EngineMode.auto,
            verdicts: verdicts,
          )!;
      final scope = serverScopeOf(const SelectedAllProviders(), pool);

      expect(pool.serverIds, [1, 2]);
      expect(scope, isA<EveryProviderServers>());
      expect((scope as EveryProviderServers).providerIds, {1, 2});
    });

    test('the session pool drops a provider whose every link is left out', () {
      final lone = [
        ProviderWithServers(provider: manualProvider, servers: [plain]),
        ProviderWithServers(provider: subscription, servers: [hysteria]),
      ];
      final pool =
          sessionPoolFor(
            const SelectedAllProviders(),
            lone,
            available: {VpnEngine.xray},
            mode: EngineMode.xray,
            verdicts: verdicts,
          )!;

      expect(
        (serverScopeOf(const SelectedAllProviders(), pool)
                as EveryProviderServers)
            .providerIds,
        {1},
      );
    });

    test('a provider Auto leaves out servers its pinned engine refuses', () {
      final pool =
          sessionPoolFor(
            SelectedBalancer.ofProvider(2),
            groups,
            available: {VpnEngine.xray},
            mode: EngineMode.xray,
            verdicts: verdicts,
          )!;

      expect(pool.serverIds, [2]);
      expect(
        serverScopeOf(SelectedBalancer.ofProvider(2), pool),
        isA<ProviderServers>(),
      );
    });

    test('a pinned server goes through even when its engine refuses it', () {
      final pool = _session(
        SelectedServer(hysteria.id),
        groups,
        available: {VpnEngine.xray},
        mode: EngineMode.xray,
        verdicts: verdicts,
      );

      expect(pool.serverIds, [hysteria.id]);
    });

    test('a provider Auto has no pool once every candidate refuses it', () {
      final providers = [
        ProviderWithServers(provider: subscription, servers: [hysteria]),
      ];
      final selection = SelectedBalancer.ofProvider(subscription.id);

      expect(
        _session(selection, providers, available: {VpnEngine.xray}).serverIds,
        [hysteria.id],
      );
      expect(
        sessionPoolFor(
          selection,
          providers,
          available: {VpnEngine.xray},
          mode: EngineMode.auto,
          verdicts: verdicts,
        ),
        isNull,
      );
    });

    test('hands a pasted [Interface] config over as an awg:// link', () {
      // The core refuses a raw INI that shares a pool with other links.
      const ini =
          '[Interface]\nPrivateKey = AAAA\nAddress = 10.0.0.2/32\n\n'
          '[Peer]\nPublicKey = BBBB\nAllowedIPs = 0.0.0.0/0\n'
          'Endpoint = wg.example.com:51820\n';
      final pasted = savedServer(
        4,
        'pasted',
        protocol: ServerProtocol.wireguard,
      ).copyWith(rawLink: ini, host: 'wg.example.com', port: 51820);

      final pool =
          connectPoolFor(const SelectedAllProviders(), [
            ProviderWithServers(
              provider: manualProvider,
              servers: [plain, pasted],
            ),
          ])!;

      final handed = pool.servers.map((pooled) => pooled.parsed.rawLink);
      expect(handed.every((link) => !link.contains('[Interface]')), isTrue);
      final reparsed = parseLink(handed.last);
      expect(reparsed, isA<LinkParsed>());
      expect((reparsed as LinkParsed).server.host, 'wg.example.com');
      expect(reparsed.server.port, 51820);
      expect(pool.servers.last.saved.rawLink, ini);
    });

    test('is nothing when no provider holds a server', () {
      expect(
        connectPoolFor(const SelectedAllProviders(), [
          ProviderWithServers(provider: manualProvider, servers: const []),
        ]),
        isNull,
      );
    });

    test('passes a fingerprint only when the providers agree', () {
      expect(poolOf().fingerprint, isNull);

      final agreed = [
        ProviderWithServers(
          provider: manualProvider.copyWith(fingerprint: const Value('chrome')),
          servers: [plain],
        ),
        ProviderWithServers(
          provider: subscription.copyWith(fingerprint: const Value('chrome')),
          servers: [vless],
        ),
      ];
      expect(
        connectPoolFor(const SelectedAllProviders(), agreed)!.fingerprint,
        'chrome',
      );
    });

    test('runs a mixed pool on mihomo with nothing left out', () {
      final pool =
          narrowToEngine(
            poolOf(),
            available: {VpnEngine.xray, VpnEngine.mihomo},
            mode: EngineMode.auto,
            verdicts: verdicts,
          )!;

      expect(pool.serverIds, [1, 2, 3]);
    });

    test('leaves out what the only linked engine cannot carry', () {
      final pool =
          narrowToEngine(
            poolOf(),
            available: {VpnEngine.xray},
            mode: EngineMode.auto,
            verdicts: verdicts,
          )!;

      expect(pool.serverIds, [1, 2]);
      expect(pool.providers.map((provider) => provider.id), [1, 2]);
    });

    test('does not change the checked fingerprint after narrowing', () {
      final pool =
          connectPoolFor(const SelectedAllProviders(), [
            ProviderWithServers(
              provider: manualProvider.copyWith(
                fingerprint: const Value('chrome'),
              ),
              servers: [plain],
            ),
            ProviderWithServers(provider: subscription, servers: [hysteria]),
          ])!;
      final narrowed =
          narrowToEngine(
            pool,
            available: {VpnEngine.xray},
            mode: EngineMode.auto,
            verdicts: verdicts,
          )!;

      expect(narrowed.serverIds, [plain.id]);
      expect(narrowed.fingerprint, pool.fingerprint);
      expect(narrowed.fingerprint, isNull);
    });

    test('leaves out nothing before the core has answered', () {
      for (final mode in [EngineMode.auto, EngineMode.xray]) {
        final pool =
            narrowToEngine(
              poolOf(),
              available: {VpnEngine.xray},
              mode: mode,
              verdicts: LinkVerdicts.empty,
            )!;
        expect(pool.serverIds, [1, 2, 3], reason: mode.name);
      }
    });

    test('leaves out a link the core refuses for xray', () {
      final refused = vless.copyWith(
        rawLink: 'vless://u@h.example.com:443?security=tls&type=xhttp',
      );
      final pool =
          connectPoolFor(const SelectedAllProviders(), [
            ProviderWithServers(provider: manualProvider, servers: [plain]),
            ProviderWithServers(provider: subscription, servers: [refused]),
          ])!;
      final refusedVerdicts = stubLinkVerdicts(
        [plain.rawLink],
        overrides: {
          refused.rawLink: linkVerdictResult(xray: false, mihomo: false),
        },
      );

      for (final (mode, engines) in [
        (EngineMode.auto, {VpnEngine.xray}),
        (EngineMode.xray, {VpnEngine.xray, VpnEngine.mihomo}),
      ]) {
        final narrowed =
            narrowToEngine(
              pool,
              available: engines,
              mode: mode,
              verdicts: refusedVerdicts,
            )!;
        expect(narrowed.serverIds, [plain.id]);
      }
    });

    test('settles on the engine carrying most when a link fits none', () {
      final carried = parsedServer('trojan://p@h.example.com:443?type=ws');
      final hysteria = parsedServer('hysteria2://p@h.example.com:443');
      final refused = parsedServer('trojan://p@h.example.com:443?type=h2');
      const both = {VpnEngine.xray, VpnEngine.mihomo};
      final mixedVerdicts = verdictsForLinks({
        carried.rawLink: linkVerdictResult(xray: true, mihomo: true),
        hysteria.rawLink: linkVerdictResult(xray: false, mihomo: true),
        refused.rawLink: linkVerdictResult(xray: false, mihomo: false),
      });
      final pool = _session(
        SelectedBalancer.ofProvider(manualProvider.id),
        _groups([
          for (final (index, server) in [carried, hysteria, refused].indexed)
            savedServer(
              index + 1,
              server.name,
            ).copyWith(rawLink: server.rawLink),
        ]),
        available: both,
        verdicts: mixedVerdicts,
      );

      expect(_enginesFor(pool, mixedVerdicts), {VpnEngine.mihomo});
      expect(pool.serverIds, [1, 2]);
    });

    test('keeps a pinned engine to what it carries', () {
      final pool =
          narrowToEngine(
            poolOf(),
            available: {VpnEngine.xray, VpnEngine.mihomo},
            mode: EngineMode.xray,
            verdicts: verdicts,
          )!;

      expect(pool.serverIds, [1, 2]);
    });

    test('drops a provider whose every link is left out', () {
      final onlyHysteria = [
        ProviderWithServers(provider: manualProvider, servers: [plain]),
        ProviderWithServers(provider: subscription, servers: [hysteria]),
      ];
      final pool =
          narrowToEngine(
            connectPoolFor(const SelectedAllProviders(), onlyHysteria)!,
            available: {VpnEngine.xray},
            mode: EngineMode.auto,
            verdicts: verdicts,
          )!;

      expect(pool.providers.map((provider) => provider.id), [1]);
    });

    test('is nothing when the pinned engine carries none of it', () {
      final pool =
          connectPoolFor(const SelectedAllProviders(), [
            ProviderWithServers(provider: subscription, servers: [hysteria]),
          ])!;

      expect(
        narrowToEngine(
          pool,
          available: {VpnEngine.xray, VpnEngine.mihomo},
          mode: EngineMode.xray,
          verdicts: verdicts,
        ),
        isNull,
      );
    });

    test('leaves the pool whole for a pinned engine the build lacks', () {
      final pool =
          narrowToEngine(
            poolOf(),
            available: {VpnEngine.mihomo},
            mode: EngineMode.xray,
            verdicts: verdicts,
          )!;

      expect(pool.serverIds, [1, 2, 3]);
    });

    test('names the live node across providers by the ids handed over', () {
      final pool = poolOf();

      final live = resolveLiveConnection(
        _reportOf(pool, picked: 1),
        pool.serverIds,
        groups,
      );

      expect(
        live,
        isA<LiveSavedServer>()
            .having((l) => l.server.id, 'server', 2)
            .having((l) => l.provider.id, 'provider', 2),
      );
    });
  });

  test(
    'a tunnel that starts drops a takeover the toast has not shown',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      var taken = false;
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(processEndChannel, (call) async {
        switch (call.method) {
          case 'noteTaken':
            taken = true;
            return null;
          case 'forgetTaken':
            taken = false;
            return null;
          case 'takeTaken':
            return taken;
          default:
            return null;
        }
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(processEndChannel, null),
      );

      await noteTunnelTaken();
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final connection = ActiveConnection(
        FakeVpnService(),
        SettingsRepository(db),
      );
      await connection.started(const [
        1,
      ], proxy: const SessionProxy(mode: ConnectionMode.proxy, port: 10808));
      expect(taken, isTrue);

      await connection.started(const [1]);

      expect(await takeTunnelTaken(), isFalse);
    },
  );

  test(
    'a core that names no session is no longer listened to once the wait for '
    'its mark is over',
    () async {
      final database = AppDatabase.inMemory();
      addTearDown(database.close);
      final service = FakeVpnService();
      final session = ActiveConnection(service, SettingsRepository(database));
      await session.restored;

      expect(await session.recordedSessionMark(), isNull);
      await pumpEventQueue();

      expect(service.markAwaited, isFalse);
    },
  );

  test('a later connect ends the disconnect by hand', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final connection = ActiveConnection(
      FakeVpnService(),
      SettingsRepository(db),
    );
    await connection.started(const [1]);
    connection.stoppedByUser();
    await pumpEventQueue();
    expect(connection.disconnectedByHand, isTrue);

    await connection.started(const [1]);
    connection.settled();
    connection.dropped();
    await pumpEventQueue();

    expect(connection.disconnectedByHand, isFalse);
  });

  group('Auto’s pool', () {
    test('a server whose ping failed does not count for its engine', () {
      final failed = _pinged(1, -1);
      final unmeasured = _pinged(2, null, protocol: ServerProtocol.hysteria2);
      final pool = _session(
        SelectedBalancer.ofProvider(manualProvider.id),
        _groups([failed, unmeasured]),
        available: {VpnEngine.xray, VpnEngine.mihomo},
        verdicts: stubLinkVerdicts(
          [failed.rawLink, unmeasured.rawLink],
          overrides: {failed.rawLink: linkVerdictResult(mihomo: false)},
        ),
      );

      expect(pool.serverIds, [2]);
    });

    test('both Autos prefer 50 responding servers over 50 failed ones', () {
      final servers = [
        for (var id = 1; id <= 55; id++) _pinged(id, 100 + id),
        for (var id = 56; id <= 111; id++)
          _pinged(id, -1, protocol: ServerProtocol.hysteria2),
      ];
      final verdicts = stubLinkVerdicts(
        servers.map((server) => server.rawLink),
        overrides: {
          for (final server in servers.take(55))
            server.rawLink: linkVerdictResult(mihomo: false),
        },
      );

      for (final selection in [
        SelectedBalancer.ofProvider(manualProvider.id),
        const SelectedAllProviders(),
      ]) {
        final pool = _session(
          selection,
          _groups(servers),
          available: {VpnEngine.xray, VpnEngine.mihomo},
          verdicts: verdicts,
        );
        expect(pool.serverIds, [for (var id = 1; id <= 50; id++) id]);
        expect(_enginesFor(pool, verdicts), {VpnEngine.xray});
      }
    });

    test(
      'the fastest eligible server counts even when both pools fill the cap',
      () {
        final servers = [
          _pinged(1, 1),
          for (var id = 2; id <= 61; id++) _pinged(id, id),
          _pinged(62, null, protocol: ServerProtocol.hysteria2),
        ];
        final verdicts = stubLinkVerdicts(
          servers.map((server) => server.rawLink),
          overrides: {servers.first.rawLink: linkVerdictResult(mihomo: false)},
        );
        final pool = _session(
          SelectedBalancer.ofProvider(manualProvider.id),
          _groups(servers),
          available: {VpnEngine.xray, VpnEngine.mihomo},
          verdicts: verdicts,
        );

        expect(pool.serverIds, [for (var id = 1; id <= 50; id++) id]);
        expect(_enginesFor(pool, verdicts), {VpnEngine.xray});
      },
    );

    test('Ping all keeps the fastest answers across subscription writes', () {
      final start = DateTime.utc(2026, 12, 29);
      ProviderWithServers group(int providerId, int first, DateTime savedAt) =>
          ProviderWithServers(
            provider: subscriptionProvider(providerId, 'Provider $providerId'),
            servers: [
              for (var id = first; id < first + 40; id++)
                _pinged(
                  id,
                  id,
                  providerId: providerId,
                ).copyWith(lastPingAt: Value(savedAt)),
            ],
          );
      final pool = _connectHands(const SelectedAllProviders(), [
        group(1, 1, start),
        group(2, 41, start.add(const Duration(seconds: 3))),
      ]);
      expect(pool.serverIds, [for (var id = 1; id <= 50; id++) id]);
    });

    test('a new answer leads the fifty until the whole list answers', () {
      final today = DateTime.utc(2026, 12, 29);
      final yesterday = today.subtract(const Duration(days: 1));
      List<int> handed({required bool complete}) =>
          _connectHands(
            SelectedBalancer.ofProvider(manualProvider.id),
            _groups([
              for (var id = 1; id <= 300; id++)
                _pinged(id, id == 300 ? 900 : id).copyWith(
                  lastPingAt: Value(complete || id == 300 ? today : yesterday),
                ),
            ]),
          ).serverIds;
      expect(handed(complete: true), [for (var id = 1; id <= 50; id++) id]);
      expect(handed(complete: false), [
        300,
        for (var id = 1; id < 50; id++) id,
      ]);
    });

    for (final count in [51, 2]) {
      test(
        'a single recent reply beats $count old ones only after a check',
        () {
          final split = _splitProvider(xrayOnly: count, mihomoOnly: 1);
          final selection = SelectedBalancer.ofProvider(manualProvider.id);
          final groups = _groups([
            for (final server in split.servers)
              _withPing(server, server.id).copyWith(
                lastPingAt: Value(
                  DateTime.utc(2026, 12, server.id > count ? 29 : 28),
                ),
              ),
          ]);
          const available = {VpnEngine.xray, VpnEngine.mihomo};
          final preview = _session(
            selection,
            groups,
            available: available,
            verdicts: split.verdicts,
          );
          expect(preview.serverIds, [
            for (var id = 1; id <= count && id <= 50; id++) id,
          ]);
          final checked = _connectHands(
            selection,
            groups,
            available: available,
            verdicts: split.verdicts,
            asked: true,
          );
          expect(checked.serverIds, [count + 1]);
        },
      );
    }

    test('ten recent answers keep the other engine without another check', () {
      final split = _splitProvider(xrayOnly: 51, mihomoOnly: 10);
      final pool = _session(
        SelectedBalancer.ofProvider(manualProvider.id),
        _groups([
          for (final server in split.servers)
            _withPing(server, server.id).copyWith(
              lastPingAt: Value(
                DateTime.utc(2026, 12, server.id > 51 ? 29 : 28),
              ),
            ),
        ]),
        available: {VpnEngine.xray, VpnEngine.mihomo},
        verdicts: split.verdicts,
      );
      expect(pool.serverIds, [for (var id = 52; id <= 61; id++) id]);
    });

    test('a ping without a date does not outweigh an unmeasured list', () {
      final split = _splitProvider(xrayOnly: 10, mihomoOnly: 1);
      final pool = _session(
        SelectedBalancer.ofProvider(manualProvider.id),
        _groups([...split.servers.take(10), _withPing(split.servers.last, 20)]),
        available: {VpnEngine.xray, VpnEngine.mihomo},
        verdicts: split.verdicts,
      );

      expect(pool.serverIds, [for (var id = 1; id <= 10; id++) id]);
    });

    test('Auto takes the engine that carries the most, xray on a tie', () {
      for (final (mihomoOnly, engine) in [
        (8, VpnEngine.xray),
        (9, VpnEngine.mihomo),
      ]) {
        final split = _splitProvider(xrayOnly: 8, mihomoOnly: mihomoOnly);
        final pool = _session(
          SelectedBalancer.ofProvider(manualProvider.id),
          _groups(split.servers),
          available: {VpnEngine.xray, VpnEngine.mihomo},
          verdicts: split.verdicts,
        );
        expect(_enginesFor(pool, split.verdicts), {engine});
      }
    });

    test(
      'the engine of a list that mostly answers beats a longer dead one',
      () {
        for (final (answering, engine) in [
          (3, VpnEngine.xray),
          (4, VpnEngine.mihomo),
        ]) {
          final split = _splitProvider(xrayOnly: 8, mihomoOnly: 9);
          final pool = _session(
            SelectedBalancer.ofProvider(manualProvider.id),
            _groups([
              for (final (index, server) in split.servers.indexed)
                _withPing(server, index < 8 + answering ? 50 : -1),
            ]),
            available: {VpnEngine.xray, VpnEngine.mihomo},
            verdicts: split.verdicts,
          );
          expect(_enginesFor(pool, split.verdicts), {engine});
        }
      },
    );

    test('the engines are counted over the whole list, before the 50', () {
      // The best 50 hold 40 for xray and 10 for mihomo.
      final split = _splitProvider(xrayOnly: 40, mihomoOnly: 50);
      final pool = _session(
        SelectedBalancer.ofProvider(manualProvider.id),
        _groups([
          for (final server in split.servers) _withPing(server, server.id),
        ]),
        available: {VpnEngine.xray, VpnEngine.mihomo},
        verdicts: split.verdicts,
      );

      expect(pool.serverIds, [for (var id = 41; id <= 90; id++) id]);
    });

    test('random timeouts leave the engine alone', () {
      for (final (xrayOnly, mihomoOnly) in [(10, 10), (30, 31)]) {
        final split = _splitProvider(
          xrayOnly: xrayOnly,
          mihomoOnly: mihomoOnly,
        );
        final random = Random(1076);
        var changes = 0;
        VpnEngine? before;
        for (var refresh = 0; refresh < 1000; refresh++) {
          final pool = _session(
            SelectedBalancer.ofProvider(manualProvider.id),
            _groups([
              for (final server in split.servers)
                _withPing(
                  server,
                  random.nextDouble() < 0.05 ? -1 : 50 + random.nextInt(20),
                ),
            ]),
            available: {VpnEngine.xray, VpnEngine.mihomo},
            verdicts: split.verdicts,
          );
          final engine = _enginesFor(pool, split.verdicts).single;
          if (before != null && engine != before) changes++;
          before = engine;
        }
        expect(changes, 0, reason: '$xrayOnly against $mihomoOnly');
      }
    });

    test('is the 50 best servers, the best ping first', () {
      final servers = [
        for (var id = 1; id <= 51; id++) _pinged(id, id == 51 ? 1 : 100 + id),
      ];
      final selection = SelectedBalancer.ofProvider(manualProvider.id);
      final groups = _groups(servers);

      final handed = _connectHands(
        selection,
        groups,
        xrayBalancerStrategy: 'leastping',
        mihomoBalancerStrategy: 'url-test',
      );

      expect(handed.serverIds, [51, for (var id = 1; id <= 49; id++) id]);
      expect(handed.xrayBalancerStrategy, 'leastping');
      expect(handed.mihomoBalancerStrategy, 'url-test');
      expect(_session(selection, groups).serverIds, handed.serverIds);
    });

    test(
      'opens with the best ping and ends with the failed at 50 or fewer',
      () {
        final servers = [
          _pinged(1, -1),
          _pinged(2, null),
          _pinged(3, 40),
          _pinged(4, null),
          _pinged(5, 20),
        ];
        final selection = SelectedBalancer.ofProvider(manualProvider.id);

        expect(_session(selection, _groups(servers)).serverIds, [
          5,
          3,
          2,
          4,
          1,
        ]);
      },
    );

    test('keeps the store’s order in a list never measured', () {
      final servers = [for (var id = 1; id <= 5; id++) _pinged(id, null)];
      final selection = SelectedBalancer.ofProvider(manualProvider.id);

      expect(_session(selection, _groups(servers)).serverIds, [1, 2, 3, 4, 5]);
    });

    test('takes unpinged servers after pinged ones', () {
      final servers = [
        for (var id = 1; id <= 48; id++) _pinged(id, null),
        _pinged(49, -1),
        _pinged(50, 30),
        _pinged(51, 10),
        _pinged(52, 20),
      ];
      final selection = SelectedBalancer.ofProvider(manualProvider.id);

      expect(_session(selection, _groups(servers)).serverIds, [
        51,
        52,
        50,
        for (var id = 1; id <= 47; id++) id,
      ]);
    });

    test('does not cap a pinned server', () {
      final servers = [for (var id = 1; id <= 60; id++) _pinged(id, id)];
      final selection = SelectedServer(60);

      expect(_session(selection, _groups(servers)).serverIds, [60]);
      expect(_connectHands(selection, _groups(servers)).serverIds, [60]);
    });

    test('follows the engine’s narrowing across providers', () {
      final first = manualProvider.copyWith(fingerprint: const Value('chrome'));
      final second = subscriptionProvider(
        2,
        'Other',
      ).copyWith(fingerprint: const Value('firefox'));
      final carriedWell = [
        for (var id = 1; id <= 30; id++) _pinged(id, 20, providerId: 1),
      ];
      final leftOut = [
        for (var id = 31; id <= 35; id++)
          _pinged(id, 1, providerId: 1, protocol: ServerProtocol.hysteria2),
      ];
      final carriedWorse = [
        for (var id = 36; id <= 65; id++) _pinged(id, 40, providerId: 2),
      ];
      final groups = [
        ProviderWithServers(
          provider: first,
          servers: [...carriedWell, ...leftOut],
        ),
        ProviderWithServers(provider: second, servers: carriedWorse),
      ];
      final verdicts = stubLinkVerdicts([
        for (final group in groups)
          for (final server in group.servers) server.rawLink,
      ]);
      const selection = SelectedAllProviders();

      final handed = _connectHands(
        selection,
        groups,
        available: {VpnEngine.xray},
        verdicts: verdicts,
      );
      final session = _session(
        selection,
        groups,
        available: {VpnEngine.xray},
        verdicts: verdicts,
      );

      expect(handed.serverIds, [
        for (var id = 1; id <= 30; id++) id,
        for (var id = 36; id <= 55; id++) id,
      ]);
      expect(handed.providers.map((provider) => provider.id), [1, 2]);
      expect(handed.fingerprint, isNull);
      expect(session.serverIds, handed.serverIds);
    });

    test('drops a provider none of whose servers made the 50', () {
      final first = manualProvider.copyWith(fingerprint: const Value('chrome'));
      final second = subscriptionProvider(
        2,
        'Other',
      ).copyWith(fingerprint: const Value('firefox'));
      final groups = [
        ProviderWithServers(
          provider: first,
          servers: [for (var id = 1; id <= 55; id++) _pinged(id, 10)],
        ),
        ProviderWithServers(
          provider: second,
          servers: [
            for (var id = 101; id <= 110; id++) _pinged(id, 100, providerId: 2),
          ],
        ),
      ];
      const selection = SelectedAllProviders();
      final verdicts = stubLinkVerdicts([
        for (final group in groups)
          for (final server in group.servers) server.rawLink,
      ]);

      final handed = _session(
        selection,
        groups,
        available: {VpnEngine.xray, VpnEngine.mihomo},
        verdicts: verdicts,
      );

      expect(handed.serverIds, [for (var id = 1; id <= 50; id++) id]);
      expect(handed.providers.map((provider) => provider.id), [1]);
      expect(handed.fingerprint, 'chrome');
    });

    test('is 50 servers out of four thousand', () {
      const count = 4000;
      final servers = [
        for (var id = 1; id <= count; id++) _pinged(id, count + 1 - id),
      ];
      final selection = SelectedBalancer.ofProvider(manualProvider.id);

      expect(autoPoolSize, 50);
      expect(_session(selection, _groups(servers)).serverIds, [
        for (var id = count; id > count - autoPoolSize; id--) id,
      ]);
    });

    test('a faster refused server takes no place in a provider Auto', () {
      final servers = [
        _pinged(1, 1, protocol: ServerProtocol.hysteria2),
        for (var id = 2; id <= 51; id++) _pinged(id, id),
      ];
      final pool = _session(
        SelectedBalancer.ofProvider(manualProvider.id),
        _groups(servers),
        available: {VpnEngine.xray},
        verdicts: stubLinkVerdicts([
          for (final server in servers) server.rawLink,
        ]),
      );

      expect(pool.serverIds, [for (var id = 2; id <= 51; id++) id]);
    });

    test('is the length the core reports for the pool it was handed', () {
      final servers = [
        for (var id = 1; id <= 51; id++) _pinged(id, id == 51 ? 1 : 100 + id),
      ];
      final selection = SelectedBalancer.ofProvider(manualProvider.id);
      final pool = _session(selection, _groups(servers));

      final live = resolveLiveConnection(
        reportedPool(
          servers: [
            for (final (index, pooled) in pool.servers.indexed)
              liveServer(pooled.saved.name, index: index),
          ],
        ),
        pool.serverIds,
        _groups(servers),
      );

      expect(pool.servers, hasLength(50));
      expect(
        live,
        isA<LiveBalancedPool>().having((node) => node.count, 'count', 50),
      );
    });

    test('is the id list a relaunch reads back', () async {
      final db = AppDatabase.inMemory();
      addTearDown(db.close);
      final settings = SettingsRepository(db);
      final servers = [
        for (var id = 1; id <= 51; id++) _pinged(id, id == 51 ? 1 : 100 + id),
      ];
      final pool = _session(
        SelectedBalancer.ofProvider(manualProvider.id),
        _groups(servers),
      );
      final active = ActiveConnection(FakeVpnService(), settings);
      await active.started(pool.serverIds);
      await active.recorded;

      final restored = await relaunch(
        settings,
        FakeVpnService()
          ..reportedStatus = VpnStatusUpdate.now(VpnStatus.connected),
      );

      expect(await settings.readConnectedServerIds(), pool.serverIds);
      expect(restored.handedOver, pool.serverIds);
    });

    test('the engine is the one the capped pool runs on', () {
      final servers = [
        for (var id = 1; id <= 50; id++) _pinged(id, 10),
        for (var id = 51; id <= 60; id++)
          _pinged(id, 500, protocol: ServerProtocol.hysteria2),
      ];
      final verdicts = stubLinkVerdicts([
        for (final server in servers) server.rawLink,
      ]);
      const available = {VpnEngine.xray, VpnEngine.mihomo};

      final capped = autoPoolEngine(
        _session(
          SelectedBalancer.ofProvider(manualProvider.id),
          _groups(servers),
          available: available,
          verdicts: verdicts,
        ),
        EngineMode.auto,
        verdicts: verdicts,
        available: available,
      );
      expect(capped, VpnEngine.xray);
    });

    test('a link that does not parse takes no place in the engine\'s pool', () {
      final servers = [
        _pinged(1, 1).copyWith(rawLink: 'not a link'),
        for (var id = 2; id <= 50; id++) _pinged(id, 10),
        for (var id = 51; id <= 60; id++)
          _pinged(id, 500, protocol: ServerProtocol.hysteria2),
      ];
      final verdicts = stubLinkVerdicts([
        for (final server in servers.skip(1)) server.rawLink,
      ]);
      const available = {VpnEngine.xray, VpnEngine.mihomo};

      final handed = _session(
        SelectedBalancer.ofProvider(manualProvider.id),
        _groups(servers),
        available: available,
        verdicts: verdicts,
      );
      final engine = autoPoolEngine(
        _session(
          SelectedBalancer.ofProvider(manualProvider.id),
          _groups(servers),
          available: available,
          verdicts: verdicts,
        ),
        EngineMode.auto,
        verdicts: verdicts,
        available: available,
      );

      expect(handed.serverIds, [for (var id = 2; id <= 51; id++) id]);
      expect(engine, VpnEngine.mihomo);
    });
  });
}
