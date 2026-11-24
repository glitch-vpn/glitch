// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/net/device_link/link_client.dart';
import 'package:glitch_vpn/data/net/device_link/link_failure.dart';

import 'fake_receiving_link.dart';
import 'fake_sending_link.dart';

/// The links a screen asked to open, with the address, port and code each was
/// asked for, and what opening answers: a link of its own, or the failure set.
class FakeLinkOpener<Link extends ClosableLink> {
  FakeLinkOpener(this.answer) : _deferred = false;

  /// Opens to a TV that sends.
  static FakeLinkOpener<ReceivingLink> receiving([
    Result<ReceivingLink, LinkFailure>? answer,
  ]) => FakeLinkOpener(answer ?? Ok(FakeReceivingLink()));

  /// Opens to a TV that receives.
  static FakeLinkOpener<SendingLink> sending([
    Result<SendingLink, LinkFailure>? answer,
  ]) => FakeLinkOpener(answer ?? Ok(FakeSendingLink()));

  /// Opens to a link that answers only when a test completes the matching
  /// entry of [pending], to hold a scan at «Connecting».
  FakeLinkOpener.deferred()
    : answer = Err(const LinkPeerNotReached()),
      _deferred = true;

  Result<Link, LinkFailure> answer;
  final bool _deferred;
  final opened = <({String host, int port, String code})>[];
  final pending = <Completer<Result<Link, LinkFailure>>>[];

  LinkOpener<Link> get opener => ({
    required address,
    required port,
    required code,
  }) async {
    opened.add((host: address.address, port: port, code: code));
    if (!_deferred) return answer;
    final reply = Completer<Result<Link, LinkFailure>>();
    pending.add(reply);
    return reply.future;
  };
}
