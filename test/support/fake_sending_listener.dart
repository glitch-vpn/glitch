// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:typed_data';

import 'package:glitch/core/result.dart';
import 'package:glitch/data/net/device_link/link_direction.dart';
import 'package:glitch/data/net/device_link/link_envelope.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/net/device_link/link_listener.dart';

import 'fake_listening_link.dart';

/// The listeners a sending screen opened, and the `outgoing` each was given,
/// which a test asks as a peer that proved the code does. Nothing is asked
/// until [peerAsks] says a peer did.
class FakeSendingListener {
  FakeSendingListener({
    this.remaining = const Duration(minutes: 2),
    this.now = DateTime.now,
  });

  final Duration remaining;
  final DateTime Function() now;

  /// The failure to open with instead of a listener, when one is set.
  LinkFailure? failToOpen;
  final opened = <FakeListeningLink<LinkSent>>[];
  final _outgoings = <LinkOutgoing>[];

  /// How many times a listener asked for the payload.
  var asked = 0;
  static const _codes = ['K7QM2X', 'P3R9TV'];

  SendingListenerOpener get opener => (outgoing) async {
    if (failToOpen case final failure?) return Err(failure);
    final link = FakeListeningLink<LinkSent>(
      code: _codes[opened.length % _codes.length],
      direction: LinkDirection.fromListener,
      remaining: remaining,
      now: now,
    );
    opened.add(link);
    _outgoings.add(() {
      asked++;
      return outgoing();
    });
    return Ok(link);
  };

  FakeListeningLink<LinkSent> get latest => opened.last;

  /// A peer proves the code and names itself, then asks for the payload: what
  /// the listener would put on the wire at that moment.
  Future<Uint8List> peerAsks(String name) {
    latest.peerArrives(name);
    return _outgoings.last();
  }

  /// The peer took the payload.
  void peerTook(String name) => latest.settle(Ok(LinkSent(peerName: name)));

  void failWith(LinkFailure failure) => latest.settle(Err(failure));
}

/// The body of what a sending listener put on the link, read back through the
/// codec every sender writes with, and the kind it said.
({LinkDocumentKind kind, Uint8List body}) sentEnvelope(Uint8List sent) {
  final envelope = readLinkEnvelope(sent);
  if (envelope == null) throw StateError('what was sent has no envelope');
  return envelope;
}
