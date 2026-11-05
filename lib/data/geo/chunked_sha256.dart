// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

import 'package:crypto/crypto.dart';

/// A SHA-256 fed a chunk at a time, so a file is hashed as it streams past and
/// never held whole.
class ChunkedSha256 {
  ChunkedSha256() {
    _hasher = sha256.startChunkedConversion(_digest);
  }

  final _DigestHolder _digest = _DigestHolder();
  late final ByteConversionSink _hasher;

  void add(List<int> chunk) => _hasher.add(chunk);

  /// The lower-case hex digest of everything added. Nothing may be added after.
  String close() {
    _hasher.close();
    return _digest.value.toString();
  }
}

class _DigestHolder implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
