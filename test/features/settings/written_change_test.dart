// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/features/settings/application/held_routing_change.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart'
    show offerableKindsProvider;
import 'package:glitch/features/settings/application/standard_routing.dart';
import 'package:glitch/features/settings/presentation/add_rule_wizard.dart';
import 'package:glitch/features/settings/presentation/group_dns_section.dart';
import 'package:glitch/features/settings/presentation/routing_changes.dart';
import 'package:glitch/features/settings/presentation/routing_rules_section.dart';
import 'package:glitch/features/settings/presentation/standard_routing_body.dart';
import 'package:glitch/features/settings/presentation/standard_routing_rows.dart';
import 'package:glitch/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_status_channel.dart';

import '../../support/advanced_routing_host.dart' show routingGroup, ruleView;
import '../../support/fake_vpn_service.dart';
import '../../support/fixtures.dart';
import '../../support/geo_downloads.dart';
import '../../support/held_routing.dart';
import '../../support/held_writes.dart';
import '../../support/process_picker_host.dart';
import '../../support/pump_screen.dart';
import '../../support/results.dart';

/// The rule's row, the target it routes to, the hops of that target and the mark
/// of an edit on its group.
const _statementsOfARule = 4;

Widget _standardRouting() =>
    SliverToBoxAdapter(child: StandardRoutingBody(onOpenMode: () {}));

/// What a press wrote takes hold also when the screen it was made on has closed
/// before the write returned, or a later write of it was refused.
void main() {
  setUpAll(loadAppFonts);

  final t = AppLocale.en.buildSync();
  final labels = t.settings.routing;
  final failure = find.text(t.storeFailure.notSaved);

  late HeldWrites writes;
  late ReconnectsAsked asks;
  late HeldGeoDownloads files;
  late ValueNotifier<bool> open;
  late int groupId;

  setUp(() async {
    asks = ReconnectsAsked();
    writes = HeldWrites();
    addTearDown(writes.database.close);
    files = HeldGeoDownloads(writes.database);
    open = ValueNotifier(true);
    addTearDown(open.dispose);
    groupId = await files.rules.defaultGroupId();
  });

  /// [sliver] as a screen under the shell's listener, over a running session that took what
  /// the store holds.
  Future<void> pumpUnderShell(
    WidgetTester tester,
    Widget sliver, {
    ShellMode mode = ShellMode.mobile,
    bool advanced = false,
  }) async {
    await pumpScreen(
      tester,
      HeldRoutingListener(
        child: Scaffold(
          body: ValueListenableBuilder(
            valueListenable: open,
            builder:
                (_, isOpen, _) =>
                    isOpen
                        ? CustomScrollView(slivers: [sliver])
                        : const SizedBox.shrink(),
          ),
        ),
      ),
      mode: mode,
      overrides: [
        ...files.overrides,
        ...asks.overrides,
        vpnServiceProvider.overrideWithValue(
          FakeVpnService()..emit(VpnStatus.connected),
        ),
        preferencesProvider.overrideWith((ref) => Stream.value(preferences())),
        offerableKindsProvider.overrideWithValue([
          if (mode.isDesktopScope) RuleKind.process else RuleKind.app,
        ]),
        windowsAppPicker(),
        runningProcessesSourceProvider.overrideWithValue(
          FakeRunningProcesses(windowsRunningProcesses),
        ),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(HeldRoutingListener)),
      listen: false,
    );
    valueOf(
      await container
          .read(settingsRepositoryProvider)
          .setDesktopAdvanced(advanced),
    );
    await startSession(container);
    await pumpFrames(tester);
    asks.count = 0;
    expect(asks.count, 0);
  }

  /// [press] is made, the screen closes, and only then does the store answer.
  Future<void> closeBeforeWritten(
    WidgetTester tester,
    Future<void> Function() press,
  ) async {
    writes.hold();
    await press();
    await pumpFrames(tester);
    open.value = false;
    await pumpFrames(tester);
    expect(asks.count, 0);
    writes.release();
    await pumpFrames(tester);
  }

  Future<void> blockSites() async {
    for (final site in ['one.example', 'two.example']) {
      valueOf(
        await files.rules.addRule(
          groupId: groupId,
          kind: RuleKind.domain,
          value: site,
          outcome: RuleOutcome.reject,
        ),
      );
    }
  }

  Future<Widget> rulesSection() async => RoutingRulesSection(
    group: routingGroup(
      id: groupId,
      position: 0,
      isDefault: true,
      rules: [
        for (final rule in (await files.rules.loadGroups()).single.rules)
          ruleView(rule.id, rule.kind, rule.value, rule.outcome),
      ],
    ),
  );

  Future<void> selectBoth(WidgetTester tester) async {
    await tester.longPress(find.text('one.example'));
    await pumpFrames(tester);
    await tester.tap(find.text('two.example'));
    await pumpFrames(tester);
  }

  group('on a screen that closes before the store answers,', () {
    testWidgets('a group\'s resolver takes hold', (tester) async {
      await pumpUnderShell(
        tester,
        SliverToBoxAdapter(
          child: GroupDnsSection(
            group: routingGroup(
              id: groupId,
              position: 0,
              isDefault: true,
              rules: const [],
            ),
          ),
        ),
        advanced: true,
      );

      await closeBeforeWritten(tester, () async {
        await tester.enterText(find.byType(EditableText).first, '9.9.9.9');
        FocusManager.instance.primaryFocus!.unfocus();
      });

      expect(asks.count, 1);
    });

    testWidgets('a DNS server picked in Standard takes hold', (tester) async {
      await pumpUnderShell(tester, _standardRouting());

      await closeBeforeWritten(tester, () async {
        await tester.ensureVisible(find.text('Quad9'));
        await tester.tap(find.text('Quad9'));
      });

      expect(asks.count, 1);
    });

    testWidgets('a site removed takes hold', (tester) async {
      await blockSites();
      await pumpUnderShell(tester, _standardRouting());

      await closeBeforeWritten(tester, () async {
        await tester.ensureVisible(find.byType(RemoveSlot).first);
        await tester.tap(find.byType(RemoveSlot).first);
      });

      expect(asks.count, 1);
    });

    testWidgets('rules deleted together take hold', (tester) async {
      await blockSites();
      await pumpUnderShell(tester, await rulesSection());
      await selectBoth(tester);

      await closeBeforeWritten(
        tester,
        () => tester.tap(find.text(t.common.delete)),
      );

      expect((await files.rules.loadGroups()).single.rules, isEmpty);
      expect(asks.count, 1);
    });
  });

  group('beside a later write the store refuses,', () {
    testWidgets('a rule whose list changed takes hold', (tester) async {
      await blockSites();
      await pumpUnderShell(tester, await rulesSection());
      await selectBoth(tester);

      writes.refuseAfter(_statementsOfARule);
      await tester.tap(find.text(labels.outcome.direct));
      await pumpFrames(tester);

      expect(asks.count, 1);
    });

    testWidgets(
      'an app the wizard added takes hold once it is closed',
      (tester) async {
        final projection = StandardProjection.read(
          mode: CatchAll.proxyAll,
          appKind: RuleKind.process,
          groups: [ruleGroupWithRules()],
        );
        await pumpUnderShell(
          tester,
          SliverToBoxAdapter(
            child: Consumer(
              builder:
                  (context, ref, _) => TextButton(
                    onPressed:
                        () => unawaited(
                          showAddRuleWizard(
                            context,
                            ref,
                            projection: projection,
                          ),
                        ),
                    child: const Text('wizard'),
                  ),
            ),
          ),
          mode: ShellMode.desktopAdvanced,
        );
        await tester.tap(find.text('wizard'));
        await pumpFrames(tester);
        await tester.tap(find.text(labels.entryKind.app).last);
        await pumpFrames(tester);
        for (final name in ['curl', 'tool']) {
          await tester.enterText(find.byType(EditableText).first, name);
          await tester.pump(const Duration(milliseconds: 300));
          await pumpFrames(tester);
          await tester.tap(find.text('Use $name.exe'));
          await pumpFrames(tester);
        }

        writes.refuseAfter(_statementsOfARule);
        await tester.tap(find.text('Add 2'));
        await pumpFrames(tester);

        expect(
          (await files.rules.loadGroups()).single.rules.single.value,
          'curl.exe',
        );
        expect(asks.count, 0);

        final wizard = tester.element(find.text('Add 2'));
        Navigator.of(wizard).pop();
        await pumpFrames(tester, frames: 30);
        ProviderScope.containerOf(
          tester.element(find.byType(HeldRoutingListener)),
          listen: false,
        ).read(heldRoutingChangeProvider.notifier).handLifted();
        await pumpFrames(tester);
        expect(asks.count, 1);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );
  });

  testWidgets('a write the store refuses is reported and costs no '
      'reconnect', (tester) async {
    await pumpUnderShell(tester, _standardRouting());

    writes.refuseAfter(0);
    await tester.ensureVisible(find.text('Quad9'));
    await tester.tap(find.text('Quad9'));
    await pumpFrames(tester);

    expect(failure, findsOneWidget);
    expect(asks.count, 0);
  });
}
