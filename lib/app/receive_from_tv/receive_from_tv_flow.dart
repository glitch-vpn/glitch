// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/result.dart';
import '../../core/ui/link_form.dart';
import '../../data/net/device_link/link_client.dart';
import '../../data/net/device_link/link_failure.dart';
import '../../data/vpn/received_payload.dart';
import 'tv_payload_opener.dart';

enum ReceiveFromTvPhase { form, receiving, arrived }

/// The state of K38's Receive from TV: the address and code, the link opened
/// from them, the wait while the TV sends and what arrived. The link opens from
/// the form and asks for the payload at once; whatever fails, or arrives
/// unreadable, returns to the form with the typed values, and leaving closes the
/// link. Nothing of what arrived is written anywhere by this class.
class ReceiveFromTvFlow extends ChangeNotifier {
  ReceiveFromTvFlow({required TvPayloadOpener open})
    : form = LinkFormController<ReceivingLink>(open: open) {
    form.addListener(notifyListeners);
  }

  /// The address and code, and the failure on either.
  final LinkFormController<ReceivingLink> form;

  ReceivingLink? _link;
  ReceiveFromTvPhase _phase = ReceiveFromTvPhase.form;
  String _peerName = '';
  ReceivedPayload? _payload;
  bool _handedOver = false;
  bool _left = false;

  ReceiveFromTvPhase get phase => _phase;
  String get peerName => _peerName;

  /// What arrived, once [phase] is [ReceiveFromTvPhase.arrived].
  ReceivedPayload? get payload => _payload;

  /// A report that was saved or shared: closing it then asks nothing.
  bool get handedOver => _handedOver;

  Future<void> connect() async {
    final opened = await form.connect();
    if (opened == null) return;
    final link = opened.link;
    if (_left) {
      unawaited(link.close());
      return;
    }
    _link = link;
    _peerName = opened.peerName;
    _phase = ReceiveFromTvPhase.receiving;
    notifyListeners();

    final received = await link.receive();
    if (_left) return;
    _link = null;
    switch (received) {
      case Ok(:final value):
        final payload = await readReceivedBytes(value);
        if (_left) return;
        if (payload == null) {
          _returnToForm(const UnreadablePayloadFailure());
          return;
        }
        _payload = payload;
        _phase = ReceiveFromTvPhase.arrived;
        notifyListeners();
      case Err(:final failure):
        // The link was open when it ended, so a listener that is gone is a link
        // cut under the transfer, not a code that ran out before it.
        _returnToForm(switch (failure) {
          LinkCodeExpired() => const LinkCutFailure(),
          _ => linkFormFailureOf(failure),
        });
    }
  }

  void markHandedOver() {
    if (_handedOver) return;
    _handedOver = true;
    notifyListeners();
  }

  /// Ends the link at once and drops what arrived.
  Future<void> leave() async {
    _left = true;
    form.leave();
    _payload = null;
    final link = _link;
    _link = null;
    await link?.close();
  }

  void _returnToForm(LinkFormFailure failure) {
    _phase = ReceiveFromTvPhase.form;
    form.fail(failure);
  }

  @override
  void dispose() {
    unawaited(leave());
    form
      ..removeListener(notifyListeners)
      ..dispose();
    super.dispose();
  }
}
