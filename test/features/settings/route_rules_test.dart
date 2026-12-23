// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/country_flag.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/presentation/routing_settings_body.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;
  final common = AppLocale.en.translations.common;
  late RecordingRuleRepository repository;

  Future<void> pump(WidgetTester tester, ShellMode mode) async {
    repository = await pumpRouteFixturePage(tester, mode);
  }

  for (final mode in [ShellMode.desktopAdvanced, ShellMode.mobile]) {
    group('on ${mode.name}', () {
      testWidgets('a rule writes where it goes, in the target’s own name', (
        tester,
      ) async {
        await pump(tester, mode);

        expect(find.text('Amsterdam'), findsAtLeastNWidgets(1));
        expect(find.text('Frankfurt'), findsAtLeastNWidgets(1));
        expect(
          find.text(labels.route.group(provider: 'Example VPN')),
          findsOne,
        );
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

      testWidgets('a name a profile gave is drawn as its server', (
        tester,
      ) async {
        repository = await pumpRouteFixturePage(
          tester,
          mode,
          state: RoutingState(
            groups: [
              routingGroup(
                id: 1,
                position: 0,
                isDefault: true,
                rules: [
                  for (final (index, name)
                      in const ['Amsterdam', '🇳🇴 Oslo'].indexed)
                    ruleView(
                      index + 1,
                      RuleKind.domain,
                      'd$index.example',
                      RuleOutcome.route,
                      target: RouteTarget.providerName(
                        providerId: 42,
                        name: name,
                      ),
                    ),
                  ruleView(
                    3,
                    RuleKind.domain,
                    'chain.example',
                    RuleOutcome.route,
                    target: RouteTarget.namedChain(
                      providerId: 42,
                      names: const ['Frankfurt', 'Riga'],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        final flags = tester
            .widgetList<CountryFlag>(find.byType(CountryFlag))
            .map((flag) => flag.countryCode);
        expect(flags, containsAll(['nl', 'de']));
        expect(find.text('Amsterdam'), findsAtLeastNWidgets(1));
        expect(find.text('Oslo'), findsOneWidget);
        expect(find.text('Riga'), findsOneWidget);
        expect(find.text(labels.route.missing.server), findsOneWidget);
        expect(find.text(labels.route.missing.chain), findsOneWidget);
        expect(find.text('${labels.filter.errors} 2'), findsOneWidget);
      });
    });
  }

  for (final mode in [ShellMode.desktopAdvanced, ShellMode.mobile]) {
    group('the rule form on ${mode.name}', () {
      Future<void> openForm(WidgetTester tester) async {
        await pump(tester, mode);
        await openRuleForm(tester);
        await tester.enterText(find.byType(EditableText).last, 'example.org');
        await tester.tap(find.text(labels.ruleOutcome.route).last);
        await pumpFrames(tester);
      }

      /// Add rule, a domain, Route to, then [choose] drives the picker to a
      /// target, and Add writes the rule.
      Future<void> addRouteRule(
        WidgetTester tester,
        Future<void> Function() choose,
      ) async {
        await openForm(tester);
        await tester.tap(find.text(labels.route.chooseServer));
        await pumpFrames(tester, frames: 12);
        await choose();

        // The form is still up, holding the pick, and Add writes it.
        expect(find.text(labels.form.action), findsOneWidget);
        final add = find.widgetWithText(GlitchButton, common.add);
        expect(tester.widget<GlitchButton>(add).onPressed, isNotNull);
        await tester.tap(add);
        await pumpFrames(tester, frames: 12);
        expect(repository.added, [
          (1, RuleKind.domain, 'example.org', RuleOutcome.route),
        ]);
      }

      testWidgets('offers the server outcome and its target', (tester) async {
        await openForm(tester);

        expect(find.text(labels.route.chooseServer), findsOneWidget);
        expect(
          tester
              .widget<GlitchButton>(
                find.widgetWithText(GlitchButton, common.add),
              )
              .onPressed,
          isNull,
          reason: 'a route has nowhere to go until a target is chosen',
        );
      });

      testWidgets('Route to takes a server in one pick', (tester) async {
        await openForm(tester);
        await tester.tap(find.text(labels.route.chooseServer));
        await pumpFrames(tester, frames: 12);

        expect(find.text(labels.route.server), findsOneWidget);
        expect(find.text(labels.route.chain), findsOneWidget);

        await tester.tap(find.text('Example VPN').last);
        await pumpFrames(tester, frames: 12);
        await tester.tap(find.text('Frankfurt').last);
        await pumpFrames(tester, frames: 12);

        expect(find.text(labels.form.action), findsOneWidget);
        expect(find.text(labels.route.chooseServer), findsNothing);
      });

      testWidgets('takes a server and adds the rule', (tester) async {
        await addRouteRule(tester, () async {
          await tester.tap(find.text('Example VPN').last);
          await pumpFrames(tester, frames: 12);
          await tester.tap(find.text('Frankfurt').last);
          await pumpFrames(tester, frames: 12);
        });

        expect(repository.addedTargets.single?.serverId, 102);
      });

      testWidgets('takes a provider’s Auto as a group', (tester) async {
        await addRouteRule(tester, () async {
          await tester.tap(find.text('Example VPN').last);
          await pumpFrames(tester, frames: 12);
          await tester.tap(
            find
                .text(AppLocale.en.translations.serverSelection.auto.title)
                .last,
          );
          await pumpFrames(tester, frames: 12);
        });

        expect(repository.addedTargets.single?.kind, RuleTargetKind.group);
        expect(repository.addedTargets.single?.providerId, 42);
      });

      testWidgets('a chain needs two servers before Done', (tester) async {
        await addRouteRule(tester, () async {
          await tester.tap(find.text(labels.route.chain));
          await pumpFrames(tester, frames: 12);

          Finder done() => find.widgetWithText(GlitchButton, common.done);
          expect(tester.widget<GlitchButton>(done()).onPressed, isNull);
          expect(find.text(labels.route.exitNote), findsOneWidget);

          for (final (slot, name) in [(0, 'Amsterdam'), (1, 'Frankfurt')]) {
            // The desktop's button is its «Change»; the phone's card is the
            // target.
            await tester.tap(
              mode.isDesktopScope
                  ? find.widgetWithText(GlitchButton, 'Change').at(slot)
                  : find.text(labels.route.chooseServer).first,
            );
            await pumpFrames(tester, frames: 12);
            await tester.tap(find.text('Example VPN').last);
            await pumpFrames(tester, frames: 12);
            await tester.tap(find.text(name).last);
            await pumpFrames(tester, frames: 12);
          }

          await tester.tap(done());
          await pumpFrames(tester, frames: 12);
        });

        final target = repository.addedTargets.single!;
        expect(target.kind, RuleTargetKind.chain);
        expect([for (final hop in target.hops) hop.serverId], [101, 102]);
      });

      testWidgets('back from Route to keeps the draft', (tester) async {
        await openForm(tester);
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
    });
  }
}
