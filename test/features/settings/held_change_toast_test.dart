// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/app/shell/shell_controller.dart';
import 'package:glitch/app/shell/shell_destination.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/rule_repository.dart';
import 'package:glitch/data/vpn/vpn_service.dart';
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/routing_changes.dart';
import 'package:glitch/features/settings/presentation/routing_settings_body.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';
import '../../support/tv_harness.dart';
import '../../support/tv_settings_harness.dart';

class _StoredRules implements RuleRepository {
  const _StoredRules();

  @override
  Future<List<RuleGroupWithRules>> loadGroups() async => _groups;

  @override
  Stream<List<RuleGroupWithRules>> watchGroups() => Stream.value(_groups);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final _groups = [
  ruleGroupWithRules(
    rules: [
      routingRule(1, RuleKind.domain, 'bank.example.com', RuleOutcome.direct),
    ],
  ),
  ruleGroupWithRules(
    id: 2,
    provider: true,
    providerId: 1,
    name: 'Example VPN',
    position: 1,
    rules: [
      routingRule(
        11,
        RuleKind.domain,
        'theirs.example',
        RuleOutcome.direct,
        groupId: 2,
      ),
    ],
  ),
];

final _t = AppLocale.en.buildSync();
final _failed = _t.connectFailure.changeNotApplied;

/// The app's one page here: Settings once it is chosen, and nothing before. It
/// watches the preferences all the while, as the shell does.
class _Page extends ConsumerWidget {
  const _Page();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(preferencesProvider);
    return ref.watch(shellControllerProvider).destination ==
            ShellDestination.settings
        ? const SettingsScreen()
        : const SizedBox.expand();
  }
}

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester, {
    ShellMode mode = ShellMode.mobile,
    VpnStatus status = VpnStatus.connected,
    bool advanced = false,
  }) async {
    await pumpScreen(
      tester,
      const HeldRoutingListener(child: _Page()),
      mode: mode,
      overrides: [
        vpnServiceProvider.overrideWithValue(FakeVpnService()..emit(status)),
        subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
        configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(preferences(desktopAdvanced: advanced)),
        ),
        availableEnginesProvider.overrideWith(
          (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
        ),
        ruleRepositoryProvider.overrideWithValue(const _StoredRules()),
        standardRoutingProvider.overrideWith(
          (ref) => Stream.value(
            StandardProjection.read(
              mode: CatchAll.proxyAll,
              appKind: RuleKind.app,
              groups: _groups,
            ),
          ),
        ),
      ],
      settle: false,
      tickersEnabled: true,
    );
  }

  Future<void> fail(WidgetTester tester, ConnectFailure failure) async {
    (tester.state(find.byType(HeldRoutingListener)) as HeldRoutingHost).report(
      failure,
    );
    await pumpFrames(tester);
  }

  final anyButton = find.descendant(
    of: find.byType(GlitchToast),
    matching: find.byWidgetPredicate(
      (widget) => widget is GlitchButton && widget.label != null,
    ),
  );
  Finder button(String label) => find.descendant(
    of: find.byType(GlitchToast),
    matching: find.widgetWithText(GlitchButton, label),
  );

  for (final mode in [ShellMode.mobile, ShellMode.desktopSimple]) {
    testWidgets('a rule of the user\'s own opens in its form, ${mode.name}', (
      tester,
    ) async {
      await pump(tester, mode: mode);
      await fail(tester, const RuleUnbuildable(1));
      expect(find.text(_failed), findsOneWidget);

      await tester.tap(button(_t.settings.routing.openRule));
      await pumpFrames(tester);

      expect(find.text(_t.settings.routing.form.editTitle), findsOneWidget);
      expect(find.text('bank.example.com'), findsWidgets);
    });

    testWidgets('what the app does not know leads to Routing, and there to '
        'nowhere, ${mode.name}', (tester) async {
      await pump(tester, mode: mode);
      await fail(tester, const SwitchFailed('Amsterdam 1'));
      expect(find.text(_failed), findsOneWidget);
      expect(find.textContaining('Amsterdam 1'), findsNothing);

      await tester.tap(button(_t.settings.routing.title));
      await pumpFrames(tester, frames: 20);
      expect(find.byType(RoutingSettingsBody), findsOneWidget);

      await fail(tester, const SwitchFailed('Amsterdam 1'));
      expect(find.text(_failed), findsOneWidget);
      expect(anyButton, findsNothing);
    });
  }

  testWidgets('a tab of the desktop opened by hand is where the person is', (
    tester,
  ) async {
    await pump(tester, mode: ShellMode.desktopSimple);
    ProviderScope.containerOf(
      tester.element(find.byType(_Page)),
    ).read(shellControllerProvider.notifier).select(ShellDestination.settings);
    await pumpFrames(tester);
    await tester.tap(find.text(_t.settings.routing.title));
    await pumpFrames(tester);

    await fail(tester, const SwitchFailed());
    expect(anyButton, findsNothing);

    await tester.tap(find.text(_t.settings.tab.connection));
    await pumpFrames(tester);
    await fail(tester, const TunnelSetupFailed());
    expect(button(_t.settings.routing.title), findsOneWidget);
  });

  testWidgets('a provider\'s rule leads to Routing', (tester) async {
    await pump(tester);
    await fail(tester, const RuleUnbuildable(11));
    expect(button(_t.settings.routing.title), findsOneWidget);
  });

  for (final (mode, section) in [
    (ShellMode.mobile, _t.settings.tab.connection),
    (ShellMode.desktopSimple, _t.settings.tab.general),
  ]) {
    testWidgets('an engine chosen by hand is named and leads to its section, '
        '${mode.name}', (tester) async {
      await pump(tester, mode: mode, advanced: true);
      await fail(
        tester,
        const NoEngineCarriesGroup(pinnedEngine: VpnEngine.xray),
      );
      expect(
        find.text(_t.connectFailure.notSupportedInEngine(engine: 'Xray')),
        findsOneWidget,
      );

      await tester.tap(button(section));
      await pumpFrames(tester, frames: 20);
      expect(find.text(_t.settings.engine.title), findsOneWidget);
    });

    testWidgets('an engine chosen by hand has no button in Standard, which '
        'does not show it, ${mode.name}', (tester) async {
      await pump(tester, mode: mode);
      await fail(
        tester,
        const NoEngineCarriesGroup(pinnedEngine: VpnEngine.xray),
      );
      expect(
        find.text(_t.connectFailure.notSupportedInEngine(engine: 'Xray')),
        findsOneWidget,
      );
      expect(anyButton, findsNothing);
    });
  }

  testWidgets('a server that no engine carries is named, with no button', (
    tester,
  ) async {
    await pump(tester);
    await fail(tester, const NoEngineCarriesGroup());
    expect(find.text(_t.connectFailure.serverNotSupported), findsOneWidget);
    expect(anyButton, findsNothing);
  });

  for (final failure in const [
    LinkCheckFailed(),
    ConfigsUnreadable(),
    SwitchRecordNotSaved(),
  ]) {
    testWidgets('${failure.runtimeType} is nobody\'s to mend, so it has no '
        'button', (tester) async {
      await pump(tester);
      await fail(tester, failure);
      expect(find.text(_failed), findsOneWidget);
      expect(anyButton, findsNothing);
    });
  }

  testWidgets('a session that ended is told as a VPN that did not start', (
    tester,
  ) async {
    await pump(tester, status: VpnStatus.disconnected);
    await fail(tester, const TunnelSetupFailed());
    expect(find.text(_t.connectFailure.other), findsOneWidget);
    expect(find.text(_failed), findsNothing);
  });

  testWidgets('a remote opens Routing from it and stays there', (tester) async {
    await underAndroid(() async {
      await pumpTvSettings(
        tester,
        sessionUp: true,
        extraOverrides: [
          ruleRepositoryProvider.overrideWithValue(const _StoredRules()),
        ],
      );
      await pressKeys(tester, [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowRight,
      ]);
      // A television edits no rule, so one the app knows leads there too.
      await fail(tester, const RuleUnbuildable(1));
      await pressKeys(tester, [LogicalKeyboardKey.select]);
      await settleTv(tester);

      expect(find.byType(GlitchToast), findsNothing);
      expect(find.text(_t.settings.routing.dnsServer.title), findsOneWidget);
    });
  });
}
