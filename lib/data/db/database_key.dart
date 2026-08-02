import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DatabaseKey {
  const DatabaseKey(this._storage);

  static const _storageKey = 'glitch_database_key';
  static const _keyBytes = 32;

  final FlutterSecureStorage _storage;

  Future<String> obtain() async {
    final existing = await _storage.read(key: _storageKey);
    if (existing != null && existing.isNotEmpty) return existing;

    final generated = _generate();
    await _storage.write(key: _storageKey, value: generated);
    return generated;
  }

  /// Base64 has no single quote, which keeps the key safe to inline into the
  /// `PRAGMA key` statement that sqlite3 accepts only as a literal.
  static String _generate() {
    final random = Random.secure();
    final bytes = List<int>.generate(_keyBytes, (_) => random.nextInt(256));
    return base64.encode(bytes);
  }
}
