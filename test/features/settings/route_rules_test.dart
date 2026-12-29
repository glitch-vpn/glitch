// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/theme/glitch_metrics.dart';
import 'package:glitch/core/ui/app_icons.dart';
import 'package:glitch/core/ui/choice_rows.dart';
import 'package:glitch/core/ui/country_flag.dart';
import 'package:glitch/core/ui/glitch_button.dart';
import 'package:glitch/core/ui/glitch_container_route.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/config_repository.dart';
import 'package:glitch/data/repositories/route_target.dart';
import 'package:glitch/core/theme/glitch_tokens.dart';
import 'package:glitch/features/settings/application/routing_notifier.dart';
import 'package:glitch/features/settings/presentation/route_target_panel.dart';
import 'package:glitch/features/settings/presentation/routing_settings_body.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/fixtures.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;
  final common = AppLocale.en.translations.common;
  late RecordingRuleRepository repository;

  Finder done() => find.widgetWithText(GlitchButton, common.done);

  Future<void> pump(WidgetTester tester, ShellMode mode) async {
    repository = await pumpRouteFixturePage(tester, mode);
  }

  for (final mode in [ShellMode.tablet, ShellMode.television]) {
    testWidgets('Back asks only for a changed chain on ${mode.name}', (
      tester,
    ) async {
      const chain = RouteTarget.chain([
        RouteHop(serverId: 1, label: 'Amsterdam'),
        RouteHop(serverId: 2, label: 'Frankfurt'),
        RouteHop(serverId: 3, label: 'Warsaw'),
      ]);
      final flow = RouteToFlow(initial: chain);
      addTearDown(flow.dispose);
      const host = SizedBox.shrink(key: Key('route'));
      await pumpScreen(tester, host, mode: mode);
      var backs = 0;
      showGlitchPanel<void>(
        tester.element(find.byWidget(host)),
        mode: mode,
        rebuildOn: flow.changes,
        builder:
            (context) =>
                flow.content(context, onChosen: (_) {}, onBack: () => backs++),
      ).ignore();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(backs, 1);
      await tester.tap(
        find
            .byWidgetPredicate(
              (widget) =>
                  widget is GlitchButton &&
                  widget.semanticLabel == common.delete,
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text(labels.route.discardChain), findsOneWidget);
      expect(backs, 1);
    });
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

      group('a chain’s place', () {
        Finder rowOf(String name) => find.ancestor(
          of: find.text(name),
          matching: find.byType(ServerChoiceRow),
        );

        /// Opens the list of providers for the place at [slot]. The phone's
        /// card is its own target, the desktop's button is its «Change».
        Future<void> openPlace(
          WidgetTester tester,
          int slot, {
          String? server,
        }) async {
          await tester.tap(
            mode.isDesktopScope
                ? find.widgetWithText(GlitchButton, 'Change').at(slot)
                : find.text(server ?? labels.route.chooseServer).last,
          );
          await pumpFrames(tester, frames: 12);
        }

        Future<void> openServers(WidgetTester tester) async {
          await tester.tap(find.text('Example VPN').last);
          await pumpFrames(tester, frames: 12);
        }

        /// A chain of Amsterdam and a place still empty.
        Future<void> startChain(WidgetTester tester) async {
          await openForm(tester);
          await tester.tap(find.text(labels.route.chooseServer));
          await pumpFrames(tester, frames: 12);
          await tester.tap(find.text(labels.route.chain));
          await pumpFrames(tester, frames: 12);
          await openPlace(tester, 0);
          await openServers(tester);
          expect(find.text(labels.route.inChain), findsNothing);
          await tester.tap(rowOf('Amsterdam'));
          await pumpFrames(tester, frames: 12);
          expect(done(), findsOneWidget);
        }

        testWidgets('Back asks before dropping the chain and Cancel keeps it', (
          tester,
        ) async {
          await startChain(tester);
          await openPlace(tester, 1);
          await openServers(tester);
          await tester.tap(rowOf('Frankfurt'));
          await pumpFrames(tester, frames: 12);

          final discard = AppLocale.en.translations.editConfig.discard;
          await tester.binding.handlePopRoute();
          await pumpFrames(tester, frames: 12);
          expect(find.text(discard.title), findsOneWidget);
          expect(find.text(labels.route.discardChain), findsOneWidget);
          await tester.tap(find.text(common.cancel).last);
          await pumpFrames(tester, frames: 12);
          expect(tester.widget<GlitchButton>(done()).onPressed, isNotNull);

          await tester.tap(find.byIcon(const AppIcons().back));
          await pumpFrames(tester, frames: 12);
          await tester.tap(find.text(discard.verb));
          await pumpFrames(tester, frames: 12);
          expect(find.text(labels.route.chooseServer), findsOneWidget);
          expect(find.text('example.org'), findsOneWidget);
        });

        void expectTaken(WidgetTester tester) {
          expect(
            find.descendant(
              of: rowOf('Amsterdam'),
              matching: find.text(labels.route.inChain),
            ),
            findsOneWidget,
          );
          expect(find.text(labels.route.inChain), findsOneWidget);
          expect(
            tester
                .widget<Opacity>(
                  find
                      .descendant(
                        of: rowOf('Amsterdam'),
                        matching: find.byType(Opacity),
                      )
                      .first,
                )
                .opacity,
            GlitchMetrics.disabledOpacity,
          );
        }

        testWidgets('dims a server of another place and says why', (
          tester,
        ) async {
          final semantics = tester.ensureSemantics();
          await startChain(tester);
          await openPlace(tester, 1);
          await openServers(tester);

          expectTaken(tester);
          final row = tester.getSemantics(
            find.bySemanticsLabel(RegExp('^Amsterdam')).last,
          );
          expect(row.label, contains(labels.route.inChain));
          expect(
            row,
            isSemantics(
              isButton: true,
              hasEnabledState: true,
              isEnabled: false,
              hasTapAction: false,
            ),
          );

          await tester.tap(rowOf('Amsterdam'));
          await pumpFrames(tester, frames: 12);
          expect(rowOf('Amsterdam'), findsOneWidget);
          expect(done(), findsNothing);

          await tester.tap(rowOf('Frankfurt'));
          await pumpFrames(tester, frames: 12);
          expect(tester.widget<GlitchButton>(done()).onPressed, isNotNull);
          semantics.dispose();
        });

        testWidgets('dims it in the search across providers', (tester) async {
          await startChain(tester);
          await openPlace(tester, 1);
          await tester.enterText(find.byType(EditableText).last, 'Amsterdam');
          await pumpFrames(tester, frames: 12);

          expectTaken(tester);
          await tester.tap(rowOf('Amsterdam'));
          await pumpFrames(tester, frames: 12);
          expect(done(), findsNothing);
        });

        testWidgets('shows its own server as chosen, and a press keeps it', (
          tester,
        ) async {
          await startChain(tester);
          await openPlace(tester, 0, server: 'Amsterdam');
          await openServers(tester);

          expect(find.text(labels.route.inChain), findsNothing);
          expect(
            tester.widget<ServerChoiceRow>(rowOf('Amsterdam')).selected,
            isTrue,
          );
          expect(
            tester.widget<ServerChoiceRow>(rowOf('Frankfurt')).selected,
            isFalse,
          );

          await tester.tap(rowOf('Amsterdam'));
          await pumpFrames(tester, frames: 12);
          expect(done(), findsOneWidget);
          expect(find.text('Amsterdam'), findsAtLeastNWidgets(1));
        });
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

      for (final bySystem in [false, true]) {
        final way = bySystem ? "the system's back" : 'the back arrow';

        Future<void> back(WidgetTester tester) async {
          if (bySystem) {
            await tester.binding.handlePopRoute();
          } else {
            await tester.tap(find.byIcon(const AppIcons().back));
          }
          await pumpFrames(tester, frames: 12);
        }

        testWidgets("$way from a provider's servers returns to Route to, and "
            'then to the form', (tester) async {
          await openForm(tester);
          await tester.tap(find.text(labels.route.chooseServer));
          await pumpFrames(tester, frames: 12);
          await tester.tap(find.text('Example VPN').last);
          await pumpFrames(tester, frames: 12);
          expect(find.text(labels.route.title), findsNothing);

          await back(tester);
          expect(find.text(labels.route.title), findsOneWidget);
          expect(find.text(labels.route.chain), findsOneWidget);

          await back(tester);
          expect(find.text(labels.form.action), findsOneWidget);
        });

        testWidgets("$way from the servers of a chain's hop returns to the "
            'providers, and then to the chain', (tester) async {
          await openForm(tester);
          await tester.tap(find.text(labels.route.chooseServer));
          await pumpFrames(tester, frames: 12);
          await tester.tap(find.text(labels.route.chain));
          await pumpFrames(tester, frames: 12);
          await tester.tap(
            mode.isDesktopScope
                ? find.widgetWithText(GlitchButton, 'Change').first
                : find.text(labels.route.chooseServer).first,
          );
          await pumpFrames(tester, frames: 12);
          await tester.tap(find.text('Example VPN').last);
          await pumpFrames(tester, frames: 12);

          await back(tester);
          expect(
            find.text(AppLocale.en.translations.serverSelection.chooseProvider),
            findsOneWidget,
          );
          expect(find.text(labels.route.title), findsNothing);

          await back(tester);
          expect(find.text(labels.route.exitNote), findsOneWidget);
        });
      }

      testWidgets('Route to stands where it was left', (tester) async {
        repository = await pumpRouteFixturePage(
          tester,
          mode,
          providers: [
            for (var id = 2; id < 82; id++)
              ProviderWithServers(
                provider: subscriptionProvider(id, 'Provider $id'),
                servers: [savedServer(id, 'S$id', providerId: id)],
              ),
          ],
        );
        await openRuleForm(tester);
        await tester.tap(find.text(labels.ruleOutcome.route).last);
        await pumpFrames(tester);
        await tester.tap(find.text(labels.route.chooseServer));
        await pumpFrames(tester, frames: 12);
        await tester.drag(
          find.textContaining('Provider ').hitTestable().last,
          const Offset(0, -900),
        );
        await pumpFrames(tester, frames: 12);
        final row = find.textContaining('Provider ').hitTestable().at(2);
        final name = tester.widget<Text>(row).data!;
        final top = tester.getTopLeft(row).dy;
        expect(name, isNot('Provider 4'));
        await tester.tap(row);
        await pumpFrames(tester, frames: 12);

        await tester.binding.handlePopRoute();
        await pumpFrames(tester, frames: 12);

        expect(find.text(labels.route.title), findsOneWidget);
        expect(tester.getTopLeft(find.text(name)).dy, top);
      });
    });
  }
}
