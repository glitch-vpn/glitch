// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/format/units.dart';
import 'package:glitch/core/format/breakable_address.dart';
import 'package:glitch/core/l10n/failure_text.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/subscriptions_footer.dart';
import 'package:glitch/core/ui/traffic_bar.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/features/home/presentation/advanced_home.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/copy_button.dart';
import '../../support/empty_subscription_home.dart'
    show deviceLimit, refused, unreachable;
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/pump_screen.dart';
import '../../support/seed_servers.dart';

final _labels = AppLocale.en.translations;

Finder get _copyButton => findIconButton(_labels.accessibility.copy);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a saved group quotes the refusal beside its servers', (
    tester,
  ) async {
    final store = await storeWithGroups(remoteNames: ['Alpha']);
    final providerId = store.groups.last.provider.id;
    const words = 'Renew **plan**\nat [our site](https://pay.example/plan)';
    await pumpAdvancedHome(
      tester,
      db: store.db,
      groups: store.groups,
      subscriptions: {
        providerId: subscriptionWithProvider(
          providerId: providerId,
          state: SubscriptionState.rejected,
          refusalText: words,
        ),
      },
    );
    expect(find.text(_labels.subscription.updateRejected), findsWidgets);
    expect(find.text('Renew plan at our site'), findsOneWidget);
    expect(find.byTooltip('Renew plan\nat our site'), findsOneWidget);
  });

  testWidgets('Connect waits for a standing server change to show its loader', (
    tester,
  ) async {
    final store = await storeWithGroups(names: ['Alpha', 'Beta']);
    final vpn = FakeVpnService();
    await pumpAdvancedHome(
      tester,
      db: store.db,
      groups: store.groups,
      vpn: vpn,
    );
    final starts = advancedHomeContainer(
      tester,
    ).read(sessionStartProvider.notifier);
    final button = find.byType(ConnectButton);
    vpn.emit(VpnStatus.connected);
    await tester.pump();

    final generation = starts.begin(replaces: true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(
      tester.widget<ConnectButton>(button).phase,
      ConnectionPhase.connected,
    );

    starts.end(generation);
    await tester.pump();
    expect(
      tester.widget<ConnectButton>(button).phase,
      ConnectionPhase.connected,
    );
  });

  testWidgets(
    'Connect shows a fresh Connect button while a change is cancelled',
    (tester) async {
      final store = await storeWithGroups(names: ['Alpha', 'Beta']);
      final vpn = FakeVpnService();
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        vpn: vpn,
      );
      final starts = advancedHomeContainer(
        tester,
      ).read(sessionStartProvider.notifier);
      final button = find.byType(ConnectButton);
      vpn.emit(VpnStatus.connected);
      await tester.pump();

      starts.begin(replaces: true);
      vpn.emit(VpnStatus.connecting);
      await tester.pump();
      final fallback = tester.widget<ConnectButton>(button).phase;

      final stopping = starts.stop(reported: VpnStatus.connecting);
      await tester.pump();
      final cancelling = tester.widget<ConnectButton>(button).phase;
      vpn.emit(VpnStatus.disconnected);
      starts.end(stopping);
      await tester.pump();
      await tester.pump(switchQuiet);

      expect(fallback, ConnectionPhase.connecting);
      expect(cancelling, ConnectionPhase.disconnected);
    },
  );

  group('the details column', () {
    String? clipboard;

    setUp(() {
      clipboard = null;
      captureClipboard((text) => clipboard = text);
    });

    testWidgets('reads «-» and Not connected without a session', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      expect(find.text(_labels.home.status.notConnected), findsOneWidget);
      expect(find.text('-'), findsNWidgets(6));
    });

    testWidgets('shows the session and confirms a copy on the glyph', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha']);
      final vpn = FakeVpnService();
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        vpn: vpn,
      );
      await tester.tap(find.text('Alpha'));
      await pumpFrames(tester);

      vpn.emit(VpnStatus.connected);
      // The column listens once a session is up; a broadcast event sent
      // before that is lost.
      await pumpFrames(tester);
      vpn.emitStats(VpnStats.now(4404019, 439398, 1438000));
      vpn.emitExternalIp(ipv4: '203.0.113.7', ipv6: '2001:db8::1');
      await pumpFrames(tester);

      expect(find.text('23m 58s'), findsOneWidget);
      expect(find.text('4.2 MB'), findsOneWidget);
      expect(find.text('429 KB'), findsOneWidget);
      expect(find.text(breakableAddress('203.0.113.7')), findsOneWidget);
      expect(find.text(breakableAddress('2001:db8::1')), findsOneWidget);

      await tester.tap(_copyButton.first);
      await pumpFrames(tester);

      expect(clipboard, '203.0.113.7');

      final icons = tester.element(find.byType(AdvancedHome)).tokens.icons;
      expect(
        find.descendant(
          of: _copyButton.first,
          matching: find.byIcon(icons.check),
        ),
        findsOneWidget,
      );

      await tester.pump(GlitchButton.copiedDuration);
      await pumpFrames(tester);
    });

    testWidgets('says why an address is missing and offers nothing to copy', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha']);
      final vpn = FakeVpnService();
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        vpn: vpn,
      );

      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);

      expect(
        find.text(_labels.connectionInfo.address.pending),
        findsNWidgets(2),
      );
      await tester.tap(_copyButton.first);
      await pumpFrames(tester);
      expect(clipboard, isNull);
    });
  });

  group('the subscriptions footer', () {
    final moment = DateTime(2026, 8, 1, 12);
    final statusBar = _labels.statusBar;

    SubscriptionWithProvider subscription(
      int id,
      String name, {
      int usedGigabytes = 5,
      SubscriptionState state = SubscriptionState.ok,
    }) => meteredSubscription(
      id,
      name,
      usedGigabytes,
      state: state,
      refillAt: DateTime(2026, 8, 12, 12),
    );

    Future<void> pumpFooter(
      WidgetTester tester,
      List<SubscriptionWithProvider> subscriptions,
    ) async {
      final store = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        subscriptions: {for (final sub in subscriptions) sub.providerId: sub},
        extra: [clockProvider.overrideWithValue(() => moment)],
      );
    }

    testWidgets('says none yet and offers no Manage all without one', (
      tester,
    ) async {
      await pumpFooter(tester, const []);

      expect(find.text(statusBar.none), findsOneWidget);
      expect(find.text(statusBar.manageAll), findsNothing);
      expect(find.text(statusBar.nothingRunningLow), findsNothing);
    });

    testWidgets('lists a few subscriptions with their figures and note', (
      tester,
    ) async {
      await pumpFooter(tester, [
        subscription(2, 'Example VPN', usedGigabytes: 16),
        subscription(3, 'Eazy VPN'),
      ]);

      final units = _labels.notification.units;
      expect(find.text(statusBar.subscriptions.toUpperCase()), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('Example VPN'), findsOneWidget);
      expect(find.text('Eazy VPN'), findsOneWidget);
      expect(
        find.text(
          '${formatBytes(16 * gb, units)} / '
          '${formatBytes(20 * gb, units)}',
        ),
        findsOneWidget,
      );
      expect(
        find.text(_labels.subscription.refill(date: '12.08')),
        findsNWidgets(2),
      );
      expect(find.textContaining(' more'), findsNothing);
      expect(find.text(statusBar.nothingRunningLow), findsNothing);
    });

    testWidgets('counts what does not fit', (tester) async {
      await pumpFooter(tester, [
        for (var id = 2; id < 9; id++) subscription(id, 'Provider $id'),
      ]);

      expect(find.text('7'), findsOneWidget);
      expect(
        find.byType(TrafficBar),
        findsNWidgets(SubscriptionsFooterRows.most),
      );
      expect(find.text(statusBar.more(n: 4)), findsOneWidget);
      expect(find.text(statusBar.nothingRunningLow), findsOneWidget);
    });

    testWidgets('lists a subscription running low first', (tester) async {
      await pumpFooter(tester, [
        for (var id = 2; id < 7; id++) subscription(id, 'Provider $id'),
        subscription(7, 'Spent', usedGigabytes: 20),
      ]);

      expect(find.text('Spent'), findsOneWidget);
      expect(find.text(statusBar.more(n: 3)), findsOneWidget);
      expect(find.text(statusBar.nothingRunningLow), findsNothing);

      final names = tester.getTopLeft(find.text('Spent')).dy;
      expect(names, lessThan(tester.getTopLeft(find.text('Provider 2')).dy));
    });

    group('with a subscription that has no servers', () {
      final others = [
        for (var id = 3; id < 9; id++) subscription(id, 'Provider $id'),
      ];
      final footer = find.byType(SubscriptionsFooter);
      Finder inFooter(String text) =>
          find.descendant(of: footer, matching: find.text(text));

      Future<void> pumpEmpty(
        WidgetTester tester,
        NoServers? noServers, {
        SubscriptionState state = SubscriptionState.ok,
        List<String> remoteNames = const [],
        KillSwitchHold? hold,
      }) async {
        final store = await storeWithGroups(names: ['Alpha']);
        final remote =
            await (store.db.select(store.db.providers)
              ..where((row) => row.id.equals(2))).getSingle();
        await pumpAdvancedHome(
          tester,
          db: store.db,
          groups: [
            ...store.groups,
            ProviderWithServers(
              provider: remote,
              servers: await seedServers(store.db, remote.id, [
                for (final name in remoteNames) (name, null),
              ]),
            ),
          ],
          vpn: hold?.vpn,
          subscriptions: {
            for (final sub in others) sub.providerId: sub,
            remote.id: subscriptionWithProvider(
              providerId: remote.id,
              providerName: 'Birch Net',
              state: state,
              noServers: noServers,
            ),
          },
          extra: [
            clockProvider.overrideWithValue(() => moment),
            ...?hold?.stateOverrides,
          ],
        );
      }

      final words = _labels.subscription.noServers;
      for (final (noServers, state, title) in [
        (deviceLimit, SubscriptionState.ok, words.deviceLimit),
        (
          const NoServers(NoServersReason.noSubscription),
          SubscriptionState.transient,
          words.noSubscription,
        ),
        (
          refused,
          SubscriptionState.rejected,
          refused.failure!.localized(_labels),
        ),
        (unreachable, SubscriptionState.transient, words.unreachable),
      ]) {
        testWidgets('says $title first', (tester) async {
          await pumpEmpty(tester, noServers, state: state);

          expect(inFooter(title), findsOneWidget);
          expect(
            tester.getTopLeft(inFooter('Birch Net')).dy,
            lessThan(tester.getTopLeft(inFooter('Provider 3')).dy),
          );
          expect(inFooter(statusBar.more(n: 4)), findsOneWidget);
          expect(find.text(statusBar.nothingRunningLow), findsNothing);
        });
      }

      testWidgets(
        'says that the kill switch holds it, asked or not',
        (tester) async {
          await pumpEmpty(tester, null, hold: KillSwitchHold());

          expect(inFooter(words.killSwitch), findsOneWidget);
          expect(find.text(statusBar.nothingRunningLow), findsNothing);
        },
        variant: TargetPlatformVariant.only(TargetPlatform.windows),
      );

      testWidgets('leaves a list that is only empty, and no internet, to what '
          'else says it', (tester) async {
        for (final reason in [NoServersReason.empty, NoServersReason.offline]) {
          await pumpEmpty(tester, NoServers(reason));

          expect(inFooter('Birch Net'), findsNothing, reason: reason.name);
        }
      });

      testWidgets('keeps one with servers among the well ones', (tester) async {
        await pumpEmpty(tester, null, remoteNames: ['Beta']);

        expect(inFooter('Birch Net'), findsNothing);
        expect(find.text(statusBar.nothingRunningLow), findsOneWidget);
      });
    });

    testWidgets('chooses its rows by the moment the rest of Home tells', (
      tester,
    ) async {
      var now = moment;
      final store = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        subscriptions: {
          for (final (index, name) in ['A', 'B', 'C'].indexed)
            index + 2: subscriptionWithProvider(
              providerId: index + 2,
              providerName: name,
            ),
          5: subscriptionWithProvider(
            providerId: 5,
            providerName: 'D',
            expiresAt: DateTime(2026, 8, 9, 12),
          ),
        },
        extra: [clockProvider.overrideWithValue(() => now)],
      );

      // The clock jumps, and a refresh comes before the minute is read again.
      now = DateTime(2026, 8, 10, 12);
      advancedHomeContainer(tester).invalidate(subscriptionsProvider);
      await tester.pump();
      await tester.pump();
      expect(find.text('C'), findsOneWidget);
      expect(find.text('D'), findsNothing);

      await tester.pump(const Duration(minutes: 1));
      await tester.pump();
      expect(find.text('C'), findsNothing);
      expect(find.text('D'), findsOneWidget);
      expect(find.text(_labels.subscription.expired), findsOneWidget);
    });

    testWidgets('draws the payment line in place of the figures', (
      tester,
    ) async {
      await pumpFooter(tester, [
        subscription(2, 'Not A VPN', state: SubscriptionState.paymentRequired),
      ]);

      expect(find.text(_labels.subscription.paymentRequired), findsOneWidget);
      expect(find.byType(TrafficBar), findsNothing);
    });

    testWidgets('Manage all opens the provider choice', (tester) async {
      await pumpFooter(tester, [subscription(2, 'Example VPN')]);

      await tester.tap(find.text(statusBar.manageAll));
      await pumpFrames(tester);

      expect(find.text(_labels.serverSelection.chooseProvider), findsOneWidget);
    });
  });

  testWidgets('rests Connect dimmed and unpressable until the core has '
      'answered, then wakes it', (tester) async {
    final initializing = Completer<void>();
    final store = await storeWithGroups(names: ['Alpha']);
    await pumpAdvancedHome(
      tester,
      db: store.db,
      groups: store.groups,
      vpn: FakeVpnService()..initializing = initializing,
    );
    final connect = find.byType(ConnectButton);

    expect(tester.widget<ConnectButton>(connect).dimmed, isTrue);
    expect(tester.widget<ConnectButton>(connect).onPressed, isNull);

    initializing.complete();
    await pumpFrames(tester);

    expect(tester.widget<ConnectButton>(connect).dimmed, isFalse);
    expect(tester.widget<ConnectButton>(connect).onPressed, isNotNull);
  });

  testWidgets('a window far below the frame reports no overflow', (
    tester,
  ) async {
    final store = await storeWithGroups(names: ['Alpha']);
    await pumpAdvancedHome(
      tester,
      db: store.db,
      groups: store.groups,
      size: const Size(380, 730),
    );

    expect(tester.takeException(), isNull);
  });
}
