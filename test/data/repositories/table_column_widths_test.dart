// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn/data/repositories/table_column_widths.dart';

void main() {
  group('the widths as stored', () {
    test('no stored value is no widths', () {
      expect(
        TableColumnWidths.decode(null, StoredTable.servers).isEmpty,
        isTrue,
      );
    });

    test('read back what was written', () {
      final widths = const TableColumnWidths()
          .withWidth('ping', 64)
          .withWidth('updated', 90.5);

      final read = TableColumnWidths.decode(
        widths.encode(),
        StoredTable.servers,
      );

      expect(read, widths);
      expect(read.of('ping'), 64);
      expect(read.of('protocol'), isNull);
      expect(read.of('updated'), 90.5);
    });

    test('a column set back to its default has no entry', () {
      final widths = const TableColumnWidths()
          .withWidth('ping', 64)
          .withWidth('ping', null);

      expect(widths.isEmpty, isTrue);
      expect(widths.encode(), isNull);
    });

    test('text that is not an object of widths reads as no widths', () {
      for (final stored in ['', 'nope', '[1, 2]', '3', '{"ping": ']) {
        expect(
          TableColumnWidths.decode(stored, StoredTable.servers).isEmpty,
          isTrue,
          reason: stored,
        );
      }
    });

    test('an entry that is no column or no positive width is dropped', () {
      final read = TableColumnWidths.decode(
        '{"ping": -4, "protocol": "wide", "updated": 80, "server": 200}',
        StoredTable.servers,
      );

      expect(read.of('ping'), isNull);
      expect(read.of('protocol'), isNull);
      expect(read.of('updated'), 80);
      expect(read.of('server'), isNull);
    });

    test('a column of another table is dropped', () {
      final read = TableColumnWidths.decode(
        '{"ping": 60, "host": 200}',
        StoredTable.inspector,
      );

      expect(read.of('ping'), isNull);
      expect(read.of('host'), 200);
    });
  });

  group('the widths in the store', () {
    late AppDatabase db;
    late SettingsRepository repository;

    setUp(() {
      db = AppDatabase.inMemory();
      repository = SettingsRepository(db);
    });

    tearDown(() => db.close());

    test('are the defaults until a column is resized', () async {
      for (final table in StoredTable.values) {
        expect((await repository.readTableColumnWidths(table)).isEmpty, isTrue);
      }
    });

    test('are kept and streamed when they change', () async {
      final streamed = <TableColumnWidths>[];
      final subscription = repository
          .watchTableColumnWidths(StoredTable.servers)
          .listen(streamed.add);
      addTearDown(subscription.cancel);
      final widths = const TableColumnWidths().withWidth('protocol', 140);

      await repository.setTableColumnWidths(StoredTable.servers, widths);
      await pumpEventQueue();

      expect(
        await repository.readTableColumnWidths(StoredTable.servers),
        widths,
      );
      expect(streamed.last, widths);
    });

    test('are kept apart for each table', () async {
      final servers = const TableColumnWidths().withWidth('ping', 60);
      final inspector = const TableColumnWidths().withWidth('host', 200);

      await repository.setTableColumnWidths(StoredTable.servers, servers);
      await repository.setTableColumnWidths(StoredTable.inspector, inspector);

      expect(
        await repository.readTableColumnWidths(StoredTable.servers),
        servers,
      );
      expect(
        await repository.readTableColumnWidths(StoredTable.inspector),
        inspector,
      );
    });

    test('an empty set returns every column to its default', () async {
      await repository.setTableColumnWidths(
        StoredTable.inspector,
        const TableColumnWidths().withWidth('host', 200),
      );
      await repository.setTableColumnWidths(
        StoredTable.inspector,
        const TableColumnWidths(),
      );

      expect(
        (await repository.readTableColumnWidths(StoredTable.inspector)).isEmpty,
        isTrue,
      );
    });

    test('are not part of the other preferences', () async {
      await repository.setTableColumnWidths(
        StoredTable.servers,
        const TableColumnWidths().withWidth('ping', 60),
      );

      expect((await repository.read()).desktopAdvanced, isFalse);
    });
  });
}
