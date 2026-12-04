// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/background_refresh.dart';
import 'package:glitch_vpn/core/utils/platform_channels.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/net/response_policy.dart';
import 'package:glitch_vpn/data/net/subscription_client.dart';
import 'package:glitch_vpn/data/notices/notice_push_texts.dart';
import 'package:glitch_vpn/data/repositories/notice_repository.dart';
import 'package:glitch_vpn/data/repositories/subscription_repository.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../support/fake_transport.dart';
import '../support/fixtures.dart';
import '../support/results.dart';

class _Texts implements NoticePushTexts {
  @override
  NoticeChannelNames get channelNames => const NoticeChannelNames(
    announcements: 'Announcements',
    subscriptionEnding: 'Ending',
    appUpdates: 'Updates',
  );

  @override
  String get lockScreenTitle => 'Notice';

  @override
  String summary(int count) => '$count notices';

  @override
  ({String title, String body}) of(NoticeItem notice) => (
    title: notice.providerName ?? 'App',
    body: notice.text ?? '',
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the background refresh', () {
    late AppDatabase db;
    late FakeSubscriptionTransport transport;
    late List<MethodCall> calls;
    late int providerId;

    Future<ProviderContainer> start() async {
      final container = await backgroundContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          subscriptionTransportProvider.overrideWithValue(transport),
          noticePushTextsProvider.overrideWithValue(_Texts()),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    setUp(() async {
      PackageInfo.setMockInitialValues(
        appName: 'Glitch VPN',
        packageName: 'io.github.glitchvpn',
        version: '0.0.0-test',
        buildNumber: '1',
        buildSignature: '',
      );
      db = AppDatabase.inMemory();
      addTearDown(db.close);
      providerId =
          valueOf(
            await SubscriptionRepository(
              db,
            ).createSubscription('https://panel.example.com/sub'),
          ).providerId;
      transport = FakeSubscriptionTransport([
        fetchResponse(
          200,
          body: oneServerLink,
          headers: {'announce': 'Maintenance tonight'},
        ),
      ]);
      calls = [];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(noticesChannel, (call) async {
        calls.add(call);
        return switch (call.method) {
          'activeIds' => <int>[],
          'post' => 'posted',
          _ => null,
        };
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(noticesChannel, null),
      );
    });

    test(
      'refreshes and posts through its own container, never the core',
      () async {
        // The container's service throws when read: a run that touched the core
        // fails here instead of resetting a running tunnel in the field.
        final container = await start();

        await runBackgroundRefresh(container);

        expect(transport.calls, hasLength(1));
        final post = calls.singleWhere((call) => call.method == 'post');
        expect((post.arguments as Map)['text'], 'Maintenance tonight');
      },
    );

    test(
      'leaves the subscription alone when the fetch reached no server',
      () async {
        transport = FakeSubscriptionTransport([
          FetchResponse.failed(
            const TransportFailed(TransportFailure.unreachable),
          ),
        ]);
        final container = await start();

        await runBackgroundRefresh(container);

        final row = await SubscriptionRepository(db).read(providerId);
        expect(row!.lastFetchAt, isNull);
        expect(calls.where((call) => call.method == 'post'), isEmpty);
      },
    );
  });
}
