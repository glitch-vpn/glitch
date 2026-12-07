// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/app/shell/shell_destination.dart';
import 'package:glitch_vpn/app/shell/tablet_shell.dart';
import 'package:glitch_vpn/core/format/units.dart';
import 'package:glitch_vpn/core/theme/glitch_tokens.dart';
import 'package:glitch_vpn/core/theme/theme_variant.dart';
import 'package:glitch_vpn/core/ui/app_icons.dart';
import 'package:glitch_vpn/core/ui/badges/protocol_line.dart';
import 'package:glitch_vpn/core/ui/glitch_drawer.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/core/ui/measure_line_width.dart';
import 'package:glitch_vpn/features/connection_info/application/connection_info.dart';
import 'package:glitch_vpn/features/connection_info/presentation/connection_summary_card.dart';
import 'package:glitch_vpn_core/vpn_stats_channel.dart';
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

  // Goldens are drawn at text ×1.0, where the label and the value both fit,
  // so they cannot see which of the two is cut once the line is short.
  for (final locale in [AppLocale.de, AppLocale.ru]) {
    testWidgets(
      'session figures stay whole at text ×1.6 in ${locale.languageCode}',
      (tester) async {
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
          locale: locale,
          size: tabletCompact,
        );

        final units = locale.translations.notification.units;
        final stats = tabletConnectionInfo.stats!;
        final downloaded = formatBytes(stats.downloadBytes, units);
        final uploaded = formatBytes(stats.uploadBytes, units);
        final duration = formatDuration(stats.durationMs);
        expect(duration, '23m 58s');
        if (locale == AppLocale.de) expect(downloaded, '4.2 MB');
        for (final figure in [downloaded, uploaded, duration]) {
          expectKeepsItsWidth(tester, figure);
        }
      },
    );
  }

  for (final locale in AppLocale.values) {
    testWidgets(
      'the protocol stays whole at text ×1.3 in ${locale.languageCode} '
      'when it fits the column',
      (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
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

        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(
            of: find.byType(ProtocolLine),
            matching: find.byType(RichText),
          ),
        );
        final factLine = paragraph.parent! as RenderBox;
        expect(paragraph.text.toPlainText(), 'vless tls xhttp');
        expect(
          paragraph.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(factLine.size.width),
        );
        expect(paragraph.didExceedMaxLines, isFalse);
        expect(
          paragraph.size.width,
          closeTo(paragraph.getMaxIntrinsicWidth(double.infinity), 0.01),
        );
      },
    );
  }

  // The sample name fits the goldens, so they cannot see a name cut on one line.
  testWidgets('a server name wider than the column ends in an ellipsis', (
    tester,
  ) async {
    const name = 'Amsterdam 1 North Sea Edge ';
    final longName = name * 4;
    await pumpScreen(
      tester,
      const ConnectionSummaryCard(),
      size: const Size(240, 640),
      overrides: [
        connectionInfoProvider(
          ConnectionSelection.none,
        ).overrideWithValue(connectedInfo(name: longName)),
      ],
    );

    final text = tester.widget<Text>(find.text(longName));
    expect(text.overflow, TextOverflow.ellipsis);
    expect(text.maxLines, 1);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(longName), matching: find.byType(RichText)),
    );
    expect(paragraph.didExceedMaxLines, isTrue);
  });

  // The sample figures fit the goldens, so they cannot see a figure that is
  // wider than the column on its own.
  testWidgets('a figure wider than the column takes the column', (
    tester,
  ) async {
    const figure = '100000h 0m';
    final collector = OverflowCollector();
    final sample = connectedInfo();
    await collector.collecting(() async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreen(
        tester,
        const ConnectionSummaryCard(),
        // The address wraps per character at this width, so the frame is
        // tall enough that the column's height is not what is measured.
        size: const Size(160, 2000),
        overrides: [
          connectionInfoProvider(ConnectionSelection.none).overrideWithValue(
            ConnectionInfo(
              phase: sample.phase,
              node: sample.node,
              stats: VpnStats.now(1, 1, 100000 * 60 * 60 * 1000),
              ipv4: sample.ipv4,
              ipv6: sample.ipv6,
            ),
          ),
        ],
      );
    });

    expect(collector.overflows, isEmpty);
    expect(find.text(figure), findsOneWidget);
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: find.text(figure), matching: find.byType(RichText)),
    );
    final factLine = paragraph.parent! as RenderBox;
    expect(paragraph.didExceedMaxLines, isTrue);
    expect(paragraph.size.width, closeTo(factLine.size.width, 1));
  });
}

void expectKeepsItsWidth(WidgetTester tester, String text) {
  final finder = find.text(text);
  expect(finder, findsOneWidget);
  final paragraph = tester.renderObject<RenderParagraph>(
    find.descendant(of: finder, matching: find.byType(RichText)),
  );
  expect(paragraph.didExceedMaxLines, isFalse);
  expect(
    paragraph.size.width,
    closeTo(paragraph.getMaxIntrinsicWidth(double.infinity), 0.01),
  );
}
