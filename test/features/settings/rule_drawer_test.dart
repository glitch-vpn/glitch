// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/features/settings/application/app_picker_controller.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/features/settings/presentation/routing_settings_body.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/process_picker_host.dart';
import '../../support/pump_screen.dart';

/// The desktop adds and edits a rule in the drawer that holds the phone's
/// rule form, through real taps.
void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;
  final common = AppLocale.en.translations.common;
  late RecordingRuleRepository repository;

  Future<void> pumpDesktop(WidgetTester tester) async {
    repository = recordingRuleRepository();
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      mode: ShellMode.desktopAdvanced,
      overrides: [
        ...advancedRoutingOverrides(
          repository: repository,
          state: routeRoutingState(),
          providers: routeProviders(),
        ),
        offerableKindsProvider.overrideWithValue(const [
          RuleKind.domain,
          RuleKind.app,
        ]),
        windowsAppPicker(),
        installedAppLabelProvider(
          'telegram.exe',
        ).overrideWith((ref) async => 'Telegram'),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester, frames: 12);
  }

  Future<void> openAddRule(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
    await pumpFrames(tester, frames: 12);
  }

  Future<void> add(WidgetTester tester) async {
    await tester.tap(find.widgetWithText(GlitchButton, common.add));
    await pumpFrames(tester, frames: 12);
  }

  testWidgets('the table offers Add rule and holds no field but its search', (
    tester,
  ) async {
    await pumpDesktop(tester);

    expect(find.byType(TextField), findsOneWidget, reason: 'the search alone');
    expect(find.widgetWithText(GlitchButton, labels.addRule), findsOneWidget);
  });

  for (final (label, outcome) in [
    (labels.outcome.block, RuleOutcome.reject),
    (labels.outcome.direct, RuleOutcome.direct),
    (labels.outcome.proxy, RuleOutcome.proxy),
  ]) {
    testWidgets('adds a rule with the ${outcome.name} action', (tester) async {
      await pumpDesktop(tester);
      await openAddRule(tester);

      await tester.enterText(find.byType(EditableText).last, 'example.org');
      await tester.tap(find.text(label).last);
      await pumpFrames(tester);
      await add(tester);

      expect(repository.added, [(1, RuleKind.domain, 'example.org', outcome)]);
      expect(find.text(labels.form.action), findsNothing);
    });
  }

  testWidgets('adds a rule through a server picked in Route to', (
    tester,
  ) async {
    await pumpDesktop(tester);
    await openAddRule(tester);
    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await tester.tap(find.text(labels.ruleOutcome.route).last);
    await pumpFrames(tester);

    expect(
      tester
          .widget<GlitchButton>(find.widgetWithText(GlitchButton, common.add))
          .onPressed,
      isNull,
      reason: 'a route has nowhere to go until a target is chosen',
    );

    await tester.tap(find.text(labels.route.chooseServer));
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text('Glitch VPN').last);
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text('Frankfurt').last);
    await pumpFrames(tester, frames: 12);
    await add(tester);

    expect(repository.added, [
      (1, RuleKind.domain, 'example.org', RuleOutcome.route),
    ]);
    expect(repository.addedTargets.single?.serverId, 102);
  });

  testWidgets('adds an app rule and shows the app by its label', (
    tester,
  ) async {
    await pumpDesktop(tester);
    await openAddRule(tester);
    await tester.tap(find.widgetWithText(GlitchButton, labels.ruleKind.app));
    await pumpFrames(tester);
    await tester.tap(find.text(labels.chooseApps));
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text('Telegram').last);
    await pumpFrames(tester, frames: 12);

    expect(find.text('Telegram'), findsOneWidget);
    expect(find.text('telegram.exe'), findsNothing);

    await add(tester);

    expect(repository.added, [
      (1, RuleKind.app, 'telegram.exe', RuleOutcome.proxy),
    ]);
  });

  group('Enter in the Value field', () {
    testWidgets('adds the rule as Add does', (tester) async {
      await pumpDesktop(tester);
      await openAddRule(tester);

      await tester.enterText(find.byType(EditableText).last, 'example.org');
      await tester.tap(find.byType(EditableText).last);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpFrames(tester, frames: 12);

      expect(repository.added, [
        (1, RuleKind.domain, 'example.org', RuleOutcome.proxy),
      ]);
      expect(find.text(labels.form.action), findsNothing);
    });

    testWidgets('adds nothing for Server with no target', (tester) async {
      await pumpDesktop(tester);
      await openAddRule(tester);
      await tester.enterText(find.byType(EditableText).last, 'example.org');
      await tester.tap(find.text(labels.ruleOutcome.route).last);
      await pumpFrames(tester);

      await tester.tap(find.byType(EditableText).last);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpFrames(tester, frames: 12);

      expect(repository.added, isEmpty);
      expect(find.text(labels.form.action), findsOneWidget);
    });

    testWidgets('adds nothing while the value is empty', (tester) async {
      await pumpDesktop(tester);
      await openAddRule(tester);

      await tester.tap(find.byType(EditableText).last);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await pumpFrames(tester, frames: 12);

      expect(repository.added, isEmpty);
    });
  });

  testWidgets('a pasted line break never enters the value', (tester) async {
    await pumpDesktop(tester);
    await openAddRule(tester);

    await tester.enterText(find.byType(EditableText).last, 'a.com\r\nb.com\n');
    await pumpFrames(tester);

    final value = tester.widget<EditableText>(find.byType(EditableText).last);
    expect(value.controller.text, 'a.comb.com');
  });

  testWidgets('edits a rule in the drawer and saves it', (tester) async {
    await pumpDesktop(tester);
    final tokens = tester.element(find.byType(RoutingSettingsBody)).tokens;

    await tester.tap(find.byIcon(tokens.icons.rename).first);
    await pumpFrames(tester, frames: 12);

    expect(find.text(labels.form.editTitle), findsOneWidget);
    await tester.enterText(find.byType(EditableText).last, 'edited.example');
    await pumpFrames(tester);
    await tester.tap(find.widgetWithText(GlitchButton, common.save));
    await pumpFrames(tester, frames: 12);

    expect(repository.edited.single.$1, 1);
    expect(repository.edited.single.$3, 'edited.example');
    expect(find.text(labels.form.editTitle), findsNothing);
  });

  testWidgets('deletes a rule from its drawer', (tester) async {
    await pumpDesktop(tester);
    final tokens = tester.element(find.byType(RoutingSettingsBody)).tokens;

    await tester.tap(find.byIcon(tokens.icons.rename).first);
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.widgetWithText(GlitchButton, common.delete));
    await pumpFrames(tester, frames: 12);

    expect(repository.deleted, [1]);
  });
}
