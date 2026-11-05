// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_drawer.dart';
import 'package:glitch_vpn/core/ui/glitch_field.dart';
import 'package:glitch_vpn/core/ui/glitch_sheet.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/sources/routing_link_import.dart';
import 'package:glitch_vpn/data/sources/rule_content.dart';
import 'package:glitch_vpn/features/settings/application/routing_import_flow.dart';
import 'package:glitch_vpn/features/settings/presentation/routing_import_panel.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/panel_host.dart';
import '../../support/pump_screen.dart';

final _labels = AppLocale.en.translations.routingImport;
final _add = AppLocale.en.translations.addConfig.submit;

const _link = RoutingLinkImport(
  profileName: 'Spellbox routing',
  rules: [
    RuleSpec(
      kind: RuleKind.domain,
      value: 'a.example',
      outcome: RuleOutcome.proxy,
    ),
    RuleSpec(kind: RuleKind.geoip, value: 'ru', outcome: RuleOutcome.direct),
  ],
  geoipUrl: 'https://cdn.jsdelivr.net/geo/geoip.dat?key=secret',
  geositeUrl: 'https://cdn.jsdelivr.net/geo/geosite.dat',
  dnsServers: ['https://dns.google/dns-query', 'tls://dns.google'],
  dnsDirectServers: ['77.88.8.8'],
  domainStrategy: 'ipifnonmatch',
);

typedef _Created = Result<int, RepositoryFailure>;

class _Run {
  _Run({
    RoutingLinkImport link = _link,
    Future<_Created> Function(String name)? create,
    this.mode = ShellMode.mobile,
  }) {
    flow = RoutingImportFlow(
      link: link,
      create: (link, name) {
        created.add(name);
        return (create ?? (_) async => const Ok(7))(name);
      },
    );
  }

  final ShellMode mode;
  final created = <String>[];
  var added = 0;
  late final RoutingImportFlow flow;

  Future<void> open(WidgetTester tester) async {
    await pumpPanelHost(tester, mode: mode);
    final host = tester.element(find.byKey(const Key('panel-host-body')));
    unawaited(showRoutingImportPanel(host, flow: flow, onAdded: () => added++));
    await tester.pumpAndSettle();
  }
}

Finder get _container => find.byType(GlitchSheet);

GlitchButton _addButton(WidgetTester tester) => tester.widget<GlitchButton>(
  find.ancestor(of: find.text(_add), matching: find.byType(GlitchButton)),
);

void main() {
  setUpAll(loadAppFonts);

  for (final (shell, mode) in [
    ('the phone\'s sheet', ShellMode.mobile),
    ('the desktop\'s drawer', ShellMode.desktopSimple),
  ]) {
    group(shell, () {
      testWidgets('asks for the name, prefilled with the profile\'s own', (
        tester,
      ) async {
        final run = _Run(mode: mode);
        await run.open(tester);

        expect(
          find.byType(mode.isDesktop ? GlitchDrawer : GlitchSheet),
          findsOneWidget,
        );
        expect(find.text(_labels.title), findsWidgets);
        expect(find.text(_labels.name), findsOneWidget);
        expect(run.flow.name.text, 'Spellbox routing');
        expect(find.text('Spellbox routing'), findsOneWidget);
        expect(_addButton(tester).onPressed, isNotNull);
      });

      testWidgets('shows what the group holds, hosts only', (tester) async {
        final run = _Run(mode: mode);
        await run.open(tester);

        final translations = AppLocale.en.translations;
        expect(find.text(_labels.rules), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(
          find.text(translations.settings.routing.geo.geoip),
          findsOneWidget,
        );
        expect(find.text('cdn.jsdelivr.net'), findsNWidgets(2));
        expect(find.text(_labels.dnsThroughVpn), findsOneWidget);
        expect(find.text('dns.google'), findsOneWidget);
        expect(find.text(_labels.dnsBypassVpn), findsOneWidget);
        expect(find.text('77.88.8.8'), findsOneWidget);
        expect(
          find.text(translations.settings.routing.domainStrategy.ifNonMatch),
          findsOneWidget,
        );
        expect(find.textContaining('secret'), findsNothing);
        expect(find.textContaining('https://'), findsNothing);
      });

      testWidgets('leaves out a row the link has nothing for', (tester) async {
        final run = _Run(
          mode: mode,
          link: const RoutingLinkImport(
            rules: [
              RuleSpec(
                kind: RuleKind.domain,
                value: 'a.example',
                outcome: RuleOutcome.proxy,
              ),
            ],
          ),
        );
        await run.open(tester);

        expect(find.text(_labels.rules), findsOneWidget);
        expect(find.text(_labels.dnsThroughVpn), findsNothing);
        expect(find.text(_labels.dnsBypassVpn), findsNothing);
        expect(find.text(_labels.nameTaken), findsNothing);
      });

      testWidgets('disables Add on an empty name and enables it again', (
        tester,
      ) async {
        final run = _Run(mode: mode);
        await run.open(tester);

        await tester.enterText(find.byType(TextField), '   ');
        await tester.pumpAndSettle();
        expect(_addButton(tester).onPressed, isNull);

        await tester.enterText(find.byType(TextField), 'Work');
        await tester.pumpAndSettle();
        expect(_addButton(tester).onPressed, isNotNull);
        expect(run.created, isEmpty);
      });

      testWidgets('writes the group under the name given and closes', (
        tester,
      ) async {
        final run = _Run(mode: mode);
        await run.open(tester);

        await tester.enterText(find.byType(TextField), ' Work ');
        await tester.pumpAndSettle();
        await tester.tap(find.text(_add));
        await tester.pumpAndSettle();

        expect(run.created, [' Work ']);
        expect(run.added, 1);
        expect(find.text(_labels.title), findsNothing);
      });

      testWidgets('adds on Enter as the button does', (tester) async {
        final run = _Run(mode: mode);
        await run.open(tester);

        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pumpAndSettle();

        expect(run.created, ['Spellbox routing']);
        expect(run.added, 1);
        expect(find.text(_labels.title), findsNothing);
      });

      testWidgets('says a name another group has under the field and stays', (
        tester,
      ) async {
        final run = _Run(
          mode: mode,
          create: (_) async => const Err(RuleGroupNameTaken()),
        );
        await run.open(tester);

        await tester.tap(find.text(_add));
        await tester.pumpAndSettle();

        expect(find.text(_labels.nameTaken), findsOneWidget);
        final field = tester.widget<GlitchField>(find.byType(GlitchField));
        expect(field.tone, GlitchFieldTone.error);
        expect(run.added, 0);
        expect(find.text(_labels.title), findsWidgets);
        expect(_addButton(tester).onPressed, isNotNull);

        await tester.enterText(find.byType(TextField), 'Other');
        await tester.pumpAndSettle();
        expect(find.text(_labels.nameTaken), findsNothing);
      });

      testWidgets('closes on an import the store refuses', (tester) async {
        final run = _Run(
          mode: mode,
          create: (_) async => const Err(DomainStrategyRefused()),
        );
        await run.open(tester);

        await tester.tap(find.text(_add));
        await tester.pumpAndSettle();

        expect(run.added, 0);
        expect(find.text(_labels.title), findsNothing);
      });
    });
  }

  testWidgets(
    'a link with no name is prefilled with the host of its geo file',
    (tester) async {
      final run = _Run(
        link: const RoutingLinkImport(
          rules: [
            RuleSpec(
              kind: RuleKind.domain,
              value: 'a.example',
              outcome: RuleOutcome.proxy,
            ),
          ],
          geoipUrl: 'https://cdn.example.com/geoip.dat',
        ),
      );
      await run.open(tester);

      expect(run.flow.name.text, 'cdn.example.com');
      expect(_container, findsOneWidget);
    },
  );

  group('the list of rules', () {
    RoutingLinkImport profile(List<RuleSpec> rules) =>
        RoutingLinkImport(profileName: 'P', rules: rules);

    testWidgets('shows every rule and counts the ones that send traffic '
        'outside the VPN', (tester) async {
      await _Run(
        link: profile(const [
          RuleSpec(
            kind: RuleKind.domain,
            value: 'ok.example',
            outcome: RuleOutcome.proxy,
          ),
          RuleSpec(
            kind: RuleKind.app,
            value: 'com.example.app',
            outcome: RuleOutcome.proxy,
          ),
          RuleSpec(
            kind: RuleKind.ip,
            value: '0.0.0.0/0',
            outcome: RuleOutcome.proxy,
          ),
          RuleSpec(
            kind: RuleKind.domain,
            value: 'direct.example',
            outcome: RuleOutcome.direct,
          ),
        ]),
      ).open(tester);

      for (final value in [
        'ok.example',
        'com.example.app',
        '0.0.0.0/0',
        'direct.example',
      ]) {
        expect(find.text(value), findsOneWidget);
      }
      expect(find.text(_labels.outsideVpn(n: 3)), findsOneWidget);
    });

    testWidgets('says the singular for one', (tester) async {
      await _Run(
        link: profile(const [
          RuleSpec(
            kind: RuleKind.process,
            value: 'steam.exe',
            outcome: RuleOutcome.proxy,
          ),
        ]),
      ).open(tester);

      expect(find.text(_labels.outsideVpn(n: 1)), findsOneWidget);
    });

    testWidgets('draws no count when no rule leaves the VPN', (tester) async {
      await _Run(
        link: profile(const [
          RuleSpec(
            kind: RuleKind.domain,
            value: 'ok.example',
            outcome: RuleOutcome.proxy,
          ),
        ]),
      ).open(tester);

      expect(find.text('ok.example'), findsOneWidget);
      expect(find.textContaining('outside the VPN'), findsNothing);
    });

    testWidgets('builds only the rows in view of a profile with thousands', (
      tester,
    ) async {
      final stopwatch = Stopwatch()..start();
      await _Run(
        link: profile([
          for (var index = 0; index < 5000; index++)
            RuleSpec(
              kind: RuleKind.domain,
              value: 'rule$index.example',
              outcome: RuleOutcome.proxy,
            ),
        ]),
      ).open(tester);
      stopwatch.stop();

      expect(find.textContaining('rule'), findsAtLeastNWidgets(1));
      expect(find.textContaining('.example').evaluate().length, lessThan(40));
      expect(stopwatch.elapsed, lessThan(const Duration(seconds: 10)));
      expect(find.text(_labels.outsideVpn(n: 1)), findsNothing);
    });

    testWidgets('draws a value it was handed as clean text', (tester) async {
      await _Run(
        link: profile(const [
          RuleSpec(
            kind: RuleKind.domain,
            value: 'a.example\u202e\nb',
            outcome: RuleOutcome.proxy,
          ),
        ]),
      ).open(tester);

      expect(find.text('a.example b'), findsOneWidget);
    });
  });
}
