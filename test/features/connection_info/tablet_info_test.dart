// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tablet_shell.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/info_tabs.dart';
import 'package:glitch_vpn/features/connection_info/presentation/tablet_info.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/pump_screen.dart';
import '../../support/tablet_harness.dart';

// K36: Info keeps its card beside its tabs. A golden shows the frame, not what a
// tap on a tab does.

final _labels = AppLocale.en.translations;

void main() {
  setUpAll(loadAppFonts);

  Future<void> pumpInfo(WidgetTester tester, {Size? size}) => pumpTabletPage(
    tester,
    ThemeVariant.dark,
    ShellDestination.info,
    const TabletPage(
      lead: TabletInfoLead(selection: ConnectionSelection.none),
      main: TabletInfoMain(),
    ),
    size: size,
  );

  testWidgets('Info tabs switch the stream and its actions', (tester) async {
    await pumpInfo(tester);
    expect(find.text(_labels.logs.search), findsOneWidget);

    await tester.tap(find.text(_labels.inspector.title));
    await pumpFrames(tester);

    expect(find.text(_labels.logs.search), findsNothing);
    expect(find.text(_labels.inspector.search), findsOneWidget);
  });

  testWidgets('the Inspector toolbar is one line: its tabs and its search', (
    tester,
  ) async {
    await pumpInfo(tester);
    await tester.tap(find.text(_labels.inspector.title));
    await pumpFrames(tester);

    final tabs = tester.getCenter(find.text('direct')).dy;
    final search = tester.getCenter(find.text(_labels.inspector.search)).dy;
    expect(search, closeTo(tabs, 1));
  });

  testWidgets('the tabs start where the column does, with their words', (
    tester,
  ) async {
    await pumpInfo(tester);

    expect(find.text(_labels.logs.title), findsOneWidget);
    expect(
      tester.getTopLeft(find.byType(GlitchSegmented<InfoTab>)).dx,
      tester.getTopLeft(find.byType(TabletInfoMain)).dx,
    );
  });

  // TB25: a large system font drops the tabs' words, not the record button's.
  // TB25: a large system font keeps the tabs' words while they fit beside the
  // record button, and drops them before it does.
  for (final (:text, :words) in [
    (text: 1.3, words: true),
    (text: 1.6, words: false),
  ]) {
    testWidgets('text x$text: the tab line has no overflow, words: $words', (
      tester,
    ) async {
      await pumpInfo(tester, size: const Size(960, 600));
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpFrames(tester);
      // The second tab, by place: an icons-only tab has no text to find.
      await tester.tapAt(
        tester.getCenter(find.byType(GlitchSegmented<InfoTab>)) +
            const Offset(24, 0),
      );
      await pumpFrames(tester);

      // The two-line rows are a phone's, which a large font overflows from
      // below on their own: the tab line is held to the sides alone.
      expect('${tester.takeException()}', isNot(contains('on the right')));
      expect(find.text(_labels.logs.title), words ? findsOne : findsNothing);
    });
  }
}
