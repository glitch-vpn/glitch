// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/core/ui/badges/protocol_line.dart';
import 'package:glitch_vpn/data/repositories/table_column_widths.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/features/home/presentation/servers_table.dart';
import 'package:glitch_vpn/features/home/presentation/table_columns.dart';
import 'package:glitch_vpn/i18n/translations.g.dart';

import '../../support/advanced_home_harness.dart';
import '../../support/pump_screen.dart';

final _head = AppLocale.en.translations.serverSelection.table;
final _protocolLabel = AppLocale.en.translations.connectionInfo.protocol;

final _handles = find.byWidgetPredicate(
  (widget) =>
      widget is MouseRegion && widget.cursor == SystemMouseCursors.resizeColumn,
);

Finder _handle(ServersTableColumn column) => _handles.at(column.index);

double _width(WidgetTester tester, ServersTableColumn column) {
  final label = switch (column) {
    ServersTableColumn.ping => _head.ping,
    ServersTableColumn.protocol => _protocolLabel,
    ServersTableColumn.updated => _head.updated,
  };
  return tester
      .getSize(
        find
            .ancestor(
              of: find.text(label.toUpperCase()),
              matching: find.byType(SizedBox),
            )
            .first,
      )
      .width;
}

/// The server column's width: from the head's left padding to the first handle.
double _serverWidth(WidgetTester tester) =>
    tester.getTopLeft(_handle(ServersTableColumn.ping)).dx -
    tester.getTopLeft(find.text(_head.server.toUpperCase())).dx;

void main() {
  setUpAll(loadAppFonts);

  Future<void> pump(
    WidgetTester tester, {
    TableColumnWidths widths = const TableColumnWidths(),
    double scale = 1,
  }) async {
    final store = await storeWithGroups(
      names: ['Alpha'],
      remoteNames: ['Beta', 'Gamma'],
    );
    await pumpAdvancedHome(
      tester,
      db: store.db,
      groups: store.groups,
      columnWidths: widths,
      scale: scale,
    );
  }

  Future<void> drag(
    WidgetTester tester,
    ServersTableColumn column,
    double dx,
  ) async {
    await tester.drag(_handle(column), Offset(dx, 0));
    await tester.pump(kDoubleTapTimeout);
  }

  test('the stored columns are the ones the table lets the user resize', () {
    expect(StoredTable.servers.columnIds, [
      for (final column in TableColumns.columns)
        if (column.resizable) column.id,
    ]);
    expect(StoredTable.servers.columnIds, [
      for (final column in ServersTableColumn.values) column.name,
    ]);
  });

  group('the servers table columns', () {
    testWidgets('start at their defaults', (tester) async {
      await pump(tester);

      expect(_width(tester, ServersTableColumn.ping), TableColumns.ping);
      expect(
        _width(tester, ServersTableColumn.protocol),
        TableColumns.protocol,
      );
      expect(_width(tester, ServersTableColumn.updated), TableColumns.updated);
    });

    testWidgets('widen when their edge is dragged left, and the server column '
        'gives the width up', (tester) async {
      await pump(tester);
      final serverBefore = _serverWidth(tester);

      await drag(tester, ServersTableColumn.protocol, -40);

      expect(
        _width(tester, ServersTableColumn.protocol),
        TableColumns.protocol + 40,
      );
      expect(_serverWidth(tester), serverBefore - 40);
      expect(_width(tester, ServersTableColumn.ping), TableColumns.ping);
    });

    testWidgets('narrow when their edge is dragged right, and the server '
        'column takes the width', (tester) async {
      await pump(tester);
      final serverBefore = _serverWidth(tester);

      await drag(tester, ServersTableColumn.updated, 20);

      expect(
        _width(tester, ServersTableColumn.updated),
        TableColumns.updatedMinimum,
      );
      expect(
        _serverWidth(tester),
        serverBefore + TableColumns.updated - TableColumns.updatedMinimum,
      );
    });

    testWidgets('keep their minimum', (tester) async {
      await pump(tester);

      await drag(tester, ServersTableColumn.ping, 200);
      await drag(tester, ServersTableColumn.protocol, 200);
      await drag(tester, ServersTableColumn.updated, 200);

      expect(_width(tester, ServersTableColumn.ping), TableColumns.pingMinimum);
      expect(
        _width(tester, ServersTableColumn.protocol),
        TableColumns.protocolMinimum,
      );
      expect(
        _width(tester, ServersTableColumn.updated),
        TableColumns.updatedMinimum,
      );
    });

    testWidgets('leave the server column its minimum and never overflow', (
      tester,
    ) async {
      await pump(tester);

      await drag(tester, ServersTableColumn.protocol, -2000);

      expect(tester.takeException(), isNull);
      expect(_serverWidth(tester), TableColumns.serverMinimum);
      expect(
        tester.getTopRight(find.text(_head.updated.toUpperCase())).dx,
        lessThanOrEqualTo(tester.getTopRight(find.byType(ServersTable)).dx),
      );
    });

    testWidgets('give a line the width the head has', (tester) async {
      await pump(tester);

      await drag(tester, ServersTableColumn.protocol, -30);

      expect(
        tester.getTopLeft(find.byType(ProtocolLine).first).dx,
        tester.getTopLeft(find.text(_protocolLabel.toUpperCase())).dx,
      );
    });

    testWidgets('return to their default on a double click on the edge', (
      tester,
    ) async {
      await pump(tester);
      await drag(tester, ServersTableColumn.protocol, -40);
      expect(
        _width(tester, ServersTableColumn.protocol),
        TableColumns.protocol + 40,
      );

      final center = tester.getCenter(_handle(ServersTableColumn.protocol));
      await tester.tapAt(center);
      await tester.pump(kDoubleTapMinTime);
      await tester.tapAt(center);
      await tester.pump(kDoubleTapTimeout);

      expect(
        _width(tester, ServersTableColumn.protocol),
        TableColumns.protocol,
      );
    });

    testWidgets('take the widths the store holds', (tester) async {
      await pump(
        tester,
        widths: const TableColumnWidths()
            .withWidth(ServersTableColumn.ping.name, 64)
            .withWidth(ServersTableColumn.protocol.name, 150),
      );

      expect(_width(tester, ServersTableColumn.ping), 64);
      expect(_width(tester, ServersTableColumn.protocol), 150);
      expect(_width(tester, ServersTableColumn.updated), TableColumns.updated);
    });

    testWidgets('scale with the interface', (tester) async {
      await pump(
        tester,
        scale: 1.25,
        widths: const TableColumnWidths().withWidth(
          ServersTableColumn.ping.name,
          60,
        ),
      );

      expect(_width(tester, ServersTableColumn.ping), 60 * 1.25);
    });

    // A golden draws no cursor, so the hover cursor of an edge is invisible to
    // the goldens of the head.
    testWidgets('show the resize cursor on an edge and no other', (
      tester,
    ) async {
      await pump(tester);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);

      MouseCursor cursor() =>
          RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1) ??
          MouseCursor.defer;

      await mouse.moveTo(tester.getCenter(_handle(ServersTableColumn.ping)));
      await tester.pump();
      expect(cursor(), SystemMouseCursors.resizeColumn);

      await mouse.moveTo(
        tester.getCenter(find.text(_head.server.toUpperCase())),
      );
      await tester.pump();
      expect(cursor(), isNot(SystemMouseCursors.resizeColumn));
    });
  });

  group('the widths written to the store', () {
    testWidgets('are what a drag leaves, and are read back by a table built '
        'from the same database', (tester) async {
      final store = await storeWithGroups(
        names: ['Alpha'],
        remoteNames: ['Beta', 'Gamma'],
      );
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);

      await drag(tester, ServersTableColumn.protocol, -40);
      await tester.pump(const Duration(milliseconds: 50));

      final stored =
          (await tester.runAsync(
            () => SettingsRepository(
              store.db,
            ).readTableColumnWidths(StoredTable.servers),
          ))!;
      expect(
        stored.of(ServersTableColumn.protocol.name),
        TableColumns.protocol + 40,
      );
      expect(stored.of(ServersTableColumn.ping.name), isNull);

      await tester.pumpWidget(const SizedBox());
      await pumpAdvancedHome(
        tester,
        db: store.db,
        groups: store.groups,
        columnWidths: stored,
      );
      expect(
        _width(tester, ServersTableColumn.protocol),
        TableColumns.protocol + 40,
      );
    });

    testWidgets('hold no entry for a column put back at its default', (
      tester,
    ) async {
      final store = await storeWithGroups(names: ['Alpha']);
      await pumpAdvancedHome(tester, db: store.db, groups: store.groups);
      await drag(tester, ServersTableColumn.ping, -20);
      await tester.pump(const Duration(milliseconds: 50));

      await drag(tester, ServersTableColumn.ping, 20);
      await tester.pump(const Duration(milliseconds: 50));

      final stored =
          (await tester.runAsync(
            () => SettingsRepository(
              store.db,
            ).readTableColumnWidths(StoredTable.servers),
          ))!;
      expect(stored.isEmpty, isTrue);
    });
  });
}
