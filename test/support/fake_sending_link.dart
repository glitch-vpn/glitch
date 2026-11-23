// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';
import 'package:glitch_vpn/features/home/application/config_sender.dart';

/// A link to a TV that opens no socket: a test scripts what the TV answers
/// and reads what it received. [hangs] leaves the transfer unanswered.
class FakeSendingLink implements SendingLink {
  FakeSendingLink({
    this.peerName = defaultPeerName,
    this.sendResult = const Ok(null),
    this.hangs = false,
  });

  static const defaultPeerName = 'Mi TV Stick';

  @override
  final String peerName;
  final Result<void, LinkFailure> sendResult;
  final bool hangs;
  final received = <String>[];
  final _ended = Completer<void>();
  var closed = false;

  @override
  Future<void> get listenerEnded => _ended.future;

  void endFromTv() => _ended.complete();

  @override
  Future<Result<void, LinkFailure>> send(Uint8List payload) {
    received.add(utf8.decode(payload));
    return hangs
        ? Completer<Result<void, LinkFailure>>().future
        : Future.value(sendResult);
  }

  @override
  Future<void> close() async => closed = true;
}

/// The links a screen asked to open, with the address, port and code each was
/// asked for, and what opening answers: a link of its own, or the failure set.
class FakeConfigSender {
  FakeConfigSender([Result<SendingLink, LinkFailure>? answer])
    : answer = answer ?? Ok(FakeSendingLink());

  Result<SendingLink, LinkFailure> answer;
  final opened = <({String host, int port, String code})>[];

  ConfigSenderOpener get opener => ({
    required address,
    required port,
    required code,
  }) async {
    opened.add((host: address.address, port: port, code: code));
    return answer;
  };
}
