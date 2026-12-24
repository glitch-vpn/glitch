// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/connect_button.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/play_button.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/sources/import_link.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/application/pasted_link_reader.dart';
import 'package:glitch/features/home/presentation/add_config_stepper.dart';
import 'package:glitch/features/home/presentation/no_servers_notice.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/features/home/presentation/subscription_details_body.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/empty_subscription_home.dart';
import '../../support/fake_device_network.dart';
import '../../support/first_run_host.dart';
import '../../support/no_servers_store.dart';
import '../../support/pump_screen.dart';
import '../../support/recording_url_launcher.dart';

final _t = AppLocale.en.translations;

typedef _Home = ({ShellMode mode, HomeStyle style});

const _homes = <String, _Home>{
  'the phone': (mode: ShellMode.mobile, style: HomeStyle.button),
  'the window': (mode: ShellMode.desktopSimple, style: HomeStyle.button),
  'the phone\'s List': (mode: ShellMode.mobile, style: HomeStyle.list),
  'the window\'s List': (mode: ShellMode.desktopSimple, style: HomeStyle.list),
  'the table': (mode: ShellMode.desktopAdvanced, style: HomeStyle.button),
  'the tablet': (mode: ShellMode.tablet, style: HomeStyle.button),
};

/// Records what Home asks for, and answers of servers that came.
class _Controller extends HomeController {
  _Controller(this.asked, {this.chosen});

  final List<String> asked;
  final ServerSelection? chosen;

  @override
  HomeState build() =>
      chosen == null ? super.build() : HomeState(selection: chosen);

  @override
  Future<Result<RefreshRefusals, RepositoryFailure>> refreshSubscription(
    int providerId,
  ) async {
    asked.add('update $providerId');
    return const Ok(RefreshRefusals(fetchFailed: true));
  }

  @override
  Future<Result<FirstFetch, RepositoryFailure>> replaceSubscriptionLink(
    int providerId,
    String url, {
    void Function(int providerId)? onCreated,
    bool Function()? cancelled,
  }) async {
    asked.add('replace $providerId $url');
    return Ok(FirstFetchFailed(providerId, unreachable));
  }

  @override
  Future<AddedSubscription?> arrivedSubscription(int providerId) async =>
      AddedSubscription(
        providerId: providerId,
        name: 'Spellbox VPN',
        serverCount: 3,
      );
}

void main() {
  setUpAll(loadAppFonts);

  late List<String> asked;
  setUp(() => asked = []);

  Finder update() =>
      find.widgetWithText(GlitchButton, _t.serverSelection.update);

  for (final MapEntry(key: name, value: home) in _homes.entries) {
    group(name, () {
      Future<NoServersStore> pump(
        WidgetTester tester,
        NoServers? noServers, {
        bool killSwitchHolds = false,
      }) async {
        final store = NoServersStore(emptySubscription(noServers));
        await pumpEmptySubscriptionHome(
          tester,
          store: store,
          mode: home.mode,
          style: home.style,
          killSwitchHolds: killSwitchHolds,
          extraOverrides: [
            homeControllerProvider.overrideWith(() => _Controller(asked)),
          ],
        );
        return store;
      }

      testWidgets('says why, when it tries, and updates on a press', (
        tester,
      ) async {
        await pump(tester, unreachable);

        expect(
          find.text(_t.subscription.noServers.unreachable),
          findsOneWidget,
        );
        expect(find.text(_t.home.empty.description), findsNothing);
        expect(
          find.textContaining(emptyHost, findRichText: true),
          findsWidgets,
        );
        expect(
          find.text(_t.subscription.triedAtNext(time: '13:04', next: '13:09')),
          findsOneWidget,
        );

        await tester.tap(update());
        await pumpFrames(tester);
        expect(asked, ['update 2']);
        expect(find.byType(GlitchToast), findsNothing);
      });

      testWidgets('shows a try of its own without moving the button', (
        tester,
      ) async {
        final store = await pump(tester, unreachable);
        final before = tester.getRect(update());
        store.fetching = {2};
        await pumpFrames(tester);

        expect(find.text(_t.addConfig.fetching), findsOneWidget);
        expect(find.text(_t.subscription.updating), findsOneWidget);
        expect(
          tester.getRect(
            find.descendant(
              of: find.byType(NoServersNotice),
              matching: find.byType(GlitchButton),
            ),
          ),
          before,
        );
      });

      testWidgets('reaches its details and its delete', (tester) async {
        await pump(tester, unreachable);
        await tester.tap(find.byType(GlitchOptionsMenu).last);
        await pumpFrames(tester);
        expect(find.text(_t.home.delete), findsOneWidget);
        await tester.tap(find.text(_t.serverSelection.details));
        await pumpFrames(tester);
        expect(find.byType(SubscriptionDetailsBody), findsOneWidget);
      });

      testWidgets('names the kill switch first, with nothing to press', (
        tester,
      ) async {
        await pump(tester, unreachable, killSwitchHolds: true);
        expect(find.text(_t.subscription.noServers.killSwitch), findsOneWidget);
        expect(find.text(_t.subscription.noServers.unreachable), findsNothing);
        expect(update(), findsNothing);
        expect(
          find.text(_t.subscription.triedAt(time: '13:04')),
          findsOneWidget,
        );
      });
    });
  }

  testWidgets('no connect can be pressed over an empty subscription', (
    tester,
  ) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: NoServersStore(emptySubscription(offline)),
    );
    expect(
      tester.widget<ConnectButton>(find.byType(ConnectButton)).onPressed,
      isNull,
    );
  });

  testWidgets('Play leaves a narrow List with nothing to play', (tester) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: NoServersStore(emptySubscription(offline)),
      style: HomeStyle.list,
      size: const Size(320, 640),
    );
    expect(find.byType(PlayButton), findsNothing);
  });

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets('the words come before the picture, $mode', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(deviceLimit)),
        mode: mode,
        size: mode == ShellMode.mobile ? const Size(320, 480) : null,
      );
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(update());
      await tester.ensureVisible(find.byType(GlitchOptionsMenu));
      await pumpFrames(tester);
      expect(find.byType(GlitchOptionsMenu).hitTestable(), findsOneWidget);
    });
  }

  testWidgets('one toast says that the servers are in, and Home has them', (
    tester,
  ) async {
    final store = NoServersStore(emptySubscription(offline));
    final groups = await pumpEmptySubscriptionHome(
      tester,
      store: store,
      extraOverrides: [
        homeControllerProvider.overrideWith(() => _Controller(asked)),
      ],
    );
    store.row = emptySubscription(null);
    groups.add([spellbox(servers: 3)]);
    await pumpFrames(tester);
    expect(find.byType(NoServersNotice), findsNothing);
    expect(find.text(_t.serverSelection.serverCount(n: 3)), findsOneWidget);

    groups.add([spellbox(servers: 4)]);
    await pumpFrames(tester);
    expect(find.byType(GlitchToast), findsOneWidget);
  });

  group('one of two', () {
    testWidgets('leaves Home to the provider that works', (tester) async {
      const chosen = SelectedServer(11);
      final store = NoServersStore(emptySubscription(refused));
      final groups = await pumpEmptySubscriptionHome(
        tester,
        store: store,
        groups: [workingProvider(), spellbox()],
        extraOverrides: [
          homeControllerProvider.overrideWith(
            () => _Controller(asked, chosen: chosen),
          ),
        ],
      );
      expect(find.byType(NoServersNotice), findsNothing);
      expect(find.text('Amsterdam 1'), findsOneWidget);

      store.row = emptySubscription(null);
      groups.add([workingProvider(), spellbox(servers: 3)]);
      await pumpFrames(tester);
      expect(find.text('Amsterdam 1'), findsOneWidget);
    });

    testWidgets('says why in the choice, and in its list\'s place', (
      tester,
    ) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(refused)),
        groups: [workingProvider(), spellbox()],
      );
      showServerSelection(tester.element(find.byType(Overlay).last));
      await pumpFrames(tester);
      final why = _t.addConfig.failure.rejected(status: 404);
      expect(find.text(why), findsOneWidget);
      await tester.tap(find.text(emptyHost));
      await pumpFrames(tester);
      expect(find.byType(NoServersNotice), findsOneWidget);
      expect(find.text(why), findsOneWidget);
    });

    testWidgets('says no internet once on the List', (tester) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(offline)),
        groups: [workingProvider(), spellbox()],
        style: HomeStyle.list,
        network: FakeDeviceNetwork()..offline = true,
        extraOverrides: [
          homeControllerProvider.overrideWith(
            () => _Controller(
              asked,
              chosen: const SelectedBalancer(ProviderGroupKey(2)),
            ),
          ),
        ],
      );
      expect(find.byType(NoServersNotice), findsOneWidget);
      expect(find.text(_t.common.noInternet), findsOneWidget);
    });
  });

  testWidgets('with several and no server, Home speaks for the last added', (
    tester,
  ) async {
    await pumpEmptySubscriptionHome(
      tester,
      store: NoServersStore(emptySubscription(offline, providerId: 3)),
      groups: [spellbox(id: 3), spellbox()],
    );
    expect(find.byType(NoServersNotice), findsOneWidget);
    expect(find.text(_t.common.noInternet), findsOneWidget);
    await tester.tap(find.text(emptyHost));
    await pumpFrames(tester);
    expect(find.byType(ProviderChoiceBody), findsOneWidget);
  });

  testWidgets('the first run says why, updates, and goes on with Next', (
    tester,
  ) async {
    await pumpFirstRun(
      tester,
      groups: [spellbox()],
      subscriptions: {2: emptySubscription(offline)},
      overrides: [
        homeControllerProvider.overrideWith(() => _Controller(asked)),
      ],
    );
    expect(find.text(_t.common.noInternet), findsOneWidget);
    expect(find.text(_t.serverSelection.serverCount(n: 0)), findsNothing);
    expect(find.text(_t.common.skip), findsNothing);
    await tester.tap(update());
    await pumpFrames(tester);
    expect(asked, ['update 2']);
  });

  group('the step', () {
    testWidgets('opens the provider\'s page, and the return asks again', (
      tester,
    ) async {
      final launcher = RecordingUrlLauncher()..install();
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(deviceLimit)),
        extraOverrides: [
          homeControllerProvider.overrideWith(() => _Controller(asked)),
        ],
      );
      await tester.tap(find.text(_t.serverSelection.account));
      await pumpFrames(tester);
      expect(launcher.launched, ['https://$emptyHost/account']);
      expect(asked, isEmpty);

      for (final state in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await pumpFrames(tester);
      expect(asked, ['update 2']);
    });

    Future<void> pasteLink(WidgetTester tester, String text) async {
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async =>
            call.method == 'Clipboard.getData' ? {'text': text} : null,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(refused)),
        extraOverrides: [
          homeControllerProvider.overrideWith(() => _Controller(asked)),
          pastedLinkReaderProvider.overrideWithValue(
            (text) async => pastedLinkFrom(text),
          ),
        ],
      );
      await tester.tap(find.text(_t.subscription.pasteLink));
      // The store answers on the real clock.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      await pumpFrames(tester);
    }

    testWidgets('puts a pasted link in the refused one\'s place', (
      tester,
    ) async {
      await pasteLink(tester, 'https://spellbox.io/sub/new');
      expect(asked, ['replace 2 https://spellbox.io/sub/new']);
    });

    testWidgets('hands any other text to the add stepper', (tester) async {
      await pasteLink(tester, 'hello');
      expect(asked, isEmpty);
      expect(find.byType(AddConfigStepperBody), findsOneWidget);
    });
  });
}
