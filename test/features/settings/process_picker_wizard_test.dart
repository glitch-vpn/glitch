// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_search_field.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/features/settings/application/executable_file.dart';
import 'package:glitch_vpn/features/settings/application/process_picker_controller.dart';
import 'package:glitch_vpn/features/settings/application/standard_routing.dart';
import 'package:glitch_vpn/features/settings/presentation/add_rule_wizard.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/panel_host.dart';
import '../../support/process_picker_host.dart';
import '../../support/pump_screen.dart';

/// The App step of Standard's «Add rule» on Windows takes the process picker's
/// extras (the tabs, the offer row, Browse…) and, on Android, none of them.
void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.buildSync().settings.routing;

  Future<FakeExecutableFile> openAppStep(
    WidgetTester tester, {
    required RuleKind appKind,
    String? browsed,
  }) async {
    final file = FakeExecutableFile(browsed);
    final host = await pumpPanelHost(
      tester,
      mode: ShellMode.desktopAdvanced,
      overrides: [
        windowsAppPicker(),
        runningProcessesSourceProvider.overrideWithValue(
          FakeRunningProcesses(windowsRunningProcesses),
        ),
        executableFileProvider.overrideWithValue(file),
      ],
    );
    final projection = StandardProjection.read(
      mode: CatchAll.proxyAll,
      appKind: appKind,
      groups: [ruleGroupWithRules()],
    );
    unawaited(
      showAddRuleWizard(host.context, host.ref, projection: projection),
    );
    await pumpFrames(tester);
    await tester.tap(find.text(labels.entryKind.app).last);
    await pumpFrames(tester);
    return file;
  }

  testWidgets(
    'on Windows the step has the tabs and Browse, and a typed name is added',
    (tester) async {
      await openAppStep(tester, appKind: RuleKind.process);

      expect(find.byType(GlitchSegmented<ProcessSource>), findsOneWidget);
      expect(find.text('Browse…'), findsOneWidget);

      await tester.enterText(find.byType(EditableText).first, 'curl');
      await tester.pump(const Duration(milliseconds: 300));
      await pumpFrames(tester);
      final search = tester.state(find.byType(GlitchSearchField));
      await tester.tap(find.text('Use curl.exe'));
      await pumpFrames(tester);

      expect(find.text('curl.exe'), findsOneWidget);
      expect(find.text('Add 1'), findsOneWidget);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).first)
            .controller
            .text,
        isEmpty,
      );
      // Replacing the field to empty it would drop the caret.
      expect(tester.state(find.byType(GlitchSearchField)), same(search));
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).first)
            .focusNode
            .hasFocus,
        isTrue,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'Browse adds the name the file dialog returns',
    (tester) async {
      final file = await openAppStep(
        tester,
        appKind: RuleKind.process,
        browsed: 'tool.exe',
      );

      await tester.enterText(find.byType(EditableText).first, 'curl');
      await tester.pump(const Duration(milliseconds: 300));
      await pumpFrames(tester);
      final search = tester.state(find.byType(GlitchSearchField));
      await tester.tap(find.text('Browse…'));
      await pumpFrames(tester);

      expect(file.asked, 1);
      expect(find.text('tool.exe'), findsOneWidget);
      expect(find.text('Add 1'), findsOneWidget);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).first)
            .controller
            .text,
        isEmpty,
      );
      // Replacing the field to empty it would drop the caret.
      expect(tester.state(find.byType(GlitchSearchField)), same(search));
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText).first)
            .focusNode
            .hasFocus,
        isTrue,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );

  testWidgets(
    'on Android the step is as it was',
    (tester) async {
      await openAppStep(tester, appKind: RuleKind.app);

      expect(find.byType(GlitchSegmented<ProcessSource>), findsNothing);
      expect(find.text('Browse…'), findsNothing);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}
