// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsAction;
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/theme/glitch_metrics.dart';
import 'package:glitch/core/ui/glitch_table_head.dart';
import 'package:glitch/core/ui/glitch_table_head_label.dart';
import 'package:glitch/features/connection_info/presentation/inspector_rows.dart';
import 'package:glitch/core/ui/resizable_table.dart';
import 'package:glitch/core/ui/table_column_layout.dart';
import 'package:glitch/data/data_providers.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch/data/repositories/table_column_widths.dart';

import '../../support/pump_screen.dart';

/// The Inspector's shape: a column that holds its content's width, two the user
/// can resize, and the rest-taking one last.
const _restLast = [
  TableColumn.fixed(id: 'time', width: 60),
  TableColumn(id: 'host', defaultWidth: 160, minimumWidth: 120),
  TableColumn(id: 'outbound', defaultWidth: 100, minimumWidth: 80),
  TableColumn.rest(id: 'rule', minimumWidth: 120),
];

/// The servers table's: the rest-taking column first.
const _restFirst = [
  TableColumn.rest(id: 'server', minimumWidth: 80),
  TableColumn(id: 'ping', defaultWidth: 56, minimumWidth: 48),
  TableColumn(id: 'updated', defaultWidth: 80, minimumWidth: 76),
];

const _gap = 8.0;

TableColumnLayout _resolve(
  List<TableColumn> columns, {
  TableColumnWidths widths = const TableColumnWidths(),
  double tableWidth = 600,
}) => TableColumnLayout.resolve(
  columns: columns,
  widths: widths,
  tableWidth: tableWidth,
  reservedWidth: _gap * (columns.length - 1),
  scale: 1,
);

final _handles = find.byWidgetPredicate(
  (widget) =>
      widget is MouseRegion && widget.cursor == SystemMouseCursors.resizeColumn,
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a column handle announces and adjusts its column width', (
    tester,
  ) async {
    final resized = <(String, double)>[];
    final finished = <String>[];
    final resets = <String>[];
    final layout = TableColumnLayout.resolve(
      columns: _restFirst,
      widths: const TableColumnWidths(),
      tableWidth: 600,
      reservedWidth: _gap * 2,
      scale: 1,
      onResize: resized.add,
      onResizeEnd: finished.add,
      onReset: resets.add,
    );
    await pumpScreen(
      tester,
      TableColumnLayoutScope(
        layout: layout,
        child: const GlitchTableHead(
          gap: _gap,
          captions: {
            'server': GlitchTableHeadLabel('Server'),
            'ping': GlitchTableHeadLabel('Ping'),
            'updated': GlitchTableHeadLabel('Updated'),
          },
        ),
      ),
      size: const Size(600, 200),
    );

    final ping = tester.getSemantics(find.bySemanticsLabel('Ping'));
    final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
    expect(find.bySemanticsLabel('PING'), findsNothing);
    expect(ping.value, '56');
    expect(ping.flagsCollection.isSlider, isTrue);
    for (final action in [SemanticsAction.increase, SemanticsAction.decrease]) {
      expect(ping.getSemanticsData().hasAction(action), isTrue);
      owner.performAction(ping.id, action);
    }
    expect(resized, [('ping', 64.0), ('ping', 48.0)]);
    expect(finished, ['ping', 'ping']);
    expect(ping.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
    owner.performAction(ping.id, SemanticsAction.tap);
    expect(resets, ['ping']);
  });

  group('the column layout', () {
    test('draws the columns at their defaults and gives the rest to one', () {
      final layout = _resolve(_restLast);

      expect(layout.widthOf('time'), 60);
      expect(layout.widthOf('host'), 160);
      expect(layout.widthOf('outbound'), 100);
      expect(layout.widthOf('rule'), 600 - 24 - 60 - 160 - 100);
    });

    test('keeps the user widths, and holds them to the minimum', () {
      final layout = _resolve(
        _restLast,
        widths: const TableColumnWidths({'host': 200, 'outbound': 10}),
      );

      expect(layout.widthOf('host'), 200);
      expect(layout.widthOf('outbound'), 80);
    });

    test('makes the last columns give way first when the width is short', () {
      final layout = _resolve(
        _restLast,
        widths: const TableColumnWidths({'host': 300, 'outbound': 200}),
        tableWidth: 600,
      );

      expect(layout.widthOf('rule'), 120);
      expect(layout.widthOf('outbound'), 96);
      expect(layout.widthOf('host'), 300);
    });

    test('takes the cut from the lower give-way ranks first', () {
      final columns = [
        const TableColumn.fixed(id: 'time', width: 60),
        const TableColumn(id: 'host', defaultWidth: 150, minimumWidth: 120),
        const TableColumn(
          id: 'outbound',
          defaultWidth: 160,
          minimumWidth: 80,
          giveWayRank: 1,
        ),
        const TableColumn.rest(id: 'rule', minimumWidth: 120),
      ];
      final layout = _resolve(columns, tableWidth: 500);

      // 500 - 24 gaps - 120 rest leaves 356 for 370 wanted: host gives 14.
      expect(layout.widthOf('host'), 136);
      expect(layout.widthOf('outbound'), 160);
    });

    test('keeps the Inspector outbound beside the details column', () {
      final columns = InspectorColumns.of(compact: false, hasRule: true);
      final layout = TableColumnLayout.resolve(
        columns: columns,
        widths: const TableColumnWidths(),
        tableWidth: 772,
        reservedWidth: InspectorColumns.reservedWidth(
          const GlitchMetrics(density: GlitchDensity.desktop),
          columns.length,
        ),
        scale: 1,
      );

      expect(layout.widthOf('host'), 120);
      expect(layout.widthOf('source'), 120);
      expect(layout.widthOf('outbound'), greaterThanOrEqualTo(128));
    });

    test('lets no column grow past what the rest column can give', () {
      final layout = _resolve(_restFirst, tableWidth: 300);

      expect(layout.clamp('ping', 1000), 56 + (300 - 16 - 56 - 80 - 80));
      expect(layout.clamp('ping', 1), 48);
    });

    test('puts an edge on the side of a column away from the rest column', () {
      final last = _resolve(_restLast);
      expect(last.edgeOwnerAfter(0), isNull, reason: 'time is fixed');
      expect(last.edgeOwnerAfter(1)!.id, 'host');
      expect(last.edgeOwnerAfter(2)!.id, 'outbound');
      expect(last.growsLeftward('host'), isFalse);

      final first = _resolve(_restFirst);
      expect(first.edgeOwnerAfter(0)!.id, 'ping');
      expect(first.edgeOwnerAfter(1)!.id, 'updated');
      expect(first.growsLeftward('updated'), isTrue);
    });
  });

  group('the table', () {
    late AppDatabase db;

    setUp(() => db = AppDatabase.inMemory());
    tearDown(() => db.close());

    Future<void> pump(
      WidgetTester tester,
      StoredTable table,
      List<TableColumn> columns, {
      TableColumnWidths widths = const TableColumnWidths(),
    }) => pumpScreen(
      tester,
      ResizableTable(
        table: table,
        columns: columns,
        reservedWidth: _gap * (columns.length - 1),
        child: Column(
          children: [
            GlitchTableHead(
              gap: _gap,
              captions: {
                for (final column in columns) column.id: Text(column.id),
              },
            ),
          ],
        ),
      ),
      overrides: [
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
        tableColumnWidthsProvider(
          table,
        ).overrideWith((ref) => Stream.value(widths)),
      ],
      size: const Size(600, 200),
      tickersEnabled: true,
    );

    double width(WidgetTester tester, String id) =>
        tester
            .getSize(
              find
                  .ancestor(of: find.text(id), matching: find.byType(SizedBox))
                  .first,
            )
            .width;

    Future<void> drag(WidgetTester tester, Finder handle, double dx) async {
      await tester.drag(handle, Offset(dx, 0));
      await tester.pump(kDoubleTapTimeout);
    }

    Future<TableColumnWidths> stored(WidgetTester tester, StoredTable table) =>
        tester
            .runAsync(() => SettingsRepository(db).readTableColumnWidths(table))
            .then((widths) => widths!);

    testWidgets('draws an edge for each column the user can resize', (
      tester,
    ) async {
      await pump(tester, StoredTable.inspector, _restLast);

      expect(_handles, findsNWidgets(2));
    });

    testWidgets('widens a column dragged away from a rest column at the '
        'right', (tester) async {
      await pump(tester, StoredTable.inspector, _restLast);

      await drag(tester, _handles.first, 30);

      expect(width(tester, 'host'), 190);
    });

    testWidgets('widens a column dragged away from a rest column at the '
        'left', (tester) async {
      await pump(tester, StoredTable.servers, _restFirst);

      await drag(tester, _handles.first, -20);

      expect(width(tester, 'ping'), 76);
    });

    testWidgets('keeps a column at its least width', (tester) async {
      await pump(tester, StoredTable.inspector, _restLast);

      await drag(tester, _handles.first, -400);

      expect(width(tester, 'host'), 120);
    });

    testWidgets('puts the default back on a double click', (tester) async {
      await pump(tester, StoredTable.inspector, _restLast);
      await drag(tester, _handles.first, 30);
      expect(width(tester, 'host'), 190);

      final center = tester.getCenter(_handles.first);
      await tester.tapAt(center);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 50));

      expect(width(tester, 'host'), 160);
      expect((await stored(tester, StoredTable.inspector)).isEmpty, isTrue);
    });

    testWidgets('keeps what a drag leaves under the table and no other', (
      tester,
    ) async {
      await pump(tester, StoredTable.inspector, _restLast);

      await drag(tester, _handles.first, 30);
      await tester.pump(const Duration(milliseconds: 50));

      expect((await stored(tester, StoredTable.inspector)).of('host'), 190);
      expect((await stored(tester, StoredTable.servers)).isEmpty, isTrue);
    });

    testWidgets('reads the stored widths of its own table back', (
      tester,
    ) async {
      await pump(
        tester,
        StoredTable.inspector,
        _restLast,
        widths: const TableColumnWidths({'host': 220}),
      );

      expect(width(tester, 'host'), 220);
    });
  });
}
