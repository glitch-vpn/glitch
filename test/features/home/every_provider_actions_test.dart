// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/core/ui/select_server_button.dart';
import 'package:glitch_vpn/data/repositories/config_repository.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/features/home/application/home_notifier.dart';
import 'package:glitch_vpn/features/home/presentation/home_screen.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/copy_button.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations;

/// A home controller that records what the lists' buttons ask of it and
/// answers with the counts a test sets.
class _RecordingHome extends HomeController {
  _RecordingHome({this.refreshing = const {}, this.pingingEvery = false});

  static final refreshedProviders = <int>[];
  static var refreshedEvery = 0;
  static var pingedEvery = 0;
  static var failedToUpdate = 0;
  static var fetchFails = false;

  static void reset() {
    refreshedProviders.clear();
    refreshedEvery = 0;
    pingedEvery = 0;
    failedToUpdate = 0;
    fetchFails = false;
  }

  final Set<int> refreshing;
  final bool pingingEvery;

  @override
  HomeState build() =>
      HomeState(refreshing: refreshing, pingingEveryProvider: pingingEvery);

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId,
  ) async {
    refreshedProviders.add(providerId);
    return Ok(RefreshRefusals(fetchFailed: fetchFails));
  }

  @override
  Future<Result<int, RepositoryFailure>> refreshEverySubscription() async {
    refreshedEvery++;
    return Ok(failedToUpdate);
  }

  @override
  Future<Result<void, RepositoryFailure>> measureEveryProviderPings() async {
    pingedEvery++;
    return const Ok(null);
  }
}

bool _loading(WidgetTester tester, String label) =>
    tester.widget<GlitchButton>(findIconButton(label)).loading;

void main() {
  setUpAll(loadAppFonts);
  setUp(_RecordingHome.reset);

  group('on the advanced servers table', () {
    Future<int> pumpTable(
      WidgetTester tester, {
      Set<int> Function(int remoteId)? refreshing,
      bool pingingEvery = false,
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
        extra: [
          homeControllerProvider.overrideWith(
            () => _RecordingHome(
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

      expect(_RecordingHome.refreshedProviders, [remoteId]);
    });

    testWidgets('a refresh whose fetch fails says one subscription could not '
        'be updated', (tester) async {
      await pumpTable(tester);
      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);
      expect(find.byType(GlitchToast), findsNothing);

      _RecordingHome.fetchFails = true;
      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);

      expect(
        find.text(_labels.serverSelection.updateAllFailed(n: 1)),
        findsOneWidget,
      );
    });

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

      expect(_RecordingHome.refreshedEvery, 1);
      expect(_RecordingHome.pingedEvery, 1);
    });

    testWidgets('a control that is running turns and does not start twice', (
      tester,
    ) async {
      await pumpTable(tester, refreshing: (_) => {99}, pingingEvery: true);

      expect(_loading(tester, _labels.serverSelection.updateAll), isTrue);
      expect(_loading(tester, _labels.serverSelection.pingAll), isTrue);
      await tester.tap(
        findIconButton(_labels.serverSelection.updateAll),
        warnIfMissed: false,
      );
      await tester.tap(
        findIconButton(_labels.serverSelection.pingAll),
        warnIfMissed: false,
      );
      await pumpFrames(tester);

      expect(_RecordingHome.refreshedEvery, 0);
      expect(_RecordingHome.pingedEvery, 0);
    });

    testWidgets('says how many subscriptions failed, and says nothing when '
        'none did', (tester) async {
      await pumpTable(tester);
      await tester.tap(findIconButton(_labels.serverSelection.updateAll));
      await pumpFrames(tester);
      expect(find.byType(GlitchToast), findsNothing);

      _RecordingHome.failedToUpdate = 2;
      await tester.tap(findIconButton(_labels.serverSelection.updateAll));
      await pumpFrames(tester);

      expect(
        find.text(_labels.serverSelection.updateAllFailed(n: 2)),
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
          homeControllerProvider.overrideWith(_RecordingHome.new),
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

      expect(_RecordingHome.refreshedEvery, 1);
      expect(_RecordingHome.pingedEvery, 1);
    });

    testWidgets('a pull down refreshes every subscription', (tester) async {
      await openPicker(tester);

      await tester.fling(
        find.text('Remote'),
        const Offset(0, 300),
        1000,
      );
      await tester.pump(const Duration(milliseconds: 500));
      await pumpFrames(tester);

      expect(_RecordingHome.refreshedEvery, 1);
    });

    testWidgets('the summary of a provider refreshes that provider alone', (
      tester,
    ) async {
      await openPicker(tester);
      await tester.tap(find.text('Remote'));
      await pumpFrames(tester);

      await tester.tap(findIconButton(_labels.accessibility.update));
      await pumpFrames(tester);

      expect(_RecordingHome.refreshedProviders, [2]);
      expect(_RecordingHome.refreshedEvery, 0);
    });
  });
}
