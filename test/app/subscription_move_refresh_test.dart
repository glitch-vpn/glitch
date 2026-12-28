// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/net/retry_holds.dart';
import 'package:glitch/data/net/subscription_client.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../support/copy_button.dart';
import '../support/fake_vpn_service.dart';
import '../support/fixtures.dart';
import '../support/home_harness.dart';
import '../support/pump_screen.dart';
import '../support/results.dart';
import '../support/scripted_server.dart';

// The default widget binding answers even loopback requests with 400.
class _LoopbackBinding extends AutomatedTestWidgetsFlutterBinding {
  @override
  bool get overrideHttpClient => false;
}

void main() {
  _LoopbackBinding();
  setUpAll(loadAppFonts);

  late ScriptedServer server;
  setUp(() async {
    server = await ScriptedServer.secure();
    addTearDown(server.close);
  });

  testWidgets(
    'Update all in the picker moves once per press and leaves the picker open',
    (tester) async {
      final database = inMemoryStore();
      final subscriptions = SubscriptionRepository(database);
      final providerId =
          valueOf(
            await subscriptions.createSubscription(server.url().toString()),
          ).providerId;
      final transport = HttpSubscriptionTransport(version: '1');
      addTearDown(transport.close);
      final labels = AppLocale.en.translations;
      final overrides = homeOverrides(vpn: FakeVpnService(), db: database);
      await pumpHome(
        tester,
        overrides: [
          for (final override in overrides)
            if (override.origin != configGroupsProvider &&
                override.origin != subscriptionsProvider)
              override,
          subscriptionTransportProvider.overrideWithValue(transport),
          retryHoldsProvider.overrideWithValue(RetryHolds()),
        ],
      );
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
        listen: false,
      );
      final scheduler = container.read(refreshSchedulerProvider);

      // Both the sockets and the parser isolate need turns of the real event loop.
      Future<void> waitForUpdate(int count) async {
        for (var attempt = 0; attempt < 200; attempt++) {
          await tester.pump(const Duration(milliseconds: 16));
          if (server.requests.length >= count &&
              scheduler.trying.value.isEmpty) {
            break;
          }
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
        }
        await pumpFrames(tester);
        expect(server.requests, hasLength(count));
        expect(scheduler.trying.value, isEmpty);
      }

      ScriptedResponse servers({String? move}) => ScriptedResponse.text(
        200,
        oneServerLink,
        headers: {
          'profile-title': 'North',
          if (move != null) 'new-url': server.url(move).toString(),
        },
      );
      server.scriptAll([
        servers(),
        servers(move: '/next'),
        servers(move: '/last'),
        ScriptedResponse.empty(304),
        servers(),
      ]);
      unawaited(scheduler.refreshDueNow());
      await waitForUpdate(1);
      await tester.tap(find.byType(SelectServerButton));
      await pumpFrames(tester);
      await tester.tap(findIconButton(labels.serverSelection.updateAll));
      await waitForUpdate(3);
      final moved = (await subscriptions.read(providerId))!;
      expect(moved.url, server.url('/next').toString());
      expect(moved.moveUrl, server.url('/last').toString());
      await tester.tap(findIconButton(labels.serverSelection.updateAll));
      await waitForUpdate(5);
      expect(server.requests.map((request) => request.path), [
        '/sub',
        '/sub',
        '/next',
        '/next',
        '/last',
      ]);
      expect(
        (await subscriptions.read(providerId))!.url,
        server.url('/last').toString(),
      );
      expect(findIconButton(labels.serverSelection.updateAll), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    },
  );
}
