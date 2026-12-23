// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/quick_actions.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final english = AppLocale.en.buildSync();
  final provider = subscriptionProvider(2, 'Provider');
  final groups = [
    ServerGroup(
      key: const ProviderGroupKey(2),
      kind: ServerGroupKind.subscription,
      provider: provider,
      members: [
        OwnMember(
          server: savedServer(1, 'Frankfurt', providerId: 2),
          owner: provider,
        ),
      ],
    ),
  ];

  group('what the tile and the shortcut are told', () {
    test('a chosen server is named and the words are the app\'s', () {
      final publication = quickActionsPublication(
        groups: groups,
        home: const HomeState(selection: SelectedServer(1)),
        translations: english,
      );
      expect(publication.hasServer, isTrue);
      expect(publication.serverName, 'Frankfurt');
      expect(publication.words, (
        notConnected: 'Not connected',
        connecting: 'Connecting…',
        disconnecting: 'Disconnecting…',
        noServer: 'No server',
        connect: 'Connect',
        disconnect: 'Disconnect',
      ));
    });

    test('a pool is called Auto, as Home calls it', () {
      final publication = quickActionsPublication(
        groups: groups,
        home: const HomeState(selection: SelectedBalancer(ProviderGroupKey(2))),
        translations: english,
      );
      expect(publication.serverName, english.serverSelection.auto.title);
    });

    test('no saved server is no server', () {
      final publication = quickActionsPublication(
        groups: const [],
        home: const HomeState(),
        translations: english,
      );
      expect(publication.hasServer, isFalse);
    });

    test('a very long name is cut for display', () {
      final long = 'n' * 500;
      final publication = quickActionsPublication(
        groups: [
          ServerGroup(
            key: const ProviderGroupKey(2),
            kind: ServerGroupKind.subscription,
            provider: provider,
            members: [
              OwnMember(
                server: savedServer(1, long, providerId: 2),
                owner: provider,
              ),
            ],
          ),
        ],
        home: const HomeState(selection: SelectedServer(1)),
        translations: english,
      );
      expect(publication.serverName.length, lessThan(long.length));
    });

    test('the payload carries every field Kotlin reads', () {
      final payload = quickActionsPayload(
        quickActionsPublication(
          groups: groups,
          home: const HomeState(selection: SelectedServer(1)),
          translations: english,
        ),
      );
      expect(
        payload.keys,
        unorderedEquals([
          'hasServer',
          'serverName',
          'requiresVpnConsent',
          'connectOverStop',
          'connectWaits',
          'sessionEnding',
          'words',
        ]),
      );
      expect(
        (payload['words']! as Map).keys,
        unorderedEquals([
          'notConnected',
          'connecting',
          'disconnecting',
          'noServer',
          'connect',
          'disconnect',
        ]),
      );
    });
  });

  group('publishing', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    late List<Map<Object?, Object?>> published;

    setUp(() {
      published = [];
      messenger.setMockMethodCallHandler(quickActionsChannel, (call) async {
        expect(call.method, 'publish');
        published.add(call.arguments as Map<Object?, Object?>);
        return null;
      });
    });
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(quickActionsChannel, null);
    });

    ProviderContainer container(
      AsyncValue<List<ServerGroup>> loaded, {
      FakeVpnService? vpn,
    }) {
      return ProviderContainer.test(
        overrides: [
          appDatabaseProvider.overrideWithValue(inMemoryStore()),
          vpnServiceProvider.overrideWithValue(vpn ?? FakeVpnService()),
          serverGroupsProvider().overrideWith((_) => loaded),
          homeControllerProvider.overrideWith(
            () => SelectedHomeController(const SelectedServer(1)),
          ),
          preferencesProvider.overrideWith((_) => Stream.value(preferences())),
        ],
      );
    }

    test('Android sends the choice once the groups have loaded', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final scope = container(AsyncData(groups));
      scope.listen(quickActionsProvider, (_, _) {});
      await scope.read(preferencesProvider.future);
      await pumpEventQueue();
      expect(published, hasLength(1));
      expect(published.single['hasServer'], isTrue);
      expect(published.single['serverName'], 'Frankfurt');
    });

    test('Android receives Switching only once Home shows it', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final vpn = FakeVpnService();
      final app = container(AsyncData(groups), vpn: vpn);
      app.listen(quickActionsProvider, (_, _) {});
      app.read(reportedStatusProvider);
      vpn.emit(VpnStatus.connected);
      await pumpEventQueue();

      final starts = app.read(sessionStartProvider.notifier);
      starts.begin(replaces: true);
      await app.pump();
      expect(app.read(connectionPhaseProvider), ConnectionPhase.switching);
      expect(app.read(statusPhaseProvider), ConnectionPhase.connected);
      expect(published.last['switching'], isNull);
      await Future<void>.delayed(
        switchQuiet + const Duration(milliseconds: 30),
      );
      await app.pump();
      expect(app.read(statusPhaseProvider), ConnectionPhase.switching);
      expect(published.last['switching'], english.home.status.switching);

      starts.stop(reported: VpnStatus.connected);
      await app.pump();
      expect(published.last['switching'], isNull);
      expect(published.last['connectOverStop'], isFalse);
      expect(published.last['sessionEnding'], isTrue);
    });

    test('nothing goes while the groups are loading', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      container(const AsyncLoading()).read(quickActionsProvider);
      await Future<void>.delayed(Duration.zero);
      expect(published, isEmpty);
    });

    test('another platform sends nothing', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      container(AsyncData(groups)).read(quickActionsProvider);
      await Future<void>.delayed(Duration.zero);
      expect(published, isEmpty);
    });

    test('proxy mode tells Android to skip VPN consent', () {
      final publication = quickActionsPublication(
        groups: groups,
        home: const HomeState(selection: SelectedServer(1)),
        translations: english,
        mode: ConnectionMode.proxy,
      );
      expect(quickActionsPayload(publication)['requiresVpnConsent'], isFalse);
    });
  });

  group('connect requests', () {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var launchAsksToConnect = false;

    setUp(() {
      launchAsksToConnect = false;
      messenger.setMockMethodCallHandler(quickActionsChannel, (call) async {
        expect(call.method, 'takeLaunchConnect');
        return launchAsksToConnect;
      });
    });
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(quickActionsChannel, null);
    });

    /// The requests the provider hands over, once the launch has been read.
    Future<List<int>> requestsAfterLaunch() async {
      final container = ProviderContainer.test();
      final requests = <int>[];
      container.listen(
        quickConnectRequestsProvider,
        (_, next) => next.whenData(requests.add),
      );
      await Future<void>.delayed(Duration.zero);
      return requests;
    }

    Future<void> hostConnects() => messenger.handlePlatformMessage(
      quickActionsChannel.name,
      quickActionsChannel.codec.encodeMethodCall(const MethodCall('connect')),
      (_) {},
    );

    test('a launch that asks to connect reaches the listener', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      launchAsksToConnect = true;
      final requests = await requestsAfterLaunch();
      expect(requests, [1]);
    });

    test('a plain launch asks nothing', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final requests = await requestsAfterLaunch();
      expect(requests, isEmpty);
    });

    test('each press on the running app is a request of its own', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      final requests = await requestsAfterLaunch();
      await hostConnects();
      await Future<void>.delayed(Duration.zero);
      await hostConnects();
      await Future<void>.delayed(Duration.zero);
      expect(requests, [1, 2]);
    });

    test('another platform has no request', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      launchAsksToConnect = true;
      final requests = await requestsAfterLaunch();
      expect(requests, isEmpty);
    });
  });
}
