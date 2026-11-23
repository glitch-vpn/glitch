// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import '../../../core/result.dart';
import '../../../data/net/device_link/link_client.dart';
import '../../../data/net/device_link/link_code.dart';
import '../../../data/net/device_link/link_failure.dart';
import '../../../data/net/device_link/link_invitation.dart';
import '../../../data/repositories/repository_failure.dart';
import 'send_link_opener.dart';

/// One config the person may send: a subscription or a server of their own.
/// [read] gives the text that goes, read only when it is sent; the store may
/// refuse it.
class SendChoice {
  const SendChoice({required this.key, required this.name, required this.read});

  /// What tells this choice from another across rebuilds.
  final Object key;
  final String name;
  final Future<Result<String, RepositoryFailure>> Function() read;

  @override
  bool operator ==(Object other) => other is SendChoice && other.key == key;

  @override
  int get hashCode => key.hashCode;
}

/// Where the field a failure sits on is.
enum SendToTvField { address, code }

/// A failure of the form, on the field it concerns: a wrong code with the tries
/// the TV says are left, an expired code, a TV that did not answer.
sealed class SendToTvFault {
  const SendToTvFault();

  SendToTvField get field;
}

final class WrongCodeFault extends SendToTvFault {
  const WrongCodeFault(this.triesLeft);

  final int triesLeft;

  @override
  SendToTvField get field => SendToTvField.code;
}

final class ExpiredCodeFault extends SendToTvFault {
  const ExpiredCodeFault();

  @override
  SendToTvField get field => SendToTvField.code;
}

final class TvNotReachedFault extends SendToTvFault {
  const TvNotReachedFault();

  @override
  SendToTvField get field => SendToTvField.address;
}

enum SendToTvPhase { form, choose, sent }

/// The state of K38's Send to TV step: the address and code, the link opened
/// from them, the one config chosen and what went. The link opens before a
/// config is chosen, so a failure shows at once; leaving the step closes it.
class SendToTvFlow extends ChangeNotifier {
  SendToTvFlow({required SendLinkOpener open}) : _open = open {
    address.addListener(_onAddressEdited);
    code.addListener(_onCodeEdited);
  }

  final SendLinkOpener _open;

  final TextEditingController address = TextEditingController();
  final TextEditingController code = TextEditingController();

  SendingLink? _link;
  SendToTvPhase _phase = SendToTvPhase.form;
  SendToTvFault? _fault;
  SendChoice? _choice;
  String _peerName = '';
  String _sentName = '';
  bool _connecting = false;
  bool _sending = false;
  bool _tooLarge = false;
  bool _left = false;

  SendToTvPhase get phase => _phase;
  SendToTvFault? get fault => _fault;
  SendChoice? get choice => _choice;
  String get peerName => _peerName;

  /// The name of what went, once [phase] is [SendToTvPhase.sent].
  String get sentName => _sentName;
  bool get connecting => _connecting;
  bool get sending => _sending;

  /// The chosen config is over what the link carries.
  bool get tooLarge => _tooLarge;

  /// Connect waits for an address and a code that both read, so a failure
  /// after it is a link that was tried.
  bool get canConnect =>
      !_connecting &&
      readLinkEndpoint(address.text) != null &&
      normalizeLinkCode(code.text) != null;

  bool get canSend => _choice != null && !_sending && !_tooLarge;

  /// Opens the link from the typed address and code. A failure is [fault], on
  /// its field, and the typed values stay.
  Future<void> connect() async {
    if (!canConnect) return;
    final endpoint = readLinkEndpoint(address.text)!;
    final symbols = normalizeLinkCode(code.text)!;
    _fault = null;
    _connecting = true;
    notifyListeners();

    final opened = await _open(
      address: endpoint.address,
      port: endpoint.port,
      code: symbols,
    );
    if (_left) {
      if (opened case Ok(:final value)) unawaited(value.close());
      return;
    }
    _connecting = false;
    switch (opened) {
      case Ok(:final value):
        _link = value;
        _peerName =
            value.peerName.isEmpty
                ? writeLinkEndpoint(endpoint)
                : value.peerName;
        _phase = SendToTvPhase.choose;
        unawaited(value.listenerEnded.then((_) => _listenerEnded(value)));
      case Err(:final failure):
        _fault = _faultOf(failure);
    }
    notifyListeners();
  }

  /// Drops the chosen config when [keys] no longer hold it, since its row went.
  void retain(Set<Object> keys) {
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

  /// Sends the chosen config. A store that refuses to give it up is returned,
  /// for the screen to report; the link stays open to try again.
  Future<RepositoryFailure?> send() async {
    final link = _link;
    final chosen = _choice;
    if (link == null || chosen == null || !canSend) return null;
    _sending = true;
    notifyListeners();

    final read = await chosen.read();
    if (_left) return null;
    final String text;
    switch (read) {
      case Ok(:final value):
        text = value;
      case Err(:final failure):
        _sending = false;
        notifyListeners();
        return failure;
    }
    final sent = await link.send(Uint8List.fromList(utf8.encode(text)));
    if (_left) return null;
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
        _endedWith(_faultOf(failure));
    }
    notifyListeners();
    return null;
  }

  /// Ends the link at once. The step's controllers stay until [dispose]: the
  /// body that holds them is still on screen while it leaves.
  Future<void> leave() async {
    _left = true;
    final link = _link;
    _link = null;
    await link?.close();
  }

  void _listenerEnded(SendingLink link) {
    if (_left || !identical(_link, link)) return;
    _link = null;
    unawaited(link.close());
    _endedWith(const ExpiredCodeFault());
    notifyListeners();
  }

  void _endedWith(SendToTvFault fault) {
    _fault = fault;
    _phase = SendToTvPhase.form;
    _choice = null;
    _tooLarge = false;
  }

  SendToTvFault _faultOf(LinkFailure failure) => switch (failure) {
    // The third wrong code closes the TV's listener.
    LinkWrongCode(:final triesLeft) when triesLeft > 0 => WrongCodeFault(
      triesLeft,
    ),
    LinkWrongCode() ||
    LinkCodeExpired() ||
    LinkAttemptsExhausted() ||
    LinkClosed() => const ExpiredCodeFault(),
    LinkPeerNotReached() ||
    LinkCannotListen() ||
    LinkPayloadTooLarge() => const TvNotReachedFault(),
  };

  void _onAddressEdited() => _clearFault(SendToTvField.address);

  void _onCodeEdited() => _clearFault(SendToTvField.code);

  void _clearFault(SendToTvField field) {
    if (_fault?.field == field) _fault = null;
    notifyListeners();
  }

  @override
  void dispose() {
    unawaited(leave());
    address
      ..removeListener(_onAddressEdited)
      ..dispose();
    code
      ..removeListener(_onCodeEdited)
      ..dispose();
    super.dispose();
  }
}
