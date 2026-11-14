// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/features/settings/application/routing_notifier.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/process_picker_host.dart';
import '../../support/pump_screen.dart';

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;
  final common = AppLocale.en.translations.common;
  late RecordingRuleRepository repository;

  Future<void> pumpPhone(WidgetTester tester) async {
    repository = recordingRuleRepository();
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      size: const Size(390, 2600),
      overrides: [
        ...advancedRoutingOverrides(repository: repository),
        offerableKindsProvider.overrideWithValue(const [
          RuleKind.domain,
          RuleKind.regexp,
          RuleKind.ip,
        ]),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
  }

  testWidgets('a phone adds a rule in a sheet, not in the table', (
    tester,
  ) async {
    await pumpPhone(tester);

    // No input row stands in the phone's table.
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
    await pumpFrames(tester, frames: 12);

    expect(find.text(labels.form.type), findsOneWidget);
    expect(find.text(labels.form.value), findsOneWidget);
    expect(find.text(labels.form.action), findsOneWidget);
    final add = find.widgetWithText(GlitchButton, common.add);
    expect(tester.widget<GlitchButton>(add).onPressed, isNull);

    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await pumpFrames(tester);
    expect(tester.widget<GlitchButton>(add).onPressed, isNotNull);

    await tester.tap(add);
    await pumpFrames(tester);

    expect(repository.added, [
      (1, RuleKind.domain, 'example.org', RuleOutcome.proxy),
    ]);
  });

  testWidgets('changing type keeps text and uses the selected matcher', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
    await pumpFrames(tester, frames: 12);
    await tester.enterText(find.byType(EditableText).last, 'example.org');
    await tester.tap(find.widgetWithText(GlitchButton, labels.ruleKind.regexp));
    await pumpFrames(tester);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).last)
          .controller
          .text,
      'example.org',
    );
    await tester.tap(find.widgetWithText(GlitchButton, common.add));
    await pumpFrames(tester);
    expect(repository.added, [
      (1, RuleKind.regexp, 'example.org', RuleOutcome.proxy),
    ]);
  });

  testWidgets('an edit keeps its selected type and value when pressed again', (
    tester,
  ) async {
    await pumpPhone(tester);
    await tester.tap(find.text('.ru').first);
    await pumpFrames(tester, frames: 12);
    final selected = find.widgetWithText(GlitchButton, labels.ruleKind.domain);
    expect(
      tester.widget<GlitchButton>(selected).type,
      GlitchButtonType.primary,
    );
    await tester.tap(selected);
    await pumpFrames(tester);
    expect(
      tester
          .widget<EditableText>(find.byType(EditableText).last)
          .controller
          .text,
      '.ru',
    );
  });

  testWidgets(
    'desktop type selection keeps the value and submits its matcher',
    (tester) async {
      repository = recordingRuleRepository();
      await pumpScreen(
        tester,
        framed(advancedRoutingPage()),
        mode: ShellMode.desktopAdvanced,
        overrides: advancedRoutingOverrides(repository: repository),
        // The routing page has indefinite animations, so pump bounded frames.
        settle: false,
        // Riverpod needs tickers to deliver the routing providers' rebuilds.
        tickersEnabled: true,
      );
      await pumpFrames(tester);
      final field = find.byType(EditableText).last;
      await tester.enterText(field, 'example.org');
      await tester.tap(find.widgetWithText(GlitchButton, labels.ruleKind.full));
      await pumpFrames(tester);
      expect(
        tester.widget<EditableText>(field).controller.text,
        'full:example.org',
      );
      await tester.tap(field);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await pumpFrames(tester);
      expect(repository.added, [
        (1, RuleKind.full, 'example.org', RuleOutcome.proxy),
      ]);
    },
  );

  testWidgets('a value the core would refuse says why and cannot be added', (
    tester,
  ) async {
    await pumpPhone(tester);

    await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
    await pumpFrames(tester, frames: 12);
    await tester.enterText(find.byType(EditableText).last, 'a,b');
    await pumpFrames(tester);

    expect(find.text(labels.invalid.comma), findsOneWidget);
    expect(
      tester
          .widget<GlitchButton>(find.widgetWithText(GlitchButton, common.add))
          .onPressed,
      isNull,
    );
  });

  testWidgets('a tap on a rule opens its edit sheet with Delete and Save', (
    tester,
  ) async {
    await pumpPhone(tester);

    await tester.tap(find.text('.ru').first);
    await pumpFrames(tester, frames: 12);

    expect(find.text(labels.form.editTitle), findsOneWidget);
    expect(find.widgetWithText(GlitchButton, common.delete), findsOneWidget);
    expect(find.widgetWithText(GlitchButton, common.save), findsOneWidget);
  });

  testWidgets('a long press on a rule starts a selection with its actions', (
    tester,
  ) async {
    await pumpPhone(tester);

    expect(find.text(labels.selected(count: 1)), findsNothing);
    await tester.longPress(find.text('.ru').first);
    await pumpFrames(tester);

    expect(find.text(labels.selected(count: 1)), findsOneWidget);
    expect(find.text(common.cancel), findsOneWidget);
    expect(find.text(common.delete), findsOneWidget);

    await tester.tap(find.text(common.cancel));
    await pumpFrames(tester);
    expect(find.text(labels.selected(count: 1)), findsNothing);
  });

  testWidgets('the desktop keeps the input row', (tester) async {
    repository = recordingRuleRepository();
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      mode: ShellMode.desktopAdvanced,
      overrides: advancedRoutingOverrides(repository: repository),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);

    expect(find.byType(EditableText), findsAtLeastNWidgets(1));
  });

  testWidgets('a phone rule sheet stays open when an app is picked', (
    tester,
  ) async {
    repository = recordingRuleRepository();
    await pumpScreen(
      tester,
      framed(advancedRoutingPage()),
      size: const Size(390, 2600),
      overrides: [
        ...advancedRoutingOverrides(repository: repository),
        offerableKindsProvider.overrideWithValue(const [
          RuleKind.domain,
          RuleKind.app,
        ]),
        windowsAppPicker(),
      ],
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);

    await tester.tap(find.widgetWithText(GlitchButton, labels.addRule));
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.widgetWithText(GlitchButton, labels.ruleKind.app));
    await pumpFrames(tester);
    await tester.tap(find.text(labels.chooseApps));
    await pumpFrames(tester, frames: 12);
    await tester.tap(find.text('Telegram').last);
    await pumpFrames(tester, frames: 12);

    expect(find.text(labels.form.action), findsOneWidget);
    await tester.tap(find.widgetWithText(GlitchButton, common.add));
    await pumpFrames(tester, frames: 12);
    expect(repository.added, [
      (1, RuleKind.app, 'telegram.exe', RuleOutcome.proxy),
    ]);
  });
}
