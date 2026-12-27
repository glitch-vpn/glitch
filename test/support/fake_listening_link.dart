// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:glitch/core/result.dart';
import 'package:glitch/data/net/device_link/link_direction.dart';
import 'package:glitch/data/net/device_link/link_failure.dart';
import 'package:glitch/data/net/device_link/link_listener.dart';
import 'package:glitch/features/home/application/config_receiver.dart';

/// A listener that opens no socket: a test settles it as a peer would.
class FakeListeningLink<Outcome extends Object>
    implements ListeningLink<Outcome> {
  FakeListeningLink({
    this.code = 'K7QM2X',
    this.direction = LinkDirection.toListener,
    this.remaining = const Duration(minutes: 2),
    this.now = DateTime.now,
  });

  @override
  final String code;
  @override
  final LinkDirection direction;
  @override
  final address = InternetAddress('192.168.1.24');
  @override
  final port = 41873;

  /// How long the code has left, read afresh so a screen counts down from it
  /// whatever the clock does between frames.
  final Duration remaining;

  /// The clock [remaining] is counted from: the screen's own, where a test
  /// holds that still.
  final DateTime Function() now;

  @override
  DateTime get closesAt => now().add(remaining);

  final _peers = StreamController<String?>.broadcast();
  final _outcome = Completer<Result<Outcome, LinkFailure>>();
  var closed = false;

  @override
  Stream<String?> get peerNames => _peers.stream;

  @override
  Future<Result<Outcome, LinkFailure>> get outcome => _outcome.future;

  void peerArrives(String? name) => _peers.add(name);

  void settle(Result<Outcome, LinkFailure> result) {
    if (!_outcome.isCompleted) _outcome.complete(result);
  }

  @override
  Future<void> close() async {
    closed = true;
    settle(const Err(LinkClosed()));
    await _peers.close();
  }
}

/// The listeners a screen opened, newest last, the failure to open with
/// instead when one is set, and a gate that holds the opening until a test
/// releases it.
class FakeConfigReceiver {
  FakeConfigReceiver({
    this.remaining = const Duration(minutes: 2),
    this.now = DateTime.now,
    List<String>? codes,
  }) : _codes = codes ?? const ['K7QM2X', 'P3R9TV'];

  final Duration remaining;
  final DateTime Function() now;
  final List<String> _codes;
  final opened = <FakeListeningLink<LinkReceived>>[];
  LinkFailure? failToOpen;
  Completer<void>? opening;

  ConfigReceiverOpener get opener => () async {
    await opening?.future;
    if (failToOpen case final failure?) return Err(failure);
    final link = FakeListeningLink<LinkReceived>(
      code: _codes[opened.length % _codes.length],
      remaining: remaining,
      now: now,
    );
    opened.add(link);
    return Ok(link);
  };

  FakeListeningLink<LinkReceived> get latest => opened.last;
}

/// What a sender hands the TV: [text] as the payload.
LinkReceived receivedText(String text, {String from = 'Pixel 8'}) =>
    LinkReceived(
      peerName: from,
      payload: Uint8List.fromList(utf8.encode(text)),
    );
