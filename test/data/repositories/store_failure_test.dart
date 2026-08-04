import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:glitch_vpn/data/db/database_key.dart';
import 'package:glitch_vpn/data/repositories/store_failure.dart';

const _path = r'C:\Users\someone\AppData\Roaming\app.glitch.vpn\glitch.db';
const _keyFragment = 'aG9sZHRoaXNrZXk9PQ';

class _NoisyError implements Exception {
  const _NoisyError();

  @override
  String toString() =>
      "SqliteException(26): file is not a database, opening $_path "
      "with PRAGMA key = '$_keyFragment'";
}

void main() {
  late List<String> printed;
  late DebugPrintCallback restore;

  setUp(() {
    printed = <String>[];
    restore = debugPrint;
    debugPrint = (message, {wrapWidth}) => printed.add(message ?? '');
  });

  tearDown(() => debugPrint = restore);

  group('a store that will not read', () {
    test('names the keychain when the database key never arrived', () {
      expect(
        reportReadFailure(const DatabaseKeyUnavailable(), StackTrace.empty),
        isA<StoreKeyUnavailable>(),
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
}
