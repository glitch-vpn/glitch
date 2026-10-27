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

/// How long a worker may take to read one payload. A real subscription reads in
/// well under a second, so a worker still busy after this is stuck on input
/// shaped to cost far more than its size.
const parseDeadline = Duration(seconds: 20);

/// Reads [input] with [parse] on a worker isolate, off the interface's own: a
/// payload nested thousands of levels deep costs hundreds of milliseconds to
/// walk. Null when the input is over the limit, the worker outlasts [deadline]
/// (and is killed) or could not finish, whatever the reason, so no caller has to
/// tell an isolate that would not spawn from a payload the parsers choke on.
Future<R?> parseOnWorker<R>(
  String input,
  R Function(String) parse, {
  Duration deadline = parseDeadline,
}) async {
  if (exceedsPayloadLimit(input)) return null;

  final replies = ReceivePort();
  Isolate? worker;
  try {
    worker = await Isolate.spawn(
      _read<R>,
      (input, parse, replies.sendPort),
      onError: replies.sendPort,
      onExit: replies.sendPort,
    );
    final reply = await replies.first.timeout(deadline);
    // A result is the one reply of a single element; an error is two and an
    // exit with nothing before it is null.
    return reply is List && reply.length == 1 ? reply.single as R : null;
  } on Object {
    return null;
  } finally {
    worker?.kill(priority: Isolate.immediate);
    replies.close();
  }
}

void _read<R>((String, R Function(String), SendPort) job) {
  final (input, parse, replies) = job;
  replies.send([parse(input)]);
}
