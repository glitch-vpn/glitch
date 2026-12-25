// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart'
    show RuleKind, RuleOutcome, StandardDns;
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch/features/settings/presentation/routing_changes.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/geo_downloads.dart';
import '../../support/held_routing.dart';
import '../../support/home_harness.dart' show inMemoryStore;
import '../../support/pump_screen.dart' show pumpFrames, pumpScreen;
import '../../support/results.dart';

/// When a change made in the settings is taken up: the hand, the open container
/// and the app itself.
void main() {
  // The app's own, which nothing here overrides.
  const rest = Duration(seconds: 2);

  late ReconnectsAsked asks;
  late HeldGeoDownloads files;
  late ProviderContainer container;
  final navigator = GlobalKey<NavigatorState>();

  SettingsRepository settings() => container.read(settingsRepositoryProvider);

  Future<void> choose(StandardDns server) async =>
      valueOf(await settings().setStandardDns(server));

  Future<void> pump(WidgetTester tester) async {
    asks = ReconnectsAsked(rest: null);
    final observer = RouteObserver<ModalRoute<void>>();
    files = HeldGeoDownloads(inMemoryStore());
    container = ProviderContainer(
      overrides: [
        ...files.overrides,
        vpnServiceProvider.overrideWithValue(
          FakeVpnService()..emit(VpnStatus.connected),
        ),
        ...asks.overrides,
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TranslationProvider(
          child: MaterialApp(
            navigatorKey: navigator,
            navigatorObservers: [observer],
            home: HeldRoutingListener(
              routeObserver: observer,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
    await pumpFrames(tester);
    await startSession(container);
    await tester.pump(rest);
    await pumpFrames(tester);
    asks.count = 0;
    addTearDown(
      () => tester.binding.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      ),
    );
  }

  Future<void> leave(WidgetTester tester, List<AppLifecycleState> steps) async {
    steps.forEach(tester.binding.handleAppLifecycleStateChanged);
    await pumpFrames(tester);
  }

  testWidgets('two changes within the rest cost one reconnect', (tester) async {
    await pump(tester);

    await choose(StandardDns.quad9);
    await tester.pump(const Duration(milliseconds: 1500));
    await choose(StandardDns.cloudflare);
    await tester.pump(const Duration(milliseconds: 1500));
    expect(asks.count, 0);

    await tester.pump(const Duration(milliseconds: 600));
    await pumpFrames(tester);
    expect(asks.count, 1);
  });

  testWidgets('a container that closes within the rest does not cut it '
      'short', (tester) async {
    await pump(tester);
    navigator.currentState!.push(
      PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
    );
    await pumpFrames(tester);
    await choose(StandardDns.quad9);
    await pumpFrames(tester);

    navigator.currentState!.pop();
    await pumpFrames(tester);
    expect(asks.count, 0);

    await tester.pump(rest);
    await pumpFrames(tester);
    expect(asks.count, 1);
  });

  testWidgets('a container that is open holds it until it closes', (
    tester,
  ) async {
    await pump(tester);
    navigator.currentState!.push(
      PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
    );
    await pumpFrames(tester);

    await tester.tapAt(const Offset(10, 10));
    await choose(StandardDns.quad9);
    await tester.pump(rest * 3);
    await pumpFrames(tester);
    expect(asks.count, 0);

    navigator.currentState!.pop();
    await pumpFrames(tester);
    expect(asks.count, 1);
  });

  testWidgets('a container nobody touches holds it for a while only', (
    tester,
  ) async {
    await pump(tester);
    navigator.currentState!.push(
      PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
    );
    await pumpFrames(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await choose(StandardDns.quad9);
    await tester.pump(const Duration(seconds: 10));
    await tester.tapAt(const Offset(10, 10));
    await tester.pump(const Duration(seconds: 24));
    await pumpFrames(tester);
    expect(asks.count, 0);

    await tester.pump(const Duration(seconds: 2));
    await pumpFrames(tester);
    expect(asks.count, 1);
  });

  testWidgets(
    'the screen going off takes it up at once, a container open or not',
    (tester) async {
      await pump(tester);
      navigator.currentState!.push(
        PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
      );
      await pumpFrames(tester);
      await tester.tapAt(const Offset(10, 10));
      await choose(StandardDns.quad9);

      await leave(tester, [AppLifecycleState.inactive]);
      expect(asks.count, 0, reason: 'a system dialog of the app\'s own');

      await leave(tester, [AppLifecycleState.hidden]);
      expect(asks.count, 1);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'a container holds it for as long behind another window as in front, and '
    'going there and back adds nothing',
    (tester) async {
      await pump(tester);
      navigator.currentState!.push(
        PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
      );
      await pumpFrames(tester);
      await tester.tapAt(const Offset(10, 10));
      await choose(StandardDns.quad9);

      await leave(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
      ]);
      await tester.pump(const Duration(seconds: 12));
      await leave(tester, [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);
      await tester.pump(const Duration(seconds: 10));
      await pumpFrames(tester);
      expect(asks.count, 0);

      await tester.pump(const Duration(seconds: 3));
      await pumpFrames(tester);
      expect(asks.count, 1);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets('a key let go behind another window is no touch', (tester) async {
    await pump(tester);
    navigator.currentState!.push(
      PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
    );
    await pumpFrames(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.altLeft);
    await choose(StandardDns.quad9);
    await tester.pump(const Duration(seconds: 20));
    HardwareKeyboard.instance.handleKeyEvent(
      const KeyUpEvent(
        physicalKey: PhysicalKeyboardKey.altLeft,
        logicalKey: LogicalKeyboardKey.altLeft,
        timeStamp: Duration.zero,
        synthesized: true,
      ),
    );
    expect(asks.count, 0);

    await tester.pump(const Duration(seconds: 6));
    await pumpFrames(tester);
    expect(asks.count, 1);
  });

  testWidgets('a file that is coming holds another change for a while only', (
    tester,
  ) async {
    await pump(tester);
    await typeGeoAddresses(files.rules);
    final watching = files.fetcher.watchRules();
    addTearDown(watching.cancel);
    valueOf(
      await files.rules.addRule(
        groupId: await files.rules.defaultGroupId(),
        kind: RuleKind.geosite,
        value: 'ru',
        outcome: RuleOutcome.reject,
      ),
    );
    await pumpFrames(tester);
    expect(files.asked, [typedGeositeUrl]);
    await choose(StandardDns.quad9);
    await tester.pump(const Duration(seconds: 24));
    await pumpFrames(tester);
    expect(asks.count, 0);

    await tester.pump(const Duration(seconds: 4));
    await pumpFrames(tester);
    expect(asks.count, 1);
  });

  testWidgets(
    'another window in front does not cut the rest short',
    (tester) async {
      await pump(tester);
      await choose(StandardDns.quad9);
      await pumpFrames(tester);

      await leave(tester, [AppLifecycleState.inactive]);
      expect(asks.count, 0);

      await tester.pump(rest);
      await pumpFrames(tester);
      expect(asks.count, 1);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  group('the toast of a change that failed', () {
    final t = AppLocale.en.buildSync();

    Future<void> tell(
      WidgetTester tester,
      VpnStatus status,
      ConnectFailure failure,
    ) async {
      await pumpScreen(
        tester,
        const HeldRoutingListener(child: SizedBox.expand()),
        overrides: [
          vpnServiceProvider.overrideWithValue(FakeVpnService()..emit(status)),
        ],
        settle: false,
        tickersEnabled: true,
      );
      final host =
          tester.state(find.byType(HeldRoutingListener)) as HeldRoutingHost;
      host.report(failure);
      await pumpFrames(tester);
    }

    testWidgets('names the change while the session goes on', (tester) async {
      await tell(
        tester,
        VpnStatus.connected,
        const SwitchFailed('Amsterdam 1'),
      );
      expect(find.text(t.connectFailure.changeNotApplied), findsOneWidget);
      expect(find.textContaining('Amsterdam 1'), findsNothing);
    });

    testWidgets('keeps the words of a failure that has its own', (
      tester,
    ) async {
      await tell(tester, VpnStatus.connected, const RuleUnbuildable(1));
      expect(find.text(t.connectFailure.invalidRule), findsOneWidget);
    });

    testWidgets('says that there is no VPN where the session ended', (
      tester,
    ) async {
      await tell(tester, VpnStatus.disconnected, const TunnelSetupFailed());
      expect(find.text(t.connectFailure.other), findsOneWidget);
    });
  });
}
