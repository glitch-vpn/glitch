// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/result.dart';
import '../../core/ui/link_form.dart';
import '../../data/net/device_link/link_client.dart';
import '../../data/net/device_link/link_direction.dart';
import '../../data/net/device_link/link_failure.dart';
import '../../data/vpn/received_document.dart';
import '../../features/home/application/device_link_steps.dart';
import '../../features/home/application/link_scan_flow.dart';
import '../../features/home/application/qr_scanner.dart';

enum ReceiveFromTvPhase { form, receiving, arrived }

/// The state of K38's Receive from TV: the address and code, the link opened
/// from them, the wait while the TV sends and what arrived. The link opens from
/// the form and asks for the document at once; whatever fails, or arrives
/// unreadable, returns to the form with the typed values, and leaving closes the
/// link. Nothing of what arrived is written anywhere by this class.
class ReceiveFromTvFlow extends ChangeNotifier with DeviceLinkFill {
  ReceiveFromTvFlow({required ReceivingLinkOpener open, QrScanner? scanner})
    : form = LinkFormController<ReceivingLink>(open: open) {
    form.addListener(notifyListeners);
    scan = LinkScanFlow.ifCamera(
      scanner: scanner,
      expected: LinkDirection.fromListener,
      form: form,
      onConnect: () => unawaited(connect()),
    )?..addListener(notifyListeners);
  }

  /// The address and code, and the failure on either.
  @override
  final LinkFormController<ReceivingLink> form;

  @override
  LinkDirection get direction => LinkDirection.fromListener;

  @override
  bool get isUntouched => _phase == ReceiveFromTvPhase.form && form.isUntouched;

  @override
  bool get isLinked => _phase != ReceiveFromTvPhase.form;

  /// The camera in front of the fields; null where there is none, the desktop.
  @override
  late final LinkScanFlow? scan;

  ReceivingLink? _link;
  ReceiveFromTvPhase _phase = ReceiveFromTvPhase.form;
  LinkPeer _peer = (name: '', host: '');
  ReceivedDocument? _received;
  bool _handedOver = false;
  bool _left = false;

  ReceiveFromTvPhase get phase => _phase;
  LinkPeer get peer => _peer;

  /// What arrived, once [phase] is [ReceiveFromTvPhase.arrived].
  ReceivedDocument? get received => _received;

  /// A report that was saved or shared: closing it then asks nothing.
  bool get handedOver => _handedOver;

  @override
  Future<void> connect() async {
    final opened = await form.connect();
    if (opened == null) return;
    final link = opened.link;
    if (_left) {
      unawaited(link.close());
      return;
    }
    _link = link;
    _peer = opened.peer;
    _phase = ReceiveFromTvPhase.receiving;
    notifyListeners();

    final transfer = await link.receive();
    if (_left) return;
    _link = null;
    switch (transfer) {
      case Ok(:final value):
        final document = await readReceivedBytes(value);
        if (_left) return;
        if (document == null) {
          _returnToForm(const UnreadablePayloadFailure());
          return;
        }
        _received = document;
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
  @override
  Future<void> leave() async {
    _left = true;
    form.leave();
    _received = null;
    final link = _link;
    _link = null;
    scan?.close();
    await link?.close();
  }

  void _returnToForm(LinkFormFailure failure) {
    _phase = ReceiveFromTvPhase.form;
    form.fail(failure);
  }

  @override
  void dispose() {
    unawaited(leave());
    scan
      ?..removeListener(notifyListeners)
      ..dispose();
    form
      ..removeListener(notifyListeners)
      ..dispose();
    super.dispose();
  }
}
