// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:ui' show CheckedState, SemanticsAction, Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'
    show AsyncValueExtensions, ProviderScope;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_drawer.dart';
import 'package:glitch/core/ui/glitch_dialog.dart';
import 'package:glitch/core/ui/glitch_options_menu.dart';
import 'package:glitch/core/ui/glitch_toast.dart';
import 'package:glitch/core/theme/glitch_icons.g.dart';
import 'package:glitch/core/ui/glitch_checkbox.dart';
import 'package:glitch/core/ui/glitch_select.dart';
import 'package:glitch/core/ui/glitch_radio.dart';
import 'package:glitch/core/ui/glitch_surface.dart';
import 'package:glitch/core/ui/glitch_toggle.dart';
import 'package:glitch/core/utils/picked_text_file.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart'
    show manualProviderDefaultName;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/server_selection.dart';
import 'package:glitch/data/repositories/server_group.dart';
import 'package:glitch/data/vpn/engine_support.dart' show EngineMode;
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/application/server_group_choices.dart';
import 'package:glitch/features/settings/presentation/applies_to.dart';
import 'package:glitch/features/settings/presentation/routing_rules_section.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart'
    show
        hysteriaServer,
        manualProvider,
        preferences,
        savedServer,
        subscriptionProvider;
import '../../support/pump_screen.dart';
import '../../support/routing_fixtures.dart';

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;
  final common = AppLocale.en.translations.common;
  late RecordingRuleRepository repository;

  Future<void> pumpPage(
    WidgetTester tester, {
    ShellMode mode = ShellMode.desktopAdvanced,
    FakeVpnService? vpn,
    FakeProfileFiles? files,
    RoutingState? state,
    ServerSelection? selection,
    List<ProviderWithServers>? providers,
    EngineMode engineMode = EngineMode.auto,
  }) async {
    repository = recordingRuleRepository();
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      mode: mode,
      size: switch (mode) {
        ShellMode.mobile => const Size(390, 2600),
        ShellMode.tablet => const Size(1280, 2000),
        _ => null,
      },
      overrides: [
        ...advancedRoutingOverrides(
          repository: repository,
          state: state,
          selection: selection,
          providers: providers,
          engineMode: engineMode,
          vpn: vpn,
          files: files,
        ),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  Future<void> addDomainRule(WidgetTester tester, String domain) async {
    await openRuleForm(tester);
    await tester.enterText(find.byType(EditableText).last, domain);
    await pumpFrames(tester);
    await tester.tap(find.widgetWithText(GlitchButton, common.add));
    await pumpFrames(tester, frames: 12);
  }

  testWidgets('opening Rules checks links saved while the screen was closed', (
    tester,
  ) async {
    final rulesVisible = ValueNotifier(false);
    final savedGroups = StreamController<List<ProviderWithServers>>();
    final vpn = FakeVpnService();
    final initialGroups = sampleProviders();
    final newServer = savedServer(104, 'refreshed', providerId: 42);
    final ruleGroup = routingGroup(
      id: 1,
      position: 0,
      isDefault: true,
      rules: [
        ruleView(1, RuleKind.domain, 'example.org', RuleOutcome.direct),
        ruleView(2, RuleKind.app, 'org.mozilla.firefox', RuleOutcome.direct),
      ],
    );
    addTearDown(rulesVisible.dispose);
    addTearDown(savedGroups.close);

    await pumpScreen(
      tester,
      Scaffold(
        body: ValueListenableBuilder(
          valueListenable: rulesVisible,
          builder:
              (context, visible, _) => CustomScrollView(
                slivers: [if (visible) RoutingRulesSection(group: ruleGroup)],
              ),
        ),
      ),
      mode: ShellMode.mobile,
      settle: false,
      tickersEnabled: true,
      overrides: [
        vpnServiceProvider.overrideWithValue(vpn),
        routingControllerProvider.overrideWith(
          () => StaticRoutingController(RoutingState(groups: [ruleGroup])),
        ),
        configGroupsProvider.overrideWith((ref) => savedGroups.stream),
        preferencesProvider.overrideWith(
          (ref) => Stream.value(preferences(desktopAdvanced: true)),
        ),
      ],
    );

    final container = ProviderScope.containerOf(
      tester.element(find.byType(CustomScrollView)),
    );
    // The store and parse cache stay in use while nothing displays verdicts.
    final configSubscription = container.listen(
      configGroupsProvider,
      (_, _) {},
    );
    final cacheSubscription = container.listen(
      storedLinkCacheProvider,
      (_, _) {},
    );
    final routingSubscription = container.listen(
      routingControllerProvider,
      (_, _) {},
    );
    final preferencesSubscription = container.listen(
      preferencesProvider,
      (_, _) {},
    );
    final previousVerdicts = container.listen(linkVerdictsProvider, (_, _) {});
    savedGroups.add(initialGroups);
    await tester.pumpAndSettle();
    await tester.pump();
    expect(previousVerdicts.read().hasValue, isTrue);
    expect(routingSubscription.read().hasValue, isTrue);
    expect(preferencesSubscription.read().hasValue, isTrue);
    previousVerdicts.close();

    savedGroups.add([
      ProviderWithServers(
        provider: initialGroups.first.provider,
        servers: [...initialGroups.first.servers, newServer],
      ),
      initialGroups.last,
    ]);
    await tester.pumpAndSettle();
    rulesVisible.value = true;
    await tester.pumpAndSettle();

    expect(find.text('example.org'), findsOneWidget);
    expect(
      vpn.checkedLinkBatches.expand((batch) => batch.links),
      contains(newServer.rawLink),
    );
    preferencesSubscription.close();
    routingSubscription.close();
    cacheSubscription.close();
    configSubscription.close();
  });

  testWidgets('lists the groups in one order, each saying where it applies', (
    tester,
  ) async {
    await pumpPage(tester);

    double top(String text) => tester.getTopLeft(find.text(text).first).dy;
    expect(top('Work'), lessThan(top('Example VPN')));
    expect(top('Example VPN'), lessThan(top('NotAVPN')));
    expect(
      find.text(labels.scope.provider(provider: 'Example VPN')),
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
      providerName: 'Example VPN',
      rules: const [],
    );

    expect(
      groupScopeLabel(
        AppLocale.en.translations,
        providerName: group.providerName,
        isProvider: group.isProvider,
        serverGroupIds: group.serverGroupIds,
        choices: sampleServerGroupChoices(),
      ),
      labels.scope.provider(provider: 'Example VPN'),
    );
    expect(group.source.label, 'glitch-ru-direct');
  });

  test('own servers are named as the home names them', () {
    final translations = AppLocale.en.translations;
    String scope(String ownServersName) => groupScopeLabel(
      translations,
      providerName: null,
      isProvider: false,
      serverGroupIds: {ownServersId},
      choices: sampleServerGroupChoices(ownServersName: ownServersName),
    );

    expect(
      scope(manualProviderDefaultName),
      translations.serverSelection.myOwnServers,
    );
    expect(scope('Мои сервера'), 'Мои сервера');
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

  testWidgets('says how many entries a provider left out', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Example VPN').first);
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

  testWidgets('a rule is added through the drawer', (tester) async {
    await pumpPage(tester);

    await addDomainRule(tester, 'example.org');

    expect(repository.added, [
      (1, RuleKind.domain, 'example.org', RuleOutcome.proxy),
    ]);
  });

  testWidgets('removing a rule offers Undo, and Undo puts it back', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.byIcon(GlitchIcons.close).first);
    await pumpFrames(tester);

    expect(find.text('Rule removed'), findsOneWidget);
    await tester.tap(find.text(AppLocale.en.translations.common.undo));
    await pumpFrames(tester);

    expect(repository.added, isEmpty);
    expect(repository.restored.single.map((entry) => entry.rule.value), [
      '.ru',
    ]);
  });

  testWidgets('a rule\'s row says whether it is ticked and keeps Edit and '
      'Delete apart', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpPage(tester);

    final row = find.bySemanticsLabel(RegExp(r'\.ru'));
    expect(
      tester.getSemantics(row).flagsCollection.isChecked,
      CheckedState.isFalse,
    );
    await tester.tap(
      find
          .descendant(
            of: find.byType(RoutingRulesSection),
            matching: find.byType(GlitchCheckbox),
          )
          .first,
    );
    await pumpFrames(tester);

    final node = tester.getSemantics(row);
    expect(node.flagsCollection.isChecked, CheckedState.isTrue);
    expect(node.flagsCollection.isFocused, isNot(Tristate.none));
    expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    for (final action in [common.edit, common.delete]) {
      final button = tester.getSemantics(find.bySemanticsLabel(action).first);
      expect(button.id, isNot(node.id));
      expect(button.flagsCollection.isChecked, CheckedState.none);
      expect(button.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    }
    handle.dispose();
  });

  testWidgets('New group\'s sources say which one is picked', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpPage(tester);
    await tester.tap(find.text(labels.group.kNew));
    await pumpFrames(tester, frames: 12);

    void expectPicked(String picked) {
      for (final label in [
        labels.newGroup.empty,
        labels.newGroup.fromGroup,
        labels.newGroup.fromLink,
        labels.newGroup.fromFile,
      ]) {
        final node = tester.getSemantics(
          find
              .ancestor(
                of: find.text(label),
                matching: find.byType(GlitchSurface),
              )
              .first,
        );
        expect(node.label, label);
        final flags = node.flagsCollection;
        expect(
          flags.isChecked,
          label == picked ? CheckedState.isTrue : CheckedState.isFalse,
          reason: label,
        );
        expect(flags.isInMutuallyExclusiveGroup, isTrue, reason: label);
        expect(flags.isFocused, isNot(Tristate.none), reason: label);
        expect(
          node.getSemanticsData().hasAction(SemanticsAction.tap),
          isTrue,
          reason: label,
        );
      }
    }

    expectPicked(labels.newGroup.empty);
    await tester.tap(find.text(labels.newGroup.fromLink));
    await pumpFrames(tester);
    expectPicked(labels.newGroup.fromLink);
    handle.dispose();
  });

  // The routing goldens show no toast, so the count in the removal toast and its Undo are only seen here.
  testWidgets('removing selected rules shows their count and offers Undo', (
    tester,
  ) async {
    await pumpPage(tester);

    final ruleCheckboxes = find.descendant(
      of: find.byType(RoutingRulesSection),
      matching: find.byType(GlitchCheckbox),
    );
    await tester.tap(ruleCheckboxes.first);
    await pumpFrames(tester);
    await tester.tap(ruleCheckboxes.at(1));
    await pumpFrames(tester);
    await tester.tap(find.text(common.delete));
    await pumpFrames(tester);

    expect(repository.deleted, [1, 2]);
    expect(find.text('2 rules removed'), findsOneWidget);
    await tester.tap(find.text(common.undo));
    await pumpFrames(tester);
    expect(repository.added, isEmpty);
    expect(repository.restored.single.map((entry) => entry.rule.value), [
      '.ru',
      '10.0.0.0/8',
    ]);
  });

  Finder selectionAction(String label) => find.descendant(
    of: find.ancestor(
      of: find.text(common.delete),
      matching: find.byType(Wrap),
    ),
    matching: find.text(label),
  );

  for (final mode in [
    ShellMode.desktopAdvanced,
    ShellMode.tablet,
    ShellMode.mobile,
  ]) {
    testWidgets('Block is not offered while an app\'s rule is selected on '
        '${mode.name}', (tester) async {
      await pumpPage(tester, mode: mode);
      Future<void> select(String value) async {
        final row = find.text(value);
        if (mode == ShellMode.desktopAdvanced) {
          await tester.tap(
            find.descendant(
              of: find.ancestor(of: row, matching: find.byType(RuleRow)),
              matching: find.byType(GlitchCheckbox),
            ),
          );
        } else if (find.text(common.delete).evaluate().isEmpty) {
          await tester.longPress(row);
        } else {
          await tester.tap(row);
        }
        await pumpFrames(tester);
      }

      await select('.ru');
      expect(selectionAction(labels.outcome.block), findsOneWidget);

      await select('org.telegram.messenger');
      expect(selectionAction(labels.outcome.block), findsNothing);
      expect(selectionAction(labels.outcome.direct), findsOneWidget);

      await select('.ru');
      expect(selectionAction(labels.outcome.block), findsNothing);
    });
  }

  testWidgets('Undo hands back the targets of the rules removed, a chain\'s '
      'hops included, in one restore', (tester) async {
    await pumpPage(tester, state: routeRoutingState());
    repository.served = routeRoutingState();

    final ruleCheckboxes = find.descendant(
      of: find.byType(RoutingRulesSection),
      matching: find.byType(GlitchCheckbox),
    );
    await tester.tap(ruleCheckboxes.at(1));
    await pumpFrames(tester);
    await tester.tap(ruleCheckboxes.at(2));
    await pumpFrames(tester);
    await tester.tap(find.text(common.delete));
    await pumpFrames(tester);
    await tester.tap(find.text(common.undo));
    await pumpFrames(tester);

    final restored = repository.restored.single;
    expect(restored.map((entry) => entry.rule.id), [2, 3]);
    expect(restored[0].target?.kind, RuleTargetKind.server);
    expect(restored[0].target?.serverId, 101);
    expect(restored[1].target?.kind, RuleTargetKind.chain);
    expect(restored[1].hops.map((hop) => hop.label), [
      'Amsterdam',
      'Frankfurt',
    ]);
  });

  testWidgets('a group is deleted once the dialog is answered', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Work').first);
    await pumpFrames(tester);
    await tester.tap(find.byType(GlitchOptionsMenu));
    await pumpFrames(tester);
    await tester.tap(find.text(labels.group.delete));
    await pumpFrames(tester);
    await tester.tap(find.widgetWithText(GlitchButton, common.delete));
    await pumpFrames(tester, frames: 12);

    expect(repository.deletedGroups, isNotEmpty);
  });

  testWidgets('a delete the store refuses shows no removal toast', (
    tester,
  ) async {
    await pumpPage(tester);
    repository.failDeletes = true;

    final ruleCheckboxes = find.descendant(
      of: find.byType(RoutingRulesSection),
      matching: find.byType(GlitchCheckbox),
    );
    await tester.tap(ruleCheckboxes.first);
    await pumpFrames(tester);
    await tester.tap(find.text(common.delete));
    await pumpFrames(tester);

    expect(repository.deleted, [1]);
    expect(find.textContaining('removed'), findsNothing);
    expect(find.text(common.undo), findsNothing);
  });

  group('the text view', () {
    Future<void> openTextOf(WidgetTester tester, String group) async {
      await pumpPage(tester);
      await tester.tap(find.text(group).first);
      await pumpFrames(tester);
      await tester.tap(find.text(labels.viewMode.text));
      await pumpFrames(tester);
    }

    testWidgets('holds one line per rule in the order of the list', (
      tester,
    ) async {
      await openTextOf(tester, 'Example VPN');

      expect(find.byType(EditableText), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'proxy domain:example.com\ndirect geosite:cn',
      );
    });

    testWidgets('Save writes the lines in the order written', (tester) async {
      await openTextOf(tester, 'Example VPN');

      await tester.enterText(
        find.byType(EditableText),
        'proxy domain:example.com\nblock keyword:ads\ndirect geosite:cn\n'
        'direct 192.168.0.0/16',
      );
      await pumpFrames(tester);
      expect(repository.replaced, isEmpty);
      await tester.tap(find.text(AppLocale.en.translations.common.save));
      await pumpFrames(tester);

      expect(repository.replaced, hasLength(1));
      final (groupId, rules) = repository.replaced.single;
      expect(groupId, 3);
      expect(
        [for (final rule in rules) (rule.outcome, rule.kind, rule.value)],
        [
          (RuleOutcome.proxy, RuleKind.domain, 'example.com'),
          (RuleOutcome.reject, RuleKind.keyword, 'ads'),
          (RuleOutcome.direct, RuleKind.geosite, 'cn'),
          (RuleOutcome.direct, RuleKind.ip, '192.168.0.0/16'),
        ],
      );
    });

    testWidgets('a malformed line shows its message and writes nothing', (
      tester,
    ) async {
      await openTextOf(tester, 'Example VPN');

      await tester.enterText(
        find.byType(EditableText),
        'proxy domain:example.com\nprxy domain:ok.ru',
      );
      await pumpFrames(tester);

      expect(find.text(labels.textView.unknownAction(line: 'prxy')), findsOne);
      await tester.tap(find.text(AppLocale.en.translations.common.save));
      await pumpFrames(tester);
      expect(repository.replaced, isEmpty);
    });

    testWidgets('Cancel puts the rules back as stored', (tester) async {
      await openTextOf(tester, 'Example VPN');

      await tester.enterText(find.byType(EditableText), 'direct domain:a.b');
      await pumpFrames(tester);
      await tester.tap(find.text(AppLocale.en.translations.common.cancel));
      await pumpFrames(tester);

      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'proxy domain:example.com\ndirect geosite:cn',
      );
      expect(repository.replaced, isEmpty);
    });

    for (final mode in [ShellMode.desktopAdvanced, ShellMode.mobile]) {
      testWidgets('text of one group does not open in another on $mode', (
        tester,
      ) async {
        await pumpPage(
          tester,
          mode: mode,
          state: RoutingState(
            groups: [
              routingGroup(
                id: 1,
                position: 0,
                isDefault: true,
                rules: [
                  ruleView(
                    1,
                    RuleKind.domain,
                    'alpha.example',
                    RuleOutcome.direct,
                  ),
                ],
              ),
              routingGroup(
                id: 2,
                position: 1,
                label: 'Mine',
                rules: [
                  ruleView(
                    2,
                    RuleKind.domain,
                    'beta.example',
                    RuleOutcome.proxy,
                    groupId: 2,
                  ),
                ],
              ),
            ],
          ),
        );

        await tester.ensureVisible(find.text(labels.viewMode.text));
        await tester.tap(find.text(labels.viewMode.text));
        await pumpFrames(tester);
        expect(
          tester
              .widget<EditableText>(find.byType(EditableText))
              .controller
              .text,
          contains('alpha.example'),
        );

        await tester.ensureVisible(find.text('Mine').first);
        await tester.tap(find.text('Mine').first);
        await pumpFrames(tester);
        await tester.ensureVisible(find.text(labels.viewMode.text));
        await tester.tap(find.text(labels.viewMode.text));
        await pumpFrames(tester);
        final opened =
            tester
                .widget<EditableText>(find.byType(EditableText))
                .controller
                .text;
        expect(opened, contains('beta.example'));
        expect(opened, isNot(contains('alpha.example')));

        await tester.ensureVisible(find.text(common.save));
        await tester.tap(find.text(common.save));
        await pumpFrames(tester);
        expect(repository.replaced, hasLength(1));
        final (groupId, rules) = repository.replaced.single;
        expect(groupId, 2);
        expect(
          [for (final rule in rules) (rule.outcome, rule.kind, rule.value)],
          [(RuleOutcome.proxy, RuleKind.domain, 'beta.example')],
        );
      });
    }

    testWidgets('an unsaved line stays with its group', (tester) async {
      await pumpPage(
        tester,
        state: RoutingState(
          groups: [
            routingGroup(
              id: 1,
              position: 0,
              isDefault: true,
              rules: [
                ruleView(
                  1,
                  RuleKind.domain,
                  'alpha.example',
                  RuleOutcome.direct,
                ),
              ],
            ),
            routingGroup(
              id: 2,
              position: 1,
              label: 'Mine',
              rules: [
                ruleView(
                  2,
                  RuleKind.domain,
                  'beta.example',
                  RuleOutcome.proxy,
                  groupId: 2,
                ),
              ],
            ),
          ],
        ),
      );

      await tester.tap(find.text(labels.viewMode.text));
      await pumpFrames(tester);
      await tester.enterText(
        find.byType(EditableText),
        'direct domain:edited.example',
      );
      await pumpFrames(tester);

      await tester.tap(find.text('Mine').first);
      await pumpFrames(tester);
      await tester.tap(find.text(labels.viewMode.text));
      await pumpFrames(tester);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        contains('beta.example'),
      );

      await tester.tap(find.text(labels.userRules).first);
      await pumpFrames(tester);
      await tester.tap(find.text(labels.viewMode.text));
      await pumpFrames(tester);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'direct domain:edited.example',
      );
    });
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

  group('Export of rules to a server', () {
    Future<FakeProfileFiles> export(
      WidgetTester tester, {
      bool nothingElse = false,
    }) async {
      final files = FakeProfileFiles();
      await pumpPage(tester, files: files);
      repository
        ..rulesToServers = 2
        ..exportsNothing = nothingElse;
      await tester.tap(find.byType(GlitchOptionsMenu));
      await pumpFrames(tester);
      await tester.tap(find.text(labels.group.export));
      await pumpFrames(tester, frames: 12);
      return files;
    }

    testWidgets('says they stay out before the file is saved', (tester) async {
      final files = await export(tester);

      expect(find.text(labels.group.exportWithout(n: 2)), findsOneWidget);
      expect(find.text(labels.group.notInFile), findsOneWidget);
      expect(files.saved, isEmpty);

      await tester.tap(find.widgetWithText(GlitchButton, labels.group.export));
      await pumpFrames(tester, frames: 12);
      expect(files.saved, hasLength(1));
    });

    testWidgets('can be turned back from', (tester) async {
      final files = await export(tester);

      await tester.tap(
        find.widgetWithText(
          GlitchButton,
          AppLocale.en.translations.common.cancel,
        ),
      );
      await pumpFrames(tester, frames: 12);

      expect(files.saved, isEmpty);
    });

    testWidgets('saves no file when the group has nothing else', (
      tester,
    ) async {
      final files = await export(tester, nothingElse: true);

      expect(find.text(labels.group.notInFile), findsOneWidget);
      expect(find.byType(GlitchToast), findsOneWidget);
      expect(files.saved, isEmpty);
    });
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
      picked: const PickedText('{"name":"Office","direct":["example.org"]}'),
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

  testWidgets('New group shows whole what a file sets before Create', (
    tester,
  ) async {
    const geosite = 'http://192.168.1.5:8080/lists/geosite.dat?of=work';
    const hidden = 'https://evil.example/q#DIRECT';
    const domain = 'online.a-bank-with-a-long-name.example';
    final files = FakeProfileFiles(
      picked: PickedText(
        jsonEncode({
          'name': 'Office',
          'enabled': false,
          'appliesTo': ['Example VPN', 'Somebody else'],
          'geosite': geosite,
          'dns': {
            'servers': ['https://dns.example/q', hidden, 'nonsense'],
            'hosts': {domain: '203.0.113.5'},
          },
          'direct': ['example.org'],
        }),
      ),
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

    final import = AppLocale.en.translations.routingImport;
    for (final shown in [
      geosite,
      hidden,
      domain,
      '203.0.113.5',
      labels.newGroup.createdOff,
    ]) {
      final text = find.text(shown);
      expect(text, findsOneWidget, reason: shown);
      expect(
        tester.renderObject<RenderParagraph>(text).didExceedMaxLines,
        isFalse,
        reason: shown,
      );
      expect(tester.widget<Text>(text).overflow, isNull, reason: shown);
    }
    expect(find.text(import.dnsBypassVpn), findsOneWidget);
    // The resolver that does not read, and the provider that is not here.
    expect(find.text(labels.profile.leftOut(n: 1)), findsNWidgets(2));
    expect(repository.created, isEmpty);

    await tester.tap(find.widgetWithText(GlitchButton, labels.newGroup.create));
    await pumpFrames(tester, frames: 12);
    expect(repository.created, [('Office', 1)]);
    expect(repository.createdScope, {42});
  });

  testWidgets('New group shows the address of a file\'s one long record', (
    tester,
  ) async {
    final domain =
        '${List.filled(12, 'a-long-label-of-a-name').join('.')}.example';
    final files = FakeProfileFiles(
      picked: PickedText(
        jsonEncode({
          'name': 'Office',
          'dns': {
            'hosts': {
              domain: ['203.0.113.5', '203.0.113.6', '203.0.113.7'],
            },
          },
        }),
      ),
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

    final list = find.ancestor(
      of: find.text(domain),
      matching: find.byType(ListView),
    );
    final position =
        tester
            .state<ScrollableState>(
              find.descendant(
                of: list.first,
                matching: find.byType(Scrollable),
              ),
            )
            .position;
    expect(position.maxScrollExtent, 0);
  });

  // New group's goldens never pick a file, so a refusal and a closed picker
  // are invisible to them.
  testWidgets('a file that does not read says so as a paste would', (
    tester,
  ) async {
    final files = FakeProfileFiles(picked: const PickedUnreadable());
    await pumpPage(tester, files: files);

    await tester.tap(find.text(labels.group.kNew));
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text(labels.newGroup.fromFile));
    await pumpFrames(tester, frames: 12);

    expect(
      find.text(AppLocale.en.translations.routingLink.refused.profile),
      findsOneWidget,
    );
    expect(
      tester.widget<GlitchToast>(find.byType(GlitchToast)).type,
      GlitchToastType.warning,
    );
    expect(_radioOn(tester, labels.newGroup.fromFile), isFalse);
    expect(repository.created, isEmpty);
  });

  testWidgets('nothing picked says nothing', (tester) async {
    final files = FakeProfileFiles(picked: const NothingPicked());
    await pumpPage(tester, files: files);

    await tester.tap(find.text(labels.group.kNew));
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text(labels.newGroup.fromFile));
    await pumpFrames(tester, frames: 12);

    expect(find.byType(GlitchToast), findsNothing);
    expect(_radioOn(tester, labels.newGroup.fromFile), isFalse);
    expect(repository.created, isEmpty);
  });

  testWidgets('a paste that is no profile says the profile was refused', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text(labels.group.kNew));
    await pumpFrames(tester, frames: 12);
    await tester.enterText(find.byType(EditableText).last, 'Mine');
    await tester.tap(find.text(labels.newGroup.fromLink));
    await pumpFrames(tester, frames: 12);
    await tester.enterText(find.byType(EditableText).last, 'not a profile');
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.widgetWithText(GlitchButton, labels.newGroup.create));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await pumpFrames(tester, frames: 12);

    expect(
      find.text(AppLocale.en.translations.routingLink.refused.profile),
      findsOneWidget,
    );
    expect(repository.created, isEmpty);
  });

  group('where a group applies', () {
    final servers = AppLocale.en.translations.serverSelection.myOwnServers;
    final exampleServers = labels.scope.provider(provider: 'Example VPN');
    final notAVpnServers = labels.scope.provider(provider: 'NotAVPN');

    Finder inChoice(Finder finder) =>
        find.descendant(of: find.byType(AppliesToChoice), matching: finder);

    Future<void> open(WidgetTester tester, String group) async {
      await tester.tap(find.text(group).first);
      await pumpFrames(tester);
    }

    Future<void> openAppliesTo(WidgetTester tester) async {
      await tester.tap(find.text(labels.appliesTo));
      await pumpFrames(tester);
    }

    testWidgets('an empty My servers is named and ticked in Selected servers', (
      tester,
    ) async {
      final selected = ValueNotifier<Set<int>?>(null);
      addTearDown(selected.dispose);
      await pumpScreen(
        tester,
        Scaffold(
          body: ValueListenableBuilder(
            valueListenable: selected,
            builder:
                (context, ids, _) => AppliesToChoice(
                  group: routingGroup(
                    id: 1,
                    position: 0,
                    rules: const [],
                    serverGroupIds: ids,
                  ),
                  onAllServers: () => selected.value = null,
                  onServerGroups: (value) => selected.value = value,
                  onToggleServerGroup: (_) {},
                ),
          ),
        ),
        mode: ShellMode.desktopAdvanced,
        tickersEnabled: true,
        overrides: [
          configGroupsProvider.overrideWith(
            (ref) => Stream.value([
              ...sampleProviders(),
              ProviderWithServers(provider: manualProvider, servers: const []),
            ]),
          ),
        ],
      );
      await pumpFrames(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AppliesToChoice)),
      );
      expect(
        groupScopeLabel(
          AppLocale.en.translations,
          providerName: null,
          isProvider: false,
          serverGroupIds: {manualProvider.id},
          choices: container.read(serverGroupChoicesProvider),
        ),
        servers,
      );
      await tester.tap(find.text(labels.scope.selected));
      await pumpFrames(tester);
      expect(selected.value, {manualProvider.id, 42, 43});
      expect(find.text(servers), findsOneWidget);
    });

    testWidgets("the list names the server groups a user's group applies to", (
      tester,
    ) async {
      await pumpPage(tester);

      expect(find.text('$servers, $exampleServers'), findsOneWidget);
    });

    testWidgets("a provider's group shows its provider in a locked field", (
      tester,
    ) async {
      await pumpPage(tester);
      await open(tester, 'Example VPN');

      final field = find.byType(LockedField);
      expect(field, findsOneWidget);
      expect(
        find.descendant(of: field, matching: find.text(exampleServers)),
        findsOneWidget,
      );
      expect(
        find.descendant(of: field, matching: find.byIcon(GlitchIcons.lock)),
        findsOneWidget,
      );
      await tester.tap(find.text(labels.appliesTo));
      await pumpFrames(tester);
      expect(find.byType(AppliesToChoice), findsNothing);
    });

    testWidgets("a user's group shows its value and opens to the choice", (
      tester,
    ) async {
      await pumpPage(tester);
      await open(tester, 'Work');

      expect(find.byType(AppliesToChoice), findsNothing);
      await openAppliesTo(tester);

      expect(inChoice(find.text(labels.scope.all)), findsOneWidget);
      expect(inChoice(find.text(labels.scope.selected)), findsOneWidget);
      expect(inChoice(find.byType(GlitchCheckbox)), findsNWidgets(3));
      expect(inChoice(find.text(servers)), findsOneWidget);
      expect(inChoice(find.text(exampleServers)), findsOneWidget);
      expect(inChoice(find.text(notAVpnServers)), findsOneWidget);
    });

    testWidgets('ticking a server group writes the set', (tester) async {
      await pumpPage(tester);
      await open(tester, 'Work');
      await openAppliesTo(tester);

      await tester.tap(inChoice(find.text(notAVpnServers)));
      await pumpFrames(tester);

      expect(repository.toggledServerGroups, [(2, 43)]);
    });

    testWidgets('unticking takes a server group out of the set', (
      tester,
    ) async {
      await pumpPage(tester);
      await open(tester, 'Work');
      await openAppliesTo(tester);

      await tester.tap(inChoice(find.text(exampleServers)));
      await pumpFrames(tester);

      expect(repository.toggledServerGroups, [(2, 42)]);
    });

    testWidgets('two taps before a rebuild each toggle one server group', (
      tester,
    ) async {
      await pumpPage(tester);
      await open(tester, 'Work');
      await openAppliesTo(tester);

      await tester.tap(inChoice(find.text(notAVpnServers)));
      await tester.tap(inChoice(find.text(servers)));
      await pumpFrames(tester);

      expect(repository.toggledServerGroups, [(2, 43), (2, ownServersId)]);
      expect(repository.scopedToServerGroups, isEmpty);
    });

    testWidgets('All servers writes that', (tester) async {
      await pumpPage(tester);
      await open(tester, 'Work');
      await openAppliesTo(tester);

      await tester.tap(inChoice(find.text(labels.scope.all)));
      await pumpFrames(tester);

      expect(repository.scopedToAll, [2]);
    });

    testWidgets('Selected servers starts from every server group ticked', (
      tester,
    ) async {
      await pumpPage(tester);
      await openAppliesTo(tester);

      expect(inChoice(find.byType(GlitchCheckbox)), findsNothing);
      await tester.tap(inChoice(find.text(labels.scope.selected)));
      await pumpFrames(tester);

      expect(repository.scopedToServerGroups, [(1, '41,42,43')]);
    });

    testWidgets('an empty set says it applies to no servers', (tester) async {
      await pumpPage(tester, state: emptiedRoutingState());
      await open(tester, 'Streaming');

      expect(find.text(labels.scope.appliesToNone), findsOneWidget);
      expect(find.text(labels.scope.none), findsAtLeastNWidgets(2));
    });

    testWidgets('a group on selected servers does not say it applies nowhere', (
      tester,
    ) async {
      await pumpPage(tester);
      await open(tester, 'Work');

      expect(find.text(labels.scope.appliesToNone), findsNothing);
    });

    testWidgets('the phone draws the same rows', (tester) async {
      await pumpPage(tester, mode: ShellMode.mobile);
      await open(tester, 'Work');
      await openAppliesTo(tester);

      expect(inChoice(find.byType(GlitchCheckbox)), findsNWidgets(3));
      await tester.tap(inChoice(find.text(exampleServers)));
      await pumpFrames(tester);
      expect(repository.toggledServerGroups, [(2, 42)]);
    });
  });

  testWidgets('New group copies the rules of a group the user picks', (
    tester,
  ) async {
    await pumpPage(tester);

    await tester.tap(find.text(labels.group.kNew));
    await pumpFrames(tester, frames: 12);
    await tester.enterText(find.byType(EditableText).last, 'Mine');
    await tester.tap(find.text(labels.newGroup.fromGroup));
    await pumpFrames(tester, frames: 12);
    expect(find.byType(GlitchSelect<int>), findsOneWidget);
    await tester.tap(find.widgetWithText(GlitchButton, labels.newGroup.create));
    await pumpFrames(tester, frames: 12);

    expect(repository.copied, [(1, 'Mine')]);
  });

  testWidgets('Tab from the server button lands on Close', (tester) async {
    await pumpPage(
      tester,
      selection: const SelectedBalancer(ProviderGroupKey(42)),
      providers: routeProviders(),
    );
    final onPage = find.text('.ru').evaluate().length;

    await tester.tap(find.text(labels.preview.action));
    await pumpFrames(tester, frames: 12);
    expect(find.text('.ru').evaluate().length, greaterThan(onPage));

    final change = find.text(AppLocale.en.translations.serverSelection.change);
    Focus.of(tester.element(change)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await pumpFrames(tester, frames: 8);

    final close = find.descendant(
      of: find.byType(GlitchDrawer),
      matching: find.byIcon(GlitchIcons.close),
    );
    expect(close, findsOneWidget);
    expect(FocusManager.instance.primaryFocus, Focus.of(tester.element(close)));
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
    await tester.tap(find.text('Example VPN').last);
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text('Frankfurt'));
    await pumpFrames(tester, frames: 12);

    // Back on the view, the picked server is the one it reads.
    expect(find.text('Frankfurt'), findsOneWidget);
    expect(find.text(labels.preview.groups.toUpperCase()), findsOneWidget);
  });

  testWidgets('What applies reads Favourites\' Auto as the home chose it', (
    tester,
  ) async {
    await pumpPage(
      tester,
      selection: const SelectedBalancer(GroupKey.favourites),
      providers: [
        ProviderWithServers(
          provider: subscriptionProvider(42, 'Example VPN'),
          servers: [
            savedServer(
              101,
              'Amsterdam',
              providerId: 42,
            ).copyWith(favourite: true),
            savedServer(102, 'Frankfurt', providerId: 42),
          ],
        ),
      ],
    );

    await tester.tap(find.text(labels.preview.action));
    await pumpFrames(tester, frames: 12);

    expect(
      find.text(
        AppLocale.en.translations.settings.routing.route.group(
          provider: AppLocale.en.translations.serverSelection.favourites,
        ),
      ),
      findsOneWidget,
    );
    expect(find.text(labels.preview.groups.toUpperCase()), findsOneWidget);
  });

  testWidgets('What applies names the group each part of its DNS is from', (
    tester,
  ) async {
    const encrypted = 'https://dns.example.com/dns-query';
    await pumpPage(
      tester,
      selection: const SelectedServer(101),
      providers: [
        ProviderWithServers(
          provider: subscriptionProvider(42, 'Example VPN'),
          servers: [savedServer(101, 'Amsterdam', providerId: 42)],
        ),
      ],
      state: RoutingState(
        groups: [
          routingGroup(
            id: 1,
            position: 0,
            label: 'Elsewhere',
            serverGroupIds: {43},
            dnsServers: '["9.9.9.9"]',
            dnsDirectServers: '["https://other.example.com/dns-query"]',
            domainStrategy: 'ipondemand',
            rules: const [],
          ),
          routingGroup(
            id: 2,
            position: 1,
            label: 'Work',
            dnsServers: '["8.8.4.4"]',
            domainStrategy: 'ipifnonmatch',
            rules: const [],
          ),
          routingGroup(
            id: 3,
            position: 2,
            label: 'Bank',
            dnsDirectServers: '["$encrypted"]',
            rules: const [],
          ),
        ],
      ),
    );
    await tester.tap(find.text(labels.preview.action));
    await pumpFrames(tester, frames: 12);

    for (final (line, value, group) in [
      (labels.preview.throughVpn, '8.8.4.4', 'Work'),
      (labels.preview.bypassVpn, encrypted, 'Bank'),
      (labels.domainStrategy.label, 'ipifnonmatch', 'Work'),
    ]) {
      final row = find.widgetWithText(Row, line);
      for (final words in [value, labels.preview.from(group: group)]) {
        expect(
          find.descendant(of: row, matching: find.text(words)),
          findsOneWidget,
        );
      }
    }
  });

  testWidgets(
    'What applies under Auto leaves out a provider the engine drops',
    (tester) async {
      await pumpPage(
        tester,
        engineMode: EngineMode.xray,
        selection: const SelectedAllProviders(),
        providers: [
          ProviderWithServers(
            provider: subscriptionProvider(42, 'Example VPN'),
            servers: [savedServer(101, 'Amsterdam', providerId: 42)],
          ),
          ProviderWithServers(
            provider: subscriptionProvider(43, 'NotAVPN'),
            servers: [hysteriaServer(103, 'Warsaw', providerId: 43)],
          ),
        ],
        state: RoutingState(
          groups: [
            routingGroup(
              id: 3,
              position: 0,
              label: 'Glitch only',
              serverGroupIds: {42},
              rules: [
                ruleView(
                  1,
                  RuleKind.domain,
                  'a.example',
                  RuleOutcome.direct,
                  groupId: 3,
                ),
              ],
            ),
            routingGroup(
              id: 4,
              position: 1,
              label: 'NotAVPN only',
              serverGroupIds: {43},
              rules: [
                ruleView(
                  2,
                  RuleKind.domain,
                  'b.example',
                  RuleOutcome.direct,
                  groupId: 4,
                ),
              ],
            ),
          ],
        ),
      );

      final onPage = find.text('a.example').evaluate().length;
      await tester.tap(find.text(labels.preview.action));
      await pumpFrames(tester, frames: 12);
      // xray drops NotAVPN's only link, so the pool Auto connects to holds
      // Example VPN alone, and the group scoped to NotAVPN does not apply.
      expect(find.text('a.example').evaluate().length, greaterThan(onPage));
      expect(find.text('b.example'), findsNothing);
    },
  );

  testWidgets('the phone stacks the list over the selected group', (
    tester,
  ) async {
    await pumpPage(tester, mode: ShellMode.mobile);

    double top(String text) => tester.getTopLeft(find.text(text).first).dy;
    expect(top(labels.catchAll.title), lessThan(top('Work')));
    expect(top('Work'), lessThan(top(labels.rulesLabel.toUpperCase())));
  });

  testWidgets('the phone keeps the rules editor’s actions above the keyboard', (
    tester,
  ) async {
    const keyboard = 300.0;
    const screen = Size(390, 800);
    await pumpScreen(
      tester,
      Scaffold(body: advancedRoutingPage()),
      mode: ShellMode.mobile,
      size: screen,
      overrides: advancedRoutingOverrides(
        repository: recordingRuleRepository(),
      ),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester, frames: 12);
    Future<void> reveal(Finder finder) async {
      await tester.ensureVisible(finder.first);
      await pumpFrames(tester, frames: 12);
    }

    await reveal(find.text('Example VPN'));
    await tester.tap(find.text('Example VPN').first);
    await pumpFrames(tester, frames: 12);
    await reveal(find.text(labels.viewMode.text));
    await tester.tap(find.text(labels.viewMode.text).first);
    await pumpFrames(tester, frames: 12);

    await reveal(find.byType(EditableText));
    await tester.tap(find.byType(EditableText));
    tester.view.viewInsets = const FakeViewPadding(bottom: keyboard);
    addTearDown(tester.view.resetViewInsets);
    await pumpFrames(tester, frames: 12);

    final common = AppLocale.en.translations.common;
    const edge = 800 - keyboard;
    expect(
      tester.getBottomLeft(find.text(common.save)).dy,
      lessThanOrEqualTo(edge),
    );
    expect(
      tester.getBottomLeft(find.text(common.cancel)).dy,
      lessThanOrEqualTo(edge),
    );
  });
}

bool _radioOn(WidgetTester tester, String label) {
  final surface =
      find
          .ancestor(of: find.text(label), matching: find.byType(GlitchSurface))
          .first;
  return tester
      .widget<GlitchRadio>(
        find.descendant(of: surface, matching: find.byType(GlitchRadio)),
      )
      .value;
}
