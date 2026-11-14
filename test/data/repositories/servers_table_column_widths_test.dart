// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/servers_table_column_widths.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';

void main() {
  group('the widths as stored', () {
    test('no stored value is no widths', () {
      expect(ServersTableColumnWidths.decode(null).isEmpty, isTrue);
    });

    test('read back what was written', () {
      final widths = const ServersTableColumnWidths()
          .withWidth(ServersTableColumn.ping, 64)
          .withWidth(ServersTableColumn.updated, 90.5);

      final read = ServersTableColumnWidths.decode(widths.encode());

      expect(read, widths);
      expect(read.of(ServersTableColumn.ping), 64);
      expect(read.of(ServersTableColumn.protocol), isNull);
      expect(read.of(ServersTableColumn.updated), 90.5);
    });

    test('a column set back to its default has no entry', () {
      final widths = const ServersTableColumnWidths()
          .withWidth(ServersTableColumn.ping, 64)
          .withWidth(ServersTableColumn.ping, null);

      expect(widths.isEmpty, isTrue);
      expect(widths.encode(), isNull);
    });

    test('text that is not an object of widths reads as no widths', () {
      for (final stored in ['', 'nope', '[1, 2]', '3', '{"ping": ']) {
        expect(
          ServersTableColumnWidths.decode(stored).isEmpty,
          isTrue,
          reason: stored,
        );
      }
    });

    test('an entry that is no column or no positive width is dropped', () {
      final read = ServersTableColumnWidths.decode(
        '{"ping": -4, "protocol": "wide", "updated": 80, "server": 200}',
      );

      expect(read.of(ServersTableColumn.ping), isNull);
      expect(read.of(ServersTableColumn.protocol), isNull);
      expect(read.of(ServersTableColumn.updated), 80);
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
      expect((await repository.readServersTableColumnWidths()).isEmpty, isTrue);
    });

    test('are kept and streamed when they change', () async {
      final streamed = <ServersTableColumnWidths>[];
      final subscription = repository.watchServersTableColumnWidths().listen(
        streamed.add,
      );
      addTearDown(subscription.cancel);
      final widths = const ServersTableColumnWidths().withWidth(
        ServersTableColumn.protocol,
        140,
      );

      await repository.setServersTableColumnWidths(widths);
      await pumpEventQueue();

      expect(await repository.readServersTableColumnWidths(), widths);
      expect(streamed.last, widths);
    });

    test('an empty set returns every column to its default', () async {
      await repository.setServersTableColumnWidths(
        const ServersTableColumnWidths().withWidth(ServersTableColumn.ping, 60),
      );
      await repository.setServersTableColumnWidths(
        const ServersTableColumnWidths(),
      );

      expect((await repository.readServersTableColumnWidths()).isEmpty, isTrue);
    });

    test('are not part of the other preferences', () async {
      await repository.setServersTableColumnWidths(
        const ServersTableColumnWidths().withWidth(ServersTableColumn.ping, 60),
      );

      expect((await repository.read()).desktopAdvanced, isFalse);
    });
  });
}
