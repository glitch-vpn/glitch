// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:drift/drift.dart'
    show ApplyInterceptor, QueryExecutor, QueryInterceptor;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch/core/result.dart';
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/database_key.dart';
import 'package:glitch/data/repositories/repository_failure.dart';
import 'package:glitch/data/repositories/store_failure.dart';

import '../../support/console.dart';
import '../../support/results.dart';

const _path = r'C:\Users\someone\AppData\Roaming\app.glitch.vpn\glitch.db';
const _keyFragment = 'aG9sZHRoaXNrZXk9PQ';

class _NoisyError implements Exception {
  const _NoisyError();

  @override
  String toString() =>
      "SqliteException(26): file is not a database, opening $_path "
      "with PRAGMA key = '$_keyFragment'";
}

/// Counts the reads and fails them while [fails] is set.
class _FailingReads extends QueryInterceptor {
  var fails = true;
  var reads = 0;

  @override
  Future<List<Map<String, Object?>>> runSelect(
    QueryExecutor executor,
    String statement,
    List<Object?> args,
  ) {
    reads++;
    if (fails && reads < 1000) throw StateError('made up');
    return super.runSelect(executor, statement, args);
  }
}

void main() {
  final printed = silenceDebugPrint();

  group('a store that will not read', () {
    test('names the keychain when the database key never arrived', () {
      expect(
        reportReadFailure(const DatabaseKeyUnavailable(), StackTrace.empty),
        isA<StoreKeyUnavailable>(),
      );
    });

    test('logs why the key did not come', () {
      reportReadFailure(
        const DatabaseKeyUnavailable('UnrecoverableKeyException'),
        StackTrace.empty,
      );

      expect(
        printed.join('\n'),
        contains('DatabaseKeyUnavailable(UnrecoverableKeyException)'),
      );
    });

    test('falls back to an unreadable store for anything else', () {
      expect(
        reportReadFailure(const _NoisyError(), StackTrace.empty),
        isA<StoreUnreadable>(),
      );
      expect(
        reportReadFailure(ArgumentError('bad'), StackTrace.empty),
        isA<StoreUnreadable>(),
      );
      expect(
        reportReadFailure('the executor threw a bare string', StackTrace.empty),
        isA<StoreUnreadable>(),
      );
    });

    test('drops the path and the key fragment the raw error carries', () {
      final failure = reportReadFailure(const _NoisyError(), StackTrace.empty);

      expect('$failure', isNot(contains(_path)));
      expect('$failure', isNot(contains(_keyFragment)));
      expect('$failure', isNot(contains('glitch.db')));
      expect('$failure', isNot(contains('PRAGMA')));
      expect('$failure', isNot(contains('SqliteException')));
    });

    test('returns a failure with nothing on it to reveal', () {
      expect(
        reportReadFailure(const _NoisyError(), StackTrace.empty),
        same(const StoreUnreadable()),
      );
      expect(
        reportReadFailure(const DatabaseKeyUnavailable(), StackTrace.empty),
        same(const StoreKeyUnavailable()),
      );
    });

    test('keeps the path and the key fragment off the console too', () {
      reportReadFailure(
        const _NoisyError(),
        StackTrace.fromString('#0 openEncryptedDatabase'),
      );

      final console = printed.join('\n');
      expect(console, isNot(contains(_path)));
      expect(console, isNot(contains(_keyFragment)));
      expect(console, isNot(contains('PRAGMA')));
      expect(console, contains('_NoisyError'));
      expect(console, contains('openEncryptedDatabase'));
    });

    test('keeps sqlite result codes, which carry no payload', () {
      reportReadFailure(const DatabaseKeyRejected(26), StackTrace.empty);

      expect(printed.join('\n'), contains('DatabaseKeyRejected(26)'));
    });

    test('names the schema step sqlite refused, and its code', () {
      reportReadFailure(
        const DatabaseStepFailed('upgrade-to-9', 1),
        StackTrace.empty,
      );

      expect(
        printed.join('\n'),
        contains('DatabaseStepFailed(upgrade-to-9, 1)'),
      );
    });
  });

  group('a sqlite error that names a missing column or table', () {
    void expectLogged(String message) {
      reportWriteFailure(
        SqliteException(extendedResultCode: 1, message: message),
        StackTrace.empty,
      );
      expect(printed.join('\n'), contains('SqliteException(1: $message)'));
    }

    SqliteException withStatement(String message) => SqliteException(
      extendedResultCode: 1,
      message: message,
      causingStatement: "PRAGMA key = '$_keyFragment'",
      parametersToStatement: [_keyFragment],
    );

    void expectNotLogged(String message) {
      printed.clear();
      reportWriteFailure(withStatement(message), StackTrace.empty);
      expect(printed.join('\n'), contains('SqliteException(1)'));
      expect(printed.join('\n'), isNot(contains(_keyFragment)));
    }

    test('logs the column after the code', () {
      expectLogged('no such column: reduce_motion');
    });

    test('logs the table, qualified or not', () {
      expectLogged('no such table: servers');
      expectLogged('no such table: main.servers');
    });

    test('logs the column an insert names', () {
      expectLogged('table app_settings has no column named reduce_motion');
    });

    test('never logs the statement or its arguments beside the name', () {
      reportWriteFailure(withStatement('no such column: a'), StackTrace.empty);

      final console = printed.join('\n');
      expect(console, contains('SqliteException(1: no such'));
      expect(console, isNot(contains(_keyFragment)));
      expect(console, isNot(contains('PRAGMA')));
    });

    test('leaves out a message that carries anything else', () {
      expectNotLogged("no such column: '$_keyFragment'");
      expectNotLogged('no such column: "reduce motion"');
      expectNotLogged('no such column: reduce motion');
      expectNotLogged('no such column: 1abc');
      expectNotLogged('x no such column: a');
      expectNotLogged("table app_settings has no column named '$_keyFragment'");
      expectNotLogged('near "$_keyFragment": syntax error');
      expectNotLogged('no such table: servers near "x"');
      expectNotLogged('no such table: servers\nPRAGMA key = x');
      expectNotLogged("PRAGMA key = '$_keyFragment'");
    });
  });

  group('a write the store refused', () {
    test('separates a refused write from a store that will not read', () {
      expect(
        reportWriteFailure(const _NoisyError(), StackTrace.empty),
        isA<StoreUnwritable>(),
      );
      expect(
        reportWriteFailure(ArgumentError('bad'), StackTrace.empty),
        isNot(isA<StoreUnreadable>()),
      );
    });

    for (final inTransaction in [false, true]) {
      test('tells a full disk from the rest'
          '${inTransaction ? ' inside a transaction' : ''}', () async {
        final db = AppDatabase.inMemory();
        addTearDown(db.close);
        await db.customStatement('CREATE TABLE filler (content BLOB)');
        final pages = await db.customSelect('PRAGMA page_count').getSingle();
        await db.customStatement(
          'PRAGMA max_page_count = ${pages.read<int>('page_count')}',
        );
        Future<void> fill() =>
            db.customStatement('INSERT INTO filler VALUES (zeroblob(1000000))');

        final written = await guardedWrite<void>(() async {
          await (inTransaction ? db.transaction(fill) : fill());
          return const Ok(null);
        });

        expect(
          (failureOf(written) as StoreUnavailable).failure,
          isA<StoreFull>(),
        );
      });
    }

    test('still names the keychain, which fails either way', () {
      expect(
        reportWriteFailure(const DatabaseKeyUnavailable(), StackTrace.empty),
        isA<StoreKeyUnavailable>(),
      );
    });

    test('drops the path and the key fragment the raw error carries', () {
      reportWriteFailure(
        const _NoisyError(),
        StackTrace.fromString('#0 insertServer'),
      );

      final console = printed.join('\n');
      expect(console, isNot(contains(_path)));
      expect(console, isNot(contains(_keyFragment)));
      expect(console, isNot(contains('PRAGMA')));
    });
  });

  group('an error off a repository stream', () {
    test('keeps the failure a repository stream raised', () {
      expect(
        storeFailureOf(const StoreKeyUnavailable()),
        same(const StoreKeyUnavailable()),
      );
      expect(
        storeFailureOf(const StoreUnwritable()),
        same(const StoreUnwritable()),
      );
    });

    test('answers for an error that came from anywhere else', () {
      expect(storeFailureOf(const _NoisyError()), isA<StoreUnreadable>());
      expect(storeFailureOf(ArgumentError('bad')), isA<StoreUnreadable>());
    });
  });

  test('a provider over a failed read does not repeat it at once', () async {
    final reads = _FailingReads();
    final store = AppDatabase(NativeDatabase.memory().interceptWith(reads));
    final items = StreamProvider(
      (ref) => store.select(store.notices).watch().reportingReadFailures(),
    );
    final count = Provider((ref) => ref.watch(items).value?.length);
    final container = ProviderContainer(retry: (_, _) => null);
    addTearDown(() async {
      container.dispose();
      await store.close();
    });
    container.listen(count, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(reads.reads, 1);
    expect(container.read(items).error, isA<StoreUnreadable>());

    reads.fails = false;
    store.markTablesUpdated({store.notices});
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(container.read(count), 0);
  });
}
