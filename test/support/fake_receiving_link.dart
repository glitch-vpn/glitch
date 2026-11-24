// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_envelope.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';

import 'fake_link_opener.dart' show defaultPeerName;

/// A link to a TV that opens no socket: a test scripts what the TV sends. With
/// no [payload] the transfer stays unanswered until [deliver] settles it.
class FakeReceivingLink implements ReceivingLink {
  FakeReceivingLink({
    this.peerName = defaultPeerName,
    Uint8List? payload,
    Result<Uint8List, LinkFailure>? answer,
  }) {
    final given = answer ?? (payload == null ? null : Ok(payload));
    if (given != null) _answer.complete(given);
  }

  /// A TV that sends [body] as its [kind], through the codec every sender
  /// writes with.
  FakeReceivingLink.of(
    LinkDocumentKind kind,
    List<int> body, {
    String peerName = defaultPeerName,
  }) : this(peerName: peerName, payload: writeLinkEnvelope(kind, body));

  FakeReceivingLink.text(
    LinkDocumentKind kind,
    String text, {
    String peerName = defaultPeerName,
  }) : this.of(kind, utf8.encode(text), peerName: peerName);

  @override
  final String peerName;
  final _answer = Completer<Result<Uint8List, LinkFailure>>();
  final _ended = Completer<void>();
  var received = 0;
  var closed = false;

  @override
  Future<void> get listenerEnded => _ended.future;

  /// Settles a transfer that was left unanswered.
  void deliver(Result<Uint8List, LinkFailure> answer) =>
      _answer.complete(answer);

  @override
  Future<Result<Uint8List, LinkFailure>> receive() {
    received++;
    return _answer.future;
  }

  @override
  Future<void> close() async => closed = true;
}
