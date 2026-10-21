// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:convert';
import 'dart:isolate';

/// The most text the app reads as one payload: a subscription's body, a paste
/// and a link's payload alike. They are lists of links, hundreds of KB at most,
/// so the ceiling guards against a hostile host or a runaway paste rather than
/// a real list.
const maximumPayloadBytes = 8 * 1024 * 1024;

/// Counts UTF-16 units first, since each is at least one byte and no more than
/// three, so encoding the text is needed only in the band between.
bool exceedsPayloadLimit(String text) {
  if (text.length > maximumPayloadBytes) return true;
  if (text.length * 3 <= maximumPayloadBytes) return false;
  return utf8.encode(text).length > maximumPayloadBytes;
}

/// Reads [input] with [parse] on a worker isolate, off the interface's own: a
/// payload nested thousands of levels deep costs hundreds of milliseconds to
/// walk. Null when the input is over the limit or the worker could not finish,
/// whatever the reason, so no caller has to tell an isolate that would not
/// spawn from a payload the parsers choke on.
Future<R?> parseOnWorker<R>(String input, R Function(String) parse) async {
  if (exceedsPayloadLimit(input)) return null;
  try {
    return await Isolate.run(() => parse(input));
  } on Object {
    return null;
  }
}
