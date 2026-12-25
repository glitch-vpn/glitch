// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/theme/theme_variant.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/check_addresses.dart';
import 'package:glitch/data/repositories/proxy_settings.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/store_failure.dart';
import 'package:glitch/data/sources/parsed_server.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnSessionMark;
import 'package:glitch/data/vpn/routing_plan.dart';
import 'package:glitch/data/vpn/session_routing.dart';

import '../../support/console.dart';
import '../../support/results.dart';

void main() {
  late AppDatabase db;
  late SettingsRepository repository;

  setUp(() {
    db = AppDatabase.inMemory();
    repository = SettingsRepository(db);
  });

  tearDown(() => db.close());

  test('starts on the dark variant', () async {
    final preferences = await repository.watch().first;

    expect(preferences.themeMode, AppThemeMode.dark);
    expect(preferences.lightPalette, LightPalette.neutral);
    expect(preferences.themeVariant, ThemeVariant.dark);
  });

  test(
    'starts with the first run open and no permission screen shown',
    () async {
      final preferences = await repository.read();

      expect(preferences.firstRunDone, isFalse);
      expect(preferences.notificationRationaleShownCount, 0);
      expect(preferences.notificationRationaleDeclined, isFalse);
    },
  );

  test('remembers the first run is done and the refusal', () async {
    await repository.markFirstRunDone();
    await repository.declineNotificationRationale();

    final preferences = await repository.read();

    expect(preferences.firstRunDone, isTrue);
    expect(preferences.notificationRationaleDeclined, isTrue);
  });

  test('counts each time the notifications rationale is shown', () async {
    await repository.countNotificationRationaleShown();
    await repository.countNotificationRationaleShown();

    expect((await repository.read()).notificationRationaleShownCount, 2);
  });

  test('returns the current preferences in one shot', () async {
    await repository.setThemeMode(AppThemeMode.light);

    final preferences = await repository.read();

    expect(preferences.themeMode, AppThemeMode.light);
    expect(preferences.lightPalette, LightPalette.neutral);
  });

  test('updates download directly, on any network, until chosen', () async {
    final preferences = await repository.read();

    expect(preferences.updateRoute, UpdateRouteChoice.directly);
    expect(preferences.updateProxy, isNull);
    expect(preferences.backgroundWifiOnly, isFalse);
  });

  test('a proxy address stays stored while updates go direct again', () async {
    await repository.setUpdateRoute(
      UpdateRouteChoice.proxy,
      proxy: 'socks5://127.0.0.1:1080',
    );
    await repository.setUpdateRoute(UpdateRouteChoice.directly);

    final preferences = await repository.read();
    expect(preferences.updateRoute, UpdateRouteChoice.directly);
    expect(preferences.updateProxy, 'socks5://127.0.0.1:1080');
  });

  test('the background network choice is stored', () async {
    await repository.setBackgroundWifiOnly(true);

    expect((await repository.read()).backgroundWifiOnly, isTrue);
  });

  group('the autostart switches', () {
    test('Start automatically turns Connect on launch on', () async {
      await repository.setStartWithSystem(true);

      final preferences = await repository.read();
      expect(preferences.startWithSystem, isTrue);
      expect(preferences.connectOnLaunch, isTrue);
    });

    test('turning Start automatically off keeps Connect on launch', () async {
      await repository.setStartWithSystem(true);
      await repository.setStartWithSystem(false);

      expect((await repository.read()).connectOnLaunch, isTrue);
    });

    test('Connect on launch off turns Start automatically off', () async {
      await repository.setStartWithSystem(true);
      await repository.setConnectOnLaunch(false);

      final preferences = await repository.read();
      expect(preferences.startWithSystem, isFalse);
      expect(preferences.connectOnLaunch, isFalse);
    });

    test('Connect on launch on leaves Start automatically alone', () async {
      await repository.setConnectOnLaunch(true);

      expect((await repository.read()).startWithSystem, isFalse);
    });
  });

  group('the probe address', () {
    test('is the default until chosen', () async {
      final preferences = await repository.read();

      expect(preferences.probeAddress, isNull);
      expect(preferences.effectiveProbeAddress, defaultProbeAddress);
    });

    test('is stored trimmed', () async {
      await repository.setProbeAddress(' https://a.example.com/204 ');

      final preferences = await repository.read();
      expect(preferences.probeAddress, 'https://a.example.com/204');
      expect(preferences.effectiveProbeAddress, 'https://a.example.com/204');
    });

    test('null and a blank one return it to the default', () async {
      await repository.setProbeAddress('https://a.example.com/204');
      await repository.setProbeAddress(null);
      expect(
        (await repository.read()).effectiveProbeAddress,
        defaultProbeAddress,
      );

      await repository.setProbeAddress('https://a.example.com/204');
      await repository.setProbeAddress('  ');
      expect(
        (await repository.read()).effectiveProbeAddress,
        defaultProbeAddress,
      );
    });

    test('an address the diagnostics refuse is refused', () async {
      await repository.setProbeAddress('https://a.example.com/204');

      expect(
        () => repository.setProbeAddress('http://192.168.1.1/'),
        throwsArgumentError,
      );
      expect(
        () => repository.setProbeAddress('ftp://a.example.com/'),
        throwsArgumentError,
      );
      expect(
        (await repository.read()).probeAddress,
        'https://a.example.com/204',
      );
    });

    test('is kept apart from the diagnostics list', () async {
      await repository.setProbeAddress('https://a.example.com/204');

      expect((await repository.read()).checkAddresses, defaultCheckAddresses);
    });
  });

  group('the check addresses', () {
    test('are the defaults until chosen', () async {
      expect((await repository.read()).checkAddresses, defaultCheckAddresses);
    });

    test('are stored in the order given', () async {
      await repository.setCheckAddresses([
        'https://b.example.com/',
        'https://a.example.com/',
      ]);

      expect((await repository.read()).checkAddresses, [
        'https://b.example.com/',
        'https://a.example.com/',
      ]);
    });

    test('can be an empty list', () async {
      await repository.setCheckAddresses([]);

      expect((await repository.read()).checkAddresses, isEmpty);
    });

    test('null returns them to the defaults', () async {
      await repository.setCheckAddresses(['https://a.example.com/']);
      await repository.setCheckAddresses(null);

      expect((await repository.read()).checkAddresses, defaultCheckAddresses);
    });

    test(
      'an address the user could not type is refused and nothing changes',
      () async {
        await repository.setCheckAddresses(['https://a.example.com/']);

        expect(
          () => repository.setCheckAddresses(['http://192.168.1.1/']),
          throwsArgumentError,
        );
        expect((await repository.read()).checkAddresses, [
          'https://a.example.com/',
        ]);
      },
    );
  });

  test('switching to light keeps the chosen palette', () async {
    await repository.setLightPalette(LightPalette.cyan);
    await repository.setThemeMode(AppThemeMode.light);

    final preferences = await repository.watch().first;

    expect(preferences.themeVariant, ThemeVariant.lightCyan);
  });

  test('a palette chosen while dark applies on the next switch', () async {
    await repository.setLightPalette(LightPalette.rose);

    expect((await repository.watch().first).themeVariant, ThemeVariant.dark);

    await repository.setThemeMode(AppThemeMode.light);

    expect(
      (await repository.watch().first).themeVariant,
      ThemeVariant.lightRose,
    );
  });

  test('interface scale is clamped to a usable range', () async {
    await repository.setInterfaceScale(9);
    expect(
      (await repository.watch().first).interfaceScale,
      SettingsRepository.maximumScale,
    );

    await repository.setInterfaceScale(0.1);
    expect(
      (await repository.watch().first).interfaceScale,
      SettingsRepository.minimumScale,
    );
  });

  test(
    'Reduce motion is unset until chosen, then keeps either answer',
    () async {
      expect((await repository.watch().first).reduceMotion, isNull);

      await repository.setReduceMotion(true);
      expect((await repository.watch().first).reduceMotion, isTrue);

      await repository.setReduceMotion(false);
      expect((await repository.watch().first).reduceMotion, isFalse);
    },
  );

  test(
    'the Home style is Button until chosen, then keeps each choice',
    () async {
      expect((await repository.watch().first).homeStyle, HomeStyle.button);

      for (final style in HomeStyle.values) {
        await repository.setHomeStyle(style);
        expect((await repository.watch().first).homeStyle, style);
      }
    },
  );

  test(
    'the connect look is unset until chosen, then keeps each choice',
    () async {
      expect((await repository.watch().first).connectLook, isNull);

      for (final look in ConnectLookChoice.values) {
        await repository.setConnectLook(look);
        expect((await repository.watch().first).connectLook, look);
      }
    },
  );

  test('changes reach an open watcher', () async {
    final seen = <ThemeVariant>[];
    final subscription = repository.watch().listen(
      (preferences) => seen.add(preferences.themeVariant),
    );
    addTearDown(subscription.cancel);

    await pumpEventQueue();
    await repository.setThemeMode(AppThemeMode.light);
    await pumpEventQueue();

    expect(seen, [ThemeVariant.dark, ThemeVariant.lightNeutral]);
  });

  group('selection', () {
    late int providerId;
    late int serverId;

    setUp(() async {
      providerId = (await db.select(db.providers).getSingle()).id;
      serverId = await db
          .into(db.servers)
          .insert(
            ServersCompanion.insert(
              providerId: providerId,
              rawLink: 'vless://uuid@a.example.com:443',
              protocol: ServerProtocol.vless,
              name: 'A',
              host: 'a.example.com',
              port: 443,
              addedAt: DateTime.utc(2026, 8, 2),
            ),
          );
    });

    test('starts empty', () async {
      expect(await repository.readSelection(), isNull);
      expect((await repository.watch().first).selection, isNull);
    });

    test('a server round-trips', () async {
      await repository.setSelection(SelectedServer(serverId));

      expect(await repository.readSelection(), SelectedServer(serverId));
      expect(
        (await repository.watch().first).selection,
        SelectedServer(serverId),
      );
    });

    test('a balancer round-trips', () async {
      await repository.setSelection(SelectedBalancer.ofProvider(providerId));

      expect(
        await repository.readSelection(),
        SelectedBalancer.ofProvider(providerId),
      );
    });

    test('auto across providers round-trips and drops the others', () async {
      await repository.setSelection(SelectedBalancer.ofProvider(providerId));
      await repository.setSelection(const SelectedAllProviders());

      expect(await repository.readSelection(), const SelectedAllProviders());
      final row = await db.select(db.appSettings).getSingle();
      expect(row.selectedBalancerProviderId, isNull);
      expect(row.selectedServerId, isNull);

      await repository.setSelection(SelectedServer(serverId));

      expect(await repository.readSelection(), SelectedServer(serverId));
      expect(
        (await db.select(db.appSettings).getSingle()).selectedAllProviders,
        isFalse,
      );
    });

    test('the balancer strategy is kept apart from the selection', () async {
      await repository.setXrayBalancerStrategy('random');
      await repository.setMihomoBalancerStrategy('fallback');
      await repository.setSelection(const SelectedAllProviders());
      await repository.setSelection(null);

      expect((await repository.read()).xrayBalancerStrategy, 'random');
      expect((await repository.read()).mihomoBalancerStrategy, 'fallback');

      await repository.setXrayBalancerStrategy(null);
      await repository.setMihomoBalancerStrategy(null);

      expect((await repository.read()).xrayBalancerStrategy, isNull);
      expect((await repository.read()).mihomoBalancerStrategy, isNull);
    });

    test('choosing one drops the other', () async {
      await repository.setSelection(SelectedServer(serverId));
      await repository.setSelection(SelectedBalancer.ofProvider(providerId));

      final row = await db.select(db.appSettings).getSingle();
      expect(row.selectedServerId, isNull);
      expect(row.selectedBalancerProviderId, providerId);

      await repository.setSelection(SelectedServer(serverId));

      final back = await db.select(db.appSettings).getSingle();
      expect(back.selectedServerId, serverId);
      expect(back.selectedBalancerProviderId, isNull);
    });

    test('clearing writes nothing selected', () async {
      await repository.setSelection(SelectedBalancer.ofProvider(providerId));
      await repository.setSelection(null);

      expect(await repository.readSelection(), isNull);
    });
  });

  group('the proxy modes', () {
    test('start on the tunnel, the default port and no login', () async {
      final preferences = await repository.read();

      expect(preferences.connectionMode, ConnectionMode.vpn);
      expect(preferences.proxy, const ProxySettings());
      expect(preferences.proxy.port, 10808);
      expect(preferences.proxy.auth, isTrue);
      expect(preferences.proxy.credentials, isNull);
    });

    test('choosing the tunnel mints nothing', () async {
      await repository.setConnectionMode(ConnectionMode.vpn);

      expect((await repository.read()).proxy.credentials, isNull);
    });

    test(
      'the first choice of a proxy mode mints a login and a password',
      () async {
        await repository.setConnectionMode(ConnectionMode.proxy);

        final preferences = await repository.read();
        final credentials = preferences.proxy.credentials!;
        expect(preferences.connectionMode, ConnectionMode.proxy);
        expect(isValidProxyCredential(credentials.login), isTrue);
        expect(isValidProxyCredential(credentials.password), isTrue);
      },
    );

    test(
      'later choices keep what was minted, and so does going back',
      () async {
        await repository.setConnectionMode(ConnectionMode.systemProxy);
        final minted = (await repository.read()).proxy.credentials;

        await repository.setConnectionMode(ConnectionMode.vpn);
        await repository.setConnectionMode(ConnectionMode.proxy);

        final preferences = await repository.read();
        expect(preferences.proxy.credentials, minted);
        expect(preferences.connectionMode, ConnectionMode.proxy);
      },
    );

    test('a blank pair is minted again', () async {
      await db
          .update(db.appSettings)
          .write(
            const AppSettingsCompanion(
              proxyLogin: Value('   '),
              proxyPassword: Value('   '),
            ),
          );

      await repository.setConnectionMode(ConnectionMode.proxy);

      final credentials = (await repository.read()).proxy.credentials!;
      expect(credentials.login.trim(), isNotEmpty);
      expect(credentials.login, isNot('   '));
    });

    test('ensuring a login stores one, and a second call keeps it', () async {
      final first = valueOf(await repository.ensureProxyCredentials());
      final second = valueOf(await repository.ensureProxyCredentials());

      expect(second.credentials, first.credentials);
      expect((await repository.read()).proxy.credentials, first.credentials);
    });

    test('a system proxy stored off Windows is read as a proxy', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await repository.setConnectionMode(ConnectionMode.systemProxy);

      final preferences = await repository.read();
      expect(preferences.connectionMode, ConnectionMode.proxy);
      expect(preferences.sessionProxy?.mode, ConnectionMode.proxy);
    });

    test('a television reads the VPN whatever mode is stored', () async {
      for (final stored in ConnectionMode.values) {
        await repository.setConnectionMode(stored);

        final television = SettingsRepository(db, television: true);
        final preferences = await television.read();
        expect(preferences.connectionMode, ConnectionMode.vpn);
        expect(preferences.sessionProxy, isNull);
        expect(
          (await television.watch().first).connectionMode,
          ConnectionMode.vpn,
        );
      }
    });

    test('Windows reads a stored system proxy as a system proxy', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      await repository.setConnectionMode(ConnectionMode.systemProxy);

      expect(
        (await repository.read()).connectionMode,
        ConnectionMode.systemProxy,
      );
    });

    test('mint again when only one half is stored', () async {
      await db
          .update(db.appSettings)
          .write(const AppSettingsCompanion(proxyLogin: Value('lonely')));

      await repository.setConnectionMode(ConnectionMode.proxy);

      final credentials = (await repository.read()).proxy.credentials!;
      expect(credentials.login, isNot('lonely'));
    });

    test('keep the port and whether a login is asked for', () async {
      await repository.setProxyPort(2080);
      await repository.setProxyAuth(false);

      final proxy = (await repository.read()).proxy;
      expect(proxy.port, 2080);
      expect(proxy.auth, isFalse);
    });

    test('refuse a port outside 1024 to 65535 and keep the old one', () async {
      for (final port in [0, 80, 1023, 65536, -5]) {
        expect(() => repository.setProxyPort(port), throwsArgumentError);
      }
      await repository.setProxyPort(1024);
      await repository.setProxyPort(65535);

      expect((await repository.read()).proxy.port, 65535);
    });

    test('store the login and the password trimmed, together', () async {
      await repository.setProxyCredentials(
        login: '  alice ',
        password: ' s3cret\t',
      );

      expect(
        (await repository.read()).proxy.credentials,
        const ProxyCredentials(login: 'alice', password: 's3cret'),
      );
    });

    test('store one half beside the other', () async {
      await repository.setProxyCredentials(login: 'alice', password: 's3cret');
      await repository.setProxyCredentials(login: 'bob');
      await repository.setProxyCredentials(password: 'other');

      expect(
        (await repository.read()).proxy.credentials,
        const ProxyCredentials(login: 'bob', password: 'other'),
      );
    });

    test('mint the half that is not stored', () async {
      await repository.setProxyCredentials(login: 'alice');

      final credentials = (await repository.read()).proxy.credentials;
      expect(credentials?.login, 'alice');
      expect(credentials?.password, isNotEmpty);
    });

    test('refuse a login or a password that is empty or has a space', () async {
      await repository.setProxyCredentials(login: 'alice', password: 's3cret');

      for (final (login, password) in [
        ('', 's3cret'),
        ('alice', ''),
        ('   ', 's3cret'),
        ('alice', '   '),
        ('al ice', 's3cret'),
        ('alice', 's3 cret'),
        ('ali:ce', 's3cret'),
        ('alice', 'pa:ss'),
        ('alice', 'a&b'),
        ('alice', 'päss'),
      ]) {
        expect(
          () =>
              repository.setProxyCredentials(login: login, password: password),
          throwsArgumentError,
          reason: '$login / $password',
        );
      }

      expect(
        (await repository.read()).proxy.credentials,
        const ProxyCredentials(login: 'alice', password: 's3cret'),
      );
    });

    test('a refusal names no value', () async {
      expect(
        () => repository.setProxyCredentials(login: 'alice', password: 'a b'),
        throwsA(
          isA<ArgumentError>().having(
            (error) => '$error',
            'message',
            isNot(contains('a b')),
          ),
        ),
      );
    });
  });

  group('the running session proxy', () {
    const session = SessionProxy(mode: ConnectionMode.proxy, port: 10808);

    test('starts with no record', () async {
      expect(await repository.readConnectedProxy(), isNull);
    });

    test('is stored with the servers', () async {
      await repository.setConnectedServerIds([4], proxy: session);

      expect(await repository.readConnectedServerIds(), [4]);
      expect(await repository.readConnectedProxy(), session);
    });

    test('a tunnel written after a proxy session leaves none behind', () async {
      await repository.setConnectedServerIds([4], proxy: session);

      await repository.setConnectedServerIds([5]);

      expect(await repository.readConnectedServerIds(), [5]);
      expect(await repository.readConnectedProxy(), isNull);
    });

    test('clears with the servers', () async {
      await repository.setConnectedServerIds([4], proxy: session);

      await repository.setConnectedServerIds(null);

      expect(await repository.readConnectedServerIds(), isNull);
      expect(await repository.readConnectedProxy(), isNull);
    });

    test('a proxy handed in with no servers is not stored', () async {
      await repository.setConnectedServerIds(null, proxy: session);

      expect(await repository.readConnectedProxy(), isNull);
    });
  });

  group('the servers the connect handed over', () {
    test('start with no record', () async {
      expect(await repository.readConnectedServerIds(), isNull);
    });

    test('keep their order', () async {
      await repository.setConnectedServerIds([7, 3, 9]);

      expect(await repository.readConnectedServerIds(), [7, 3, 9]);
    });

    test('keep the running choice with the pool', () async {
      for (final choice in [
        const SelectedServer(7),
        const SelectedServer(7, pickedFrom: GroupKey.favourites),
        SelectedBalancer.ofProvider(1),
        const SelectedBalancer(GroupKey.favourites),
        const SelectedAllProviders(),
      ]) {
        await repository.setConnectedServerIds([7], selection: choice);

        expect((await repository.readConnectedSession())?.selection, choice);
      }
    });

    test('keep what the session took of the routing, and its mark', () async {
      const routing = SessionRouting(scope: ProviderServers(3), digest: 'took');

      const mark = VpnSessionMark('core:1');
      await repository.setConnectedServerIds([7], routing: routing, mark: mark);

      final session = await repository.readConnectedSession();
      expect(session?.mark, mark);
      final stored = session?.routing;
      expect(stored?.digest, 'took');
      expect(
        stored?.scope,
        isA<ProviderServers>().having((it) => it.providerId, 'provider', 3),
      );
    });

    test('older records still identify the servers', () async {
      await db
          .update(db.appSettings)
          .write(const AppSettingsCompanion(connectedServerIds: Value('[7]')));

      final single = await repository.readConnectedSession();
      expect(single?.serverIds, [7]);
      expect(single?.selection, const SelectedServer(7));
      expect(single?.routing, isNull);

      await db
          .update(db.appSettings)
          .write(
            const AppSettingsCompanion(connectedServerIds: Value('[7,3]')),
          );

      final pool = await repository.readConnectedSession();
      expect(pool?.serverIds, [7, 3]);
      expect(pool?.selection, isNull);
    });

    test('clear to no record', () async {
      await repository.setConnectedServerIds([7]);

      await repository.setConnectedServerIds(null);

      expect(await repository.readConnectedServerIds(), isNull);
    });

    test(
      'read as no record when what is stored is not a list of ids',
      () async {
        for (final stored in ['not json', '{"a": 1}', '[1, "2"]']) {
          await db
              .update(db.appSettings)
              .write(AppSettingsCompanion(connectedServerIds: Value(stored)));

          expect(
            await repository.readConnectedServerIds(),
            isNull,
            reason: stored,
          );
        }
      },
    );
  });

  group('routing preferences', () {
    test('start on the defaults the design draws', () async {
      final preferences = await repository.watch().first;

      expect(preferences.catchAll, CatchAll.proxyAll);
      expect(preferences.standardDns, StandardDns.automatic);
      expect(preferences.shareHwid, isTrue);
      expect(preferences.disableIpv6, isFalse);
      expect(preferences.disableUdp, isFalse);
    });

    test('each one round-trips', () async {
      await repository.setCatchAll(CatchAll.directAll);
      await repository.setStandardDns(StandardDns.quad9);
      await repository.setShareHwid(false);
      await repository.setDisableIpv6(true);
      await repository.setDisableUdp(true);

      final preferences = await repository.watch().first;

      expect(preferences.catchAll, CatchAll.directAll);
      expect(preferences.standardDns, StandardDns.quad9);
      expect(preferences.shareHwid, isFalse);
      expect(preferences.disableIpv6, isTrue);
      expect(preferences.disableUdp, isTrue);
    });
  });

  group('desktop shell', () {
    test('starts simple', () async {
      expect((await repository.read()).desktopAdvanced, isFalse);
    });

    test('advanced round-trips and reaches an open watcher', () async {
      final seen = repository.watch().map((p) => p.desktopAdvanced);
      final expectation = expectLater(seen, emitsThrough(isTrue));

      await repository.setDesktopAdvanced(true);

      await expectation;
      expect((await repository.read()).desktopAdvanced, isTrue);
    });
  });

  group('hwid', () {
    // Remnawave takes ^[a-zA-Z0-9=-]{10,64}$; a provider's own filter in front of
    // it can refuse a UUID with dashes.
    final hex32 = RegExp(r'^[0-9a-f]{32}$');

    test('is not minted before it is asked for', () async {
      expect((await db.select(db.appSettings).getSingle()).hwid, isNull);
    });

    test('is 32 hex characters', () async {
      expect(await repository.hwid(), matches(hex32));
    });

    test('minting never repeats itself and always answers the format', () {
      final minted = {for (var i = 0; i < 500; i++) mintHwid()};

      expect(minted, hasLength(500));
      expect(minted.every(hex32.hasMatch), isTrue);
    });

    test('the second call answers with the first value', () async {
      final first = await repository.hwid();

      expect(await repository.hwid(), first);
    });

    test('two callers racing on the first launch agree', () async {
      final minted = await Future.wait([repository.hwid(), repository.hwid()]);

      expect(minted.first, minted.last);
      expect((await db.select(db.appSettings).getSingle()).hwid, minted.first);
    });

    test('a later launch reads the stored value rather than minting', () async {
      final first = await repository.hwid();

      expect(await SettingsRepository(db).hwid(), first);
    });

    test('rotating hands back a value nothing has met', () async {
      final first = await repository.hwid();

      final rotated = valueOf(await repository.regenerateHwid());

      expect(rotated, matches(hex32));
      expect(rotated, isNot(first));
      expect((await db.select(db.appSettings).getSingle()).hwid, rotated);
      expect(await repository.hwid(), rotated);
    });

    test('rotating on a first launch mints rather than reading', () async {
      final rotated = valueOf(await repository.regenerateHwid());

      expect(rotated, matches(hex32));
      expect(await repository.hwid(), rotated);
    });
  });

  group('a store that refuses the mint', () {
    silenceDebugPrint();

    setUp(
      () => db.customStatement(
        'CREATE TRIGGER refuse_hwid BEFORE UPDATE OF hwid ON app_settings '
        "BEGIN SELECT RAISE(ABORT, 'no'); END",
      ),
    );

    test('says the write was refused rather than the read', () async {
      await expectLater(repository.hwid(), throwsA(isA<StoreUnwritable>()));

      final failure = failureOf(await repository.regenerateHwid());
      expect(failure, isA<StoreUnavailable>());
      expect((failure as StoreUnavailable).failure, isA<StoreUnwritable>());
    });

    test('leaves a stored identifier readable', () async {
      await db.customStatement('DROP TRIGGER refuse_hwid');
      final first = await repository.hwid();
      await db.customStatement(
        'CREATE TRIGGER refuse_hwid BEFORE UPDATE OF hwid ON app_settings '
        "BEGIN SELECT RAISE(ABORT, 'no'); END",
      );

      expect(await repository.hwid(), first);
    });
  });

  group('a store that refuses a write', () {
    silenceDebugPrint();

    setUp(() => db.customStatement('DROP TABLE app_settings'));

    test('every setter comes back with a typed failure', () async {
      expect(
        await repository.setThemeMode(AppThemeMode.light),
        isA<Err<void, RepositoryFailure>>(),
      );
      expect(
        await repository.setLightPalette(LightPalette.rose),
        isA<Err<void, RepositoryFailure>>(),
      );
      expect(
        await repository.setInterfaceScale(1.2),
        isA<Err<void, RepositoryFailure>>(),
      );
      expect(
        await repository.setSelection(null),
        isA<Err<void, RepositoryFailure>>(),
      );
      expect(
        await repository.setDesktopAdvanced(true),
        isA<Err<void, RepositoryFailure>>(),
      );
    });

    test('the failure names the store rather than the statement', () async {
      final failure = failureOf(
        await repository.setThemeMode(AppThemeMode.light),
      );

      expect(failure, isA<StoreUnavailable>());
      expect('$failure', isNot(contains('app_settings')));
    });

    test('a read of the identifier raises rather than answering', () async {
      await expectLater(repository.hwid(), throwsA(isA<StoreUnreadable>()));
    });
  });
}
