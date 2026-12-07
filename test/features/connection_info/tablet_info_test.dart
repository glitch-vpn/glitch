// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tablet_shell.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/glitch_drawer.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/core/ui/measure_line_width.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_summary_card.dart';
import 'package:glitch_vpn/features/connection_info/presentation/info_tabs.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_rows.dart';
import 'package:glitch_vpn/features/connection_info/presentation/logs_view.dart';
import 'package:glitch_vpn/features/connection_info/presentation/tablet_info.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/connection_info_fixtures.dart';
import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/overflow_collector.dart';
import '../../support/pump_screen.dart';
import '../../support/tablet_harness.dart';

// K36: Info keeps its card beside its tabs. A golden shows the frame, not what a
// tap on a tab does.

final _labels = AppLocale.en.translations;

void main() {
  setUpAll(loadAppFonts);

  Future<FakeVpnService> pumpInfo(WidgetTester tester, {Size? size}) =>
      pumpTabletPage(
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

  // The goldens cannot show whether closing the drawer clears the selection.
  testWidgets('a tablet log opens in the right drawer', (tester) async {
    await pumpInfo(tester);
    final log = sampleLogs[1];
    final row = find.text(log.message);
    final logs = find.byType(LogsView);
    final listSize = tester.getSize(logs);
    final drawer = find.byType(GlitchDrawer);

    await tester.tap(row);
    await pumpFrames(tester);

    expect(drawer, findsOneWidget);
    expect(
      tester.getTopRight(drawer).dx,
      tester.getTopRight(find.byType(TabletShell)).dx,
    );
    expect(tester.getSize(logs), listSize);
    expect(tester.widget<LogsView>(logs).selected, same(log));
    expect(find.descendant(of: drawer, matching: row), findsOneWidget);
    expect(
      find.descendant(of: drawer, matching: find.text(_labels.record.copyJson)),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: drawer,
        matching: find.byIcon(const AppIcons().close),
      ),
    );
    await pumpFrames(tester);
    expect(drawer, findsNothing);
    expect(row, findsOneWidget);
    expect(tester.widget<LogsView>(logs).selected, isNull);
  });

  // The goldens cannot show a tap on the scrim clearing the selection.
  testWidgets('a compact tablet keeps a connection selected in the drawer', (
    tester,
  ) async {
    final vpn = await pumpInfo(tester, size: tabletCompact);
    await tester.tap(find.text(_labels.inspector.title));
    await pumpFrames(tester);
    await startInspectorRecording(tester);
    final connection = connectionSamples[2];
    vpn.emitConnection(connection);
    await pumpFrames(tester);

    final row = find.widgetWithText(TouchInspectorRow, 'netflix.com:443');
    final drawer = find.byType(GlitchDrawer);
    await tester.tap(row);
    await pumpFrames(tester);

    expect(
      find.descendant(of: drawer, matching: find.text(connection.host)),
      findsOneWidget,
    );
    expect(tester.widget<TouchInspectorRow>(row).selected, isTrue);

    await tester.tapAt(tester.getCenter(find.byType(TabletInfoLead)));
    await pumpFrames(tester);
    expect(drawer, findsNothing);
    expect(tester.widget<TouchInspectorRow>(row).selected, isFalse);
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

      // The tab line is held to its sides: its words give way before the
      // record button does.
      expect('${tester.takeException()}', isNot(contains('on the right')));
      expect(find.text(_labels.logs.title), words ? findsOne : findsNothing);
    });
  }

  testWidgets('the connection card holds at text ×1.6 in Russian', (
    tester,
  ) async {
    final collector = OverflowCollector();
    await collector.collecting(() async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpTabletPage(
        tester,
        ThemeVariant.dark,
        ShellDestination.info,
        const TabletPage(
          lead: TabletInfoLead(selection: ConnectionSelection.none),
          main: TabletInfoMain(),
        ),
        locale: AppLocale.ru,
        size: tabletCompact,
      );
    });

    expect(collector.overflows, isEmpty);
    final country = find.text(AppLocale.ru.translations.connectionInfo.country);
    final row = find.ancestor(of: country, matching: find.byType(SizedBox));
    expect(row, findsWidgets);
    expect(
      tester.getSize(row.first).height,
      greaterThan(ConnectionSummaryCard.rowHeight),
    );
  });

  for (final locale in [
    AppLocale.en,
    AppLocale.ru,
    AppLocale.de,
    AppLocale.tr,
    AppLocale.es,
  ]) {
    testWidgets(
      'the connection card holds at text ×2.0 in ${locale.languageCode}',
      (tester) async {
        final collector = OverflowCollector();
        await collector.collecting(() async {
          tester.platformDispatcher.textScaleFactorTestValue = 2;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpTabletPage(
            tester,
            ThemeVariant.dark,
            ShellDestination.info,
            const TabletPage(
              lead: TabletInfoLead(selection: ConnectionSelection.none),
              main: TabletInfoMain(),
            ),
            locale: locale,
            size: tabletCompact,
          );
        });

        expect(collector.overflows, isEmpty);
      },
    );
  }

  for (final scale in [1.0, 1.3, 2.0]) {
    testWidgets('the IPv6 address is whole in the 240 lead at text ×$scale', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpTabletPage(
        tester,
        ThemeVariant.dark,
        ShellDestination.info,
        const TabletPage(
          lead: TabletInfoLead(selection: ConnectionSelection.none),
          main: TabletInfoMain(),
        ),
        locale: AppLocale.ru,
        size: tabletCompact,
      );

      const address = '2001:db8:381:76cb::';
      final addressText = find.byWidgetPredicate(
        (widget) =>
            widget is Text &&
            widget.semanticsLabel?.replaceAll('\u200B', '') == address,
      );
      final richText = find.descendant(
        of: addressText,
        matching: find.byType(RichText),
      );
      final paragraph = tester.renderObject<RenderParagraph>(richText);
      expect(paragraph.didExceedMaxLines, isFalse);
      expect(paragraph.text.toPlainText().replaceAll('\u200B', ''), address);
      final line = lineHeightOf(
        tester.element(addressText),
        tester.element(addressText).tokens.typography.codeS,
      );
      final height = tester.getSize(richText).height;
      expect(height, scale == 1 ? line : greaterThan(line));
    });
  }
}
