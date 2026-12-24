// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

import 'response_policy.dart';

/// What a `Retry-After` asked for: no try of the app's own before [until].
/// [status] is the answer it came with.
typedef RetryHold = ({DateTime until, int status});

/// The `Retry-After` each provider last asked for, kept across restarts in a
/// file of the app's own folder. It names a provider by its id and holds no
/// address. A folder that cannot be read or written leaves the holds in memory.
///
/// The file is a few entries, read once and written when a provider asks to
/// wait, so it is touched synchronously.
class RetryHolds {
  RetryHolds({Future<Directory> Function()? directory})
    : _directory = directory;

  static const fileName = 'retry_after.json';

  final Future<Directory> Function()? _directory;
  File? _file;

  late final Future<Map<int, RetryHold>> _holds = _load();

  /// The hold on [providerId] at [now], or null once it is over. One further
  /// off than a provider may ask for comes of a clock that was set back, and
  /// holds nothing.
  Future<RetryHold?> standing(int providerId, {required DateTime now}) async {
    final hold = (await _holds)[providerId];
    return hold != null && _stands(hold, now) ? hold : null;
  }

  /// Puts [hold] in place of the one [providerId] had; null lifts it. The holds
  /// that are over at [now], those of deleted providers among them, go too.
  Future<void> replace(
    int providerId,
    RetryHold? hold, {
    required DateTime now,
  }) async {
    final holds = await _holds;
    if (hold == null) {
      if (holds.remove(providerId) == null) return;
    } else {
      holds[providerId] = hold;
    }
    holds.removeWhere((_, hold) => !_stands(hold, now));
    try {
      _file?.writeAsStringSync(
        jsonEncode({
          for (final MapEntry(key: id, value: hold) in holds.entries)
            '$id': {
              'until': hold.until.millisecondsSinceEpoch,
              'status': hold.status,
            },
        }),
      );
    } on FileSystemException {
      return;
    }
  }

  static bool _stands(RetryHold hold, DateTime now) =>
      hold.until.isAfter(now) &&
      !hold.until.isAfter(now.add(maximumRetryAfter));

  Future<Map<int, RetryHold>> _load() async {
    final holds = <int, RetryHold>{};
    final directory = _directory;
    if (directory == null) return holds;
    try {
      final file = _file = File(p.join((await directory()).path, fileName));
      if (!file.existsSync()) return holds;
      final stored = jsonDecode(file.readAsStringSync());
      if (stored is! Map<String, Object?>) return holds;
      for (final MapEntry(key: id, value: hold) in stored.entries) {
        if ((int.tryParse(id), hold) case (
          final int providerId,
          {'until': final int until, 'status': final int status},
        )) {
          holds[providerId] = (
            until: DateTime.fromMillisecondsSinceEpoch(until, isUtc: true),
            status: status,
          );
        }
      }
    } on Object {
      return holds;
    }
    return holds;
  }
}
