// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_dialog.dart';
import 'package:glitch_vpn/core/ui/glitch_options_menu.dart';
import 'package:glitch_vpn/core/ui/glitch_toast.dart';
import 'package:glitch_vpn/core/theme/glitch_icons.g.dart';
import 'package:glitch_vpn/core/ui/glitch_toggle.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/vpn/vpn_service.dart'
    show ConnectFailure, NothingSelected;
import 'package:glitch_vpn/features/settings/application/routing_reconnect.dart';
import 'package:glitch_vpn/features/settings/presentation/routing_groups_list.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;
  late RecordingRuleRepository repository;

  Future<void> pumpPage(
    WidgetTester tester, {
    ShellMode mode = ShellMode.desktopAdvanced,
    FakeVpnService? vpn,
    FakeProfileFiles? files,
    Future<Result<void, ConnectFailure>> Function()? reconnect,
  }) async {
    repository = recordingRuleRepository();
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      mode: mode,
      size: mode == ShellMode.mobile ? const Size(390, 2600) : null,
      overrides: [
        ...advancedRoutingOverrides(
          repository: repository,
          vpn: vpn,
          files: files,
        ),
        routingReconnectProvider.overrideWithValue(
          reconnect ?? () async => const Ok(null),
        ),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  testWidgets('lists the groups in one order, each saying where it applies', (
    tester,
  ) async {
    await pumpPage(tester);

    double top(String text) => tester.getTopLeft(find.text(text).first).dy;
    expect(top('Work'), lessThan(top('Glitch VPN')));
    expect(top('Glitch VPN'), lessThan(top('NotAVPN')));
    expect(
      find.text(labels.scope.provider(provider: 'Glitch VPN')),
      findsOneWidget,
    );
    expect(find.text(labels.scope.all), findsAtLeastNWidgets(2));
    // A group's second line says where it applies, not how many rules it has.
    expect(find.textContaining(RegExp(r'^\d+ rules?$')), findsNothing);
  });

  test("a provider's group named by its profile applies to the provider's "
      'servers', () {
    final group = routingGroup(
      id: 3,
      position: 2,
      providerId: 42,
      label: 'glitch-ru-direct',
      providerName: 'Glitch VPN',
      rules: const [],
    );

    expect(
      groupScopeLabel(AppLocale.en.translations, group),
      labels.scope.provider(provider: 'Glitch VPN'),
    );
    expect(group.source.label, 'glitch-ru-direct');
  });

  testWidgets('reorders groups by dragging the handle', (tester) async {
    await pumpPage(tester);

    final handles = find.byIcon(GlitchIcons.dragIndicator);
    expect(handles, findsNWidgets(4));
    final gesture = await tester.startGesture(tester.getCenter(handles.first));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, 60));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.moveBy(const Offset(0, 60));
    await tester.pump(const Duration(milliseconds: 100));
    await gesture.up();
    await pumpFrames(tester);

    expect(repository.reordered, hasLength(1));
    expect(repository.reordered.single.first, isNot(1));
  });

  testWidgets('a provider group applies to all servers by a tap', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text('Glitch VPN').first);
    await pumpFrames(tester);
    await tester.tap(find.text(labels.scope.all).last);
    await pumpFrames(tester);

    expect(repository.scoped, [(3, true)]);
  });

  testWidgets('says how many entries a provider left out', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Glitch VPN').first);
    await pumpFrames(tester);

    expect(find.text(labels.profile.leftOut(n: 3)), findsOneWidget);
    expect(find.text(labels.group.providerReset), findsOneWidget);
  });

  testWidgets('asks before deleting a group', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Work').first);
    await pumpFrames(tester);
    await tester.tap(find.byType(GlitchOptionsMenu));
    await pumpFrames(tester);
    await tester.tap(find.text(labels.group.delete));
    await pumpFrames(tester);

    expect(find.byType(GlitchDialog), findsOneWidget);
    expect(find.text(labels.group.deleteTitle(name: 'Work')), findsOneWidget);
    expect(find.text(labels.group.deleteBody), findsOneWidget);
  });

  testWidgets('a group\'s switch is its own tap', (tester) async {
    await pumpPage(tester);

    expect(find.byType(GlitchToggle), findsNWidgets(4));
  });

  testWidgets('adding a rule through the input row says it waits for the next '
      'connection while a session is up', (tester) async {
    final vpn = FakeVpnService()..emit(VpnStatus.connected);
    await pumpPage(tester, vpn: vpn);

    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);

    expect(repository.added, [
      (1, RuleKind.domain, 'example.org', RuleOutcome.proxy),
    ]);
    expect(find.text(labels.appliesOnNextConnection), findsOneWidget);
    expect(find.text(labels.reconnect), findsOneWidget);
    expect(find.byType(GlitchToast), findsOneWidget);
  });

  testWidgets('a reconnect that fails says why in the connect failure words', (
    tester,
  ) async {
    final vpn = FakeVpnService()..emit(VpnStatus.connected);
    await pumpPage(
      tester,
      vpn: vpn,
      reconnect: () async => const Err(NothingSelected()),
    );

    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);
    await tester.tap(find.text(labels.reconnect));
    await pumpFrames(tester);

    final failure = AppLocale.en.translations.connectFailure.nothingSelected;
    expect(find.text(failure), findsOneWidget);
  });

  testWidgets('says nothing about the next connection while none is up', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);

    expect(find.text(labels.appliesOnNextConnection), findsNothing);
  });

  testWidgets('removing a rule offers Undo, and Undo puts it back', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.byIcon(GlitchIcons.close).first);
    await pumpFrames(tester);

    expect(find.text(labels.removed), findsOneWidget);
    await tester.tap(find.text(AppLocale.en.translations.common.undo));
    await pumpFrames(tester);

    expect(repository.added, [(1, RuleKind.domain, '.ru', RuleOutcome.direct)]);
  });

  testWidgets('the text view edits a provider group as well', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Glitch VPN').first);
    await pumpFrames(tester);
    await tester.tap(find.text(labels.viewMode.text));
    await pumpFrames(tester);
    // The first box is Direct, holding `geosite:cn`.
    await tester.enterText(
      find.byType(EditableText).first,
      'geosite:cn\ndomain:a.example',
    );
    await tester.testTextInput.receiveAction(TextInputAction.done);
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFrames(tester);

    expect(repository.replaced, hasLength(1));
    final (groupId, outcome, rules) = repository.replaced.single;
    expect(groupId, 3);
    expect(outcome, RuleOutcome.direct);
    expect(rules, [(RuleKind.geosite, 'cn'), (RuleKind.domain, 'a.example')]);
  });

  testWidgets('Export saves the group as its profile', (tester) async {
    final files = FakeProfileFiles();
    await pumpPage(tester, files: files);

    await tester.tap(find.text('Work').first);
    await pumpFrames(tester);
    await tester.tap(find.byType(GlitchOptionsMenu));
    await pumpFrames(tester);
    await tester.tap(find.text(labels.group.export));
    await pumpFrames(tester);

    expect(repository.exported, [2]);
    expect(files.saved, [('Work.json', '{"export":2}')]);
  });

  testWidgets('Export is in every menu, Rename and Delete in own groups\'', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.byType(GlitchOptionsMenu));
    await pumpFrames(tester);
    expect(find.text(labels.group.export), findsOneWidget);
    expect(find.text(labels.group.rename), findsNothing);
    expect(find.text(labels.group.delete), findsNothing);
  });

  testWidgets('New group creates a group from a file the user picks', (
    tester,
  ) async {
    final files = FakeProfileFiles(
      picked: '{"name":"Office","direct":["example.org"]}',
    );
    await pumpPage(tester, files: files);

    await tester.tap(find.text(labels.group.kNew));
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text(labels.newGroup.fromFile));
    await pumpFrames(tester, frames: 12);
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.widgetWithText(GlitchButton, labels.newGroup.create));
    await pumpFrames(tester, frames: 12);

    expect(repository.created, [('Office', 1)]);
  });

  testWidgets('What applies picks a server as the home does', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text(labels.preview.action));
    await pumpFrames(tester, frames: 12);
    await tester.tap(
      find.text(AppLocale.en.translations.serverSelection.change),
    );
    await pumpFrames(tester, frames: 12);

    // Auto across providers, then the providers, with a search over all of it.
    expect(
      find.text(AppLocale.en.translations.serverSelection.search.all),
      findsOneWidget,
    );
    expect(
      find.text(AppLocale.en.translations.serverSelection.auto.title),
      findsOneWidget,
    );
    await tester.tap(find.text('Glitch VPN').last);
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text('Frankfurt'));
    await pumpFrames(tester, frames: 12);

    // Back on the view, the picked server is the one it reads.
    expect(find.text('Frankfurt'), findsOneWidget);
    expect(find.text(labels.preview.groups.toUpperCase()), findsOneWidget);
  });

  testWidgets('the phone stacks the list over the selected group', (
    tester,
  ) async {
    await pumpPage(tester, mode: ShellMode.mobile);

    double top(String text) => tester.getTopLeft(find.text(text).first).dy;
    expect(top(labels.catchAll.title), lessThan(top('Work')));
    expect(top('Work'), lessThan(top(labels.rulesLabel.toUpperCase())));
  });
}
