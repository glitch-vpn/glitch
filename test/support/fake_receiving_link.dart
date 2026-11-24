// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:glitch_vpn/app/receive_from_tv/tv_payload_opener.dart';
import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_envelope.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';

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
    LinkPayloadKind kind,
    List<int> body, {
    String peerName = defaultPeerName,
  }) : this(peerName: peerName, payload: writeLinkEnvelope(kind, body));

  FakeReceivingLink.text(
    LinkPayloadKind kind,
    String text, {
    String peerName = defaultPeerName,
  }) : this.of(kind, utf8.encode(text), peerName: peerName);

  static const defaultPeerName = 'Mi TV Stick';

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

/// The links a screen asked to open, with the address, port and code each was
/// asked for, and what opening answers: a link of its own, or the failure set.
class FakeTvPayload {
  FakeTvPayload([Result<ReceivingLink, LinkFailure>? answer])
    : answer = answer ?? Ok(FakeReceivingLink());

  Result<ReceivingLink, LinkFailure> answer;
  final opened = <({String host, int port, String code})>[];

  TvPayloadOpener get opener => ({
    required address,
    required port,
    required code,
  }) async {
    opened.add((host: address.address, port: port, code: code));
    return answer;
  };
}
