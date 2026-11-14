// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart' show TargetPlatform;
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/data/data_providers.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/vpn/installed_apps_source.dart';
import 'package:glitch_vpn/features/settings/application/app_picker_controller.dart';
import 'package:glitch_vpn/features/settings/presentation/app_choice_row.dart';
import 'package:glitch_vpn/features/settings/presentation/rule_form_sheet.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/fixtures.dart';
import '../../support/panel_host.dart';
import '../../support/process_picker_host.dart';
import '../../support/pump_screen.dart';

class _ManyApps extends AppPickerController {
  @override
  AppPickerState build() => AppPickerReady(
    apps: [
      for (var index = 0; index < 30; index++)
        PickableApp(
          value: 'tool$index.exe',
          label: 'Tool $index',
          subtitle: null,
          iconKey: 'tool$index.exe',
        ),
    ],
    icons: const {},
  );
}

void main() {
  setUpAll(loadAppFonts);

  final labels = AppLocale.en.translations.settings.routing;

  testWidgets(
    'the desktop drawer\'s process list fills the drawer down to Browse',
    (tester) async {
      final host = await pumpPanelHost(
        tester,
        mode: ShellMode.desktopAdvanced,
        overrides: <Override>[
          appPickerControllerProvider.overrideWith(_ManyApps.new),
          runningProcessesSourceProvider.overrideWithValue(
            FakeRunningProcesses(const []),
          ),
        ],
      );
      unawaited(
        showRuleForm(
          host.context,
          groupId: 1,
          rule: routingRule(
            1,
            RuleKind.process,
            'tool1.exe',
            RuleOutcome.direct,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('tool1.exe'));
      await tester.pumpAndSettle();

      final browse = tester.getRect(find.text(labels.wizard.browse));
      final screenHeight =
          tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final rowsAboveBrowse = [
        for (final element in find.byType(AppChoiceRow).evaluate())
          tester.getRect(find.byWidget(element.widget)),
      ].where((row) => row.bottom <= browse.top);

      expect(browse.top, greaterThan(screenHeight / 2));
      expect(rowsAboveBrowse.length, greaterThan(6));
    },
    variant: TargetPlatformVariant.only(TargetPlatform.windows),
  );
}
