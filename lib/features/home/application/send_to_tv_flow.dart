// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../../core/result.dart';
import '../../../core/ui/link_form.dart';
import '../../../data/net/device_link/link_client.dart';
import '../../../data/net/device_link/link_direction.dart';
import '../../../data/net/device_link/link_failure.dart';
import '../../../data/repositories/repository_failure.dart';
import 'config_sender.dart';
import 'device_link_steps.dart';
import 'qr_scan_flow.dart' show QrScanHost, ScannerSlot;
import 'qr_scanner.dart';

enum SendChoiceKind { subscription, server }

/// Which provider or server a choice is: its kind and row id.
typedef SendChoiceKey = ({SendChoiceKind kind, int id});

/// One config the person may send: a subscription or a server of their own.
/// [read] gives the text that goes, read when it is sent; the store may refuse
/// it.
class SendChoice {
  const SendChoice({required this.key, required this.name, required this.read});

  /// What tells this choice from another across rebuilds.
  final SendChoiceKey key;
  final String name;
  final Future<Result<String, RepositoryFailure>> Function() read;

  @override
  bool operator ==(Object other) => other is SendChoice && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

enum SendToTvPhase { form, choose, sent }

/// The state of K38's Send to TV step: the address and code, the link opened
/// from them, the one config chosen and what went. The link opens before a
/// config is chosen, so a failure shows at once; leaving the step closes it.
///
/// A step opened from a config's own options has that config as its
/// [presetChoice]: it is chosen from the start and the step lists nothing to
/// choose from.
class SendToTvFlow extends ChangeNotifier with DeviceLinkInput {
  SendToTvFlow({
    required ConfigSenderOpener open,
    this.presetChoice,
    QrScanner? scanner,
    QrScanHost? scanHost,
  }) : _choice = presetChoice,
       form = LinkFormController<SendingLink>(open: open),
       scanSlot = ScannerSlot(scanner: scanner, host: scanHost) {
    form.addListener(notifyListeners);
    scanSlot.addListener(notifyListeners);
  }

  /// The address and code, and the failure on either.
  @override
  final LinkFormController<SendingLink> form;

  @override
  final ScannerSlot scanSlot;

  /// The config whose options opened this step, or null for a step that lists
  /// every config to choose one from.
  final SendChoice? presetChoice;

  @override
  LinkDirection get direction => LinkDirection.toListener;

  @override
  bool get isUntouched =>
      _phase == SendToTvPhase.form && form.isUntouched && !scanConnecting;

  @override
  bool get holdsInput => !isUntouched && _phase != SendToTvPhase.sent;

  @override
  bool get isLinked => _phase != SendToTvPhase.form;

  SendingLink? _link;
  SendToTvPhase _phase = SendToTvPhase.form;
  SendChoice? _choice;
  LinkPeer _peer = (name: '', host: '');
  String _sentName = '';
  bool _sending = false;
  bool _tooLarge = false;
  bool _left = false;

  SendToTvPhase get phase => _phase;
  SendChoice? get choice => _choice;
  LinkPeer get peer => _peer;

  /// The name of what went, once [phase] is [SendToTvPhase.sent].
  String get sentName => _sentName;
  bool get sending => _sending;

  /// The chosen config is over what the link carries.
  bool get tooLarge => _tooLarge;

  bool get canSend => _choice != null && !_sending && !_tooLarge;

  /// Opens the link from the typed address and code. A failure is the form's,
  /// on its field.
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
    _phase = SendToTvPhase.choose;
    unawaited(
      link.endedBeforeTransfer.then(
        (failure) => _endedBeforeTransfer(link, failure),
      ),
    );
    notifyListeners();
  }

  /// Drops the chosen config when [keys] no longer hold it, since its row went.
  void retain(Set<SendChoiceKey> keys) {
    final chosen = _choice;
    if (chosen == null || keys.contains(chosen.key)) return;
    _choice = null;
    _tooLarge = false;
    notifyListeners();
  }

  void choose(SendChoice choice) {
    if (_phase != SendToTvPhase.choose || _sending || _choice == choice) {
      return;
    }
    _choice = choice;
    _tooLarge = false;
    notifyListeners();
  }

  /// Sends the chosen config. A store that refuses to give it up is the
  /// result's failure, for the screen to report; the link stays open to try
  /// again.
  Future<Result<void, RepositoryFailure>> send() async {
    final link = _link;
    final chosen = _choice;
    if (link == null || chosen == null || !canSend) return const Ok(null);
    _sending = true;
    notifyListeners();

    final read = await chosen.read();
    if (_left) return const Ok(null);
    final String text;
    switch (read) {
      case Ok(:final value):
        text = value;
      case Err():
        _sending = false;
        notifyListeners();
        return read;
    }
    final sent = await link.send(Uint8List.fromList(utf8.encode(text)));
    if (_left) return const Ok(null);
    _sending = false;
    switch (sent) {
      case Ok():
        _link = null;
        _sentName = chosen.name;
        _phase = SendToTvPhase.sent;
      case Err(failure: LinkPayloadTooLarge()):
        _tooLarge = true;
      case Err(:final failure):
        _link = null;
        _endedWith(linkFormFailureOf(failure));
    }
    notifyListeners();
    return const Ok(null);
  }

  /// Ends the link at once. The step's controllers stay until [dispose]: the
  /// body that holds them is still on screen while it leaves.
  @override
  Future<void> leave() async {
    _left = true;
    form.leave();
    final link = _link;
    _link = null;
    closeScanner();
    await link?.close();
  }

  void _endedBeforeTransfer(SendingLink link, LinkFailure failure) {
    if (_left || !identical(_link, link)) return;
    _link = null;
    unawaited(link.close());
    _endedWith(linkFormFailureOf(failure));
  }

  void _endedWith(LinkFormFailure failure) {
    _phase = SendToTvPhase.form;
    _choice = presetChoice;
    _tooLarge = false;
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
