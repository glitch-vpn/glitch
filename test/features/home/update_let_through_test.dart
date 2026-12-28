// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/home_shell.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/ui/own_route.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/subscription_repository.dart';
import 'package:glitch/data/sources/incoming_link.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/add_config_panel.dart';
import 'package:glitch/features/home/presentation/server_actions.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/features/home/presentation/subscription_details_body.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/ended_leave.dart';
import '../../support/fixtures.dart';
import '../../support/home_harness.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/no_servers_store.dart';
import '../../support/pump_screen.dart';

final _t = AppLocale.en.translations;
final _words = _t.subscription.noServers;
final _letThrough = _words.letThrough;

typedef _Refreshed = Result<RefreshRefusals, RepositoryFailure>;

/// Refuses what goes without a leave while [refuses], and answers the rest with
/// [answers] in turn, then with servers.
class _Controller extends HomeController {
  _Controller(this.answers, {this.refuses = true});

  final List<_Refreshed> answers;
  final bool refuses;
  final asked = <(int, FetchLeave?)>[];

  /// Holds an answer back until it completes.
  Completer<void>? answering;

  @override
  Future<_Refreshed> refreshSubscription(
    int providerId, {
    FetchLeave? letThrough,
  }) async {
    asked.add((providerId, letThrough));
    if (letThrough == null && refuses) return const Err(KillSwitchHolding());
    await answering?.future;
    final _Refreshed answer =
        answers.isEmpty ? const Ok(RefreshRefusals.empty) : answers.removeAt(0);
    endLeave(letThrough, answer);
    return answer;
  }

  @override
  Future<Result<EveryRefresh, RepositoryFailure>>
  refreshEverySubscription() async => const Err(KillSwitchHolding());
}

void main() {
  setUpAll(loadAppFonts);
  const windows = TargetPlatformVariant({TargetPlatform.windows});
  const host = 'panel.example.com';
  final own = letThroughOriginOf('https://$host/sub')!;
  final cdn = fetchOriginOf(Uri.parse('https://cdn.example.com/list'));

  /// The table over subscriptions that have servers.
  Future<_Controller> pump(
    WidgetTester tester, {
    List<_Refreshed> answers = const [],
    KillSwitchHold? hold,
    Map<int, SubscriptionWithProvider>? subscriptions,
    bool refuses = true,
    ShellMode mode = ShellMode.desktopAdvanced,
    NoServersStore? store,
  }) async {
    final controller = _Controller([...answers], refuses: refuses);
    final held = hold ?? KillSwitchHold();
    final rows = subscriptions ?? {1: subscriptionWithProvider()};
    await pumpHome(
      tester,
      mode: mode,
      root: const HomeShell(animate: false),
      overrides: [
        ...homeOverrides(
          vpn: held.vpn,
          groups: [
            for (final id in rows.keys)
              ProviderWithServers(
                provider: subscriptionProvider(id, 'Provider $id'),
                servers: [savedServer(id * 10, 'Server $id', providerId: id)],
              ),
          ],
          subscriptions: rows,
          noServersStore: store,
        ),
        ...held.stateOverrides,
        homeCollectingProvider.overrideWithValue(false),
        homeControllerProvider.overrideWith(() => controller),
      ],
    );
    return controller;
  }

  Finder inToast(String label) => find.descendant(
    of: find.byType(GlitchToast),
    matching: find.widgetWithText(GlitchButton, label),
  );
  String said(WidgetTester tester) =>
      tester.widget<GlitchToast>(find.byType(GlitchToast)).message!;
  final held = '${_words.killSwitch}\n${_letThrough.onceTo(host: host)}';

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(inToast(label));
    await pumpFrames(tester);
  }

  testWidgets(
    'a moved update asks only the new origin on its second press',
    (tester) async {
      final controller = await pump(
        tester,
        answers: [failedUpdateEndedBy(NeedsNewAddress(cdn))],
      );
      await tester.tap(find.byTooltip(_t.accessibility.update).first);
      await pumpFrames(tester);
      await press(tester, _letThrough.allow);
      await press(tester, _letThrough.allow);
      expect(controller.asked.last.$2!.origins, {cdn});
      expect(controller.asked.last.$2!.forMove, isTrue);
    },
    variant: windows,
  );

  testWidgets('the group\'s Refresh offers one download, and a redirect asks '
      'again', (tester) async {
    final controller = await pump(
      tester,
      answers: [failedUpdateEndedBy(NeedsOrigin(cdn))],
    );
    await tester.tap(find.byTooltip(_t.accessibility.update).first);
    await pumpFrames(tester);
    expect(said(tester), held);
    expect(controller.asked, [(1, null)]);

    await press(tester, _letThrough.allow);
    expect(controller.asked.last.$2!.origins, {own});
    expect(
      said(tester),
      '${_letThrough.redirect(host: cdn.host)}\n${_letThrough.once}',
    );

    await press(tester, _letThrough.allow);
    expect(controller.asked.last.$2!.origins, {own, cdn});
    expect(find.byType(GlitchToast), findsNothing);
  }, variant: windows);

  testWidgets('the details\' Update offers the same', (tester) async {
    await pump(tester);
    showSubscriptionDetails(tester.element(find.byType(Overlay).last), 1);
    await pumpFrames(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(SubscriptionDetailsBody),
        matching: find.bySemanticsLabel(_t.accessibility.update),
      ),
    );
    await pumpFrames(tester);
    expect(said(tester), held);
    expect(inToast(_letThrough.allow), findsOneWidget);
  }, variant: windows);

  testWidgets('a failed connection to the only server leads to Allow', (
    tester,
  ) async {
    final controller = await pump(
      tester,
      mode: ShellMode.desktopSimple,
      hold: KillSwitchHold(phase: ConnectionPhase.error),
    );
    ProviderScope.containerOf(tester.element(find.byType(HomeShell)))
        .read(standingConnectFailureProvider.notifier)
        .tell(const NoEngineCarriesGroup());
    await pumpFrames(tester);
    await tester.tap(
      find.widgetWithText(GlitchButton, _t.serverSelection.update),
    );
    await pumpFrames(tester);
    expect(said(tester), held);
    await press(tester, _letThrough.allow);
    expect(controller.asked.last.$2!.origins, {own});
    expect(
      find.widgetWithText(GlitchButton, _t.home.empty.action),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(GlitchButton, _t.serverSelection.update),
      findsNothing,
    );
  }, variant: windows);

  testWidgets('the Kill switch button on an update closes Details', (
    tester,
  ) async {
    await pump(tester, hold: KillSwitchHold(supported: false));
    showSubscriptionDetails(tester.element(find.byType(Overlay).last), 1);
    await pumpFrames(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(SubscriptionDetailsBody),
        matching: find.bySemanticsLabel(_t.accessibility.update),
      ),
    );
    await pumpFrames(tester);
    await press(tester, _t.settings.killSwitch.title);
    expect(find.byType(SubscriptionDetailsBody), findsNothing);
    expect(
      find.text(_t.settings.killSwitch.title).hitTestable(),
      findsOneWidget,
    );
  }, variant: windows);

  testWidgets('a cut download says so, and Try again asks anew', (
    tester,
  ) async {
    final controller = await pump(
      tester,
      answers: [failedUpdateEndedBy(const BrokenOff())],
    );
    await tester.tap(find.byTooltip(_t.accessibility.update).first);
    await pumpFrames(tester);
    await press(tester, _letThrough.allow);
    expect(said(tester), _letThrough.interrupted);

    await press(tester, _t.appUpdate.tryAgain);
    expect(controller.asked.last, (1, null));
    expect(said(tester), held);
  }, variant: windows);

  testWidgets('an offer pressed after the switch went off is an ordinary '
      'update', (tester) async {
    final hold = KillSwitchHold();
    final controller = await pump(tester, hold: hold);
    await tester.tap(find.byTooltip(_t.accessibility.update).first);
    await pumpFrames(tester);
    hold.killSwitch.setOn(false);
    await pumpFrames(tester);
    await press(tester, _letThrough.allow);
    expect(controller.asked, [(1, null), (1, null)]);
  }, variant: windows);

  testWidgets('a lost link offers it once the address did not answer', (
    tester,
  ) async {
    await pump(
      tester,
      hold: KillSwitchHold(phase: ConnectionPhase.connected, linkLost: true),
      refuses: false,
      answers: [const Ok(RefreshRefusals(fetchFailed: true, unanswered: true))],
    );
    await tester.tap(find.byTooltip(_t.accessibility.update).first);
    await pumpFrames(tester);
    expect(said(tester), held);
  }, variant: windows);

  testWidgets('a provider that refused over a lost link is not asked again '
      'past the kill switch', (tester) async {
    await pump(
      tester,
      hold: KillSwitchHold(phase: ConnectionPhase.connected, linkLost: true),
      refuses: false,
      answers: [const Ok(RefreshRefusals(fetchFailed: true))],
    );
    await tester.tap(find.byTooltip(_t.accessibility.update).first);
    await pumpFrames(tester);
    expect(
      said(tester),
      'Example VPN\n${_t.serverSelection.updateAllFailed(n: 1)}',
    );
    expect(inToast(_letThrough.allow), findsNothing);
  }, variant: windows);

  Future<void> updateAll(WidgetTester tester, _Controller controller) async {
    refreshEverySubscription(
      tester.element(find.byType(HomeShell).first),
      controller,
    ).ignore();
    await pumpFrames(tester);
  }

  testWidgets('Update all over one subscription offers its download', (
    tester,
  ) async {
    final controller = await pump(tester);
    await updateAll(tester, controller);
    expect(said(tester), held);
  }, variant: windows);

  testWidgets('Update all over one subscription offers it over a lost link '
      'too', (tester) async {
    final controller = await pump(
      tester,
      hold: KillSwitchHold(phase: ConnectionPhase.connected, linkLost: true),
      refuses: false,
      answers: [const Ok(RefreshRefusals(fetchFailed: true, unanswered: true))],
    );
    await updateAll(tester, controller);
    expect(controller.asked, [(1, null)]);
    expect(said(tester), held);
  }, variant: windows);

  testWidgets('an address that did not answer says so on another page', (
    tester,
  ) async {
    final controller = await pump(
      tester,
      hold: KillSwitchHold(phase: ConnectionPhase.connected, linkLost: true),
      refuses: false,
      answers: [const Ok(RefreshRefusals(fetchFailed: true, unanswered: true))],
    );
    controller.answering = Completer();
    await tester.tap(find.byTooltip(_t.accessibility.update).first);
    await pumpFrames(tester);
    ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    ).read(shellControllerProvider.notifier).select(ShellDestination.info);
    await pumpFrames(tester);

    controller.answering!.complete();
    await pumpFrames(tester);
    expect(said(tester), held);
  }, variant: windows);

  group('the Kill switch button, pressed over what was opened since,', () {
    BuildContext page(WidgetTester tester) =>
        tester.element(find.byType(HomeShell));

    Future<void> hold(WidgetTester tester) async {
      final controller = await pump(
        tester,
        mode: ShellMode.desktopSimple,
        subscriptions: {
          for (final id in [1, 2]) id: subscriptionWithProvider(providerId: id),
        },
      );
      await updateAll(tester, controller);
    }

    void expectRow() => expect(
      find.text(_t.settings.killSwitch.title).hitTestable(),
      findsOneWidget,
    );

    testWidgets('closes a panel and the question over it', (tester) async {
      await hold(tester);
      showServerSelection(page(tester)).ignore();
      await pumpFrames(tester);
      showGlitchDialog(
        page(tester),
        title: 'Question',
        cancel: 'No',
        verb: 'Yes',
        mode: ShellMode.desktopSimple,
      ).ignore();
      await pumpFrames(tester);

      await press(tester, _t.settings.killSwitch.title);
      expect(find.byType(GlitchDialog), findsNothing);
      expect(find.byType(ProviderChoiceBody), findsNothing);
      expectRow();
    }, variant: windows);

    for (final (name, onBack) in [
      ('a panel', null),
      ('a later step of a panel', () {}),
    ]) {
      testWidgets('leaves $name that asks before it closes', (tester) async {
        await hold(tester);
        showGlitchPanel<void>(
          page(tester),
          mode: ShellMode.desktopSimple,
          builder:
              (_) => GlitchPanelContent(
                title: 'Report',
                onBack: onBack,
                body: PopScope<Object?>(
                  canPop: false,
                  child: const Text('Unsaved'),
                ),
              ),
        ).ignore();
        await pumpFrames(tester);

        await press(tester, _t.settings.killSwitch.title);
        expect(find.text('Unsaved'), findsOneWidget);
        closeOwnRoute(tester.element(find.text('Unsaved')));
        await pumpFrames(tester);
        expectRow();
      }, variant: windows);
    }

    testWidgets('closes a panel at a later step', (tester) async {
      await hold(tester);
      showGlitchPanel<void>(
        page(tester),
        mode: ShellMode.desktopSimple,
        builder:
            (_) => GlitchPanelContent(
              title: 'Servers',
              onBack: () {},
              body: const Text('A later step'),
            ),
      ).ignore();
      await pumpFrames(tester);

      await press(tester, _t.settings.killSwitch.title);
      expect(find.text('A later step'), findsNothing);
      expectRow();
    }, variant: windows);
  });

  testWidgets('Update all over several leads to the kill switch', (
    tester,
  ) async {
    final controller = await pump(
      tester,
      mode: ShellMode.desktopSimple,
      subscriptions: {
        for (final id in [1, 2]) id: subscriptionWithProvider(providerId: id),
      },
    );
    showServerSelection(tester.element(find.byType(Overlay).last));
    await pumpFrames(tester);
    await tester.tap(find.byTooltip(_t.serverSelection.updateAll).last);
    await pumpFrames(tester);
    expect(said(tester), '${_words.killSwitch}\n${_words.connectOrTurnOff}');
    await press(tester, _t.settings.killSwitch.title);
    expect(
      ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      ).read(shellControllerProvider).destination,
      ShellDestination.settings,
    );
    expect(find.byType(ProviderChoiceBody), findsNothing);
    expect(
      find.text(_t.settings.killSwitch.title).hitTestable(),
      findsOneWidget,
    );
    expect(controller.asked, isEmpty);
  }, variant: windows);

  testWidgets('a stepper closed for the kill switch\'s row leaves its link to '
      'the next one', (tester) async {
    const link = 'https://192.168.1.1/sub/8f3ac91e2b7d';
    await pump(tester);
    final open = ProviderScope.containerOf(
      tester.element(find.byType(HomeShell)),
    ).read(openAddConfigProvider);
    open.keptLink = IncomingConfigs(link, servers: const []);

    await tester.tap(find.bySemanticsLabel(_t.accessibility.add));
    await pumpFrames(tester);
    expect(open.flow!.input.text, link);
    expect(open.keptLink, isNull);
  }, variant: windows);
}
