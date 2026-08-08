// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';

/// Accepts standard and URL-safe alphabets, padded or not, because the Go core
/// is equally permissive (`awgconfig.decodeBase64Flexible`) — rejecting here
/// what the core would run turns valid links into import errors.
String? decodeBase64Flexible(String input) {
  final trimmed = input.trim();
  if (trimmed.isEmpty) return null;

  final normalised = trimmed.replaceAll('-', '+').replaceAll('_', '/');
  final padded = normalised.padRight((normalised.length + 3) & ~3, '=');

  try {
    return utf8.decode(base64.decode(padded));
  } on FormatException {
    return null;
  }
}
