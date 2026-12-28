// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/services.dart';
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
import 'package:glitch/core/ui/glyph_slot.dart';
import 'package:glitch/core/ui/own_route.dart';
import 'package:glitch/data/connect_cause.dart';
import 'package:glitch/data/db/tables.dart' show ConnectionMode;
import 'package:glitch/data/live_session.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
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
final _asks = _t.subscription.bypassKillSwitch;

typedef _Refreshed = Result<RefreshRefusals, RepositoryFailure>;

/// Refuses what goes without a leave while [refuses], and answers the rest with
/// [answers] in turn, then with servers.
class _Controller extends HomeController {
  _Controller(this.answers, {this.refuses = true});

  final List<_Refreshed> answers;
  final bool refuses;
  final asked = <(int, FetchLeave?)>[];

  /// The leaves each Update all went with.
  final rounds = <Map<int, FetchLeave>?>[];
  LetThroughEnd? roundEnd;

  /// Those whose own servers bring the update; null leaves it to the controller.
  Set<int>? broughtByOwn;
  final triedOwn = <Set<int>>[];
  Set<int>? leftOut;
  bool Function()? stillWanted;

  @override
  Future<EveryRefresh> refreshWithoutAsking(Set<int> providerIds) async {
    final brought = broughtByOwn;
    if (brought == null) return super.refreshWithoutAsking(providerIds);
    triedOwn.add(providerIds);
    return {
      for (final id in providerIds.intersection(brought))
        id: RefreshRefusals.empty,
    };
  }

  @override
  Future<_Refreshed> refreshSubscription(
    int providerId, {
    FetchLeave? letThrough,
  }) async {
    asked.add((providerId, letThrough));
    if (letThrough == null && refuses) return const Err(KillSwitchHolding());
    final _Refreshed answer =
        answers.isEmpty ? const Ok(RefreshRefusals.empty) : answers.removeAt(0);
    endLeave(letThrough, answer);
    return answer;
  }

  @override
  Future<Result<EveryRefresh, RepositoryFailure>> refreshEverySubscription({
    Map<int, FetchLeave>? letThrough,
    Set<int> except = const {},
    bool Function()? stillWanted,
  }) async {
    this.stillWanted = stillWanted;
    rounds.add(letThrough);
    leftOut = except;
    if (letThrough == null && refuses) return const Err(KillSwitchHolding());
    final end = roundEnd;
    if (end != null) letThrough!.values.first.end = end;
    return Ok({
      if (end == null)
        for (final id in letThrough?.keys ?? const <int>[])
          id: RefreshRefusals.empty,
    });
  }
}

void main() {
  setUpAll(loadAppFonts);
  const windows = TargetPlatformVariant({TargetPlatform.windows});
  const host = 'panel.example.com';
  final own = letThroughOriginOf('https://$host/sub')!;
  final cdn = fetchOriginOf(Uri.parse('http://cdn.example.com/list'));
  final unavailable =
      '${_t.settings.killSwitch.unavailable}\n${_words.restartComputer}';

  /// The table over subscriptions that have servers.
  Future<_Controller> pump(
    WidgetTester tester, {
    List<_Refreshed> answers = const [],
    KillSwitchHold? hold,
    Map<int, SubscriptionWithProvider>? subscriptions,
    bool refuses = true,
    ShellMode mode = ShellMode.desktopAdvanced,
    NoServersStore? store,
    bool hasServers = true,
    AppPreferences? chosen,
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
                servers: [
                  if (hasServers)
                    savedServer(id * 10, 'Server $id', providerId: id),
                ],
              ),
          ],
          subscriptions: rows,
          noServersStore: store,
          preferences: chosen,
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

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(inToast(label));
    await pumpFrames(tester);
  }

  Future<void> answer(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(GlitchDialog),
        matching: find.widgetWithText(GlitchButton, label),
      ),
    );
    await pumpFrames(tester);
  }

  final update = _t.serverSelection.update;
  final cancel = _t.common.cancel;
  Future<void> refreshGroup(WidgetTester tester) async {
    await tester.tap(find.byTooltip(_t.accessibility.update).first);
    await pumpFrames(tester);
  }

  void expectQuestion(
    WidgetTester tester,
    String request, {
    String name = 'Example VPN',
    bool canConnect = true,
  }) {
    final dialog = tester.widget<GlitchDialog>(find.byType(GlitchDialog));
    expect(dialog.title, _asks.update(name: name));
    expect(
      dialog.body,
      canConnect ? _asks.connectToUpdate(request: request) : request,
    );
    expect(find.byType(GlitchToast), findsNothing);
  }

  testWidgets('the group\'s Refresh asks, and once more before a redirect over '
      'plain http', (tester) async {
    final controller = await pump(
      tester,
      answers: [failedUpdateEndedBy(NeedsOrigin(cdn))],
    );
    await refreshGroup(tester);
    expectQuestion(tester, _asks.request(host: host));
    expect(controller.asked, isEmpty);

    await answer(tester, update);
    expect(controller.asked.single.$2!.origins, {own});
    expectQuestion(tester, _asks.requestUnencrypted(host: cdn.host));

    await answer(tester, update);
    expect(controller.asked.last.$2!.origins, {own, cdn});
    expect(find.byType(GlitchDialog), findsNothing);
    expect(find.byType(GlitchToast), findsNothing);
  }, variant: windows);

  testWidgets('Cancel updates nothing and says nothing', (tester) async {
    final controller = await pump(
      tester,
      answers: [failedUpdateEndedBy(NeedsOrigin(cdn))],
    );
    await refreshGroup(tester);
    await answer(tester, cancel);
    expect(controller.asked, isEmpty);
    expect(find.byType(GlitchToast), findsNothing);

    await refreshGroup(tester);
    await answer(tester, update);
    await answer(tester, cancel);
    expect(controller.asked, hasLength(1));
    expect(find.byType(GlitchDialog), findsNothing);
    expect(find.byType(GlitchToast), findsNothing);
  }, variant: windows);

  testWidgets(
    'the question names the address the store has now, with its port',
    (tester) async {
      await pump(
        tester,
        hold: KillSwitchHold(address: 'http://new.example.com:8443/list'),
      );
      await refreshGroup(tester);
      expectQuestion(
        tester,
        _asks.requestUnencrypted(host: 'new.example.com:8443'),
      );
    },
    variant: windows,
  );

  testWidgets('a long name is cut, so the end of the question is read', (
    tester,
  ) async {
    await pump(
      tester,
      subscriptions: {
        1: subscriptionWithProvider(
          providerName: 'Northern Lights Private Network',
        ),
      },
    );
    await refreshGroup(tester);
    expectQuestion(
      tester,
      _asks.request(host: host),
      name: 'Northern Lights Private…',
    );
  }, variant: windows);

  testWidgets('with no server at all nobody is sent to connect', (
    tester,
  ) async {
    await pump(tester, hasServers: false, mode: ShellMode.desktopSimple);
    unawaited(refreshProvider(tester.element(find.byType(HomeShell)), 1));
    await pumpFrames(tester);
    expectQuestion(tester, _asks.request(host: host), canConnect: false);
  }, variant: windows);

  for (final mode in [ConnectionMode.proxy, ConnectionMode.systemProxy]) {
    testWidgets('with ${mode.name} chosen, which the switch refuses, nobody is '
        'sent to connect', (tester) async {
      await pump(tester, chosen: preferences(connectionMode: mode));
      await refreshGroup(tester);
      expectQuestion(tester, _asks.request(host: host), canConnect: false);
    }, variant: windows);
  }

  testWidgets('a second press at once asks no second question', (tester) async {
    final addressRead = Completer<void>();
    final controller = await pump(
      tester,
      hold: KillSwitchHold(addressRead: addressRead.future),
    );
    final refresh = find.byTooltip(_t.accessibility.update).first;
    await tester.tap(refresh);
    await tester.tap(refresh);
    addressRead.complete();
    await pumpFrames(tester);
    expect(find.byType(GlitchDialog), findsOneWidget);
    await answer(tester, update);
    expect(find.byType(GlitchDialog), findsNothing);
    expect(controller.asked, hasLength(1));

    await refreshGroup(tester);
    expect(find.byType(GlitchDialog), findsOneWidget);
  }, variant: windows);

  for (final label in [cancel, update]) {
    testWidgets('the focus is back on what was pressed after $label', (
      tester,
    ) async {
      await pump(tester);
      final pressed = Focus.of(
        tester.element(
          find.descendant(
            of: find.byTooltip(_t.accessibility.update).first,
            matching: find.byType(GlyphSlot),
          ),
        ),
      )..requestFocus();
      await tester.pump();
      expect(pressed.hasPrimaryFocus, isTrue);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpFrames(tester);
      expect(find.byType(GlitchDialog), findsOneWidget);
      expect(pressed.hasPrimaryFocus, isFalse);

      if (label == update) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      }
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpFrames(tester);
      expect(find.byType(GlitchDialog), findsNothing);
      expect(pressed.hasPrimaryFocus, isTrue);
    }, variant: windows);
  }

  testWidgets('the details\' Update asks the same', (tester) async {
    final controller = await pump(tester);
    showSubscriptionDetails(tester.element(find.byType(Overlay).last), 1);
    await pumpFrames(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(SubscriptionDetailsBody),
        matching: find.bySemanticsLabel(_t.accessibility.update),
      ),
    );
    await pumpFrames(tester);
    expectQuestion(tester, _asks.request(host: host));
    await answer(tester, update);
    expect(controller.asked.single.$2!.origins, {own});
    expect(find.byType(SubscriptionDetailsBody), findsOneWidget);
  }, variant: windows);

  testWidgets(
    'a failed connection to the only server leads to the question, which does '
    'not send back to it',
    (tester) async {
      final controller = await pump(
        tester,
        mode: ShellMode.desktopSimple,
        hold: KillSwitchHold(phase: ConnectionPhase.error),
      );
      ProviderScope.containerOf(tester.element(find.byType(HomeShell)))
          .read(standingConnectFailureProvider.notifier)
          .tell(const NoEngineCarriesGroup());
      await pumpFrames(tester);
      await tester.tap(find.widgetWithText(GlitchButton, update));
      await pumpFrames(tester);
      expectQuestion(tester, _asks.request(host: host), canConnect: false);
      await answer(tester, update);
      expect(controller.asked.single.$2!.origins, {own});
      expect(
        find.widgetWithText(GlitchButton, _t.home.empty.action),
        findsOneWidget,
      );
      expect(find.widgetWithText(GlitchButton, update), findsNothing);
    },
    variant: windows,
  );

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
    await refreshGroup(tester);
    await answer(tester, update);
    expect(said(tester), _words.letThrough.interrupted);

    await press(tester, _t.appUpdate.tryAgain);
    expect(controller.asked, hasLength(1));
    expect(find.byType(GlitchDialog), findsOneWidget);
  }, variant: windows);

  testWidgets('a service that does not start is told, and Try again sends what '
      'was allowed', (tester) async {
    final controller = await pump(
      tester,
      answers: [failedUpdateEndedBy(const NoServiceAnswer())],
    );
    await refreshGroup(tester);
    await answer(tester, update);
    expect(said(tester), unavailable);

    await press(tester, _t.appUpdate.tryAgain);
    expect(find.byType(GlitchDialog), findsNothing);
    expect(controller.asked.last.$2!.origins, {own});
  }, variant: windows);

  testWidgets(
    'Update pressed after the switch went off is an ordinary update',
    (tester) async {
      final hold = KillSwitchHold();
      final controller = await pump(tester, hold: hold, refuses: false);
      await refreshGroup(tester);
      hold.killSwitch.setOn(false);
      await pumpFrames(tester);
      await answer(tester, update);
      expect(controller.asked, [(1, null)]);
    },
    variant: windows,
  );

  for (final (phase, way) in [
    (ConnectionPhase.connected, 'goes through the VPN'),
    (ConnectionPhase.error, 'goes with the leave given'),
  ]) {
    testWidgets('an answer given while a connect runs waits for it, and on '
        '${phase.name} $way', (tester) async {
      final hold = KillSwitchHold();
      final controller = await pump(tester, hold: hold, refuses: false);
      await refreshGroup(tester);
      hold.phase = ConnectionPhase.connecting;
      await pumpFrames(tester);
      await answer(tester, update);
      expect(controller.asked, isEmpty);

      hold.phase = phase;
      await pumpFrames(tester);
      expect(
        controller.asked.single.$2?.origins,
        phase == ConnectionPhase.connected ? isNull : {own},
      );
      expect(find.byType(GlitchDialog), findsNothing);
    }, variant: windows);
  }

  testWidgets('a lost link asks at once, and sends nobody to connect', (
    tester,
  ) async {
    final controller = await pump(
      tester,
      hold: KillSwitchHold(phase: ConnectionPhase.connected, linkLost: true),
      refuses: false,
    );
    await refreshGroup(tester);
    expectQuestion(tester, _asks.request(host: host), canConnect: false);
    expect(controller.asked, isEmpty);
  }, variant: windows);

  testWidgets('a VPN that is up asks nothing', (tester) async {
    final controller = await pump(
      tester,
      hold: KillSwitchHold(phase: ConnectionPhase.connected),
      refuses: false,
    );
    await refreshGroup(tester);
    expect(find.byType(GlitchDialog), findsNothing);
    expect(controller.asked, [(1, null)]);
  }, variant: windows);

  Future<void> updateAll(WidgetTester tester, _Controller controller) async {
    refreshEverySubscription(
      tester.element(find.byType(HomeShell).first),
      controller,
    ).ignore();
    await pumpFrames(tester);
  }

  testWidgets('Update all is wanted for as long as its page is open', (
    tester,
  ) async {
    final controller = await pump(
      tester,
      hold: KillSwitchHold(phase: ConnectionPhase.connected),
      refuses: false,
      subscriptions: {
        for (final id in [1, 2]) id: subscriptionWithProvider(providerId: id),
      },
    );
    final navigator = Navigator.of(
      tester.element(find.byType(HomeShell).first),
    );
    const page = Key('page');
    navigator
        .push(
          PageRouteBuilder<void>(
            pageBuilder: (_, _, _) => const SizedBox(key: page),
          ),
        )
        .ignore();
    await pumpFrames(tester);
    refreshEverySubscription(
      tester.element(find.byKey(page)),
      controller,
    ).ignore();
    await pumpFrames(tester);

    expect(controller.stillWanted!(), isTrue);
    navigator.pop();
    expect(controller.stillWanted!(), isFalse);
    await pumpFrames(tester);
  }, variant: windows);

  final several = {
    for (final id in [1, 2]) id: subscriptionWithProvider(providerId: id),
  };

  testWidgets('Update all over one subscription asks about it by its name', (
    tester,
  ) async {
    final controller = await pump(tester);
    await updateAll(tester, controller);
    expectQuestion(tester, _asks.request(host: host));
  }, variant: windows);

  for (final (address, request, isEncrypted) in [
    ('https://panel.example.com/sub', _asks.requests, true),
    ('http://panel.example.com/sub', _asks.requestsPartlyUnencrypted, false),
  ]) {
    testWidgets('Update all over several asks once, $address', (tester) async {
      final controller = await pump(
        tester,
        subscriptions: several,
        hold: KillSwitchHold(address: address),
      );
      await updateAll(tester, controller);
      final dialog = tester.widget<GlitchDialog>(find.byType(GlitchDialog));
      expect(dialog.title, _asks.updateAll);
      expect(dialog.body, _asks.connectToUpdate(request: request));

      await answer(tester, _t.serverSelection.updateAll);
      final leaves = controller.rounds.single!;
      expect(leaves.keys, [1, 2]);
      expect(leaves[1], isNot(same(leaves[2])));
      for (final leave in leaves.values) {
        expect(leave.origins, {letThroughOriginOf(address)});
        expect(leave.allows(cdn), !isEncrypted);
      }
      expect(find.byType(GlitchDialog), findsNothing);
      expect(find.byType(GlitchToast), findsNothing);
    }, variant: windows);
  }

  testWidgets('what the subscription\'s own servers brought is asked about by '
      'nobody', (tester) async {
    final controller = await pump(tester)
      ..broughtByOwn = {1};
    await refreshGroup(tester);
    expect(controller.triedOwn, [
      {1},
    ]);
    expect(controller.asked, isEmpty);
    expect(find.byType(GlitchDialog), findsNothing);
    expect(find.byType(GlitchToast), findsNothing);
  }, variant: windows);

  testWidgets('the question comes where none of them did, and a redirect does '
      'not try them again', (tester) async {
    final controller = await pump(
        tester,
        answers: [failedUpdateEndedBy(NeedsOrigin(cdn))],
      )
      ..broughtByOwn = {};
    await refreshGroup(tester);
    expectQuestion(tester, _asks.request(host: host));
    await answer(tester, update);
    expect(find.byType(GlitchDialog), findsOneWidget);
    expect(controller.triedOwn, hasLength(1));
  }, variant: windows);

  testWidgets('Update all asks once about those left', (tester) async {
    final controller = await pump(tester, subscriptions: several)
      ..broughtByOwn = {1};
    await updateAll(tester, controller);
    expect(find.byType(GlitchDialog), findsOneWidget);
    await answer(tester, _t.serverSelection.updateAll);
    expect(controller.rounds.single!.keys, [2]);
    expect(controller.leftOut, {1});

    controller.broughtByOwn = {1, 2};
    await updateAll(tester, controller);
    expect(find.byType(GlitchDialog), findsNothing);
    expect(controller.rounds, hasLength(1));
  }, variant: windows);

  for (final phase in [ConnectionPhase.connected, ConnectionPhase.error]) {
    testWidgets('Update pressed while a connect runs waits for it, to '
        '${phase.name}', (tester) async {
      final hold = KillSwitchHold();
      final controller = await pump(tester, hold: hold, refuses: false);
      hold.phase = ConnectionPhase.connecting;
      await pumpFrames(tester);
      await refreshGroup(tester);
      expect(controller.asked, isEmpty);
      expect(find.byType(GlitchDialog), findsNothing);
      expect(find.byType(GlitchToast), findsNothing);

      hold.phase = phase;
      await pumpFrames(tester);
      if (phase == ConnectionPhase.connected) {
        expect(controller.asked, [(1, null)]);
        expect(find.byType(GlitchDialog), findsNothing);
      } else {
        expect(controller.asked, isEmpty);
        expectQuestion(tester, _asks.request(host: host), canConnect: false);
      }
    }, variant: windows);
  }

  testWidgets('Cancel on Update all updates nothing and says nothing', (
    tester,
  ) async {
    final controller = await pump(tester, subscriptions: several);
    await updateAll(tester, controller);
    await answer(tester, cancel);
    expect(controller.rounds, isEmpty);
    expect(find.byType(GlitchToast), findsNothing);
  }, variant: windows);

  testWidgets('Update all answered while a connect runs waits for it', (
    tester,
  ) async {
    final hold = KillSwitchHold();
    final controller = await pump(
      tester,
      subscriptions: several,
      hold: hold,
      refuses: false,
    );
    await updateAll(tester, controller);
    hold.phase = ConnectionPhase.connecting;
    await pumpFrames(tester);
    await answer(tester, _t.serverSelection.updateAll);
    expect(controller.rounds, isEmpty);

    hold.phase = ConnectionPhase.connected;
    await pumpFrames(tester);
    expect(controller.rounds, [null]);
  }, variant: windows);

  testWidgets('Update all without a service says so once', (tester) async {
    final controller = await pump(tester, subscriptions: several)
      ..roundEnd = const NoServiceAnswer();
    await updateAll(tester, controller);
    await answer(tester, _t.serverSelection.updateAll);
    expect(said(tester), unavailable);

    await press(tester, _t.appUpdate.tryAgain);
    expect(find.byType(GlitchDialog), findsOneWidget);
  }, variant: windows);

  group('the Kill switch button, pressed over what was opened since,', () {
    BuildContext page(WidgetTester tester) =>
        tester.element(find.byType(HomeShell));

    Future<void> hold(WidgetTester tester) async {
      final controller = await pump(
        tester,
        mode: ShellMode.desktopSimple,
        subscriptions: several,
        hold: KillSwitchHold(supported: false),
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

  testWidgets(
    'Update all that nothing can let past leads to the kill switch',
    (tester) async {
      final controller = await pump(
        tester,
        mode: ShellMode.desktopSimple,
        subscriptions: several,
        hold: KillSwitchHold(supported: false),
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
    },
    variant: windows,
  );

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
