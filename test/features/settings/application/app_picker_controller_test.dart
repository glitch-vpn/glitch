// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/vpn/installed_apps_source.dart';
import 'package:glitch/data/vpn/routing_rules_service.dart';
import 'package:glitch/features/settings/application/app_picker_controller.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart';
import 'package:mocktail/mocktail.dart';

class _FakeCore extends Mock implements GlitchVpnCore {}

const _chrome = AndroidAppInfo(packageName: 'com.chrome', appName: 'Chrome');
const _telegram = AndroidAppInfo(
  packageName: 'org.telegram.messenger',
  appName: 'Telegram',
);

void main() {
  setUpAll(() => registerFallbackValue(<String>[]));

  late _FakeCore core;

  setUp(() {
    core = _FakeCore();
    when(() => core.appsIcon(any(), any())).thenAnswer((_) async => {});
  });

  /// Answers the listing from [_chrome] + [_telegram], filtered by the query the
  /// source forwards, so a search is observable through the state alone.
  void answerListing() {
    when(
      () => core.appsListing(
        any(),
        query: any(named: 'query'),
        launchableOnly: any(named: 'launchableOnly'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((invocation) async {
      final query = invocation.namedArguments[#query] as String?;
      const all = [_chrome, _telegram];
      final items =
          query == null
              ? all
              : [
                for (final app in all)
                  if (app.appName.toLowerCase().contains(query.toLowerCase()))
                    app,
              ];
      return AndroidAppsPage(items: items, total: items.length);
    });
  }

  ProviderContainer harness(RoutingPlatform platform) {
    final container = ProviderContainer(
      overrides: [
        installedAppsSourceProvider.overrideWithValue(
          InstalledAppsSource(core: core, platform: platform),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(appPickerControllerProvider, (_, _) {});
    return container;
  }

  AppPickerState stateOf(ProviderContainer container) =>
      container.read(appPickerControllerProvider);

  test('opens loading, then settles into the mapped apps', () async {
    answerListing();
    final container = harness(RoutingPlatform.android);

    expect(stateOf(container), isA<AppPickerLoading>());

    await pumpEventQueue();

    final ready = stateOf(container) as AppPickerReady;
    expect(ready.apps.map((app) => app.value), [
      'com.chrome',
      'org.telegram.messenger',
    ]);
  });

  test('turning off «hide system apps» lists every package again', () async {
    answerListing();
    final container = harness(RoutingPlatform.android);
    await pumpEventQueue();
    verify(
      () => core.appsListing(
        any(),
        query: any(named: 'query'),
        launchableOnly: true,
        limit: any(named: 'limit'),
      ),
    ).called(1);

    container.read(hideSystemAppsProvider.notifier).set(false);
    await pumpEventQueue();

    verify(
      () => core.appsListing(
        any(),
        query: any(named: 'query'),
        launchableOnly: false,
        limit: any(named: 'limit'),
      ),
    ).called(1);
  });

  test('fills row artwork in behind the list', () async {
    answerListing();
    final bytes = Uint8List.fromList(const [1, 2, 3]);
    when(
      () => core.appsIcon(any(), any()),
    ).thenAnswer((_) async => {'com.chrome': bytes});

    final container = harness(RoutingPlatform.android);
    await pumpEventQueue();

    expect(
      (stateOf(container) as AppPickerReady).icons,
      containsPair('com.chrome', bytes),
    );
  });

  test('a debounced search re-queries behind the rows it has', () async {
    answerListing();
    final container = harness(RoutingPlatform.android);
    await pumpEventQueue();

    final states = <AppPickerState>[];
    container.listen(
      appPickerControllerProvider,
      (_, next) => states.add(next),
    );

    container.read(appPickerControllerProvider.notifier).search('tele');
    // Past the 250ms debounce window.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    await pumpEventQueue();

    expect(states, isNot(contains(isA<AppPickerLoading>())));
    expect(
      (stateOf(container) as AppPickerReady).apps.map((app) => app.value),
      ['org.telegram.messenger'],
    );
  });

  test('an empty listing is loaded-and-empty, not still loading', () async {
    when(
      () => core.appsListing(
        any(),
        query: any(named: 'query'),
        launchableOnly: any(named: 'launchableOnly'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) async => const AndroidAppsPage(items: [], total: 0));

    final container = harness(RoutingPlatform.android);
    await pumpEventQueue();

    expect(stateOf(container), isA<AppPickerReady>());
    expect((stateOf(container) as AppPickerReady).apps, isEmpty);
  });

  test(
    'an unsupported platform surfaces the failure, not an empty list',
    () async {
      // The default test target is Android, so a desktop platform stands in for
      // an OS the plugin has no installed-apps backend for.
      final container = harness(RoutingPlatform.desktop);
      await pumpEventQueue();

      expect(
        (stateOf(container) as AppPickerUnavailable).failure,
        isA<InstalledAppsUnsupported>(),
      );
    },
  );

  ProviderContainer openPicker() {
    final container = ProviderContainer(
      overrides: [
        installedAppsSourceProvider.overrideWithValue(
          InstalledAppsSource(core: core, platform: RoutingPlatform.android),
        ),
      ],
    );
    container.listen(appPickerControllerProvider, (_, _) {});
    return container;
  }

  test('a load that ends after the picker has gone is dropped', () async {
    final listing = Completer<AndroidAppsPage>();
    when(
      () => core.appsListing(
        any(),
        query: any(named: 'query'),
        launchableOnly: any(named: 'launchableOnly'),
        limit: any(named: 'limit'),
      ),
    ).thenAnswer((_) => listing.future);

    final closedWhileListing = openPicker();
    await pumpEventQueue();
    closedWhileListing.dispose();
    listing.complete(const AndroidAppsPage(items: [_chrome], total: 1));
    await pumpEventQueue();

    answerListing();
    final icons = Completer<Map<String, Uint8List>>();
    when(() => core.appsIcon(any(), any())).thenAnswer((_) => icons.future);
    final closedWhileIconsLoad = openPicker();
    await pumpEventQueue();
    expect(stateOf(closedWhileIconsLoad), isA<AppPickerReady>());

    closedWhileIconsLoad.dispose();
    icons.complete({
      'com.chrome': Uint8List.fromList(const [1, 2, 3]),
    });
    await pumpEventQueue();
  });

  test('a core that throws surfaces a core error', () async {
    when(
      () => core.appsListing(
        any(),
        query: any(named: 'query'),
        launchableOnly: any(named: 'launchableOnly'),
        limit: any(named: 'limit'),
      ),
    ).thenThrow(Exception('platform channel died'));

    final container = harness(RoutingPlatform.android);
    await pumpEventQueue();

    expect(
      (stateOf(container) as AppPickerUnavailable).failure,
      isA<InstalledAppsCoreError>(),
    );
  });
}
