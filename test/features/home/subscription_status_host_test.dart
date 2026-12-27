// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/window_seen.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/time/clock.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/subscription_status_bar.dart';
import 'package:glitch/core/ui/traffic_bar.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/active_connection.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/app_lifecycle.dart';
import '../../support/copy_button.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

/// A local moment, so the dates do not move with the machine's zone.
final _now = DateTime(2026, 8, 10, 12);

final _example = subscriptionProvider(
  2,
  'Example VPN',
  lastUsedAt: DateTime(2026),
);
const _minute = Duration(minutes: 1);
final _eazy = subscriptionProvider(3, 'Eazy VPN');

SubscriptionWithProvider _subscription(
  int providerId,
  String name, {
  SubscriptionState state = SubscriptionState.ok,
  int used = 0,
  int? total,
  DateTime? expiresAt,
}) => subscriptionWithProvider(
  providerId: providerId,
  providerName: name,
  state: state,
  trafficDown: used,
  trafficTotal: total,
  expiresAt: expiresAt,
);

List<ProviderWithServers> _groups() => [
  ProviderWithServers(
    provider: _example,
    servers: [savedServer(1, 'A', providerId: 2)],
  ),
  ProviderWithServers(
    provider: _eazy,
    servers: [savedServer(2, 'B', providerId: 3)],
  ),
];

Future<void> _pump(
  WidgetTester tester,
  Map<int, SubscriptionWithProvider> subscriptions, {
  ShellMode mode = ShellMode.mobile,
  FakeVpnService? vpn,
  LiveConnection? live,
  bool selectFirstServer = true,
}) async {
  await pumpHome(
    tester,
    root: mode == ShellMode.mobile ? const HomeScreen() : const HomeShell(),
    overrides: [
      ...homeOverrides(
        vpn: vpn ?? FakeVpnService(),
        groups: _groups(),
        subscriptions: subscriptions,
      ),
      clockProvider.overrideWithValue(() => _now),
      if (live != null) liveConnectionProvider.overrideWithValue(live),
    ],
    mode: mode,
  );
  if (selectFirstServer) {
    await _select(tester, (controller) => controller.selectServer(1));
  }
}

Future<void> _select(
  WidgetTester tester,
  Future<Object?> Function(HomeController controller) choose,
) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(HomeScreen)),
  );
  await choose(container.read(homeControllerProvider.notifier));
  await pumpFrames(tester);
}

void main() {
  setUpAll(loadAppFonts);

  group('on the phone', () {
    testWidgets('draws no bar without a subscription', (tester) async {
      await _pump(tester, const {});

      expect(find.byType(SubscriptionStatusBar), findsNothing);
    });

    testWidgets('draws the selected server\'s subscription', (tester) async {
      await _pump(tester, {
        2: _subscription(2, 'Example VPN', used: 3 * gb, total: 20 * gb),
      });

      expect(find.text('3 GB / 20 GB'), findsOneWidget);
    });

    testWidgets('draws none before anything is selected', (tester) async {
      await _pump(tester, {
        2: _subscription(2, 'Example VPN', used: 3 * gb, total: 20 * gb),
      }, selectFirstServer: false);

      expect(find.byType(SubscriptionStatusBar), findsNothing);
    });

    testWidgets('draws none for a provider without a subscription', (
      tester,
    ) async {
      await _pump(tester, {
        2: _subscription(2, 'Example VPN', used: 3 * gb, total: 20 * gb),
      });
      await _select(tester, (controller) => controller.selectServer(2));

      expect(find.byType(SubscriptionStatusBar), findsNothing);
    });

    testWidgets('follows a provider\'s Auto', (tester) async {
      await _pump(tester, {
        2: _subscription(2, 'Example VPN', used: 3 * gb, total: 20 * gb),
        3: _subscription(3, 'Eazy VPN', used: 5 * gb, total: 30 * gb),
      });
      await _select(
        tester,
        (controller) => controller.selectGroupAuto(const ProviderGroupKey(3)),
      );

      expect(find.text('5 GB / 30 GB'), findsOneWidget);
    });

    group('under Auto across every provider', () {
      final subscriptions = {
        2: _subscription(2, 'Example VPN', used: 3 * gb, total: 20 * gb),
        3: _subscription(3, 'Eazy VPN', used: 5 * gb, total: 30 * gb),
      };

      testWidgets('draws none while disconnected', (tester) async {
        await _pump(tester, subscriptions);
        await _select(tester, (controller) => controller.selectAllProviders());

        expect(find.byType(SubscriptionStatusBar), findsNothing);
      });

      testWidgets('draws the live node\'s provider', (tester) async {
        final groups = _groups();
        await _pump(
          tester,
          subscriptions,
          live: LiveSavedServer(
            provider: _eazy,
            server: groups.last.servers.single,
          ),
        );
        await _select(tester, (controller) => controller.selectAllProviders());

        expect(find.text('5 GB / 30 GB'), findsOneWidget);
      });

      testWidgets('draws none while the pool is unnamed', (tester) async {
        await _pump(tester, subscriptions, live: const LiveBalancedPool(2));
        await _select(tester, (controller) => controller.selectAllProviders());

        expect(find.byType(SubscriptionStatusBar), findsNothing);
      });
    });

    testWidgets('follows the provider picked among several', (tester) async {
      await _pump(tester, {
        2: _subscription(2, 'Example VPN', used: 3 * gb, total: 20 * gb),
        3: _subscription(3, 'Eazy VPN', used: 5 * gb, total: 30 * gb),
      });
      expect(find.text('3 GB / 20 GB'), findsOneWidget);

      await _select(tester, (controller) => controller.selectServer(2));

      expect(find.text('5 GB / 30 GB'), findsOneWidget);
      expect(find.text('3 GB / 20 GB'), findsNothing);
    });

    testWidgets('counts the days once the plan is running low', (tester) async {
      await _pump(tester, {
        2: _subscription(
          2,
          'Example VPN',
          used: 16 * gb,
          total: 20 * gb,
          expiresAt: DateTime(2026, 8, 13, 12),
        ),
      });

      expect(find.text('16 GB / 20 GB'), findsOneWidget);
      expect(
        find.text(_labels.subscription.expiresIn.days(n: 3)),
        findsOneWidget,
      );
    });

    group('left open for days', () {
      late DateTime clock;
      late int looks;

      Future<void> pumpExpiring(
        WidgetTester tester, {
        DateTime? expiresAt,
        bool dated = true,
        ShellMode mode = ShellMode.mobile,
      }) async {
        clock = DateTime(2026, 8, 10, 23, 30);
        looks = 0;
        await pumpHome(
          tester,
          root: const WindowSeenTickers(child: HomeScreen()),
          // Connect's own motion would draw on its own.
          reduceMotion: true,
          mode: mode,
          overrides: [
            ...homeOverrides(
              vpn: FakeVpnService(),
              groups: _groups(),
              subscriptions: {
                2: _subscription(
                  2,
                  'Example VPN',
                  used: 3 * gb,
                  total: 20 * gb,
                  expiresAt:
                      dated ? expiresAt ?? DateTime(2026, 8, 12, 12) : null,
                ),
              },
            ),
            clockProvider.overrideWithValue(() {
              looks++;
              return clock;
            }),
          ],
        );
        await _select(tester, (controller) => controller.selectServer(1));
      }

      /// Both clocks go on by [time], the device's and the timers'.
      Future<void> pass(WidgetTester tester, Duration time) async {
        for (var gone = Duration.zero; gone < time; gone += _minute) {
          clock = clock.add(_minute);
          await tester.binding.delayed(_minute);
        }
        await tester.pump();
      }

      /// The device's clock is found [by] further on, or back, with no more
      /// than a minute awake to see it.
      Future<void> jump(WidgetTester tester, Duration by) async {
        clock = clock.add(by);
        await tester.binding.delayed(_minute);
        await tester.pump();
      }

      testWidgets('counts from the day it is and says when the plan ended', (
        tester,
      ) async {
        await pumpExpiring(tester);
        expect(
          find.text(_labels.subscription.expiresIn.days(n: 1)),
          findsOneWidget,
        );

        await jump(tester, const Duration(hours: 13));
        expect(
          find.text(_labels.subscription.expiresIn.hours(n: 23)),
          findsOneWidget,
        );

        await jump(tester, const Duration(days: 2));
        expect(find.text(_labels.subscription.expired), findsOneWidget);
      });

      testWidgets('takes «Expired» back when the clock is set back', (
        tester,
      ) async {
        await pumpExpiring(tester, expiresAt: DateTime(2026, 8, 10, 23));
        expect(find.text(_labels.subscription.expired), findsOneWidget);

        await jump(tester, const Duration(hours: -2));
        expect(find.text(_labels.subscription.expiresIn.hours(n: 1)), findsOne);
      });

      for (final mode in [
        ShellMode.mobile,
        ShellMode.tablet,
        ShellMode.desktopAdvanced,
      ]) {
        testWidgets('draws nothing in a minute that changes no word on '
            '${mode.name}', (tester) async {
          await pumpExpiring(
            tester,
            expiresAt: DateTime(2026, 8, 11, 1, 1),
            mode: mode,
          );
          await tester.pump(const Duration(seconds: 5));
          bool redraws() =>
              find
                  .descendant(
                    of: find.byType(HomeScreen),
                    matching: find.byElementPredicate(
                      (element) => element.dirty,
                    ),
                  )
                  .evaluate()
                  .isNotEmpty;
          expect(redraws(), isFalse);
          looks = 0;

          clock = clock.add(_minute);
          await tester.binding.delayed(_minute);
          expect(looks, isPositive, reason: 'the minute was read');
          expect(redraws(), isFalse);

          // Ninety minutes are left: thirty-one on, the hours turn to minutes.
          clock = clock.add(const Duration(minutes: 31));
          await tester.binding.delayed(_minute);
          expect(redraws(), isTrue);
        });
      }

      testWidgets('runs no clock for a plan with no date', (tester) async {
        await pumpExpiring(tester, dated: false);
        looks = 0;

        await pass(tester, const Duration(minutes: 5));
        expect(looks, 0);
      });

      testWidgets('turns over by the hour and the minute to Expired', (
        tester,
      ) async {
        await pumpExpiring(tester, expiresAt: DateTime(2026, 8, 11, 1));
        expect(find.text(_labels.subscription.expiresIn.hours(n: 1)), findsOne);

        await pass(tester, const Duration(minutes: 30));
        expect(find.text(_labels.subscription.expiresIn.hours(n: 1)), findsOne);

        await pass(tester, _minute);
        expect(
          find.text(_labels.subscription.expiresIn.minutes(n: 59)),
          findsOne,
        );

        await pass(tester, const Duration(minutes: 59));
        expect(find.text(_labels.subscription.expired), findsOneWidget);
      });

      testWidgets('looks at the clock again once it is seen, and not before', (
        tester,
      ) async {
        await pumpExpiring(tester);

        goToBackground(tester);
        looks = 0;
        await jump(tester, const Duration(days: 3));
        expect(looks, 0);

        returnFromBackground(tester);
        await tester.pump();
        await tester.pump(Duration.zero);
        await tester.pump();
        expect(find.text(_labels.subscription.expired), findsOneWidget);
      });
    });

    testWidgets('says payment is required instead of the figures', (
      tester,
    ) async {
      await _pump(tester, {
        2: _subscription(
          2,
          'Example VPN',
          state: SubscriptionState.paymentRequired,
          used: 3 * gb,
          total: 20 * gb,
        ),
      });

      expect(find.text(_labels.subscription.paymentRequired), findsOneWidget);
      expect(find.byType(TrafficBar), findsNothing);
    });
  });

  group('on the simple desktop', () {
    testWidgets('draws the bar across the window and opens Details', (
      tester,
    ) async {
      await _pump(tester, {
        2: _subscription(2, 'Example VPN', used: 3 * gb, total: 20 * gb),
      }, mode: ShellMode.desktopSimple);

      final bar = find.byType(SubscriptionStatusBar);
      expect(bar, findsOneWidget);
      expect(tester.getSize(bar).width, ShellMode.desktopSimple.frame.width);
      expect(find.byType(SubscriptionStatusDetails), findsNothing);

      await tester.tap(find.text(_labels.serverSelection.details));
      await pumpFrames(tester);
      expect(find.byType(SubscriptionStatusDetails), findsOneWidget);
    });

    testWidgets('draws none without a subscription', (tester) async {
      await _pump(tester, const {}, mode: ShellMode.desktopSimple);

      expect(find.byType(SubscriptionStatusBar), findsNothing);
    });
  });

  group('the addresses traffic leaves by', () {
    Future<FakeVpnService> openDetails(WidgetTester tester) async {
      final vpn = FakeVpnService();
      await _pump(
        tester,
        {2: _subscription(2, 'Example VPN', used: 3 * gb, total: 20 * gb)},
        mode: ShellMode.desktopSimple,
        vpn: vpn,
      );
      vpn.emit(VpnStatus.connected);
      await pumpFrames(tester);
      await tester.tap(find.text(_labels.serverSelection.details));
      await pumpFrames(tester);
      return vpn;
    }

    Finder copyControls() => find.descendant(
      of: find.byType(SubscriptionStatusDetails),
      matching: find.byType(GlitchButton),
    );

    testWidgets('read as unknown until the core reports them', (tester) async {
      await openDetails(tester);

      expect(
        find.text(_labels.connectionInfo.address.pending),
        findsNWidgets(2),
      );
      for (final button in tester.widgetList<GlitchButton>(copyControls())) {
        expect(button.onPressed, isNull);
      }
    });

    testWidgets('replace the placeholders once they land, and copy', (
      tester,
    ) async {
      final vpn = await openDetails(tester);
      final copied = <String>[];
      captureClipboard((text) => copied.add(text!));

      vpn.emitExternalIp(ipv4: '203.0.113.7', ipv6: '2001:db8::1');
      await pumpFrames(tester);

      expect(find.text('203.0.113.7'), findsOneWidget);
      expect(find.text('2001:db8::1'), findsOneWidget);
      expect(find.text(_labels.connectionInfo.address.pending), findsNothing);

      await tester.tap(copyControls().first);
      await tester.tap(copyControls().last);
      await tester.pump();

      expect(copied, ['203.0.113.7', '2001:db8::1']);
    });

    testWidgets('never borrow the address the client dials in to', (
      tester,
    ) async {
      final vpn = await openDetails(tester);

      vpn.emitExternalIp(ipv4Error: 'disabled', ipv6Error: 'disabled');
      await pumpFrames(tester);

      expect(find.text('A.example.com'), findsNothing);
      expect(find.text(savedServer(1, 'A').host), findsNothing);
      expect(
        find.text(_labels.connectionInfo.address.disabled),
        findsNWidgets(2),
      );
    });

    testWidgets('say which reason each absent one has', (tester) async {
      final vpn = await openDetails(tester);

      vpn.emitExternalIp(
        ipv4Error: 'Get "https://api.ipify.org": dial tcp: no route',
        ipv6Error: 'disabled',
      );
      await pumpFrames(tester);

      expect(find.text(_labels.connectionInfo.address.failed), findsOneWidget);
      expect(
        find.text(_labels.connectionInfo.address.disabled),
        findsOneWidget,
      );
      expect(find.textContaining('ipify'), findsNothing);
    });
  });
}
