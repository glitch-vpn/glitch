// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/layout/shell_mode.dart';
import 'package:glitch_vpn/core/ui/glitch_button.dart';
import 'package:glitch_vpn/core/ui/glitch_search_field.dart';
import 'package:glitch_vpn/core/ui/glitch_segmented.dart';
import 'package:glitch_vpn/features/connection_info/application/inspector_controller.dart';
import 'package:glitch_vpn/features/connection_info/presentation/info_toolbar.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_toolbar.dart';
import 'package:glitch_vpn/features/connection_info/presentation/inspector_view.dart';
import 'package:glitch_vpn/features/connection_info/presentation/logs_view.dart';
import 'package:glitch_vpn/features/connection_info/presentation/record_details.dart';
import 'package:glitch_vpn/features/connection_info/presentation/recording_status.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';
import 'package:glitch_vpn_core/vpn_conn_channel.dart';

import '../../support/fake_vpn_service.dart';
import '../../support/inspector_host.dart';
import '../../support/overflow_collector.dart';
import '../../support/pump_screen.dart';

/// K24's «Короткий тулбар desktop»: the toolbar across the Info body, one line
/// where the search keeps 248, two lines under it, Clear as an icon under that,
/// and never moved by a record's details column.
void main() {
  setUpAll(loadAppFonts);

  const lineHeight = 48.0;
  const minimumSearch = 248.0;
  // The least Logs' search gets at 749, in Russian.
  const logsSearchFloor = 145.0;
  const locales = [AppLocale.ru, AppLocale.de];

  late FakeVpnService vpn;
  final epoch = DateTime.utc(2026, 11, 26, 12);
  final selection = ValueNotifier<VpnConnEvent?>(null);

  setUp(() {
    vpn = FakeVpnService();
    selection.value = null;
  });

  Future<void> pumpTab(
    WidgetTester tester,
    AppLocale locale,
    double width,
  ) async {
    reduceMotion(tester);
    await pumpScreen(
      tester,
      Material(
        type: MaterialType.transparency,
        child: ValueListenableBuilder<VpnConnEvent?>(
          valueListenable: selection,
          builder:
              (context, selected, _) => InfoTabBody(
                toolbar: const InspectorToolbar(),
                table: InspectorView(
                  selected: selected,
                  onSelect: (event) => selection.value = event,
                ),
                details: switch (selected) {
                  final event? => ConnectionDetailsColumn(
                    event: event,
                    onClose: () => selection.value = null,
                  ),
                  null => null,
                },
              ),
        ),
      ),
      mode: ShellMode.desktopAdvanced,
      size: Size(width, 600),
      locale: locale,
      overrides: inspectorOverrides(vpn, clock: () => epoch),
      settle: false,
      tickersEnabled: true,
    );
    await pumpFrames(tester);
    await startInspectorRecording(tester);
    vpn.emitConnection(connectionSamples.first);
    await pumpFrames(tester);
  }

  Size toolbarSize(WidgetTester tester) =>
      tester.getSize(find.byType(InspectorToolbar));

  Finder clearButton(AppLocale locale) {
    final word = t.stream.clear;
    return find.byWidgetPredicate(
      (widget) =>
          widget is GlitchButton &&
          (widget.label == word || widget.semanticLabel == word),
    );
  }

  Finder tabs() => find.byType(GlitchSegmented<InspectorFilter>);

  for (final locale in locales) {
    testWidgets('1124 holds one line with 248 for the search ($locale)', (
      tester,
    ) async {
      await pumpTab(tester, locale, 1124);

      expect(tester.takeException(), isNull);
      expect(toolbarSize(tester).height, lineHeight);
      expect(
        tester.getSize(find.byType(GlitchSearchField)).width,
        greaterThanOrEqualTo(minimumSearch),
      );
      expect(tester.getSize(tabs()).width, 288);
      expect(tester.widget<GlitchButton>(clearButton(locale)).label, isNotNull);
    });

    for (final width in [899.0, 780.0]) {
      testWidgets('$width puts the search on a second line ($locale)', (
        tester,
      ) async {
        await pumpTab(tester, locale, width);

        expect(tester.takeException(), isNull);
        expect(toolbarSize(tester).height, 2 * lineHeight);
        final search = tester.getRect(find.byType(GlitchSearchField));
        expect(search.top, greaterThanOrEqualTo(lineHeight));
        expect(search.left, tester.getRect(tabs()).left);
        expect(search.width, width - 48);
        expect(
          tester.widget<GlitchButton>(clearButton(locale)).label,
          isNotNull,
        );
      });
    }

    testWidgets('749 keeps the tabs whole by turning Clear into an icon '
        '($locale)', (tester) async {
      await pumpTab(tester, locale, 749);

      expect(tester.takeException(), isNull);
      expect(toolbarSize(tester).height, 2 * lineHeight);
      expect(tester.getSize(tabs()).width, 288);
      expect(tester.widget<GlitchButton>(clearButton(locale)).label, isNull);
      // An icon button like Share's.
      expect(
        tester.getSize(clearButton(locale)),
        tester.getSize(find.bySemanticsLabel(t.accessibility.share)),
      );
      expect(find.byType(RecordingClock), findsOneWidget);
    });

    testWidgets('the toolbar stays where it is when a row is selected '
        '($locale)', (tester) async {
      await pumpTab(tester, locale, 1124);
      List<Rect> rects() => [
        tester.getRect(find.byType(InspectorToolbar)),
        tester.getRect(find.byType(GlitchSearchField)),
        tester.getRect(clearButton(locale)),
      ];
      final before = rects();

      await tester.tap(find.textContaining('api.telegram.org'));
      await pumpFrames(tester);
      expect(find.byType(ConnectionDetailsColumn), findsOneWidget);
      expect(rects(), before);

      selection.value = null;
      await pumpFrames(tester);
      expect(find.byType(ConnectionDetailsColumn), findsNothing);
      expect(rects(), before);
    });

    testWidgets('a recording that stops does not change the lines '
        '($locale)', (tester) async {
      // At 960 the running pair alone would fit one line and the stopped pair
      // would not; the longest pair decides, so both stay on two.
      await pumpTab(tester, locale, 960);
      expect(toolbarSize(tester).height, 2 * lineHeight);
      final stop = t.inspector.stopRecording;
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is GlitchButton && widget.label == stop,
        ),
      );
      await pumpFrames(tester);

      expect(find.byType(RecordingClock), findsNothing);
      expect(toolbarSize(tester).height, 2 * lineHeight);
    });
  }

  testWidgets('at 749 Tab reaches Clear, Share and the search, and a tick '
      'keeps Clear', (tester) async {
    await pumpTab(tester, AppLocale.de, 749);
    final clear = clearButton(AppLocale.de);
    final clearState = tester.state(clear);

    await tester.pump(const Duration(seconds: 1));
    expect(tester.state(clear), same(clearState));

    final reached = <String>{};
    for (var press = 0; press < 20; press++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus?.context;
      if (focused == null) continue;
      if (focused.findAncestorWidgetOfExactType<GlitchSearchField>() != null) {
        reached.add('search');
      }
      final button = focused.findAncestorWidgetOfExactType<GlitchButton>();
      if (button?.semanticLabel == t.stream.clear) reached.add('clear');
      if (button?.semanticLabel == t.accessibility.share) reached.add('share');
    }

    expect(reached, containsAll(['clear', 'share', 'search']));
    expect(tester.state(clear), same(clearState));
  });

  testWidgets('the Logs toolbar fits its narrowest body without overflow', (
    tester,
  ) async {
    for (final locale in locales) {
      final collector = OverflowCollector();
      await collector.collecting(() async {
        await pumpScreen(
          tester,
          const Material(
            type: MaterialType.transparency,
            child: InfoTabBody(toolbar: LogsToolbar(), table: SizedBox()),
          ),
          mode: ShellMode.desktopAdvanced,
          size: const Size(749, 400),
          locale: locale,
        );
      });
      expect(collector.overflows, isEmpty, reason: '$locale');
      // Logs keeps one line: its search gets less than the Inspector's
      // minimum here, and fits.
      final width = tester.getSize(find.byType(GlitchSearchField)).width;
      expect(width, greaterThanOrEqualTo(logsSearchFloor));
    }
  });
}
