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
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/net/fetch_leave.dart';
import 'package:glitch/data/net/no_servers.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/features/home/application/home_notifier.dart';
import 'package:glitch/features/home/presentation/server_selection_panel.dart';
import 'package:glitch/features/settings/application/settings_section.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/empty_subscription_home.dart';
import '../../support/ended_leave.dart';
import '../../support/fixtures.dart';
import '../../support/kill_switch_hold.dart';
import '../../support/no_servers_store.dart';
import '../../support/pump_screen.dart';

final _t = AppLocale.en.translations;
final _words = _t.subscription.noServers;
final _asks = _t.subscription.bypassKillSwitch;

typedef _Refreshed = Result<RefreshRefusals, RepositoryFailure>;

/// Every Home the kill switch can stand on: Windows has no phone.
const _homes = <String, ({ShellMode mode, HomeStyle style})>{
  'the window': (mode: ShellMode.desktopSimple, style: HomeStyle.button),
  'the window\'s List': (mode: ShellMode.desktopSimple, style: HomeStyle.list),
  'the table': (mode: ShellMode.desktopAdvanced, style: HomeStyle.button),
  'the tablet': (mode: ShellMode.tablet, style: HomeStyle.button),
};

/// Refuses an update while [refuses], as the real one does under the kill
/// switch, and answers those that were let through with [answers] in turn.
class _Controller extends HomeController {
  _Controller(this.answers, {this.refuses = true});

  final List<FutureOr<_Refreshed>> answers;
  final bool refuses;
  final leaves = <FetchLeave?>[];

  @override
  Future<_Refreshed> refreshSubscription(
    int providerId, {
    FetchLeave? letThrough,
  }) async {
    leaves.add(letThrough);
    if (letThrough == null && refuses) return const Err(KillSwitchHolding());
    final answer =
        answers.isEmpty
            ? const Ok<RefreshRefusals, RepositoryFailure>(
              RefreshRefusals.empty,
            )
            : await answers.removeAt(0);
    endLeave(letThrough, answer);
    return answer;
  }
}

void main() {
  setUpAll(loadAppFonts);
  const windows = TargetPlatformVariant({TargetPlatform.windows});
  final own = letThroughOriginOf('https://$emptyHost/sub/8f3ac91e')!;

  Finder button(String label) => find.widgetWithText(GlitchButton, label);
  final update = button(_t.serverSelection.update);
  final setting = button(_t.settings.killSwitch.title);
  final confirm = find.descendant(
    of: find.byType(GlitchDialog),
    matching: update,
  );

  Future<({_Controller controller, NoServersStore store})> pump(
    WidgetTester tester, {
    List<FutureOr<_Refreshed>> answers = const [],
    ({ShellMode mode, HomeStyle style})? home,
    KillSwitchHold? hold,
    NoServers? noServers,
    NoServersStore? store,
    bool refuses = true,
  }) async {
    final controller = _Controller([...answers], refuses: refuses);
    final rows = store ?? NoServersStore(emptySubscription(noServers));
    await pumpEmptySubscriptionHome(
      tester,
      store: rows,
      mode: home?.mode ?? ShellMode.desktopSimple,
      style: home?.style ?? HomeStyle.button,
      hold: hold ?? KillSwitchHold(address: 'https://$emptyHost/sub/8f3ac91e'),
      extraOverrides: [homeControllerProvider.overrideWith(() => controller)],
    );
    return (controller: controller, store: rows);
  }

  for (final MapEntry(key: name, value: home) in _homes.entries) {
    testWidgets('$name keeps the reason over one Update, which asks', (
      tester,
    ) async {
      final (:controller, store: _) = await pump(
        tester,
        home: home,
        noServers: unreachable,
      );
      expect(findOutsideSummary(_words.killSwitch), findsOneWidget);
      expect(find.text(_words.connectOrTurnOff), findsNothing);
      expect(find.text(_words.unreachable), findsNothing);

      await tester.tap(update);
      await pumpFrames(tester);
      final dialog = tester.widget<GlitchDialog>(find.byType(GlitchDialog));
      expect(dialog.title, _asks.update(name: emptyHost));
      expect(dialog.body, _asks.request(host: emptyHost));
      expect(controller.leaves, isEmpty);

      await tester.tap(confirm);
      await pumpFrames(tester);
      expect(controller.leaves.single!.origins, {own});
      expect(find.byType(GlitchToast), findsNothing);
      expect(tester.takeException(), isNull);
    }, variant: windows);
  }

  testWidgets('what the download ended on is said, and the reason stays', (
    tester,
  ) async {
    await pump(tester, answers: [failedUpdateEndedBy(const BrokenOff())]);
    await tester.tap(update);
    await pumpFrames(tester);
    await tester.tap(confirm);
    await pumpFrames(tester);
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).message,
      _words.letThrough.interrupted,
    );
    expect(findOutsideSummary(_words.killSwitch), findsOneWidget);
    expect(update, findsOneWidget);
  }, variant: windows);

  testWidgets('shows the download while it runs, and once', (tester) async {
    final answer = Completer<_Refreshed>();
    final (:controller, :store) = await pump(tester, answers: [answer.future]);
    await tester.tap(update);
    await pumpFrames(tester);
    await tester.tap(confirm);
    store.fetching = {2};
    await pumpFrames(tester);
    expect(find.text(_t.addConfig.fetching), findsOneWidget);
    expect(tester.widget<GlitchButton>(update).loading, isTrue);

    answer.complete(failedUpdateEndedBy(const BrokenOff()));
    store.fetching = const {};
    await pumpFrames(tester);
    expect(find.text(_t.addConfig.fetching), findsNothing);
    expect(controller.leaves, hasLength(1));
  }, variant: windows);

  testWidgets('what the provider answered stands, and Update asks anew', (
    tester,
  ) async {
    final store = NoServersStore(emptySubscription(null));
    final (:controller, store: _) = await pump(tester, store: store);
    await tester.tap(update);
    await pumpFrames(tester);
    await tester.tap(confirm);
    store.row = emptySubscription(
      const NoServers(NoServersReason.empty, letThrough: true),
    );
    await pumpFrames(tester);
    expect(find.text(_words.killSwitch), findsNothing);
    expect(controller.leaves, hasLength(1));

    await tester.tap(update);
    await pumpFrames(tester);
    expect(controller.leaves, hasLength(1));
    expect(confirm, findsOneWidget);
  }, variant: windows);

  testWidgets('once the switch is off Update asks nothing', (tester) async {
    final hold = KillSwitchHold();
    final (:controller, store: _) = await pump(
      tester,
      hold: hold,
      noServers: unreachable,
      refuses: false,
    );
    hold.killSwitch.setOn(false);
    await pumpFrames(tester);
    await tester.tap(update);
    await pumpFrames(tester);
    expect(find.byType(GlitchDialog), findsNothing);
    expect(controller.leaves, [null]);
  }, variant: windows);

  testWidgets(
    'the empty provider closes its panel for the Kill switch row',
    (tester) async {
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(null)),
        groups: [workingProvider(), spellbox()],
        mode: ShellMode.desktopSimple,
        hold: KillSwitchHold(supported: false),
      );
      unawaited(showServerSelection(tester.element(find.byType(Overlay).last)));
      await pumpFrames(tester);
      await tester.tap(find.text(emptyHost));
      await pumpFrames(tester);
      await tester.tap(setting);
      await pumpFrames(tester);
      expect(find.byType(ServerChoiceBody), findsNothing);
      expect(
        find.text(_t.settings.killSwitch.title).hitTestable(),
        findsOneWidget,
      );
    },
    variant: windows,
  );

  for (final (name, hold, host) in [
    ('a core without passes', KillSwitchHold(supported: false), emptyHost),
    ('the local network', KillSwitchHold(), '192.168.1.10'),
  ]) {
    testWidgets('$name leads to the kill switch\'s row', (tester) async {
      await pump(
        tester,
        hold: hold,
        store: NoServersStore(
          subscriptionWithProvider(
            providerId: 2,
            providerName: emptyHost,
            subscriptionHost: host,
          ),
        ),
      );
      expect(findOutsideSummary(_words.killSwitch), findsOneWidget);
      expect(find.text(_words.connectOrTurnOff), findsOneWidget);
      expect(update, findsNothing);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(HomeShell)),
      );
      await tester.tap(setting);
      await pumpFrames(tester);
      expect(
        container.read(shellControllerProvider).destination,
        ShellDestination.settings,
      );
      expect(
        container.read(requestedSettingsSectionProvider),
        SettingsSection.connection,
      );
    }, variant: windows);
  }

  testWidgets(
    'in the table under a provider that works, the group\'s line asks',
    (tester) async {
      final controller = _Controller([]);
      await pumpEmptySubscriptionHome(
        tester,
        store: NoServersStore(emptySubscription(null)),
        groups: [workingProvider(), spellbox()],
        mode: ShellMode.desktopAdvanced,
        hold: KillSwitchHold(address: 'https://$emptyHost/sub/8f3ac91e'),
        extraOverrides: [homeControllerProvider.overrideWith(() => controller)],
      );
      expect(findOutsideSummary(_words.killSwitch), findsOneWidget);
      await tester.tap(update);
      await pumpFrames(tester);
      final dialog = tester.widget<GlitchDialog>(find.byType(GlitchDialog));
      expect(
        dialog.body,
        _asks.connectToUpdate(request: _asks.request(host: emptyHost)),
      );
      await tester.tap(confirm);
      await pumpFrames(tester);
      expect(controller.leaves.single!.origins, {own});
      expect(find.byType(GlitchToast), findsNothing);
    },
    variant: windows,
  );
}
