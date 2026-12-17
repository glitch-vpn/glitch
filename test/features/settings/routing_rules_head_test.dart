// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/core/ui/glitch_field.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/features/settings/presentation/settings_screen.dart';
import 'package:glitch/i18n/translations.g.dart';

import '../../support/advanced_routing_host.dart';
import '../../support/overflow_collector.dart';
import '../../support/pump_screen.dart';
import '../../support/settings_host.dart';

/// K16's Rules head at the simple window, where the pane beside the groups is
/// about 350 wide: the title and the view switch keep the first line, the
/// search the next.
void main() {
  setUpAll(loadAppFonts);

  for (final locale in AppLocale.values) {
    testWidgets('the rules head is whole and Text can be pressed in '
        '${locale.name}', (tester) async {
      final collector = OverflowCollector();
      final window = ShellMode.desktopSimple.frame;
      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await collector.collecting(() async {
        await pumpScreen(
          tester,
          const SettingsScreen(),
          mode: ShellMode.desktopSimple,
          locale: locale,
          size: window,
          overrides: [
            ...advancedRoutingOverrides(repository: recordingRuleRepository()),
            ...settingsStoreOverrides(db),
          ],
          settle: false,
          tickersEnabled: true,
        );
        await pumpFrames(tester, frames: 12);
        final labels = locale.buildSync().settings;
        await tester.tap(find.text(labels.routing.title));
        await pumpFrames(tester, frames: 12);

        final text = find.text(labels.routing.viewMode.text);
        final table = find.text(labels.routing.viewMode.table);
        expect(table, findsOneWidget);
        expect(
          tester.getTopRight(text).dx,
          lessThanOrEqualTo(window.width),
          reason: 'the switch stays inside the window',
        );
        expect(find.byType(GlitchField), findsWidgets);
        final search = tester.getRect(find.byType(GlitchField).first);
        expect(search.right, lessThanOrEqualTo(window.width));

        await tester.tap(text);
        await pumpFrames(tester, frames: 12);
        expect(find.byType(EditableText), findsOneWidget);
      });

      expect(collector.overflows, isEmpty);
    });
  }
}
