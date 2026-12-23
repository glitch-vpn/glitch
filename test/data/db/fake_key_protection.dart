// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:glitch/data/db/key_protection.dart';

/// Seals by flipping every bit, so a sealed key is not the key itself, and
/// throws what a test puts into a failure field, for as long as it is there.
class FakeKeyProtection implements KeyProtection {
  FakeKeyProtection({this.delay = Duration.zero});

  final Duration delay;
  Object? sealFailure;
  Object? openFailure;
  void Function()? whileSealing;
  var seals = 0;

  @override
  Future<Uint8List> seal(Uint8List plain) async {
    await _answer(sealFailure);
    whileSealing?.call();
    seals++;
    return _flipped(plain);
  }

  @override
  Future<Uint8List> open(Uint8List sealed) async {
    await _answer(openFailure);
    return _flipped(sealed);
  }

  Future<void> _answer(Object? failure) async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (failure != null) throw failure;
  }

  static Uint8List _flipped(Uint8List bytes) =>
      Uint8List.fromList([for (final byte in bytes) byte ^ 0xff]);
}
