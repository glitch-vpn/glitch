// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/app_container.dart';
import 'package:glitch/app/connect_failure_notice.dart';
import 'package:glitch/app/notification_disconnect.dart';
import 'package:glitch/app/system_start.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart'
    show ConnectionMode, RuleKind, RuleOutcome;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/automatic_start_repository.dart';
import 'package:glitch/data/vpn/autostart_permissions.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/system_proxy_session.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';
import 'package:hand_disconnect/hand_disconnect.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/geo_downloads.dart';
import '../support/provider_container.dart';
import '../support/results.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'connects by reason, the switches, and what the process already holds',
    () {
      for (final reason in VpnSystemStart.values) {
        for (final connectOnLaunch in [false, true]) {
          for (final hasServer in [false, true]) {
            for (final tunnelAlreadyUp in [false, true]) {
              for (final disconnectedByHand in [false, true]) {
                final connects =
                    automaticDecline(
                      systemStart: reason,
                      connectOnLaunch: connectOnLaunch,
                      hasServer: hasServer,
                      tunnelAlreadyUp: tunnelAlreadyUp,
                      disconnectedByHand: disconnectedByHand,
                    ) ==
                    null;
                final sticky =
                    reason == VpnSystemStart.alwaysOn ||
                    reason == VpnSystemStart.restart ||
                    reason == VpnSystemStart.quickAction;
                final expected =
                    hasServer &&
                    !tunnelAlreadyUp &&
                    (sticky || (!disconnectedByHand && connectOnLaunch));
                expect(
                  connects,
                  expected,
                  reason:
                      '$reason launch=$connectOnLaunch '
                      'server=$hasServer '
                      'up=$tunnelAlreadyUp hand=$disconnectedByHand',
                );
              }
            }
          }
        }
      }
    },
  );

  test('always-on declines a proxy and lets a VPN through', () {
    for (final mode in [ConnectionMode.proxy, ConnectionMode.systemProxy]) {
      expect(
        automaticDecline(
          systemStart: VpnSystemStart.alwaysOn,
          connectOnLaunch: false,
          hasServer: true,
          tunnelAlreadyUp: false,
          disconnectedByHand: true,
          connectionMode: mode,
        ),
        alwaysOnRequiresTunnelReason,
      );
    }
    expect(
      automaticDecline(
        systemStart: VpnSystemStart.alwaysOn,
        connectOnLaunch: false,
        hasServer: true,
        tunnelAlreadyUp: false,
        disconnectedByHand: true,
        connectionMode: ConnectionMode.vpn,
      ),
      isNull,
    );
  });

  test('a missing VPN consent declines last', () {
    for (final connectOnLaunch in [false, true]) {
      expect(
        automaticDecline(
          systemStart: VpnSystemStart.boot,
          connectOnLaunch: connectOnLaunch,
          hasServer: true,
          tunnelAlreadyUp: false,
          disconnectedByHand: false,
          vpnConsentMissing: true,
        ),
        connectOnLaunch ? 'no VPN consent' : 'Connect on launch is off',
      );
    }
  });

  group('onVpnSystemStart', () {
    late AppDatabase db;
    late FakeVpnService vpn;
    late ProviderContainer container;
    late bool vpnConsent;
    late int consentReads;

    setUp(() {
      vpnConsent = true;
      consentReads = 0;
      db = AppDatabase.inMemory();
      vpn = FakeVpnService();
      container = makeContainer(
        db,
        overrides: [
          vpnServiceProvider.overrideWithValue(vpn),
          systemPermissionReadsProvider.overrideWithValue(
            SystemPermissionReads(
              vpnConsent: () async {
                consentReads++;
                return vpnConsent;
              },
            ),
          ),
        ],
      );
      adoptUiContainer(container);
      addTearDown(() => adoptUiContainer(null));
    });

    Future<void> seedServer() async {
      final added = await container
          .read(configRepositoryProvider)
          .addConfigs(oneServerLink);
      expect(added.added, isNotEmpty);
    }

    Future<int> connectFor(VpnSystemStart reason) async {
      var calls = 0;
      await onVpnSystemStart(
        reason,
        connect: (_) async {
          calls++;
          vpn.emit(VpnStatus.connected);
          return const Ok(null);
        },
      );
      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.disconnected);
      return calls;
    }

    Future<List<String>> recorded() async {
      final starts =
          await container.read(automaticStartRepositoryProvider).watch().first;
      return [for (final start in starts) start.message];
    }

    test('records an always-on proxy decline and starts no engine', () async {
      await seedServer();
      await container
          .read(settingsRepositoryProvider)
          .setConnectionMode(ConnectionMode.proxy);
      expect(await connectFor(VpnSystemStart.alwaysOn), 0);
      expect(await recorded(), [
        'did not connect by itself (always-on): Android always-on requires a VPN tunnel',
      ]);
    });

    test('a background quick action declines a VPN without consent', () async {
      await seedServer();
      vpnConsent = false;
      await onVpnSystemStart(VpnSystemStart.quickAction);

      expect(consentReads, 1);
      expect(vpn.connected, isNull);
      expect(await recorded(), [
        'did not connect by itself (tile or shortcut): no VPN consent',
      ]);
    });

    test('a tile start reports a core that could not initialize', () async {
      await seedServer();
      vpn.unavailable = true;
      adoptUiContainer(null);
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      headlessContainerForTesting =
          () async => makeContainer(
            db,
            overrides: [
              vpnServiceProvider.overrideWithValue(vpn),
              appOnScreenProvider.overrideWithValue(() => false),
              deviceNetworkProvider.overrideWith(
                (_) => throw StateError('No network channel in this engine'),
              ),
            ],
          );
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      final notices = <MethodCall>[];
      messenger.setMockMethodCallHandler(connectFailureChannel, (call) async {
        notices.add(call);
        return null;
      });
      addTearDown(() {
        headlessContainerForTesting = null;
        debugDefaultTargetPlatformOverride = null;
        messenger.setMockMethodCallHandler(connectFailureChannel, null);
      });

      await onVpnSystemStart(VpnSystemStart.quickAction);

      expect(notices.map((call) => call.method), ['show']);
      expect(notices.single.arguments, {
        'title': t.connectFailure.other,
        'text': t.tray.status.failed,
      });
      expect(await recorded(), [
        'did not connect by itself (tile or shortcut): the connect failed: CoreUnavailable',
      ]);
    });

    test(
      'a background quick action starts a proxy without reading consent',
      () async {
        await seedServer();
        await container
            .read(settingsRepositoryProvider)
            .setConnectionMode(ConnectionMode.proxy);
        vpn.reportsSteps = true;
        await onVpnSystemStart(VpnSystemStart.quickAction);

        expect(consentReads, 0);
        expect(vpn.preferences?.connectionMode, ConnectionMode.proxy);
        expect(await recorded(), ['connected by itself: tile or shortcut']);
      },
    );

    test('a start decided for a proxy starts no VPN on a mode that turned '
        'meanwhile', () async {
      await seedServer();
      final settings = container.read(settingsRepositoryProvider);
      await settings.setConnectionMode(ConnectionMode.proxy);
      container.listen(sessionStartProvider, (_, start) {
        if (start == PendingStart.fresh) {
          unawaited(settings.setConnectionMode(ConnectionMode.vpn));
        }
      });
      vpn.reportsSteps = true;
      await onVpnSystemStart(VpnSystemStart.quickAction);

      expect((await settings.read()).connectionMode, ConnectionMode.vpn);
      expect(vpn.connected, isNull);
      expect(await recorded(), [
        'did not connect by itself (tile or shortcut): cancelled',
      ]);
    });

    test(
      'a background quick action starts VPN with an existing grant',
      () async {
        await seedServer();
        vpn.reportsSteps = true;
        await onVpnSystemStart(VpnSystemStart.quickAction);

        expect(consentReads, isPositive);
        expect(vpn.preferences?.connectionMode, ConnectionMode.vpn);
        expect(await recorded(), ['connected by itself: tile or shortcut']);
      },
    );

    // The app is open here: its container is adopted. What stands behind a press
    // is that the files the rules lack are asked for once the session is up.
    for (final (start, isPress) in [
      (VpnSystemStart.quickAction, true),
      (VpnSystemStart.alwaysOn, false),
      (VpnSystemStart.restart, false),
    ]) {
      test('${start.name} with the app open asks for '
          '${isPress ? 'the' : 'no'} missing geo file', () async {
        final files = SessionGeoFiles(db);
        final open = makeContainer(
          db,
          overrides: [
            ...files.dataOverrides,
            vpnServiceProvider.overrideWithValue(vpn),
            systemPermissionReadsProvider.overrideWithValue(
              SystemPermissionReads(vpnConsent: () async => true),
            ),
          ],
        );
        adoptUiContainer(open);
        await seedServer();
        await typeGeoAddresses(files.rules);
        valueOf(
          await files.rules.addRule(
            groupId: await files.rules.defaultGroupId(),
            kind: RuleKind.geosite,
            value: 'category-ads-all',
            outcome: RuleOutcome.reject,
          ),
        );
        vpn.reportsSteps = true;

        await onVpnSystemStart(start);
        await pumpEventQueue();

        expect(vpn.connected, isNotNull);
        expect(files.asked, isPress ? [typedGeositeUrl] : isEmpty);
      });
    }

    test(
      'connects always-on when a server is saved and the tunnel is down',
      () async {
        await seedServer();

        expect(await connectFor(VpnSystemStart.alwaysOn), 1);
        expect(await recorded(), ['connected by itself: always-on']);
      },
    );

    test('declines when no server is saved', () async {
      expect(await connectFor(VpnSystemStart.restart), 0);
      expect(await recorded(), [
        'did not connect by itself (service restart): no server',
      ]);
    });

    test('names no server ahead of a tunnel already up', () async {
      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);

      expect(await connectFor(VpnSystemStart.alwaysOn), 0);
      expect(await recorded(), [
        'did not connect by itself (always-on): no server',
      ]);
    });

    test('declines over a tunnel that is already up', () async {
      await seedServer();
      vpn.reportedStatus = VpnStatusUpdate.now(VpnStatus.connected);

      expect(await connectFor(VpnSystemStart.alwaysOn), 0);
      expect(await recorded(), [
        'did not connect by itself (always-on): a tunnel already up',
      ]);
    });

    test('a boot does not connect when Connect on launch is off', () async {
      await seedServer();
      final serverId = (await db.select(db.servers).get()).single.id;
      final active = container.read(activeConnectionProvider);
      await active.restored;
      await active.started([serverId]);

      final rebooted =
          FakeVpnService()
            ..reportedStatus = VpnStatusUpdate.now(VpnStatus.disconnected);
      adoptUiContainer(
        makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(rebooted)],
        ),
      );

      expect(await connectFor(VpnSystemStart.boot), 0);
      expect(await connectFor(VpnSystemStart.update), 0);
      expect(await recorded(), [
        'did not connect by itself (boot): Connect on launch is off',
        'did not connect by itself (app update): Connect on launch is off',
      ]);
    });

    test('connects a boot when Connect on launch is on', () async {
      await seedServer();
      await container.read(settingsRepositoryProvider).setConnectOnLaunch(true);

      expect(await connectFor(VpnSystemStart.boot), 1);
      expect(await recorded(), ['connected by itself: boot']);
    });

    test(
      'a tile start leaves behind what the session before had kept',
      () async {
        await seedServer();
        final [kept] = await db.select(db.servers).get();
        await db
            .into(db.servers)
            .insert(
              kept
                  .toCompanion(true)
                  .copyWith(
                    id: const Value.absent(),
                    rawLink: const Value('vless://u@left.example.com:443#Left'),
                    pendingRemoval: const Value(true),
                  ),
            );
        List<int>? atConnect;

        await onVpnSystemStart(
          VpnSystemStart.quickAction,
          connect: (_) async {
            atConnect = [
              for (final row in await db.select(db.servers).get()) row.id,
            ];
            vpn.emit(VpnStatus.connected);
            return const Ok(null);
          },
        );

        expect(atConnect, [kept.id]);
      },
    );

    test('connects an update when Connect on launch is on', () async {
      await seedServer();
      await container.read(settingsRepositoryProvider).setConnectOnLaunch(true);

      expect(await connectFor(VpnSystemStart.update), 1);
      expect(await recorded(), ['connected by itself: app update']);
    });

    test(
      'a boot does not connect after the user disconnected in this process',
      () async {
        await seedServer();
        await container
            .read(settingsRepositoryProvider)
            .setConnectOnLaunch(true);
        final active = container.read(activeConnectionProvider);
        await active.restored;
        active.stoppedByUser();

        expect(await connectFor(VpnSystemStart.boot), 0);
        expect(active.disconnectedByHand, isTrue);
        expect(await recorded(), [
          'did not connect by itself (boot): disconnected by hand',
        ]);
      },
    );

    test(
      'always-on still connects after the user disconnected in this process',
      () async {
        await seedServer();
        final active = container.read(activeConnectionProvider);
        await active.restored;
        active.stoppedByUser();

        expect(await connectFor(VpnSystemStart.alwaysOn), 1);
        expect(await recorded(), ['connected by itself: always-on']);
      },
    );

    test('Start automatically does not change the decision', () async {
      await seedServer();
      final settings = container.read(settingsRepositoryProvider);
      await settings.setConnectOnLaunch(true);

      await settings.setStartWithSystem(false);
      expect(await connectFor(VpnSystemStart.boot), 1);

      await settings.setStartWithSystem(true);
      expect(await connectFor(VpnSystemStart.update), 1);
    });

    test('a sticky restart connects with both switches off', () async {
      await seedServer();

      expect(await connectFor(VpnSystemStart.restart), 1);
      expect(await recorded(), ['connected by itself: service restart']);
    });

    test(
      'a boot waits for disconnected by hand when the core does not start',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(handDisconnectChannel, (call) async {
              if (call.method != 'read') return null;
              await Future<void>.delayed(const Duration(milliseconds: 300));
              return true;
            });
        vpn.unavailable = true;
        await seedServer();
        await container
            .read(settingsRepositoryProvider)
            .setConnectOnLaunch(true);

        expect(await connectFor(VpnSystemStart.boot), 0);
        expect(await recorded(), [
          'did not connect by itself (boot): disconnected by hand',
        ]);
      },
    );

    test('a boot names the core that did not start, not the consent', () async {
      vpn.unavailable = true;
      vpnConsent = false;
      await seedServer();
      await container.read(settingsRepositoryProvider).setConnectOnLaunch(true);

      expect(await connectFor(VpnSystemStart.boot), 0);
      expect(await recorded(), [
        'did not connect by itself (boot): the connect failed: CoreUnavailable',
      ]);
    });

    test('declines when the core does not start', () async {
      vpn.unavailable = true;
      await seedServer();

      expect(await connectFor(VpnSystemStart.alwaysOn), 0);
      expect(await recorded(), [
        'did not connect by itself (always-on): the connect failed: CoreUnavailable',
      ]);
    });

    test('a start cancelled while connecting is not a connection', () async {
      await seedServer();

      var calls = 0;
      await onVpnSystemStart(
        VpnSystemStart.alwaysOn,
        connect: (_) async {
          calls++;
          vpn.emit(VpnStatus.connecting);
          Future<void>.delayed(Duration.zero, () {
            vpn.emit(VpnStatus.disconnected);
            vpn.emit(VpnStatus.connecting);
            vpn.emit(VpnStatus.connected);
          });
          return const Ok(null);
        },
      );

      expect(calls, 1);
      expect(await recorded(), [
        'did not connect by itself (always-on): cancelled',
      ]);
    });

    test(
      'a start the core accepted and then refused names the refusal',
      () async {
        await seedServer();

        await onVpnSystemStart(
          VpnSystemStart.alwaysOn,
          connect: (_) async {
            vpn.emit(VpnStatus.connecting);
            Future<void>.delayed(Duration.zero, () {
              vpn.emit(
                VpnStatus.error,
                reason: 'Failed to start: vless://example.invalid',
              );
            });
            return const Ok(null);
          },
        );

        expect(await recorded(), [
          'did not connect by itself (always-on): the connect failed: startFailed',
        ]);
      },
    );

    test('a tunnel lost before the start connected is no lost session', () async {
      await seedServer();

      await onVpnSystemStart(
        VpnSystemStart.restart,
        connect: (_) async {
          vpn.emit(VpnStatus.connecting);
          vpn.emit(VpnStatus.error, reason: lostTunnelReason);
          return const Ok(null);
        },
      );

      expect(await recorded(), [
        'did not connect by itself (service restart): the connect failed: other',
      ]);
    });

    test('a session Windows was not pointed at says so', () async {
      await seedServer();

      await onVpnSystemStart(
        VpnSystemStart.restart,
        connect: (_) async {
          vpn.emit(VpnStatus.connecting);
          vpn.emit(VpnStatus.error, reason: systemProxyRefusedReason);
          return const Ok(null);
        },
      );

      expect(await recorded(), [
        'did not connect by itself (service restart): '
            'the connect failed: system proxy refused',
      ]);
    });

    test('records a failed connect by its kind', () async {
      await seedServer();

      var calls = 0;
      await onVpnSystemStart(
        VpnSystemStart.restart,
        connect: (_) async {
          calls++;
          return const Err(VpnPermissionDenied());
        },
      );

      expect(calls, 1);
      expect(await recorded(), [
        'did not connect by itself (service restart): '
            'the connect failed: VpnPermissionDenied',
      ]);
    });

    test('records a start the person cancelled as no failure', () async {
      await seedServer();

      await onVpnSystemStart(
        VpnSystemStart.quickAction,
        connect: (_) async => const Err(StartCancelled()),
      );

      expect(await recorded(), [
        'did not connect by itself (tile or shortcut): cancelled',
      ]);
    });
  });

  test('a system start with no interface writes its record', () async {
    final db = AppDatabase.inMemory();
    addTearDown(db.close);
    final vpn = FakeVpnService();
    adoptUiContainer(null);
    headlessContainerForTesting =
        () async => ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            appVersionProvider.overrideWithValue('0.0.0-test'),
            vpnServiceProvider.overrideWithValue(vpn),
          ],
        );
    addTearDown(() {
      headlessContainerForTesting = null;
      adoptUiContainer(null);
    });

    await onVpnSystemStart(VpnSystemStart.restart);

    final starts = await AutomaticStartRepository(db).watch().first;
    expect(
      [for (final start in starts) start.message],
      ['did not connect by itself (service restart): no server'],
    );
  });

  test('a Disconnect during a headless start is written beside it', () async {
    final folder = Directory.systemTemp.createTempSync('glitch_start_stop');
    addTearDown(() => folder.deleteSync(recursive: true));
    final file = File('${folder.path}${Platform.pathSeparator}glitch.db');
    // As on the device, every container opens a connection of its own. One that
    // meets the other's transaction is refused at once here, not after 5 s.
    AppDatabase open() => AppDatabase(
      NativeDatabase(
        file,
        setup: (database) => database.execute('PRAGMA busy_timeout = 0'),
      ),
    );
    final vpn = FakeVpnService();
    final seedDb = open();
    final seed = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(seedDb),
        appVersionProvider.overrideWithValue('0.0.0-test'),
        vpnServiceProvider.overrideWithValue(vpn),
      ],
    );
    await seed.read(configRepositoryProvider).addConfigs(oneServerLink);
    seed.dispose();
    await seedDb.close();

    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var disconnectedByHand = false;
    messenger.setMockMethodCallHandler(handDisconnectChannel, (call) async {
      if (call.method == 'write') disconnectedByHand = call.arguments == true;
      return null;
    });
    adoptUiContainer(null);
    headlessContainerForTesting =
        () async => ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWith((ref) {
              final db = open();
              ref.onDispose(db.close);
              return db;
            }),
            appVersionProvider.overrideWithValue('0.0.0-test'),
            vpnServiceProvider.overrideWithValue(vpn),
            systemPermissionReadsProvider.overrideWithValue(
              SystemPermissionReads(vpnConsent: () async => true),
            ),
          ],
        );
    addTearDown(() {
      headlessContainerForTesting = null;
      messenger.setMockMethodCallHandler(handDisconnectChannel, null);
    });
    final refusedWrites = <String>[];
    final print = debugPrint;
    debugPrint = (message, {wrapWidth}) {
      if (message?.contains('local store unavailable') ?? false) {
        refusedWrites.add(message!.split('\n').first);
      }
    };
    addTearDown(() => debugPrint = print);

    final start = onVpnSystemStart(VpnSystemStart.quickAction);
    while (vpn.status.status != VpnStatus.connecting) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    vpn
      ..emit(VpnStatus.connecting)
      ..reportsSteps = true;
    await onNotificationDisconnect(VpnDisconnectSource.notification);
    await start;

    expect(refusedWrites, isEmpty);
    expect(disconnectedByHand, isTrue);
    final db = open();
    addTearDown(db.close);
    final settings = await db.select(db.appSettings).getSingle();
    expect(settings.connectedServerIds, isNull);
    final starts = await AutomaticStartRepository(db).watch().first;
    expect(
      [for (final start in starts) start.message],
      ['did not connect by itself (tile or shortcut): cancelled'],
    );
  });

  for (final start in [
    VpnSystemStart.boot,
    VpnSystemStart.update,
    VpnSystemStart.quickAction,
  ]) {
    test(
      'a headless ${start.name} starts with the proxy notification',
      () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        final vpn = FakeVpnService()..reportsSteps = true;
        final seed = makeContainer(
          db,
          overrides: [vpnServiceProvider.overrideWithValue(vpn)],
        );
        final settings = SettingsRepository(db);
        await seed.read(configRepositoryProvider).addConfigs(oneServerLink);
        await settings.setConnectionMode(ConnectionMode.proxy);
        await settings.setProxyPort(15808);
        await settings.setConnectOnLaunch(true);
        await settings.setLocaleCode('en');

        adoptUiContainer(null);
        headlessContainerForTesting =
            () async => ProviderContainer(
              overrides: [
                appDatabaseProvider.overrideWithValue(db),
                appVersionProvider.overrideWithValue('0.0.0-test'),
                vpnServiceProvider.overrideWithValue(vpn),
              ],
            );
        addTearDown(() => headlessContainerForTesting = null);

        await onVpnSystemStart(start);

        final words = AppLocale.en.buildSync();
        expect(
          vpn.notification?.title,
          words.notification.proxy(address: '127.0.0.1:15808'),
        );
      },
    );
  }
}
