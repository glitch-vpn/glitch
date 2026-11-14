// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/data/repositories/route_target.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/presentation/route_target_panel.dart';
import 'package:glitch_vpn/features/settings/presentation/routing_settings_body.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;
  final common = AppLocale.en.translations.common;
  late RecordingRuleRepository repository;

  Future<void> pump(WidgetTester tester, ShellMode mode) async {
    repository = recordingRuleRepository();
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      mode: mode,
      size: mode == ShellMode.mobile ? const Size(390, 2600) : null,
      overrides: [
        ...advancedRoutingOverrides(
          repository: repository,
          state: routeRoutingState(),
          providers: routeProviders(),
        ),
        offerableKindsProvider.overrideWithValue(const [RuleKind.domain]),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester, frames: 12);
  }

  for (final mode in [ShellMode.desktopAdvanced, ShellMode.mobile]) {
    group('on ${mode.name}', () {
      testWidgets('a rule writes where it goes, in the target’s own name', (
        tester,
      ) async {
        await pump(tester, mode);

        expect(find.text('Amsterdam'), findsAtLeastNWidgets(1));
        expect(find.text('Frankfurt'), findsAtLeastNWidgets(1));
        expect(find.text(labels.route.group(provider: 'Glitch VPN')), findsOne);
      });

      testWidgets('a rule whose server is gone says traffic is blocked', (
        tester,
      ) async {
        await pump(tester, mode);

        expect(find.text('Oslo'), findsOneWidget);
        expect(find.text(labels.route.missing.server), findsOneWidget);
        // One missing target, counted among the errors.
        expect(find.text('${labels.filter.errors} 1'), findsOneWidget);
      });
    });
  }

  testWidgets('the desktop’s input row takes a target before it adds', (
    tester,
  ) async {
    await pump(tester, ShellMode.desktopAdvanced);

    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await pumpFrames(tester);
    await tester.tap(find.text(labels.ruleOutcome.route).last);
    await pumpFrames(tester);

    expect(find.text(labels.route.chooseServer), findsOneWidget);

    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);
    expect(repository.added, isEmpty);
  });

  testWidgets('a phone rule sheet offers the server outcome and its target', (
    tester,
  ) async {
    await pump(tester, ShellMode.mobile);

    await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text(labels.ruleOutcome.route).last);
    await pumpFrames(tester);

    expect(find.text(labels.route.chooseServer), findsOneWidget);
    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await pumpFrames(tester);
    expect(
      tester
          .widget<GlitchButton>(find.widgetWithText(GlitchButton, common.add))
          .onPressed,
      isNull,
      reason: 'a route has nowhere to go until a target is chosen',
    );
  });

  /// Add rule, a domain, Route to, then [choose] drives the picker to a target.
  Future<void> addPhoneRouteRule(
    WidgetTester tester,
    Future<void> Function() choose,
  ) async {
    await pump(tester, ShellMode.mobile);
    await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
    await pumpFrames(tester, frames: 12);
    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await tester.tap(find.text(labels.ruleOutcome.route).last);
    await pumpFrames(tester);
    await tester.tap(find.text(labels.route.chooseServer));
    await pumpFrames(tester, frames: 12);
    await choose();

    // The rule's sheet is still up, holding the pick, and Add writes it.
    expect(find.text(labels.form.action), findsOneWidget);
    final add = find.widgetWithText(GlitchButton, common.add);
    expect(tester.widget<GlitchButton>(add).onPressed, isNotNull);
    await tester.tap(add);
    await pumpFrames(tester, frames: 12);
    expect(repository.added, [
      (1, RuleKind.domain, 'example.org', RuleOutcome.route),
    ]);
  }

  testWidgets('a phone rule sheet takes a server and adds the rule', (
    tester,
  ) async {
    await addPhoneRouteRule(tester, () async {
      await tester.tap(find.text('Glitch VPN').last);
      await pumpFrames(tester, frames: 12);
      await tester.tap(find.text('Frankfurt').last);
      await pumpFrames(tester, frames: 12);
    });

    expect(repository.addedTargets.single?.serverId, 102);
  });

  testWidgets('a phone rule sheet takes a provider’s group', (tester) async {
    await addPhoneRouteRule(tester, () async {
      await tester.tap(find.text('Glitch VPN').last);
      await pumpFrames(tester, frames: 12);
      await tester.tap(
        find.text(AppLocale.en.translations.serverSelection.auto.title).last,
      );
      await pumpFrames(tester, frames: 12);
    });

    expect(repository.addedTargets.single?.kind, RuleTargetKind.group);
  });

  testWidgets('a phone rule sheet takes a chain', (tester) async {
    await addPhoneRouteRule(tester, () async {
      await tester.tap(find.text(labels.route.chain));
      await pumpFrames(tester, frames: 12);
      for (final name in ['Amsterdam', 'Frankfurt']) {
        await tester.tap(find.text(labels.route.chooseServer).first);
        await pumpFrames(tester, frames: 12);
        await tester.tap(find.text('Glitch VPN').last);
        await pumpFrames(tester, frames: 12);
        await tester.tap(find.text(name).last);
        await pumpFrames(tester, frames: 12);
      }
      await tester.tap(find.widgetWithText(GlitchButton, common.done));
      await pumpFrames(tester, frames: 12);
    });

    expect(repository.addedTargets.single?.kind, RuleTargetKind.chain);
  });

  testWidgets('back from the phone rule sheet’s Route to keeps the draft', (
    tester,
  ) async {
    await pump(tester, ShellMode.mobile);
    await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
    await pumpFrames(tester, frames: 12);
    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await tester.tap(find.text(labels.ruleOutcome.route).last);
    await pumpFrames(tester);
    await tester.tap(find.text(labels.route.chooseServer));
    await pumpFrames(tester, frames: 12);
    await tester.tap(
      find.byIcon(
        tester.element(find.byType(RoutingSettingsBody)).tokens.icons.back,
      ),
    );
    await pumpFrames(tester, frames: 12);

    expect(find.text(labels.form.action), findsOneWidget);
    expect(find.text('example.org'), findsOneWidget);
  });

  testWidgets('the desktop’s input row adds a rule through a server', (
    tester,
  ) async {
    await pump(tester, ShellMode.desktopAdvanced);

    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await pumpFrames(tester);
    await tester.tap(find.text(labels.ruleOutcome.route).last);
    await pumpFrames(tester);
    await tester.tap(find.text(labels.route.chooseServer));
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text('Glitch VPN').last);
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text('Frankfurt').last);
    await pumpFrames(tester, frames: 12);

    await tester.tap(find.byType(EditableText).last);
    await pumpFrames(tester);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await pumpFrames(tester);
    expect(repository.added, [
      (1, RuleKind.domain, 'example.org', RuleOutcome.route),
    ]);
    expect(repository.addedTargets.single?.serverId, 102);
  });

  group('Route to', () {
    Future<List<RouteTarget>> open(
      WidgetTester tester,
      ShellMode mode, {
      RouteTarget? initial,
    }) async {
      await pump(tester, mode);
      final chosen = <RouteTarget>[];
      showRouteTo(
        tester.element(find.byType(RoutingSettingsBody)),
        initial: initial,
        onChosen: chosen.add,
      );
      await pumpFrames(tester, frames: 12);
      return chosen;
    }

    for (final mode in [ShellMode.desktopAdvanced, ShellMode.mobile]) {
      testWidgets('a server is one pick on ${mode.name}', (tester) async {
        final chosen = await open(tester, mode);

        // The desktop's drawer stands over the input row, whose Action
        // segment names the same word.
        expect(
          find.text(labels.route.server),
          findsNWidgets(mode == ShellMode.mobile ? 1 : 2),
        );
        expect(find.text(labels.route.chain), findsOneWidget);

        await tester.tap(find.text('Glitch VPN').last);
        await pumpFrames(tester, frames: 12);
        await tester.tap(find.text('Frankfurt').last);
        await pumpFrames(tester, frames: 12);

        expect(chosen, [
          const RouteTarget.server(serverId: 102, name: 'Frankfurt'),
        ]);
      });

      testWidgets('a provider’s Auto is a group on ${mode.name}', (
        tester,
      ) async {
        final chosen = await open(tester, mode);

        await tester.tap(find.text('Glitch VPN').last);
        await pumpFrames(tester, frames: 12);
        await tester.tap(
          find.text(AppLocale.en.translations.serverSelection.auto.title).last,
        );
        await pumpFrames(tester, frames: 12);

        expect(chosen.single.kind, RuleTargetKind.group);
        expect(chosen.single.providerId, 42);
      });

      testWidgets('a chain needs two servers before Done on ${mode.name}', (
        tester,
      ) async {
        final chosen = await open(tester, mode);
        await tester.tap(find.text(labels.route.chain));
        await pumpFrames(tester, frames: 12);

        Finder done() => find.widgetWithText(GlitchButton, common.done);
        expect(tester.widget<GlitchButton>(done()).onPressed, isNull);
        expect(find.text(labels.route.exitNote), findsOneWidget);

        for (final (slot, name) in [(0, 'Amsterdam'), (1, 'Frankfurt')]) {
          // The desktop's button is its «Change»; the phone's card is the target.
          await tester.tap(
            mode.isDesktop
                ? find.widgetWithText(GlitchButton, 'Change').at(slot)
                : find.text(labels.route.chooseServer).first,
          );
          await pumpFrames(tester, frames: 12);
          await tester.tap(find.text('Glitch VPN').last);
          await pumpFrames(tester, frames: 12);
          await tester.tap(find.text(name).last);
          await pumpFrames(tester, frames: 12);
          expect(slot, lessThan(2));
        }

        await tester.tap(done());
        await pumpFrames(tester, frames: 12);

        expect(chosen.single.kind, RuleTargetKind.chain);
        expect(
          [for (final hop in chosen.single.hops) hop.serverId],
          [101, 102],
        );
      });
    }
  });
}
