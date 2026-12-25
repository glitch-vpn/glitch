// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/select_server_button.dart';
import 'package:glitch/data/db/tables.dart' show UpdateRouteChoice;
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/sources/parse_failure.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/home_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/copy_button.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

bool _loading(WidgetTester tester, String label) =>
    tester.widget<GlitchButton>(findIconButton(label)).loading;

void main() {
  setUpAll(loadAppFonts);
  setUp(CountingRefresh.reset);

  group('on the advanced servers table', () {
    Future<int> pumpTable(
      WidgetTester tester, {
      Set<int> Function(int remoteId)? refreshing,
      bool pingingEvery = false,
      UpdateRouteChoice updateRoute = UpdateRouteChoice.directly,
    }) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta', 'Gamma'],
      );
      final remoteId = store.groups.last.provider.id;
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        preferences: preferences(updateRoute: updateRoute),
        extra: [
          homeControllerProvider.overrideWith(
            () => CountingRefresh(
              refreshing: refreshing?.call(remoteId) ?? const {},
              pingingEvery: pingingEvery,
            ),
          ),
        ],
      );
      return remoteId;
    }

    testWidgets('a subscription group refreshes from its header, an own group '
        'has no such button', (tester) async {
      final remoteId = await pumpTable(tester);

      expect(findIconButton(_labels.accessibility.update), findsOneWidget);
      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshed, [remoteId]);
    });

    testWidgets('a refresh whose fetch fails says one subscription could not '
        'be updated', (tester) async {
      await pumpTable(tester);
      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);
      expect(find.byType(GlitchToast), findsNothing);

      CountingRefresh.fetchFails = true;
      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);

      expect(
        find.text(_labels.serverSelection.updateAllFailed(n: 1)),
        findsOneWidget,
      );
    });

    testWidgets('a failure names the route the person chose where nothing '
        'answered over it, and not where the provider refused', (tester) async {
      await pumpTable(tester, updateRoute: UpdateRouteChoice.proxy);
      final failed = _labels.serverSelection.updateAllFailed(n: 1);
      final updates = _labels.settings.updates;
      final update = findIconButton(_labels.accessibility.update);

      CountingRefresh.fetchFails = true;
      await tester.tap(update);
      await pumpFrames(tester);
      expect(find.text(failed), findsOneWidget);

      CountingRefresh.refusals = const RefreshRefusals(
        chosenRoute: UpdateRouteChoice.proxy,
      );
      await tester.tap(update);
      await pumpFrames(tester);
      expect(
        find.text('$failed\n${updates.title} · ${updates.proxy}'),
        findsOneWidget,
      );
    });

    testWidgets(
      'Update all names the failed proxy even after a change to Direct',
      (tester) async {
        await pumpTable(tester);
        CountingRefresh.failedToUpdate = 2;
        CountingRefresh.refusals = const RefreshRefusals(
          chosenRoute: UpdateRouteChoice.proxy,
        );
        await tester.tap(findIconButton(_labels.serverSelection.updateAll));
        await pumpFrames(tester);
        final updates = _labels.settings.updates;
        expect(
          find.text(
            '${_labels.serverSelection.updateAllFailed(n: 2)}\n${updates.title} · ${updates.proxy}',
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets('the group button turns while its refresh runs', (
      tester,
    ) async {
      await pumpTable(tester, refreshing: (remoteId) => {remoteId});
      expect(_loading(tester, _labels.accessibility.update), isTrue);
    });

    testWidgets('the toolbar refreshes every subscription and pings every '
        'server', (tester) async {
      await pumpTable(tester);

      await tester.tap(findIconButton(_labels.serverSelection.updateAll));
      await pumpFrames(tester);
      await tester.tap(findIconButton(_labels.serverSelection.pingAll));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshedEvery, 1);
      expect(CountingRefresh.pingedEvery, 1);
    });

    testWidgets('a running refresh turns and does not start twice, and a '
        'running Ping all is its stop', (tester) async {
      await pumpTable(tester, refreshing: (_) => {99}, pingingEvery: true);

      expect(_loading(tester, _labels.serverSelection.updateAll), isTrue);
      await tester.tap(
        findIconButton(_labels.serverSelection.updateAll),
        warnIfMissed: false,
      );
      final stop = findIconButton(
        _labels.serverSelection.stopPing(measured: '0', total: '0'),
      );
      expect(stop, findsOneWidget);
      await tester.tap(stop);
      await pumpFrames(tester);

      expect(CountingRefresh.refreshedEvery, 0);
      // The controller ends the open run when asked for it again.
      expect(CountingRefresh.pingedEvery, 1);
    });

    testWidgets('says how many subscriptions failed and entries did not read, '
        'and says nothing when none did', (tester) async {
      await pumpTable(tester);
      await tester.tap(findIconButton(_labels.serverSelection.updateAll));
      await pumpFrames(tester);
      expect(find.byType(GlitchToast), findsNothing);

      CountingRefresh.failedToUpdate = 2;
      CountingRefresh.refusals = const RefreshRefusals(
        refused: [MalformedLink('ss://…', 'unreadable link')],
      );
      await tester.tap(findIconButton(_labels.serverSelection.updateAll));
      await pumpFrames(tester);

      expect(
        find.textContaining(
          '${_labels.serverSelection.updateAllFailed(n: 2)}\n'
          '${_labels.addConfig.rejected(count: 1)}',
        ),
        findsOneWidget,
      );
    });
  });

  group('on the phone', () {
    Future<void> openPicker(WidgetTester tester) async {
      await pumpHome(
        tester,
        root: const HomeScreen(),
        overrides: [
          ...homeOverrides(
            vpn: FakeVpnService(),
            subscriptions: {
              2: subscriptionWithProvider(
                providerId: 2,
                providerName: 'Remote',
              ),
            },
            groups: [
              ProviderWithServers(
                provider: subscriptionProvider(2, 'Remote'),
                servers: [savedServer(2, 'B', providerId: 2)],
              ),
            ],
          ),
          homeControllerProvider.overrideWith(CountingRefresh.new),
        ],
      );
      await tester.tap(find.byType(SelectServerButton));
      await pumpFrames(tester);
    }

    testWidgets('the provider list has the two controls at its head', (
      tester,
    ) async {
      await openPicker(tester);

      await tester.tap(findIconButton(_labels.serverSelection.updateAll));
      await pumpFrames(tester);
      await tester.tap(findIconButton(_labels.serverSelection.pingAll));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshedEvery, 1);
      expect(CountingRefresh.pingedEvery, 1);
    });

    testWidgets('a pull down refreshes every subscription', (tester) async {
      await openPicker(tester);

      await tester.fling(find.text('Remote'), const Offset(0, 300), 1000);
      await tester.pump(const Duration(milliseconds: 500));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshedEvery, 1);
    });

    testWidgets('the summary of a provider refreshes that provider alone', (
      tester,
    ) async {
      await openPicker(tester);
      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);

      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);

      expect(CountingRefresh.refreshed, [2]);
      expect(CountingRefresh.refreshedEvery, 0);
    });
  });
}
