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
import 'config_sender.dart';

enum SendChoiceKind { subscription, server }

/// Which provider or server a choice is: its kind and row id.
typedef SendChoiceKey = ({SendChoiceKind kind, int id});

/// One config the person may send: a subscription or a server of their own.
/// [read] gives the text that goes, read when it is sent from the store, so
/// the choice holds no config text; the store may refuse it. The flow keeps
/// the choice as a value and [SendToTvFlow.retain] drops it when its row goes,
/// which is enough since only [name] is held beyond the row.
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

/// Where the field a failure sits on is.
enum SendToTvField { address, code }

/// A failure of the form, on the field it concerns: a wrong code with the tries
/// the TV says are left, an expired code, a TV that did not answer.
sealed class SendToTvFailure {
  const SendToTvFailure();

  SendToTvField get field;
}

final class WrongCodeFailure extends SendToTvFailure {
  const WrongCodeFailure(this.triesLeft);

  final int triesLeft;

  @override
  SendToTvField get field => SendToTvField.code;
}

final class ExpiredCodeFailure extends SendToTvFailure {
  const ExpiredCodeFailure();

  @override
  SendToTvField get field => SendToTvField.code;
}

final class TvNotReachedFailure extends SendToTvFailure {
  const TvNotReachedFailure();

  @override
  SendToTvField get field => SendToTvField.address;
}

enum SendToTvPhase { form, choose, sent }

/// The state of K38's Send to TV step: the address and code, the link opened
/// from them, the one config chosen and what went. The link opens before a
/// config is chosen, so a failure shows at once; leaving the step closes it.
class SendToTvFlow extends ChangeNotifier {
  SendToTvFlow({required ConfigSenderOpener open}) : _open = open {
    address.addListener(_onAddressEdited);
    code.addListener(_onCodeEdited);
  }

  final ConfigSenderOpener _open;

  final TextEditingController address = TextEditingController();
  final TextEditingController code = TextEditingController();

  SendingLink? _link;
  SendToTvPhase _phase = SendToTvPhase.form;
  SendToTvFailure? _failure;
  SendChoice? _choice;
  String _peerName = '';
  String _sentName = '';
  bool _connecting = false;
  bool _sending = false;
  bool _tooLarge = false;
  bool _left = false;

  SendToTvPhase get phase => _phase;
  SendToTvFailure? get failure => _failure;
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

  /// Opens the link from the typed address and code. A failure is [failure], on
  /// its field, and the typed values stay.
  Future<void> connect() async {
    if (!canConnect) return;
    final endpoint = readLinkEndpoint(address.text)!;
    final symbols = normalizeLinkCode(code.text)!;
    _failure = null;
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
        _failure = _failureOf(failure);
    }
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
        _endedWith(_failureOf(failure));
    }
    notifyListeners();
    return const Ok(null);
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
    _endedWith(const ExpiredCodeFailure());
    notifyListeners();
  }

  void _endedWith(SendToTvFailure failure) {
    _failure = failure;
    _phase = SendToTvPhase.form;
    _choice = null;
    _tooLarge = false;
  }

  SendToTvFailure _failureOf(LinkFailure failure) => switch (failure) {
    // The third wrong code closes the TV's listener.
    LinkWrongCode(:final triesLeft) when triesLeft > 0 => WrongCodeFailure(
      triesLeft,
    ),
    LinkWrongCode() ||
    LinkCodeExpired() ||
    LinkAttemptsExhausted() ||
    LinkClosed() => const ExpiredCodeFailure(),
    LinkPeerNotReached() ||
    LinkCannotListen() ||
    LinkPayloadTooLarge() => const TvNotReachedFailure(),
  };

  void _onAddressEdited() => _clearFailure(SendToTvField.address);

  void _onCodeEdited() => _clearFailure(SendToTvField.code);

  void _clearFailure(SendToTvField field) {
    if (_failure?.field == field) _failure = null;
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
