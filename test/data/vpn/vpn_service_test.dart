// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/app_folders.dart';
import 'package:glitch/data/data_providers.dart'
    show
        availableEnginesProvider,
        vpnInitializationProvider,
        vpnServiceProvider;
import 'package:glitch/data/db/app_database.dart' show SavedServer;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/check_addresses.dart';
import 'package:glitch/data/repositories/active_connection.dart'
    show connectPoolFor;
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart'
    show AppPreferences;
import 'package:glitch/data/repositories/config_repository.dart'
    show ProviderWithServers;
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/core/l10n/failure_text.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch/data/vpn/engine_support.dart';
import 'package:glitch/data/vpn/link_verdicts.dart' show linkCheckTimeout;
import 'package:glitch/data/vpn/installed_apps_source.dart';
import 'package:glitch/data/vpn/route_targets.dart';
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/data/vpn/windows_service_presence.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch/data/vpn/session_records.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';
import 'package:glitch_vpn_core/vpn_ip_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:glitch_vpn_core/vpn_traffic_block_channel.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fake_vpn_service.dart' show testNotificationTexts;
import '../../support/fixtures.dart';
import '../../support/link_verdicts.dart';
import '../../support/results.dart';

class _CoreSpy extends Mock implements GlitchVpnCore {}

class _ServicePresence extends Mock implements WindowsServicePresenceSource {}

/// `availableEngines()` asks the loaded binary through a static, so what a build
/// links is fixed by overriding it rather than by the injected core.
class _Build extends VpnService {
  _Build(
    this.engines, {
    required super.core,
    super.installedAppsSource,
    super.installedServicePresence,
    super.platform,
    super.isWindows,
    super.trafficBlockReportTimeout,
  }) : super(initializeCore: _initializeMockCore);

  final Set<VpnEngine> engines;

  @override
  Future<Set<VpnEngine>> availableEngines() async => engines;
}

Future<void> _initializeMockCore() async {}

/// An installed-apps read that answers [packages], or fails when it is null.
class _InstalledPackages extends InstalledAppsSource {
  _InstalledPackages(this.packages);

  final Set<String>? packages;
  int reads = 0;

  @override
  Future<Result<Set<String>, InstalledAppsFailure>> installedPackages(
    Set<String> names,
  ) async {
    reads++;
    final read = packages;
    return read == null ? const Err(InstalledAppsCoreError()) : Ok(read);
  }
}

/// A VLESS link carries `security=tls`, since xray refuses one with none to a
/// public host.
ParsedServer _server(ServerProtocol protocol) => ParsedServer(
  rawLink:
      '${protocol.label}://uuid@${protocol.label}.example.com:443'
      '${protocol == ServerProtocol.vless ? '?security=tls' : ''}',
  protocol: protocol,
  name: protocol.label,
  host: '${protocol.label}.example.com',
  port: 443,
);

void main() {
  setUpAll(() {
    registerFallbackValue(VpnEngine.mihomo);
    registerFallbackValue(testNotificationTexts);
  });

  late _CoreSpy core;

  void answerConnectWith(Object? error) {
    when(
      () => core.connect(
        engine: any(named: 'engine'),
        config: any(named: 'config'),
        notification: any(named: 'notification'),
        balancerStrategy: any(named: 'balancerStrategy'),
        fingerprint: any(named: 'fingerprint'),
        probeUrl: any(named: 'probeUrl'),
        allowElevation: any(named: 'allowElevation'),
      ),
    ).thenAnswer((_) async {
      if (error != null) throw error;
    });
    when(
      () => core.connect(
        engine: any(named: 'engine'),
        config: any(named: 'config'),
        notification: any(named: 'notification'),
        balancerStrategy: any(named: 'balancerStrategy'),
        fingerprint: any(named: 'fingerprint'),
        routing: any(named: 'routing'),
        dns: any(named: 'dns'),
        domainStrategy: any(named: 'domainStrategy'),
        splitTunnelingType: any(named: 'splitTunnelingType'),
        splitTunnelingApps: any(named: 'splitTunnelingApps'),
        geoAssetsDir: any(named: 'geoAssetsDir'),
        probeUrl: any(named: 'probeUrl'),
        allowElevation: any(named: 'allowElevation'),
      ),
    ).thenAnswer((_) async {
      if (error != null) throw error;
    });
  }

  setUp(() {
    core = _CoreSpy();
    when(
      () => core.status,
    ).thenReturn(VpnStatusUpdate.now(VpnStatus.disconnected));
    answerConnectWith(null);
    GlitchVpnCore.debugCheckLinksJsonProvider = stubCheckLinksJson(
      (link, _) => defaultStubVerdict(link),
    );
  });

  tearDown(() {
    GlitchVpnCore.debugCheckLinksJsonProvider = null;
  });

  test(
    'a stop without a terminal report is requested again after 15 seconds',
    () {
      fakeAsync((clock) {
        final reports = StreamController<VpnStatusUpdate>.broadcast();
        when(
          () => core.status,
        ).thenReturn(VpnStatusUpdate.now(VpnStatus.disconnecting));
        when(() => core.onStatusChanged).thenAnswer((_) => reports.stream);
        when(() => core.disconnect()).thenAnswer((_) async {});
        final service = VpnService(core: core);
        var finished = false;

        unawaited(service.waitForStop().then((_) => finished = true));
        clock.elapse(const Duration(seconds: 14, milliseconds: 999));
        verifyNever(() => core.disconnect());
        expect(finished, isFalse);

        clock.elapse(const Duration(milliseconds: 1));
        verify(() => core.disconnect()).called(1);
        expect(finished, isTrue);
        unawaited(reports.close());
      });
    },
  );
  group('starting a proxy', () {
    const port = 15808;
    const login = 'example-user1';
    const password = 'example-password';
    const proxy = ProxySettings(port: port, login: login, password: password);

    for (final (platform, mode, authenticate, replace) in [
      (RoutingPlatform.android, ConnectionMode.proxy, true, false),
      (RoutingPlatform.android, ConnectionMode.proxy, false, false),
      (RoutingPlatform.desktop, ConnectionMode.proxy, true, true),
      (RoutingPlatform.desktop, ConnectionMode.systemProxy, false, true),
    ]) {
      test(
        '$platform starts $mode with auth=$authenticate and the selected routing',
        () async {
          final servicePresence = _ServicePresence();
          final apps = _InstalledPackages(null);
          final service = _Build(
            const {VpnEngine.xray},
            core: core,
            platform: platform,
            isWindows: platform == RoutingPlatform.desktop,
            installedServicePresence: servicePresence,
            installedAppsSource: apps,
          );
          if (platform == RoutingPlatform.desktop) {
            when(() => core.trafficBlock).thenReturn(
              TrafficBlockEvent.tryParse('{"on":false,"localNetworks":false}'),
            );
          }
          Future<void> start() => core.connect(
            engine: VpnEngine.xray,
            config: any(named: 'config'),
            notification: testNotificationTexts,
            proxyPort: port,
            proxyAuth: authenticate,
            proxyUser: authenticate ? login : null,
            proxyPass: authenticate ? password : null,
            routing: any(
              named: 'routing',
              that: isA<VpnRouting>().having(
                (route) => route.mode,
                'mode',
                'direct-all',
              ),
            ),
            dns: any(named: 'dns'),
            splitTunnelingApps: const [],
            probeUrl: defaultProbeAddress,
            allowElevation: false,
            replace: replace,
          );
          when(start).thenAnswer((_) async {});

          final result = await service.connect(
            notification: testNotificationTexts,
            servers: [_server(ServerProtocol.vless)],
            groups: [
              ruleGroupWithRules(
                id: 1,
                rules: [
                  routingRule(
                    1,
                    RuleKind.app,
                    'example.app',
                    RuleOutcome.proxy,
                  ),
                ],
              ),
            ],
            preferences: preferences(
              connectionMode: mode,
              proxy: ProxySettings(
                port: port,
                auth: mode == ConnectionMode.systemProxy || authenticate,
                login: login,
                password: password,
              ),
              catchAll: CatchAll.directAll,
            ),
            replace: replace,
          );

          expect(result, isA<Ok<void, ConnectFailure>>());
          verify(start).called(1);
          verifyZeroInteractions(servicePresence);
          verifyNever(() => core.disconnect());
          expect(apps.reads, 0);
        },
      );
    }

    test(
      'an active Windows traffic block refuses a proxy before handover',
      () async {
        final servicePresence = _ServicePresence();
        when(() => core.trafficBlock).thenReturn(
          TrafficBlockEvent.tryParse('{"on":true,"localNetworks":true}'),
        );
        final service = _Build(
          const {VpnEngine.xray},
          core: core,
          isWindows: true,
          installedServicePresence: servicePresence,
        );
        final result = await service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
          preferences: preferences(
            connectionMode: ConnectionMode.proxy,
            proxy: proxy,
          ),
          confirmStart: () async => throw StateError('session was handed over'),
        );
        expect(
          result,
          isA<Err<void, ConnectFailure>>().having(
            (error) => error.failure,
            'failure',
            isA<KillSwitchBlocksProxy>(),
          ),
        );
        verifyZeroInteractions(servicePresence);
      },
    );

    test(
      'a traffic block reported during the handover refuses a proxy',
      () async {
        TrafficBlockEvent? reported;
        when(() => core.trafficBlock).thenAnswer((_) => reported);
        final service = _Build(
          const {VpnEngine.xray},
          core: core,
          isWindows: true,
        );
        final result = await service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
          preferences: preferences(
            connectionMode: ConnectionMode.proxy,
            proxy: proxy,
          ),
          confirmStart: () async {
            reported = TrafficBlockEvent.tryParse(
              '{"on":true,"localNetworks":true}',
            );
            return true;
          },
        );
        expect(
          result,
          isA<Err<void, ConnectFailure>>().having(
            (error) => error.failure,
            'failure',
            isA<KillSwitchBlocksProxy>(),
          ),
        );
      },
    );

    test('a blank login is not handed to the core', () async {
      final service = _Build(
        const {VpnEngine.xray},
        core: core,
        platform: RoutingPlatform.android,
        isWindows: false,
      );
      final result = await service.connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        preferences: preferences(
          connectionMode: ConnectionMode.proxy,
          proxy: const ProxySettings(
            port: port,
            auth: true,
            login: ' ',
            password: 'example-password',
          ),
        ),
      );
      expect(
        result,
        isA<Err<void, ConnectFailure>>().having(
          (error) => error.failure,
          'failure',
          isA<ConfigsUnreadable>(),
        ),
      );
      verifyNever(
        () => core.connect(
          engine: any(named: 'engine'),
          config: any(named: 'config'),
          notification: any(named: 'notification'),
        ),
      );
    });

    test(
      'an installed service that has not reported the block is waited for',
      () async {
        final events = StreamController<TrafficBlockEvent>();
        addTearDown(events.close);
        TrafficBlockEvent? held;
        when(() => core.trafficBlock).thenAnswer((_) => held);
        when(() => core.onTrafficBlockChanged).thenAnswer((_) => events.stream);
        final servicePresence = _ServicePresence();
        when(
          () => servicePresence.read(),
        ).thenAnswer((_) async => WindowsServicePresence.running);
        final service = _Build(
          const {VpnEngine.xray},
          core: core,
          isWindows: true,
          installedServicePresence: servicePresence,
          trafficBlockReportTimeout: const Duration(seconds: 2),
        );
        var handedOver = false;
        final connecting = service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
          preferences: preferences(
            connectionMode: ConnectionMode.proxy,
            proxy: proxy,
          ),
          confirmStart: () async {
            handedOver = true;
            return true;
          },
        );
        await Future<void>.delayed(Duration.zero);
        held = TrafficBlockEvent.tryParse('{"on":true,"localNetworks":false}');
        events.add(held!);
        expect(
          await connecting,
          isA<Err<void, ConnectFailure>>().having(
            (error) => error.failure,
            'failure',
            isA<KillSwitchBlocksProxy>(),
          ),
        );
        expect(handedOver, isFalse);
      },
    );

    for (final (presence, timeout) in [
      (WindowsServicePresence.running, Duration.zero),
      (WindowsServicePresence.stopped, const Duration(days: 1)),
    ]) {
      test(
        'a ${presence.name} service that says nothing about the block does not '
        'hold the start',
        () async {
          when(() => core.trafficBlock).thenReturn(null);
          when(
            () => core.onTrafficBlockChanged,
          ).thenAnswer((_) => const Stream.empty());
          when(
            () => core.connect(
              engine: any(named: 'engine'),
              config: any(named: 'config'),
              notification: any(named: 'notification'),
              balancerStrategy: any(named: 'balancerStrategy'),
              fingerprint: any(named: 'fingerprint'),
              routing: any(named: 'routing'),
              dns: any(named: 'dns'),
              domainStrategy: any(named: 'domainStrategy'),
              splitTunnelingType: any(named: 'splitTunnelingType'),
              splitTunnelingApps: any(named: 'splitTunnelingApps'),
              geoAssetsDir: any(named: 'geoAssetsDir'),
              probeUrl: any(named: 'probeUrl'),
              proxyPort: any(named: 'proxyPort'),
              proxyAuth: any(named: 'proxyAuth'),
              proxyUser: any(named: 'proxyUser'),
              proxyPass: any(named: 'proxyPass'),
              allowElevation: any(named: 'allowElevation'),
              replace: any(named: 'replace'),
            ),
          ).thenAnswer((_) async {});
          final servicePresence = _ServicePresence();
          when(() => servicePresence.read()).thenAnswer((_) async => presence);
          final service = _Build(
            const {VpnEngine.xray},
            core: core,
            isWindows: true,
            installedServicePresence: servicePresence,
            trafficBlockReportTimeout: timeout,
          );
          final result = await service.connect(
            notification: testNotificationTexts,
            servers: [_server(ServerProtocol.vless)],
            preferences: preferences(
              connectionMode: ConnectionMode.proxy,
              proxy: proxy,
            ),
          );
          expect(result, isA<Ok<void, ConnectFailure>>());
        },
      );
    }

    test(
      'both engines report a taken proxy port on the status stream',
      () async {
        final statuses = StreamController<VpnStatusUpdate>();
        when(() => core.onStatusChanged).thenAnswer((_) => statuses.stream);
        final failures = VpnService(core: core).onEngineRefused.toList();
        for (final engine in ['Xray', 'Mihomo']) {
          statuses.add(
            VpnStatusUpdate.now(
              VpnStatus.error,
              reason: '[$engine] Port in use: 127.0.0.1:$port',
            ),
          );
        }
        await statuses.close();
        expect(
          await failures,
          List.filled(
            2,
            isA<ProxyPortInUse>().having(
              (failure) => failure.port,
              'port',
              port,
            ),
          ),
        );
      },
    );
  });

  test('quit waits for the stop report after disconnect returns', () async {
    final service = VpnService(core: core);
    final reports = VpnStatusChannel.instance;
    reports.emit(VpnStatus.connected);
    addTearDown(() => reports.emit(VpnStatus.disconnected));
    when(() => core.status).thenAnswer((_) => reports.value);
    when(() => core.onStatusChanged).thenAnswer((_) => reports.stream);
    when(() => core.disconnect()).thenAnswer((_) async {
      reports.emit(VpnStatus.disconnecting);
    });

    var stopped = false;
    final quitting = service
        .stopForQuit(Future.value(const Ok(null)))
        .then((_) => stopped = true);
    await pumpEventQueue();

    verify(() => core.disconnect()).called(1);
    expect(stopped, isFalse);
    reports.emit(VpnStatus.disconnected);
    await quitting;
    expect(stopped, isTrue);
  });

  test('quit times out when the core never reports its stop', () async {
    final service = VpnService(core: core);
    final reports = VpnStatusChannel.instance;
    reports.emit(VpnStatus.disconnecting);
    addTearDown(() => reports.emit(VpnStatus.disconnected));
    when(() => core.status).thenAnswer((_) => reports.value);
    when(() => core.onStatusChanged).thenAnswer((_) => reports.stream);

    await expectLater(
      service.stopForQuit(Future.value(const Ok(null))),
      throwsA(isA<TimeoutException>()),
    );
    verifyNever(() => core.disconnect());
  });

  test('quit leaves an unavailable core untouched', () async {
    final service = VpnService(
      core: core,
      initializeCore: () async => throw ArgumentError('Missing DLL'),
    );
    final ready = service.initialize();
    expect(await ready, isA<Err<void, ConnectFailure>>());
    await service.stopForQuit(ready);
    verifyZeroInteractions(core);
  });

  test(
    'quit waits for a slow startup replay and a terminal stop report',
    () async {
      final service = VpnService(core: core);
      final reports = VpnStatusChannel.instance;
      addTearDown(() => reports.emit(VpnStatus.disconnected));
      when(() => core.status).thenAnswer((_) => reports.value);
      when(() => core.onStatusChanged).thenAnswer((_) => reports.stream);
      when(() => core.disconnect()).thenAnswer((_) async {
        reports.emit(VpnStatus.disconnecting);
        // A connected event already in flight cannot finish the stop.
        reports.emit(VpnStatus.connected);
      });

      final ready = Completer<Result<void, ConnectFailure>>();
      var stopped = false;
      final quitting = service
          .stopForQuit(ready.future)
          .then((_) => stopped = true);
      await Future<void>.delayed(const Duration(milliseconds: 600));
      verifyZeroInteractions(core);
      expect(stopped, isFalse);
      reports.emit(VpnStatus.connected);
      ready.complete(const Ok(null));
      await pumpEventQueue();
      verify(() => core.disconnect()).called(1);
      expect(stopped, isFalse);

      reports.emit(VpnStatus.error, reason: 'Engine failed while stopping');
      await quitting;
      expect(stopped, isTrue);
    },
  );

  test('quit times out even if startup never reports', () {
    fakeAsync((clock) {
      final service = VpnService(core: core);
      final ready = Completer<Result<void, ConnectFailure>>();
      Object? failure;
      unawaited(
        service.stopForQuit(ready.future).catchError((Object error) {
          failure = error;
        }),
      );
      clock.elapse(const Duration(seconds: 3));
      expect(failure, isA<TimeoutException>());
      ready.complete(const Ok(null));
      clock.flushMicrotasks();
      verifyZeroInteractions(core);
    });
  });

  test(
    'quit refuses new connects and connects still choosing an engine',
    () async {
      final readingEngines = Completer<void>();
      final engines = Completer<Set<VpnEngine>>();
      final ready = Completer<Result<void, ConnectFailure>>();
      final reports = VpnStatusChannel.instance;
      when(() => core.status).thenAnswer((_) => reports.value);
      when(() => core.onStatusChanged).thenAnswer((_) => reports.stream);
      when(() => core.disconnect()).thenAnswer((_) async {});
      final service = VpnService(
        core: core,
        initializeCore: _initializeMockCore,
        readLinkedEngines: () {
          readingEngines.complete();
          return engines.future;
        },
      );
      Future<Result<void, ConnectFailure>> connect() => service.connect(
        servers: [_server(ServerProtocol.vless)],
        notification: testNotificationTexts,
      );

      final preparing = connect();
      await readingEngines.future;
      final quitting = service.stopForQuit(ready.future);
      engines.complete({VpnEngine.xray});
      expect(failureOf(await preparing), isA<TunnelSetupFailed>());
      expect(failureOf(await connect()), isA<TunnelSetupFailed>());
      ready.complete(const Ok(null));
      await quitting;
      verifyNever(
        () => core.connect(
          engine: any(named: 'engine'),
          config: any(named: 'config'),
          notification: any(named: 'notification'),
          probeUrl: any(named: 'probeUrl'),
          allowElevation: any(named: 'allowElevation'),
        ),
      );
    },
  );

  test('reads no versions before the core has initialised', () async {
    var reads = 0;
    final service = VpnService(
      core: core,
      readCoreVersions: () async {
        reads++;
        return const CoreVersions(xrayCore: '1.0.0');
      },
    );

    final versions = await service.coreVersions();

    expect(versions.xrayCore, isNull);
    expect(versions.mihomo, isNull);
    expect(reads, 0);
  });

  test('an empty group never reaches the core', () async {
    final service = _Build(const {VpnEngine.mihomo}, core: core);

    expect(
      failureOf(
        await service.connect(
          notification: testNotificationTexts,
          servers: const [],
        ),
      ),
      isA<NothingSelected>(),
    );
    verifyNever(
      () => core.connect(
        engine: any(named: 'engine'),
        config: any(named: 'config'),
        notification: any(named: 'notification'),
        probeUrl: any(named: 'probeUrl'),
        allowElevation: any(named: 'allowElevation'),
      ),
    );
  });

  test('a build without mihomo cannot carry a mixed group', () async {
    final service = _Build(const {VpnEngine.xray}, core: core);

    final failure = failureOf(
      await service.connect(
        notification: testNotificationTexts,
        servers: [
          _server(ServerProtocol.vless),
          _server(ServerProtocol.amneziaWg),
        ],
      ),
    );

    expect(failure, isA<NoEngineCarriesGroup>());
  });

  test('a build without mihomo cannot carry hysteria2 at all', () async {
    final service = _Build(const {VpnEngine.xray}, core: core);

    expect(
      failureOf(
        await service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.hysteria2)],
        ),
      ),
      isA<NoEngineCarriesGroup>(),
    );
  });

  test('mihomo carries the same mixed group without complaint', () async {
    final service = _Build(const {VpnEngine.mihomo}, core: core);
    final servers = [
      _server(ServerProtocol.vless),
      _server(ServerProtocol.amneziaWg),
    ];

    expect(
      await service.connect(
        notification: testNotificationTexts,
        servers: servers,
      ),
      isA<Ok<void, ConnectFailure>>(),
    );

    final captured =
        verify(
          () => core.connect(
            engine: captureAny(named: 'engine'),
            config: captureAny(named: 'config'),
            notification: any(named: 'notification'),
            balancerStrategy: captureAny(named: 'balancerStrategy'),
            probeUrl: any(named: 'probeUrl'),
            allowElevation: any(named: 'allowElevation'),
          ),
        ).captured;

    expect(captured[0], VpnEngine.mihomo);
    expect(captured[1], servers.map((s) => s.rawLink).join('\n'));
    expect(captured[2], 'url-test');
  });

  group('a connect runs the strategy of the engine it starts', () {
    Future<String?> strategyOn(
      Set<VpnEngine> linked,
      List<ParsedServer> servers,
      EngineMode mode,
    ) async {
      final service = _Build(linked, core: core);
      await service.connect(
        notification: testNotificationTexts,
        servers: servers,
        xrayBalancerStrategy: 'random',
        mihomoBalancerStrategy: 'fallback',
        preferences: preferences(engineMode: mode),
      );
      return verify(
            () => core.connect(
              engine: any(named: 'engine'),
              config: any(named: 'config'),
              notification: any(named: 'notification'),
              balancerStrategy: captureAny(named: 'balancerStrategy'),
              fingerprint: any(named: 'fingerprint'),
              routing: any(named: 'routing'),
              dns: any(named: 'dns'),
              domainStrategy: any(named: 'domainStrategy'),
              splitTunnelingType: any(named: 'splitTunnelingType'),
              splitTunnelingApps: any(named: 'splitTunnelingApps'),
              geoAssetsDir: any(named: 'geoAssetsDir'),
              probeUrl: any(named: 'probeUrl'),
              allowElevation: any(named: 'allowElevation'),
            ),
          ).captured.single
          as String?;
    }

    final pair = [_server(ServerProtocol.vless), _server(ServerProtocol.vless)];

    test('xray’s on xray', () async {
      expect(
        await strategyOn(const {VpnEngine.xray}, pair, EngineMode.auto),
        'random',
      );
    });

    test('mihomo’s on mihomo', () async {
      expect(
        await strategyOn(const {VpnEngine.mihomo}, pair, EngineMode.mihomo),
        'fallback',
      );
    });
  });

  group('a ping run', () {
    tearDown(() => GlitchVpnCore.debugMeasurePingsJsonProvider = null);

    test('a run the core refuses is the stream\'s error', () async {
      GlitchVpnCore.debugMeasurePingsJsonProvider =
          (_) async => '{"error":"no engine"}';

      final run = VpnService(core: core).measurePings([
        'vless://uuid@h.example.com:443',
      ], probeUrl: 'https://probe.example.com/generate_204');

      await expectLater(run, emitsError(isA<PingRunFailed>()));
    });

    test('names the pinned engine in the request and leaves the core\'s '
        'concurrency and timeout unset', () async {
      String? request;
      GlitchVpnCore.debugMeasurePingsJsonProvider = (json) async {
        request = json;
        return '[{"index":0,"engine":"xray","alive":false,"delayMs":-1}]';
      };

      await VpnService(core: core)
          .measurePings(
            ['vless://uuid@h.example.com:443'],
            probeUrl: 'https://probe.example.com/generate_204',
            engine: VpnEngine.xray,
          )
          .toList();

      final sent = jsonDecode(request!) as Map<String, Object?>;
      expect(sent['engine'], 'xray');
      expect(sent.containsKey('concurrency'), isFalse);
      expect(sent.containsKey('timeoutMs'), isFalse);
      expect(sent.containsKey('checkCut'), isFalse);
    });

    test('asks the core for cut servers when told to', () async {
      String? request;
      GlitchVpnCore.debugMeasurePingsJsonProvider = (json) async {
        request = json;
        return '[{"index":0,"engine":"xray","alive":false,"delayMs":-1}]';
      };

      await VpnService(core: core)
          .measurePings(
            ['vless://uuid@h.example.com:443'],
            probeUrl: 'https://probe.example.com/generate_204',
            checkCut: true,
          )
          .toList();

      expect(jsonDecode(request!)['checkCut'], isTrue);
    });

    test('names the probe address in the request', () async {
      String? request;
      GlitchVpnCore.debugMeasurePingsJsonProvider = (json) async {
        request = json;
        return '[{"index":0,"engine":"xray","alive":false,"delayMs":-1}]';
      };

      await VpnService(core: core).measurePings([
        'vless://uuid@h.example.com:443',
      ], probeUrl: 'https://probe.example.com/generate_204').toList();

      expect(
        jsonDecode(request!)['probeUrl'],
        'https://probe.example.com/generate_204',
      );
    });

    test('names each server by the link a session holds for it', () async {
      String? request;
      GlitchVpnCore.debugMeasurePingsJsonProvider = (json) async {
        request = json;
        return '[{"index":0,"engine":"xray","alive":false,"delayMs":-1},'
            '{"index":1,"engine":"mihomo","alive":true,"delayMs":42},'
            '{"index":2,"engine":"","alive":false,"delayMs":-1}]';
      };
      final stored = [
        'vless://uuid@h.example.com:443',
        '''
[Interface]
PrivateKey = $wireguardPrivateKey
Address = 10.8.0.2/32
[Peer]
PublicKey = $wireguardPublicKey
Endpoint = wg.example.com:51820
AllowedIPs = 0.0.0.0/0
''',
        'not a link',
      ];
      final pool = connectPoolFor(
        SelectedBalancer.ofProvider(manualProvider.id),
        [
          ProviderWithServers(
            provider: manualProvider,
            servers: [
              for (final (index, link) in stored.indexed)
                savedServer(index, 's$index').copyWith(rawLink: link),
            ],
          ),
        ],
      );

      final results =
          await VpnService(core: core)
              .measurePings(
                stored,
                probeUrl: 'https://probe.example.com/generate_204',
              )
              .toList();

      expect(jsonDecode(request!)['links'], [
        for (final server in pool!.servers) server.parsed.rawLink,
        'not a link',
      ]);
      expect(results.singleWhere((ping) => ping.alive).index, 1);
    });

    test('answers a result per link', () async {
      GlitchVpnCore.debugMeasurePingsJsonProvider =
          (_) async =>
              '[{"index":0,"engine":"xray","alive":true,"delayMs":42}]';

      final results =
          await VpnService(core: core).measurePings([
            'vless://uuid@h.example.com:443',
          ], probeUrl: 'https://probe.example.com/generate_204').toList();

      expect(results.single.delayMs, 42);
    });
  });

  group('a connect names the address the core probes through', () {
    Future<String> probedOn({AppPreferences? preferences}) async {
      final service = _Build(const {VpnEngine.xray}, core: core);
      await service.connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        preferences: preferences,
      );
      final Object? probeUrl =
          preferences == null
              ? verify(
                () => core.connect(
                  engine: any(named: 'engine'),
                  config: any(named: 'config'),
                  notification: any(named: 'notification'),
                  balancerStrategy: any(named: 'balancerStrategy'),
                  fingerprint: any(named: 'fingerprint'),
                  probeUrl: captureAny(named: 'probeUrl'),
                  allowElevation: any(named: 'allowElevation'),
                ),
              ).captured.single
              : verify(
                () => core.connect(
                  engine: any(named: 'engine'),
                  config: any(named: 'config'),
                  notification: any(named: 'notification'),
                  balancerStrategy: any(named: 'balancerStrategy'),
                  fingerprint: any(named: 'fingerprint'),
                  routing: any(named: 'routing'),
                  dns: any(named: 'dns'),
                  domainStrategy: any(named: 'domainStrategy'),
                  splitTunnelingType: any(named: 'splitTunnelingType'),
                  splitTunnelingApps: any(named: 'splitTunnelingApps'),
                  geoAssetsDir: any(named: 'geoAssetsDir'),
                  probeUrl: captureAny(named: 'probeUrl'),
                  allowElevation: any(named: 'allowElevation'),
                ),
              ).captured.single;
      return probeUrl! as String;
    }

    test('the user’s own address', () async {
      expect(
        await probedOn(
          preferences: preferences(
            probeAddress: 'https://probe.example.com/generate_204',
          ),
        ),
        'https://probe.example.com/generate_204',
      );
    });

    test('the default when the user set none', () async {
      expect(await probedOn(preferences: preferences()), defaultProbeAddress);
    });

    test('the default when no preferences are passed', () async {
      expect(await probedOn(), defaultProbeAddress);
    });
  });

  group('capabilities the core could not read', () {
    test('still connect, on the engine the group needs', () async {
      final service = _Build(const {}, core: core);

      expect(
        await service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
        ),
        isA<Ok<void, ConnectFailure>>(),
      );
      expect(
        verify(
          () => core.connect(
            engine: captureAny(named: 'engine'),
            config: any(named: 'config'),
            notification: any(named: 'notification'),
            balancerStrategy: any(named: 'balancerStrategy'),
            probeUrl: any(named: 'probeUrl'),
            allowElevation: any(named: 'allowElevation'),
          ),
        ).captured.single,
        VpnEngine.xray,
      );
    });

    test('send a link xray refuses to mihomo, though xray is linked', () async {
      const link =
          'vless://uuid@vless.example.com:443?security=tls&allowInsecure=1';
      GlitchVpnCore.debugCheckLinksJsonProvider = stubCheckLinksJson(
        (_, _) => linkVerdictResult(xray: false, mihomo: true),
      );
      final service = _Build(const {
        VpnEngine.xray,
        VpnEngine.mihomo,
      }, core: core);

      await service.connect(
        notification: testNotificationTexts,
        servers: [
          ParsedServer(
            rawLink: link,
            protocol: ServerProtocol.vless,
            name: 'vless',
            host: 'vless.example.com',
            port: 443,
          ),
        ],
      );

      expect(
        verify(
          () => core.connect(
            engine: captureAny(named: 'engine'),
            config: any(named: 'config'),
            notification: any(named: 'notification'),
            balancerStrategy: any(named: 'balancerStrategy'),
            probeUrl: any(named: 'probeUrl'),
            allowElevation: any(named: 'allowElevation'),
          ),
        ).captured.single,
        VpnEngine.mihomo,
      );
    });

    test('leave every engine a candidate rather than none', () {
      final server = _server(ServerProtocol.hysteria2);
      expect(
        engineForServers(
          [server],
          const {},
          EngineMode.auto,
          verdicts: stubLinkVerdicts([server.rawLink]),
        ),
        VpnEngine.mihomo,
      );
    });

    test('are not remembered, so a later read can still succeed', () async {
      var reads = 0;
      final service = VpnService(
        core: core,
        initializeCore: _initializeMockCore,
        readLinkedEngines: () async {
          reads++;
          return reads == 1 ? const {} : const {VpnEngine.mihomo};
        },
      );

      expect(await service.availableEngines(), isEmpty);
      expect(await service.availableEngines(), {VpnEngine.mihomo});
      expect(await service.availableEngines(), {VpnEngine.mihomo});
      expect(reads, 2);
    });
  });

  test(
    'a connect does not ask the plugin for the notification permission',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final methods = <String>[];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        const MethodChannel('glitch_vpn_core'),
        (call) async {
          methods.add(call.method);
          return true;
        },
      );
      addTearDown(
        () => messenger.setMockMethodCallHandler(
          const MethodChannel('glitch_vpn_core'),
          null,
        ),
      );
      final service = _Build(const {VpnEngine.xray}, core: core);

      await service.connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
      );

      expect(methods, isNot(contains('requestNotificationPermission')));
    },
  );

  group('a session that takes the place of the running one', () {
    late List<bool> replaces;
    late List<Object?> namedSessions;
    Object? lacked;

    Future<Result<void, ConnectFailure>> replaceWith({
      VpnSessionMark? inPlaceOf,
      AppPreferences? preferences,
      Object? error,
      Future<bool> Function()? confirmStart,
      Set<String>? mayLack,
    }) {
      replaces = [];
      namedSessions = [];
      Future<void> answer(Invocation call) async {
        namedSessions.add(call.namedArguments[#inPlaceOf]);
        lacked = call.namedArguments[#mayLack];
        replaces.add(call.namedArguments[#replace]! as bool);
        if (error != null) throw error;
      }

      when(
        () => core.connect(
          engine: any(named: 'engine'),
          config: any(named: 'config'),
          notification: any(named: 'notification'),
          balancerStrategy: any(named: 'balancerStrategy'),
          fingerprint: any(named: 'fingerprint'),
          routing: any(named: 'routing'),
          dns: any(named: 'dns'),
          domainStrategy: any(named: 'domainStrategy'),
          splitTunnelingType: any(named: 'splitTunnelingType'),
          splitTunnelingApps: any(named: 'splitTunnelingApps'),
          geoAssetsDir: any(named: 'geoAssetsDir'),
          probeUrl: any(named: 'probeUrl'),
          allowElevation: any(named: 'allowElevation'),
          replace: any(named: 'replace'),
          inPlaceOf: any(named: 'inPlaceOf'),
          mayLack: any(named: 'mayLack'),
        ),
      ).thenAnswer(answer);
      return _Build(const {VpnEngine.xray}, core: core).connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        preferences: preferences,
        replace: true,
        inPlaceOf: inPlaceOf,
        mayLack: mayLack,
        confirmStart: confirmStart,
      );
    }

    for (final (status, code, failure) in [
      (VpnStatus.connected, 'SWAP_NOT_POSSIBLE', isA<ReplaceRefused>()),
      (VpnStatus.disconnected, 'SWAP_NOT_POSSIBLE', isA<StartCancelled>()),
      (VpnStatus.error, 'ENGINE_NOT_IN_BUILD', isA<StartCancelled>()),
      (VpnStatus.connected, 'SWAP_FAILED', isA<SwitchFailed>()),
    ]) {
      test('of the one named alone, refused as $code over ${status.name}, '
          'tells whether it stands', () async {
        when(() => core.status).thenReturn(VpnStatusUpdate.now(status));
        const mark = VpnSessionMark('core:1');

        final refused = failureOf(
          await replaceWith(
            inPlaceOf: mark,
            error: PlatformException(code: code),
          ),
        );

        expect(refused, failure);
        expect(namedSessions, [mark]);
      });
    }

    for (final (status, code, failure) in [
      (
        VpnStatus.connected,
        'SWAP_LOSES_RULES',
        isA<RulesWouldBeLost>().having(
          (refused) => refused.unreadLists,
          'the lists the core names',
          {'geosite:mix@drop', 'geoip:de'},
        ),
      ),
      (VpnStatus.connected, 'SWAP_NOT_POSSIBLE', isA<RulesWouldBeLost>()),
      (VpnStatus.disconnected, 'SWAP_NOT_POSSIBLE', isA<StartCancelled>()),
      (VpnStatus.connected, 'SWAP_FAILED', isA<SwitchFailed>()),
    ]) {
      test('that may lack only the lists it names, refused as $code over '
          '${status.name}, tells whether it was for a rule', () async {
        when(() => core.status).thenReturn(VpnStatusUpdate.now(status));

        final refused = failureOf(
          await replaceWith(
            inPlaceOf: const VpnSessionMark('core:1'),
            mayLack: {'geosite:ads'},
            error: PlatformException(
              code: code,
              message: '[Xray] Fewer rules: geosite:mix@drop, geoip:de',
            ),
          ),
        );

        expect(refused, failure);
        expect(lacked, {'geosite:ads'});
      });
    }

    test('is one call of the core, with the settings or without', () async {
      for (final stored in [null, preferences()]) {
        expect(
          await replaceWith(preferences: stored),
          isA<Ok<void, ConnectFailure>>(),
        );
        expect(replaces, [true]);
      }
      verifyNever(() => core.disconnect());
    });

    test(
      'given up before the core leaves the running session its names',
      () async {
        final service = _Build(const {VpnEngine.mihomo}, core: core);
        Future<void> connect(String name, {VpnSessionMark? inPlaceOf}) =>
            service.connect(
              notification: testNotificationTexts,
              servers: [
                ParsedServer(
                  rawLink:
                      'vless://uuid@hop.example.net:443?security=tls#$name',
                  protocol: ServerProtocol.vless,
                  name: name,
                  host: 'hop.example.net',
                  port: 443,
                ),
              ],
              replace: inPlaceOf != null,
              inPlaceOf: inPlaceOf,
              confirmStart: () async => inPlaceOf == null,
            );
        await connect('Running');

        await connect('Candidate', inPlaceOf: const VpnSessionMark('core:1'));

        expect(service.sessionPoolNames, {'Running'});
      },
    );

    final sessionEnded = isA<SwitchSessionEnded>().having(
      (failure) => failure.toldByStatus,
      'toldByStatus',
      isTrue,
    );
    for (final (code, failure) in [
      ('REPLACE_CANCELLED', isA<StartCancelled>()),
      ('SWAP_FAILED', isA<SwitchFailed>()),
      ('SWAP_RESTORE_FAILED', sessionEnded),
      ('SWAP_INTERFACE_CHANGED', sessionEnded),
      ('SWAP_UNANSWERED', isA<SwitchUnconfirmed>()),
      ('SWAP_SUPERSEDED', isA<SwitchSuperseded>()),
    ]) {
      test('$code classifies before the standing-session refusal', () async {
        when(
          () => core.status,
        ).thenReturn(VpnStatusUpdate.now(VpnStatus.connected));
        final refused = failureOf(
          await replaceWith(error: PlatformException(code: code)),
        );
        expect(refused, failure);
        expect(replaces, [true]);
      });
    }

    for (final status in VpnStatus.values) {
      test(
        'always-on is told from the connect when the status is ${status.name}',
        () async {
          when(() => core.status).thenReturn(VpnStatusUpdate.now(status));
          final failure = failureOf(
            await replaceWith(
              error: PlatformException(
                code: 'ALWAYS_ON_REQUIRES_VPN',
                message: alwaysOnRequiresTunnelReason,
              ),
            ),
          );
          expect(failure, isA<AlwaysOnRequiresTunnel>());
          expect(failure.toldByStatus, isFalse);
          // The reason the plugin sets when Android refuses the proxy service.
          expect(
            isEngineRefusal(
              VpnStatusUpdate.now(
                VpnStatus.error,
                reason: 'startProxySession error: ALWAYS_ON_REQUIRES_VPN',
              ),
            ),
            isFalse,
          );
        },
      );
    }

    for (final (status, failure) in [
      (VpnStatus.connected, isA<ReplaceRefused>()),
      (VpnStatus.connecting, isA<ReplaceRefused>()),
      (VpnStatus.error, isA<CoreRefusedStart>()),
    ]) {
      test('refused with the status ${status.name} says whether the old one '
          'runs on', () async {
        when(() => core.status).thenReturn(VpnStatusUpdate.now(status));
        expect(
          failureOf(
            await replaceWith(
              error: PlatformException(code: 'ENGINE_NOT_IN_BUILD'),
            ),
          ),
          failure,
        );
      });
    }

    test('asks nothing of the core once it no longer stands', () async {
      expect(
        await replaceWith(confirmStart: () async => false),
        isA<Ok<void, ConnectFailure>>(),
      );
      expect(replaces, isEmpty);
    });
  });

  group('a core that throws instead of connecting', () {
    Future<Object> failureFor(String code, {String? message}) async {
      answerConnectWith(PlatformException(code: code, message: message));
      final service = _Build(const {VpnEngine.xray}, core: core);
      return failureOf(
        await service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
        ),
      );
    }

    test('reports a declined consent dialog as its own failure', () async {
      expect(await failureFor('DENIED'), isA<VpnPermissionDenied>());
    });

    test('reports a consent closed at once as its own failure', () async {
      expect(
        await failureFor('CONSENT_CLOSED_AT_ONCE'),
        isA<ConsentClosedAtOnce>(),
      );
    });

    test(
      'reports a declined administrator prompt as its own failure',
      () async {
        expect(
          await failureFor('ELEVATION_REQUIRED'),
          isA<AdministratorRightsNeeded>(),
        );
      },
    );

    test("reports another app's VPN as its own failure", () async {
      final failure = await failureFor('ANOTHER_VPN_ACTIVE');

      expect(failure, isA<AnotherVpnActive>());
      expect((failure as ConnectFailure).toldByStatus, isTrue);
    });

    test('names the Windows service that is not running', () async {
      expect(await failureFor('SERVICE_NOT_RUNNING'), isA<ServiceNotRunning>());
      // The service went away during a start the person pressed.
      expect(
        await failureFor('XRAY_START_FAILED', message: 'service stopped'),
        isA<ServiceNotRunning>(),
      );
    });

    test('tells an engine that would not start', () async {
      expect(await failureFor('XRAY_START_FAILED'), isA<EngineStartFailed>());
    });

    test('reads an unfamiliar code as a refusal the status tells', () async {
      expect(
        await failureFor('PREPARE_TUNNEL_FAILED'),
        isA<CoreRefusedStart>(),
      );
      expect(await failureFor('TUN_ERROR'), isA<CoreRefusedStart>());
    });

    test('tells a start the person cancelled from a refusal', () async {
      expect(await failureFor('SYSTEM_START_CANCELLED'), isA<StartCancelled>());
    });

    test('reads BUSY as a failure of the connect alone', () async {
      final failure = await failureFor('BUSY');

      expect(failure, isA<TunnelSetupFailed>());
      expect((failure as ConnectFailure).toldByStatus, isFalse);
    });

    test('names the type of a throw that is not a refusal', () async {
      answerConnectWith(StateError('boom 203.0.113.9'));
      final service = _Build(const {VpnEngine.xray}, core: core);

      final failure = failureOf(
        await service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
        ),
      );

      expect(
        failure,
        isA<TunnelSetupFailed>().having((f) => f.cause, 'cause', 'StateError'),
      );
    });
  });

  group('the core is quiet at every launch', () {
    test(
      'logs are off and the inspector is off once it has initialised',
      () async {
        final calls = <String>[];
        final service = VpnService(
          core: core,
          initializeCore: () async => calls.add('initialize'),
          setLogsVerbosity: (level) async => calls.add('logs $level'),
          setConnectionInspector: (on) async => calls.add('inspector $on'),
        );

        final result = await service.initialize();

        expect(result, isA<Ok<void, ConnectFailure>>());
        expect(calls.first, 'initialize');
        expect(calls.skip(1), unorderedEquals(['logs -1', 'inspector false']));
      },
    );

    test('the log ring is set to the Logs screen length once', () async {
      final lengths = <int>[];
      final service = VpnService(
        core: core,
        initializeCore: () async {},
        setLogsVerbosity: (_) async {},
        setLogRingLength: (lines) async => lengths.add(lines),
        setConnectionInspector: (_) async {},
      );

      await service.initialize();
      await service.initialize();

      expect(lengths, [2000]);
      expect(VpnService.logCapacity, 2000);
    });

    test('nothing is sent to a core that did not initialise', () async {
      final calls = <String>[];
      final service = VpnService(
        core: core,
        initializeCore: () async => throw StateError('no library'),
        setLogsVerbosity: (level) async => calls.add('logs $level'),
        setConnectionInspector: (on) async => calls.add('inspector $on'),
      );

      expect(await service.initialize(), isA<Err<void, ConnectFailure>>());
      await service.setInspector(on: true);
      expect(calls, isEmpty);
    });

    test('a level and the inspector go to the core once it is up', () async {
      final calls = <String>[];
      final service = VpnService(
        core: core,
        initializeCore: () async {},
        setLogsVerbosity: (level) async => calls.add('logs $level'),
        setConnectionInspector: (on) async => calls.add('inspector $on'),
      );
      await service.initialize();
      calls.clear();

      await service.setLogLevel(LogLevelChoice.debug);
      await service.setInspector(on: true);

      expect(calls, ['logs 2', 'inspector true']);
      expect(service.logLevel, LogLevelChoice.debug);
    });
  });

  group('portable core initialization', () {
    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      GlitchVpnCore.debugRegisterStatus = (_) {};
      GlitchVpnCore.debugActiveEngine = () => '';
    });

    tearDown(() {
      GlitchVpnCore.debugRegisterStatus = null;
      GlitchVpnCore.debugActiveEngine = null;
      GlitchVpnCore.debugWindowsInitialization = null;
      GlitchVpnCore.debugCapabilitiesJsonProvider = null;
      GlitchVpnCore.debugResetCapabilitiesCache();
      GlitchVpnCore.debugResetInitialization();
    });

    ProviderContainer portableApp() => ProviderContainer.test(
      overrides: [
        portableDataDirectoryProvider.overrideWithValue(Directory('userdata')),
      ],
    );

    test('an early engine lookup waits for in-process startup', () async {
      final serviceChoices = <bool>[];
      final ready = Completer<void>();
      var capabilityReads = 0;
      GlitchVpnCore.debugWindowsInitialization = (
        isDebug: false,
        setUseServiceIPC: serviceChoices.add,
        initialize: () => ready.future,
      );
      GlitchVpnCore.debugCapabilitiesJsonProvider = () async {
        capabilityReads++;
        return '{"engines":["xray"]}';
      };
      final container = portableApp();
      final engines = container.read(availableEnginesProvider.future);
      await pumpEventQueue();
      expect(serviceChoices, [false]);
      expect(capabilityReads, 0);

      final startup = container.read(vpnInitializationProvider.future);
      ready.complete();
      expect(await startup, isA<Ok<void, ConnectFailure>>());
      expect(await engines, {VpnEngine.xray});
      expect(serviceChoices, [false]);
    });

    test(
      'engine lookups never select the service after startup fails',
      () async {
        final serviceChoices = <bool>[];
        GlitchVpnCore.debugWindowsInitialization = (
          isDebug: false,
          setUseServiceIPC: serviceChoices.add,
          initialize: () async => throw StateError('Core is unavailable'),
        );
        final container = portableApp();

        expect(
          await container.read(vpnInitializationProvider.future),
          isA<Err<void, ConnectFailure>>(),
        );
        expect(await container.read(availableEnginesProvider.future), isEmpty);
        expect(
          await container.read(vpnServiceProvider).availableEngines(),
          isEmpty,
        );
        expect(serviceChoices, [false]);
      },
    );
  });

  group('a session on mihomo', () {
    test('knows its proxies by their remarks and hides its hosts', () async {
      final statuses = StreamController<VpnStatusUpdate>.broadcast();
      when(() => core.onStatusChanged).thenAnswer((_) => statuses.stream);
      final service = _Build(const {VpnEngine.mihomo}, core: core);
      const server = ParsedServer(
        rawLink:
            'vless://uuid@hop.example.net:443?security=tls#%F0%9F%87%A9%F0%9F%87%AA%20Premium',
        protocol: ServerProtocol.vless,
        name: 'Premium',
        host: 'hop.example.net',
        port: 443,
      );
      await service.connect(
        notification: testNotificationTexts,
        servers: [server],
      );
      final refusals = <EngineRefused>[];
      service.onEngineRefused.cast<EngineRefused>().listen(refusals.add);

      statuses.add(
        VpnStatusUpdate.now(
          VpnStatus.error,
          reason: 'invalid config: dial hop.example.net:443 using Premium',
        ),
      );
      await pumpEventQueue();

      expect(service.sessionPoolNames, contains('🇩🇪 Premium'));
      expect(refusals.single.detail.value, isNot(contains('hop.example')));
      expect(refusals.single.detail.value, isNot(contains('Premium')));
    });
  });

  group('a server the core refuses is said to be not supported', () {
    const carriedByMihomo = (xray: false, mihomo: true);
    const carriedByBoth = (xray: true, mihomo: true);
    const carriedByNeither = (xray: false, mihomo: false);
    for (final (mode, carried, words) in [
      (EngineMode.xray, carriedByMihomo, 'Not supported in Xray'),
      (EngineMode.auto, carriedByMihomo, 'Server not supported'),
      (EngineMode.xray, carriedByBoth, 'Server not supported'),
      (EngineMode.xray, carriedByNeither, 'Server not supported'),
    ]) {
      test('$words: engine ${mode.name}, carried by $carried', () async {
        GlitchVpnCore.debugCheckLinksJsonProvider = stubCheckLinksJson(
          (_, _) =>
              linkVerdictResult(xray: carried.xray, mihomo: carried.mihomo),
        );
        final statuses = StreamController<VpnStatusUpdate>.broadcast();
        when(() => core.onStatusChanged).thenAnswer((_) => statuses.stream);
        final service = _Build(const {
          VpnEngine.xray,
          VpnEngine.mihomo,
        }, core: core);
        final refusals = <ReportedConnectFailure>[];
        service.onEngineRefused.listen(refusals.add);

        await service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
          preferences: preferences(engineMode: mode),
        );
        statuses.add(
          VpnStatusUpdate.now(VpnStatus.error, reason: 'invalid config'),
        );
        await pumpEventQueue();

        expect(refusals.single.localized(AppLocale.en.translations), words);
      });
    }
  });

  for (final (attachedOver, before, kind) in [
    (
      VpnStatus.disconnected,
      [VpnStatus.connecting, VpnStatus.connected],
      EngineRefusalKind.tunnelLost,
    ),
    // A session that was up before this process listened.
    (VpnStatus.connected, <VpnStatus>[], EngineRefusalKind.tunnelLost),
    // A start that failed before this process listened reads as no session up.
    (VpnStatus.disconnected, <VpnStatus>[], EngineRefusalKind.other),
    (VpnStatus.connecting, <VpnStatus>[], EngineRefusalKind.other),
    (VpnStatus.connected, [VpnStatus.connecting], EngineRefusalKind.other),
  ]) {
    test('a tunnel lost over ${attachedOver.name} after '
        '${before.map((status) => status.name)} reads ${kind.name}', () async {
      when(() => core.status).thenReturn(VpnStatusUpdate.now(attachedOver));
      final statuses = StreamController<VpnStatusUpdate>.broadcast();
      when(() => core.onStatusChanged).thenAnswer((_) => statuses.stream);
      final refusals = <EngineRefused>[];
      VpnService(
        core: core,
      ).onEngineRefused.cast<EngineRefused>().listen(refusals.add);

      for (final status in before) {
        statuses.add(VpnStatusUpdate.now(status));
      }
      statuses.add(
        VpnStatusUpdate.now(
          VpnStatus.error,
          reason: '[Mihomo] Tunnel lost: its routes are gone',
        ),
      );
      await pumpEventQueue();

      expect(refusals.single.kind, kind);
    });
  }

  test('a stopped service is no refusal of the engine', () async {
    final statuses = StreamController<VpnStatusUpdate>.broadcast();
    when(() => core.onStatusChanged).thenAnswer((_) => statuses.stream);
    final refusals = <EngineRefused>[];
    VpnService(
      core: core,
    ).onEngineRefused.cast<EngineRefused>().listen(refusals.add);

    statuses.add(
      VpnStatusUpdate.now(VpnStatus.error, reason: 'service stopped'),
    );
    statuses.add(
      VpnStatusUpdate.now(VpnStatus.error, reason: 'invalid config'),
    );
    await pumpEventQueue();

    expect(refusals, hasLength(1));
  });

  for (final chosen in [null, preferences()]) {
    test('passes on whether the administrator prompt may show, '
        '${chosen == null ? 'without' : 'with'} routing', () async {
      final service = _Build(const {VpnEngine.xray}, core: core);
      for (final allowed in [true, false]) {
        await service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
          preferences: chosen,
          allowElevation: allowed,
        );
      }

      final asked =
          chosen == null
              ? verify(
                () => core.connect(
                  engine: any(named: 'engine'),
                  config: any(named: 'config'),
                  notification: any(named: 'notification'),
                  balancerStrategy: any(named: 'balancerStrategy'),
                  fingerprint: any(named: 'fingerprint'),
                  probeUrl: any(named: 'probeUrl'),
                  allowElevation: captureAny(named: 'allowElevation'),
                ),
              )
              : verify(
                () => core.connect(
                  engine: any(named: 'engine'),
                  config: any(named: 'config'),
                  notification: any(named: 'notification'),
                  balancerStrategy: any(named: 'balancerStrategy'),
                  fingerprint: any(named: 'fingerprint'),
                  routing: any(named: 'routing'),
                  dns: any(named: 'dns'),
                  domainStrategy: any(named: 'domainStrategy'),
                  splitTunnelingType: any(named: 'splitTunnelingType'),
                  splitTunnelingApps: any(named: 'splitTunnelingApps'),
                  geoAssetsDir: any(named: 'geoAssetsDir'),
                  probeUrl: any(named: 'probeUrl'),
                  allowElevation: captureAny(named: 'allowElevation'),
                ),
              );
      expect(asked.captured, [true, false]);
    });
  }

  group('what the app has stored', () {
    test('keeps the redactor while its hosts and names are equal', () {
      final service = VpnService(core: core);
      final provider = subscriptionProvider(1, 'Remote');
      final server = savedServer(1, 'Berlin');
      void remember(SavedServer row, String host) => service.rememberStored(
        providers: [
          ProviderWithServers(provider: provider, servers: [row]),
        ],
        subscriptionHosts: {host},
      );

      remember(server, 'sub.example.org');
      final first = service.recordRedactor;
      remember(server.copyWith(lastPingMs: const Value(25)), 'sub.example.org');
      expect(service.recordRedactor, same(first));

      remember(server, 'fallback.example.org');
      expect(service.recordRedactor, isNot(same(first)));
      expect(
        service.recordRedactor.text('via fallback.example.org').value,
        isNot(contains('fallback.example.org')),
      );
    });

    test(
      'names and hosts count with no connect, as after a relaunch',
      () async {
        final statuses = StreamController<VpnStatusUpdate>.broadcast();
        when(() => core.onStatusChanged).thenAnswer((_) => statuses.stream);
        final service = VpnService(core: core);
        service.rememberStored(
          providers: [
            ProviderWithServers(
              provider: subscriptionProvider(1, 'Remote'),
              servers: [savedServer(1, 'Berlin')],
            ),
          ],
          subscriptionHosts: {'sub.provider-example.org'},
        );
        final refusals = <EngineRefused>[];
        service.onEngineRefused.cast<EngineRefused>().listen(refusals.add);

        statuses.add(
          VpnStatusUpdate.now(
            VpnStatus.error,
            reason:
                'invalid config: dial Berlin.example.com:443 using Berlin '
                'via sub.provider-example.org',
          ),
        );
        await pumpEventQueue();

        final detail = refusals.single.detail.value;
        expect(detail, isNot(contains('Berlin')));
        expect(detail, isNot(contains('provider-example')));
      },
    );

    test('a connect adds to them and does not drop them', () async {
      final service = _Build(const {VpnEngine.xray}, core: core);
      service.rememberStored(
        providers: [
          ProviderWithServers(
            provider: subscriptionProvider(1, 'Remote'),
            servers: [savedServer(1, 'Berlin')],
          ),
        ],
        subscriptionHosts: const {},
      );
      await service.connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
      );
      expect(
        service.recordRedactor.text('using Berlin').value,
        isNot(contains('Berlin')),
      );
      expect(service.sessionPoolNames, isNot(contains('Berlin')));
    });

    test('a connect adds the servers a shared name of a route stands '
        'for', () async {
      final service = _Build(const {VpnEngine.xray}, core: core);
      service.rememberStored(providers: const [], subscriptionHosts: const {});
      final servers = [
        for (final id in [1, 2])
          savedServer(id, 'Edge').copyWith(
            host: 'edge$id.example.net',
            rawLink: 'vless://uuid@edge$id.example.net:443?security=tls#Edge',
          ),
      ];
      await service.connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        preferences: preferences(),
        groups: [
          ruleGroupWithRules(
            rules: [
              routingRule(1, RuleKind.domain, 'a.example', RuleOutcome.route),
            ],
            targets: const {
              1: RouteTarget.providerName(providerId: 1, name: 'Edge'),
            },
          ),
        ],
        providers: [
          ProviderWithServers(
            provider: subscriptionProvider(1, 'Remote'),
            servers: servers,
          ),
        ],
      );

      final text =
          service.recordRedactor
              .text('dial edge2.example.net:443 using Edge')
              .value;
      expect(text, isNot(contains('edge2.example.net')));
      expect(text, isNot(contains('Edge')));
    });

    test('a stored remark masks text but never steers the verdict', () async {
      final service = _Build(const {VpnEngine.mihomo}, core: core);
      final stored = ProviderWithServers(
        provider: subscriptionProvider(1, 'Remote'),
        servers: [
          savedServer(1, 'DIRECT'),
          savedServer(2, 'rt-s5'),
          savedServer(3, 'Stored only'),
        ],
      );
      service.rememberStored(providers: [stored], subscriptionHosts: const {});
      await service.connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        providers: [stored],
      );

      expect(
        service.recordRedactor.text('dial Stored only rt-s5').value,
        isNot(anyOf(contains('Stored only'), contains('rt-s5'))),
      );
      expect(service.sessionPoolNames, isEmpty);
      String tag(String outbound) =>
          service.recordRedactor
              .connection(
                VpnConnEvent(
                  engine: 'mihomo',
                  src: '',
                  status: 'accepted',
                  network: 'tcp',
                  host: 'example.com',
                  port: '443',
                  inbound: 'tun',
                  outbound: outbound,
                  rule: '',
                  at: DateTime.utc(2026),
                ),
              )
              .outbound
              .value;
      expect(tag('DIRECT'), 'direct');
      expect(tag('rt-s5'), 'rt-s5');
    });

    test(
      'a reserved remark in the live pool reads as its renamed proxy',
      () async {
        final service = _Build(const {VpnEngine.mihomo}, core: core);
        await service.connect(
          notification: testNotificationTexts,
          servers: const [
            ParsedServer(
              rawLink: 'vless://uuid@hop.example.net:443?security=tls#DIRECT',
              protocol: ServerProtocol.vless,
              name: 'DIRECT',
              host: 'hop.example.net',
              port: 443,
            ),
          ],
        );
        expect(service.sessionPoolNames, {'DIRECT (2)'});
      },
    );

    test('a vmess JSON link has no remark: its ps names the proxy', () async {
      final service = _Build(const {VpnEngine.mihomo}, core: core);
      final payload = base64.encode(
        utf8.encode(
          jsonEncode({
            'v': '2',
            'ps': '🇩🇪 Office, Berlin',
            'add': 'vm.example.com',
            'port': '443',
            'id': '11111111-2222-3333-4444-555555555555',
          }),
        ),
      );
      await service.connect(
        notification: testNotificationTexts,
        servers: [
          ParsedServer(
            rawLink: 'vmess://$payload',
            protocol: ServerProtocol.vmess,
            name: 'Renamed',
            host: 'vm.example.com',
            port: 443,
          ),
        ],
      );

      expect(service.sessionPoolNames, {'🇩🇪 Office  Berlin'});
      expect(
        service.recordRedactor.text('using 🇩🇪 Office  Berlin').value,
        isNot(contains('Office')),
      );
    });

    test('a remark that does not decode neither fails a connect nor empties '
        'the redactor', () async {
      final service = _Build(const {VpnEngine.xray}, core: core);
      final providers = [
        ProviderWithServers(
          provider: subscriptionProvider(1, 'Remote'),
          servers: [
            savedServer(1, '%E0%A4%A'),
            savedServer(2, '%zz'),
            savedServer(3, 'Berlin'),
          ],
        ),
      ];

      service.rememberStored(providers: providers, subscriptionHosts: const {});
      expect(
        service.recordRedactor.text('using Berlin').value,
        isNot(contains('Berlin')),
      );

      final result = await service.connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        providers: providers,
      );
      expect(result, isA<Ok<void, ConnectFailure>>());
      expect(
        service.recordRedactor.text('using Berlin').value,
        isNot(contains('Berlin')),
      );
    });
  });

  group('an engine that refuses the start', () {
    test('arrives as a failure with its kind and a redacted reason', () async {
      final statuses = StreamController<VpnStatusUpdate>.broadcast();
      when(() => core.onStatusChanged).thenAnswer((_) => statuses.stream);
      final service = VpnService(core: core);
      final refusals = <EngineRefused>[];
      service.onEngineRefused.cast<EngineRefused>().listen(refusals.add);

      statuses.add(VpnStatusUpdate.now(VpnStatus.connecting));
      statuses.add(VpnStatusUpdate.now(VpnStatus.error));
      statuses.add(
        VpnStatusUpdate.now(VpnStatus.error, reason: 'EngineStart=-2'),
      );
      statuses.add(
        VpnStatusUpdate.now(
          VpnStatus.error,
          reason: '[Xray] invalid opts: vless://u@198.51.100.7:443?x=1',
        ),
      );
      await pumpEventQueue();

      expect(refusals.map((r) => r.kind), [
        EngineRefusalKind.startFailed,
        EngineRefusalKind.invalidOptions,
      ]);
      expect(refusals.last.detail.value, isNot(contains('198.51')));
      expect(refusals.last.detail.value, isNot(contains('x=1')));
    });
  });

  group('a provider’s TLS fingerprint', () {
    Future<String?> reachedCore(
      Set<VpnEngine> build, {
      String? fingerprint,
      bool routed = false,
    }) async {
      final result = await _Build(build, core: core).connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        fingerprint: fingerprint,
        preferences: routed ? preferences() : null,
      );

      expect(result, isA<Ok<void, ConnectFailure>>());
      final captured =
          routed
              ? verify(
                () => core.connect(
                  engine: any(named: 'engine'),
                  config: any(named: 'config'),
                  notification: any(named: 'notification'),
                  balancerStrategy: any(named: 'balancerStrategy'),
                  fingerprint: captureAny(named: 'fingerprint'),
                  routing: any(named: 'routing'),
                  dns: any(named: 'dns'),
                  domainStrategy: any(named: 'domainStrategy'),
                  splitTunnelingType: any(named: 'splitTunnelingType'),
                  splitTunnelingApps: any(named: 'splitTunnelingApps'),
                  geoAssetsDir: any(named: 'geoAssetsDir'),
                  probeUrl: any(named: 'probeUrl'),
                  allowElevation: any(named: 'allowElevation'),
                ),
              ).captured
              : verify(
                () => core.connect(
                  engine: any(named: 'engine'),
                  config: any(named: 'config'),
                  notification: any(named: 'notification'),
                  balancerStrategy: any(named: 'balancerStrategy'),
                  fingerprint: captureAny(named: 'fingerprint'),
                  probeUrl: any(named: 'probeUrl'),
                  allowElevation: any(named: 'allowElevation'),
                ),
              ).captured;
      return captured.single as String?;
    }

    for (final routed in [false, true]) {
      final path = routed ? 'with preferences' : 'without preferences';

      test('reaches the core $path when the engine lists it', () async {
        expect(
          await reachedCore(
            const {VpnEngine.mihomo},
            fingerprint: 'chrome120',
            routed: routed,
          ),
          'chrome120',
        );
      });

      test('is left out $path when the engine does not list it', () async {
        expect(
          await reachedCore(
            const {VpnEngine.xray},
            fingerprint: 'chrome120',
            routed: routed,
          ),
          '',
        );
      });

      test('is left out $path when the provider has none', () async {
        expect(await reachedCore(const {VpnEngine.xray}, routed: routed), '');
      });
    }
  });

  group('the TLS fingerprint setting', () {
    Future<String?> reachedCore(
      Set<VpnEngine> build, {
      required EngineMode engineMode,
      String? stored,
      String? providers,
    }) async {
      final result = await _Build(build, core: core).connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        fingerprint: providers,
        preferences: preferences(
          engineMode: engineMode,
          tlsFingerprint: stored,
        ),
      );

      expect(result, isA<Ok<void, ConnectFailure>>());
      return verify(
            () => core.connect(
              engine: any(named: 'engine'),
              config: any(named: 'config'),
              notification: any(named: 'notification'),
              balancerStrategy: any(named: 'balancerStrategy'),
              fingerprint: captureAny(named: 'fingerprint'),
              routing: any(named: 'routing'),
              dns: any(named: 'dns'),
              domainStrategy: any(named: 'domainStrategy'),
              splitTunnelingType: any(named: 'splitTunnelingType'),
              splitTunnelingApps: any(named: 'splitTunnelingApps'),
              geoAssetsDir: any(named: 'geoAssetsDir'),
              probeUrl: any(named: 'probeUrl'),
              allowElevation: any(named: 'allowElevation'),
            ),
          ).captured.single
          as String?;
    }

    for (final engine in [VpnEngine.xray, VpnEngine.mihomo]) {
      test('reaches the core on ${engine.name}', () async {
        expect(
          await reachedCore(
            {engine},
            engineMode: EngineMode.auto,
            stored: 'chrome',
          ),
          'chrome',
        );
      });
    }

    test('is left out when no choice is stored', () async {
      expect(
        await reachedCore({VpnEngine.xray}, engineMode: EngineMode.auto),
        '',
      );
    });

    test(
      'is left out when the engine that connects does not list it',
      () async {
        expect(
          await reachedCore(
            {VpnEngine.xray},
            engineMode: EngineMode.xray,
            stored: 'chrome120',
          ),
          '',
        );
      },
    );

    test('yields to the provider’s own choice', () async {
      expect(
        await reachedCore(
          {VpnEngine.xray},
          engineMode: EngineMode.auto,
          stored: 'chrome',
          providers: 'firefox',
        ),
        'firefox',
      );
    });
  });

  test('preferences route the assembled config into the core', () async {
    when(
      () => core.connect(
        engine: any(named: 'engine'),
        config: any(named: 'config'),
        notification: any(named: 'notification'),
        balancerStrategy: any(named: 'balancerStrategy'),
        routing: any(named: 'routing'),
        dns: any(named: 'dns'),
        domainStrategy: any(named: 'domainStrategy'),
        splitTunnelingType: any(named: 'splitTunnelingType'),
        splitTunnelingApps: any(named: 'splitTunnelingApps'),
        geoAssetsDir: any(named: 'geoAssetsDir'),
        probeUrl: any(named: 'probeUrl'),
        allowElevation: any(named: 'allowElevation'),
      ),
    ).thenAnswer((_) async {});

    final service = _Build(const {VpnEngine.mihomo}, core: core);

    final result = await service.connect(
      notification: testNotificationTexts,
      servers: [_server(ServerProtocol.vless)],
      preferences: preferences(engineMode: EngineMode.mihomo),
      scope: const ProviderServers(42),
      groups: [
        ruleGroupWithRules(
          id: 2,
          provider: true,
          rules: [
            routingRule(
              1,
              RuleKind.domain,
              'example.com',
              RuleOutcome.proxy,
              groupId: 2,
            ),
            routingRule(
              2,
              RuleKind.app,
              'com.my.bank',
              RuleOutcome.direct,
              groupId: 2,
            ),
          ],
        ),
      ],
      geoAssetsDir: '/geo/assets',
    );

    expect(result, isA<Ok<void, ConnectFailure>>());

    final captured =
        verify(
          () => core.connect(
            engine: any(named: 'engine'),
            config: any(named: 'config'),
            notification: any(named: 'notification'),
            balancerStrategy: any(named: 'balancerStrategy'),
            routing: captureAny(named: 'routing'),
            dns: any(named: 'dns'),
            domainStrategy: any(named: 'domainStrategy'),
            splitTunnelingType: captureAny(named: 'splitTunnelingType'),
            splitTunnelingApps: captureAny(named: 'splitTunnelingApps'),
            geoAssetsDir: captureAny(named: 'geoAssetsDir'),
            probeUrl: any(named: 'probeUrl'),
            allowElevation: any(named: 'allowElevation'),
          ),
        ).captured;

    expect(captured.whereType<VpnRouting>().single.tiers.single.proxy, [
      'domain:example.com',
    ]);
    expect(
      captured.whereType<SplitTunnelingType>().single,
      SplitTunnelingType.blacklist,
    );
    expect(captured.whereType<List<String>>().single, ['com.my.bank']);
    expect(captured.whereType<String>().single, '/geo/assets');
  });

  group('a split-tunnel whitelist', () {
    Future<Result<void, ConnectFailure>> connectWith(
      Set<String>? installed, {
      required CatchAll catchAll,
      required List<RuleGroupWithRules> ownRules,
      List<RuleGroupWithRules> providerRules = const [],
      void Function(CatchAll, VpnEngine, ResolvedRoutes)? onAssembled,
    }) => _Build(
      const {VpnEngine.mihomo},
      core: core,
      installedAppsSource: _InstalledPackages(installed),
    ).connect(
      notification: testNotificationTexts,
      servers: [_server(ServerProtocol.vless)],
      preferences: preferences(
        engineMode: EngineMode.mihomo,
        catchAll: catchAll,
      ),
      groups: [...ownRules, ...providerRules],
      scope: const ProviderServers(42),
      onAssembled: onAssembled,
    );

    List<Object?> sentToCore() =>
        verify(
          () => core.connect(
            engine: any(named: 'engine'),
            config: any(named: 'config'),
            notification: any(named: 'notification'),
            balancerStrategy: any(named: 'balancerStrategy'),
            routing: any(named: 'routing'),
            dns: any(named: 'dns'),
            domainStrategy: any(named: 'domainStrategy'),
            splitTunnelingType: captureAny(named: 'splitTunnelingType'),
            splitTunnelingApps: captureAny(named: 'splitTunnelingApps'),
            geoAssetsDir: any(named: 'geoAssetsDir'),
            probeUrl: any(named: 'probeUrl'),
            allowElevation: any(named: 'allowElevation'),
          ),
        ).captured;

    final userProxy = ruleGroupWithRules(
      id: 1,
      isDefault: true,
      rules: [routingRule(1, RuleKind.app, 'com.present', RuleOutcome.proxy)],
    );
    final providerOnList = ruleGroupWithRules(
      id: 2,
      provider: true,
      rules: [
        routingRule(
          2,
          RuleKind.app,
          'com.listed',
          RuleOutcome.proxy,
          groupId: 2,
          fromAppList: true,
        ),
      ],
    );
    final userBypass = ruleGroupWithRules(
      id: 3,
      rules: [routingRule(3, RuleKind.app, 'com.bank', RuleOutcome.direct)],
    );

    test('names the installed apps the device reports', () async {
      final result = await connectWith(
        {'com.present'},
        catchAll: CatchAll.directAll,
        ownRules: [userProxy],
      );

      expect(result, isA<Ok<void, ConnectFailure>>());
      expect(sentToCore(), [
        SplitTunnelingType.whitelist,
        ['com.present'],
      ]);
    });

    for (final (installed, catchAll) in [
      ({'com.present'}, CatchAll.proxyAll),
      (<String>{}, CatchAll.directAll),
    ]) {
      test('with $installed installed the caller hears that a direct-all '
          'session is ${catchAll.name}', () async {
        final heard = <CatchAll>[];

        await connectWith(
          installed,
          catchAll: CatchAll.directAll,
          ownRules: [userProxy],
          onAssembled: (catchAll, _, _) => heard.add(catchAll),
        );

        expect(heard, [catchAll]);
      });
    }

    for (final (source, own, supplied) in [
      ('personal', [userProxy], <RuleGroupWithRules>[]),
      ('provider', <RuleGroupWithRules>[], [providerOnList]),
    ]) {
      test(
        'refuses a direct-all connect when the $source app list cannot be checked',
        () async {
          final result = await connectWith(
            null,
            catchAll: CatchAll.directAll,
            ownRules: own,
            providerRules: supplied,
          );

          expect(failureOf(result), isA<TunnelSetupFailed>());
          verifyNever(
            () => core.connect(
              engine: any(named: 'engine'),
              config: any(named: 'config'),
              notification: any(named: 'notification'),
              balancerStrategy: any(named: 'balancerStrategy'),
              routing: any(named: 'routing'),
              dns: any(named: 'dns'),
              domainStrategy: any(named: 'domainStrategy'),
              splitTunnelingType: any(named: 'splitTunnelingType'),
              splitTunnelingApps: any(named: 'splitTunnelingApps'),
              geoAssetsDir: any(named: 'geoAssetsDir'),
              probeUrl: any(named: 'probeUrl'),
              allowElevation: any(named: 'allowElevation'),
            ),
          );
        },
      );
    }

    for (final (catchAll, installed, type, apps) in [
      (CatchAll.proxyAll, null, SplitTunnelingType.blacklist, ['com.bank']),
      (
        CatchAll.directAll,
        {'com.listed'},
        SplitTunnelingType.whitelist,
        ['com.listed'],
      ),
    ]) {
      test("a provider's `on` list fits itself to ${catchAll.name}", () async {
        final result = await connectWith(
          installed,
          catchAll: catchAll,
          ownRules: [userBypass],
          providerRules: [providerOnList],
        );

        expect(result, isA<Ok<void, ConnectFailure>>());
        expect(sentToCore(), [type, apps]);
      });
    }
  });

  group('the groups the engine receives', () {
    RuleGroupWithRules provider(int id, int providerId) => ruleGroupWithRules(
      id: id,
      provider: true,
      providerId: providerId,
      position: id,
      rules: [
        routingRule(
          id,
          RuleKind.domain,
          'p$id.example',
          RuleOutcome.direct,
          groupId: id,
        ),
      ],
    );

    Future<List<String>> directTiersFor(
      List<RuleGroupWithRules> groups,
      ServerScope scope,
    ) async {
      clearInteractions(core);
      when(
        () => core.connect(
          engine: any(named: 'engine'),
          config: any(named: 'config'),
          notification: any(named: 'notification'),
          balancerStrategy: any(named: 'balancerStrategy'),
          routing: any(named: 'routing'),
          dns: any(named: 'dns'),
          domainStrategy: any(named: 'domainStrategy'),
          splitTunnelingType: any(named: 'splitTunnelingType'),
          splitTunnelingApps: any(named: 'splitTunnelingApps'),
          geoAssetsDir: any(named: 'geoAssetsDir'),
          probeUrl: any(named: 'probeUrl'),
          allowElevation: any(named: 'allowElevation'),
        ),
      ).thenAnswer((_) async {});
      await _Build(const {VpnEngine.mihomo}, core: core).connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        preferences: preferences(
          engineMode: EngineMode.mihomo,
          desktopAdvanced: true,
        ),
        groups: groups,
        scope: scope,
      );
      final routing =
          verify(
                () => core.connect(
                  engine: any(named: 'engine'),
                  config: any(named: 'config'),
                  notification: any(named: 'notification'),
                  balancerStrategy: any(named: 'balancerStrategy'),
                  routing: captureAny(named: 'routing'),
                  dns: any(named: 'dns'),
                  domainStrategy: any(named: 'domainStrategy'),
                  splitTunnelingType: any(named: 'splitTunnelingType'),
                  splitTunnelingApps: any(named: 'splitTunnelingApps'),
                  geoAssetsDir: any(named: 'geoAssetsDir'),
                  probeUrl: any(named: 'probeUrl'),
                  allowElevation: any(named: 'allowElevation'),
                ),
              ).captured.single
              as VpnRouting;
      return [for (final tier in routing.tiers) ...tier.direct];
    }

    RuleGroupWithRules userGroup(int id, {Set<int>? serverGroupIds}) =>
        ruleGroupWithRules(
          id: id,
          isDefault: false,
          position: id,
          serverGroupIds: serverGroupIds,
          rules: [
            routingRule(
              id,
              RuleKind.domain,
              'u$id.example',
              RuleOutcome.direct,
              groupId: id,
            ),
          ],
        );

    test("a user's group reaches the engine on the servers of the providers "
        'in its set', () async {
      final groups = [
        userGroup(5),
        userGroup(6, serverGroupIds: {10}),
        userGroup(7, serverGroupIds: {20}),
        userGroup(8, serverGroupIds: {}),
        provider(2, 10),
      ];

      expect(await directTiersFor(groups, const ProviderServers(10)), [
        'domain:p2.example',
        'domain:u5.example',
        'domain:u6.example',
      ]);
      expect(await directTiersFor(groups, const ProviderServers(30)), [
        'domain:u5.example',
      ]);
    });

    test("Auto takes a user's group only when it covers every provider of the "
        'pool', () async {
      final groups = [
        userGroup(5),
        userGroup(6, serverGroupIds: {10, 20}),
        userGroup(7, serverGroupIds: {10}),
        provider(2, 10),
      ];

      expect(
        await directTiersFor(groups, const EveryProviderServers({10, 20})),
        ['domain:u5.example', 'domain:u6.example'],
      );
    });
  });

  group('the addresses traffic leaves by', () {
    ExternalAddresses read({
      String? ipv4,
      String? ipv6,
      String? ipv4Error,
      String? ipv6Error,
      VpnIpv6Verdict ipv6Verdict = VpnIpv6Verdict.unknown,
    }) => ExternalAddresses.from(
      VpnExternalIp(
        ipv4: ipv4,
        ipv6: ipv6,
        ipv4Error: ipv4Error,
        ipv6Error: ipv6Error,
        ipv6Verdict: ipv6Verdict,
        at: DateTime.utc(2026),
      ),
    );

    test('come through as reported', () {
      final addresses = read(ipv4: '203.0.113.7', ipv6: '2001:db8::1');

      expect(
        addresses.ipv4,
        isA<ExternalAddressReported>().having(
          (a) => a.value,
          'value',
          '203.0.113.7',
        ),
      );
      expect(
        addresses.ipv6,
        isA<ExternalAddressReported>().having(
          (a) => a.value,
          'value',
          '2001:db8::1',
        ),
      );
    });

    test('tell the reasons for an absent one apart', () {
      expect(
        read(ipv4: '203.0.113.7', ipv6Error: 'disabled').ipv6,
        isA<ExternalAddressDisabled>(),
      );
      expect(
        read(
          ipv4: '203.0.113.7',
          ipv6Error:
              'Get "https://api6.ipify.org": '
              'dial tcp: lookup failed',
        ).ipv6,
        isA<ExternalAddressFailed>(),
      );
    });

    test(
      'name an exit without IPv6 only for the absent verdict and no address',
      () {
        expect(
          read(
            ipv4: '203.0.113.7',
            ipv6Error: 'refused',
            ipv6Verdict: VpnIpv6Verdict.absent,
          ).ipv6,
          isA<ExternalAddressAbsent>(),
        );
        expect(
          read(ipv4: '203.0.113.7', ipv6Error: 'refused').ipv6,
          isA<ExternalAddressFailed>(),
        );
        expect(
          read(
            ipv4: '203.0.113.7',
            ipv6: '2001:db8::1',
            ipv6Verdict: VpnIpv6Verdict.absent,
          ).ipv6,
          isA<ExternalAddressReported>(),
        );
      },
    );

    /// The fetch error names the echo host and can carry a whole URL, so the
    /// failure has to be the only thing that survives the translation.
    test('keep no part of the fetch error', () {
      final failed =
          read(
                ipv4Error: 'Get "https://api.ipify.org": dial tcp 1.2.3.4:443',
                ipv6Error: 'disabled',
              ).ipv4
              as ExternalAddressFailed;

      expect(failed.toString(), isNot(contains('ipify')));
    });

    test('read a report with neither address nor reason as pending', () {
      final addresses = read();

      expect(addresses.ipv4, isA<ExternalAddressPending>());
      expect(addresses.ipv6, isA<ExternalAddressPending>());
    });
  });

  group('a rule that routes to a named server', () {
    final named = savedServer(1, 'berlin', providerId: 1);
    final groups = [
      ruleGroupWithRules(
        rules: [
          routingRule(1, RuleKind.domain, 'a.example', RuleOutcome.route),
        ],
        targets: const {1: RouteTarget.server(serverId: 1, name: 'berlin')},
      ),
    ];

    Future<Result<void, ConnectFailure>> connectWith({required bool carried}) {
      GlitchVpnCore.debugCapabilitiesJsonProvider =
          () async => jsonEncode({
            'engines': ['xray', 'mihomo'],
            'features': [if (carried) 'routeTargets'],
          });
      GlitchVpnCore.debugResetCapabilitiesCache();
      addTearDown(() {
        GlitchVpnCore.debugCapabilitiesJsonProvider = null;
        GlitchVpnCore.debugResetCapabilitiesCache();
      });
      return _Build(const {
        VpnEngine.xray,
        VpnEngine.mihomo,
      }, core: core).connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        groups: groups,
        preferences: preferences(desktopAdvanced: true),
        providers: [
          ProviderWithServers(provider: manualProvider, servers: [named]),
        ],
      );
    }

    Future<void> neverReachedCore() async => verifyNever(
      () => core.connect(
        engine: any(named: 'engine'),
        config: any(named: 'config'),
        notification: any(named: 'notification'),
        balancerStrategy: any(named: 'balancerStrategy'),
        fingerprint: any(named: 'fingerprint'),
        routing: any(named: 'routing'),
        dns: any(named: 'dns'),
        domainStrategy: any(named: 'domainStrategy'),
        splitTunnelingType: any(named: 'splitTunnelingType'),
        splitTunnelingApps: any(named: 'splitTunnelingApps'),
        geoAssetsDir: any(named: 'geoAssetsDir'),
        probeUrl: any(named: 'probeUrl'),
        allowElevation: any(named: 'allowElevation'),
      ),
    );

    test('goes to the core as a route with its target', () async {
      expect(await connectWith(carried: true), isA<Ok<void, ConnectFailure>>());

      final routing =
          verify(
                () => core.connect(
                  engine: any(named: 'engine'),
                  config: any(named: 'config'),
                  notification: any(named: 'notification'),
                  balancerStrategy: any(named: 'balancerStrategy'),
                  fingerprint: any(named: 'fingerprint'),
                  routing: captureAny(named: 'routing'),
                  dns: any(named: 'dns'),
                  domainStrategy: any(named: 'domainStrategy'),
                  splitTunnelingType: any(named: 'splitTunnelingType'),
                  splitTunnelingApps: any(named: 'splitTunnelingApps'),
                  geoAssetsDir: any(named: 'geoAssetsDir'),
                  probeUrl: any(named: 'probeUrl'),
                  allowElevation: any(named: 'allowElevation'),
                ),
              ).captured.single
              as VpnRouting;
      expect(routing.tiers.single.routes.single.to, 's1');
      expect(routing.targets!.servers.single.link, named.rawLink);
    });

    test('refuses the connect on a core that carries no targets', () async {
      final result = await connectWith(carried: false);

      expect(
        (result as Err<void, ConnectFailure>).failure,
        isA<RouteTargetsNotInBuild>(),
      );
      await neverReachedCore();
    });

    test('reads the core’s own refusal as the same failure', () async {
      answerConnectWith(PlatformException(code: 'ROUTE_TARGETS_NOT_IN_BUILD'));

      final result = await connectWith(carried: true);

      expect(
        (result as Err<void, ConnectFailure>).failure,
        isA<RouteTargetsNotInBuild>(),
      );
    });
  });

  group('verdicts from the core before connecting', () {
    test('waits for the link check before starting the tunnel', () async {
      final gate = Completer<void>();
      GlitchVpnCore.debugCheckLinksJsonProvider = (requestJson) async {
        await gate.future;
        return stubCheckLinksJson(
          (_, _) => linkVerdictResult(xray: false, mihomo: true),
        )(requestJson);
      };

      final service = _Build(const {
        VpnEngine.xray,
        VpnEngine.mihomo,
      }, core: core);
      final connecting = service.connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
      );
      await pumpEventQueue();
      verifyNever(
        () => core.connect(
          engine: any(named: 'engine'),
          config: any(named: 'config'),
          notification: any(named: 'notification'),
          balancerStrategy: any(named: 'balancerStrategy'),
          fingerprint: any(named: 'fingerprint'),
          probeUrl: any(named: 'probeUrl'),
          allowElevation: any(named: 'allowElevation'),
        ),
      );

      gate.complete();
      expect(await connecting, isA<Ok<void, ConnectFailure>>());
      expect(
        verify(
          () => core.connect(
            engine: captureAny(named: 'engine'),
            config: any(named: 'config'),
            notification: any(named: 'notification'),
            balancerStrategy: any(named: 'balancerStrategy'),
            probeUrl: any(named: 'probeUrl'),
            allowElevation: any(named: 'allowElevation'),
          ),
        ).captured.single,
        VpnEngine.mihomo,
      );
    });

    test(
      'refuses to connect without falling back when the link check fails',
      () async {
        GlitchVpnCore.debugCheckLinksJsonProvider =
            (_) async => jsonEncode({'error': 'core check failed'});
        final service = _Build(const {
          VpnEngine.xray,
          VpnEngine.mihomo,
        }, core: core);

        final result = await service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
        );

        expect(failureOf(result), isA<LinkCheckFailed>());
        verifyNever(
          () => core.connect(
            engine: any(named: 'engine'),
            config: any(named: 'config'),
            notification: any(named: 'notification'),
            balancerStrategy: any(named: 'balancerStrategy'),
            fingerprint: any(named: 'fingerprint'),
            probeUrl: any(named: 'probeUrl'),
            allowElevation: any(named: 'allowElevation'),
          ),
        );
      },
    );

    test('judges the pool under each engine’s accepted fingerprint', () async {
      final seenFingerprints = <String>[];
      GlitchVpnCore.debugCheckLinksJsonProvider = (requestJson) async {
        final decoded = jsonDecode(requestJson) as Map<String, Object?>;
        final fingerprint = (decoded['fingerprint'] as String?) ?? '';
        seenFingerprints.add(fingerprint);
        return stubCheckLinksJson(
          (_, requested) =>
              linkVerdictResult(xray: requested != 'chrome', mihomo: true),
        )(requestJson);
      };

      final service = _Build(const {
        VpnEngine.xray,
        VpnEngine.mihomo,
      }, core: core);
      final result = await service.connect(
        notification: testNotificationTexts,
        servers: [_server(ServerProtocol.vless)],
        fingerprint: 'chrome',
      );

      expect(result, isA<Ok<void, ConnectFailure>>());
      expect(seenFingerprints, ['chrome']);
      expect(
        verify(
          () => core.connect(
            engine: captureAny(named: 'engine'),
            config: any(named: 'config'),
            notification: any(named: 'notification'),
            balancerStrategy: any(named: 'balancerStrategy'),
            fingerprint: any(named: 'fingerprint'),
            probeUrl: any(named: 'probeUrl'),
            allowElevation: any(named: 'allowElevation'),
          ),
        ).captured.single,
        VpnEngine.mihomo,
      );
    });

    test(
      'checks route targets under their own fingerprint and reads laterHop',
      () async {
        GlitchVpnCore.debugCapabilitiesJsonProvider =
            () async => jsonEncode({
              'engines': ['xray', 'mihomo'],
              'features': ['routeTargets'],
            });
        GlitchVpnCore.debugResetCapabilitiesCache();
        addTearDown(() {
          GlitchVpnCore.debugCapabilitiesJsonProvider = null;
          GlitchVpnCore.debugResetCapabilitiesCache();
        });

        final hop1 = savedServer(1, 'first', providerId: 1);
        final hop2 = savedServer(2, 'second', providerId: 1);
        GlitchVpnCore.debugCheckLinksJsonProvider = stubCheckLinksJson((
          link,
          fingerprint,
        ) {
          if (link == hop2.rawLink && fingerprint.isEmpty) {
            return linkVerdictResult(
              xray: false,
              xrayLaterHop: true,
              mihomo: true,
              mihomoLaterHop: true,
            );
          }
          return linkVerdictResult(xray: true, mihomo: true);
        });

        final service = _Build(const {
          VpnEngine.xray,
          VpnEngine.mihomo,
        }, core: core);
        final result = await service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
          fingerprint: 'chrome',
          groups: [
            ruleGroupWithRules(
              rules: [
                routingRule(1, RuleKind.domain, 'a.example', RuleOutcome.route),
              ],
              targets: const {
                1: RouteTarget.chain([
                  RouteHop(serverId: 1, label: 'first'),
                  RouteHop(serverId: 2, label: 'second'),
                ]),
              },
            ),
          ],
          preferences: preferences(
            desktopAdvanced: true,
            engineMode: EngineMode.xray,
          ),
          providers: [
            ProviderWithServers(
              provider: manualProvider,
              servers: [hop1, hop2],
            ),
          ],
        );

        expect(result, isA<Ok<void, ConnectFailure>>());
        final routing =
            verify(
                  () => core.connect(
                    engine: any(named: 'engine'),
                    config: any(named: 'config'),
                    notification: any(named: 'notification'),
                    balancerStrategy: any(named: 'balancerStrategy'),
                    fingerprint: any(named: 'fingerprint'),
                    routing: captureAny(named: 'routing'),
                    dns: any(named: 'dns'),
                    domainStrategy: any(named: 'domainStrategy'),
                    splitTunnelingType: any(named: 'splitTunnelingType'),
                    splitTunnelingApps: any(named: 'splitTunnelingApps'),
                    geoAssetsDir: any(named: 'geoAssetsDir'),
                    probeUrl: any(named: 'probeUrl'),
                    allowElevation: any(named: 'allowElevation'),
                  ),
                ).captured.single
                as VpnRouting;
        expect(routing.tiers.single.routes.single.to, 'c1');
        expect(routing.targets!.chains.single.hops, ['s1', 's2']);
      },
    );

    test(
      'a disconnect during the link check does not start the tunnel',
      () async {
        final gate = Completer<void>();
        GlitchVpnCore.debugCheckLinksJsonProvider = (requestJson) async {
          await gate.future;
          return stubCheckLinksJson((_, _) => linkVerdictResult())(requestJson);
        };
        when(() => core.disconnect()).thenAnswer((_) async {});
        final service = _Build(const {
          VpnEngine.xray,
          VpnEngine.mihomo,
        }, core: core);

        final connecting = service.connect(
          notification: testNotificationTexts,
          servers: [_server(ServerProtocol.vless)],
        );
        await pumpEventQueue();
        await service.disconnect();
        gate.complete();

        expect(await connecting, isA<Ok<void, ConnectFailure>>());
        verifyNever(
          () => core.connect(
            engine: any(named: 'engine'),
            config: any(named: 'config'),
            notification: any(named: 'notification'),
            balancerStrategy: any(named: 'balancerStrategy'),
            fingerprint: any(named: 'fingerprint'),
            probeUrl: any(named: 'probeUrl'),
            allowElevation: any(named: 'allowElevation'),
          ),
        );
      },
    );

    test(
      'a link check that does not answer is a failed check and can run again',
      () {
        fakeAsync((clock) {
          var calls = 0;
          final gate = Completer<void>();
          GlitchVpnCore.debugCheckLinksJsonProvider = (requestJson) async {
            calls++;
            await gate.future;
            return stubCheckLinksJson((_, _) => linkVerdictResult())(
              requestJson,
            );
          };
          final service = _Build(const {
            VpnEngine.xray,
            VpnEngine.mihomo,
          }, core: core);
          Result<void, ConnectFailure>? first;
          unawaited(
            service
                .connect(
                  notification: testNotificationTexts,
                  servers: [_server(ServerProtocol.vless)],
                )
                .then((value) => first = value),
          );
          clock.elapse(linkCheckTimeout);
          clock.flushMicrotasks();

          expect(failureOf(first!), isA<LinkCheckFailed>());
          verifyNever(
            () => core.connect(
              engine: any(named: 'engine'),
              config: any(named: 'config'),
              notification: any(named: 'notification'),
              balancerStrategy: any(named: 'balancerStrategy'),
              fingerprint: any(named: 'fingerprint'),
              probeUrl: any(named: 'probeUrl'),
              allowElevation: any(named: 'allowElevation'),
            ),
          );

          GlitchVpnCore.debugCheckLinksJsonProvider = (requestJson) async {
            calls++;
            return stubCheckLinksJson((_, _) => linkVerdictResult())(
              requestJson,
            );
          };
          Result<void, ConnectFailure>? second;
          unawaited(
            service
                .connect(
                  notification: testNotificationTexts,
                  servers: [_server(ServerProtocol.vless)],
                )
                .then((value) => second = value),
          );
          clock.flushMicrotasks();

          expect(second, isA<Ok<void, ConnectFailure>>());
          expect(calls, 2);
        });
      },
    );
  });
}
