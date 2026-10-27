// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import '../../core/utils/untrusted_input.dart';
import '../sources/incoming_link.dart';

/// A subscription asking to relocate: `new-url` moves the whole address,
/// `new-domain` only its host. It is surfaced for a confirmation step the user
/// drives and never acted on here — a move applied silently loses every
/// user who never confirmed it. No `toString`: [newUrl] authorises a fetch the
/// way the stored address does.
class PendingMove {
  const PendingMove({this.newUrl, this.newDomain});

  final String? newUrl;
  final String? newDomain;
}

/// A [PendingMove] judged against the address stored today: the full address it
/// would move to, and what the user is told about it. [target] is a credential
/// like the stored address, so only [maskedCurrent] and [maskedTarget] may be drawn and there is no
/// `toString`.
///
/// A [refused] target names the user's own network from a subscription that is
/// not on it. The local-address rule keys off the stored address, so storing it
/// would let the provider's `autorouting`, geo and `fallback-url` addresses
/// reach that network from then on; it is shown and never stored.
class MoveProposal {
  const MoveProposal({
    required this.target,
    required this.maskedCurrent,
    required this.maskedTarget,
    required this.insecure,
    required this.refused,
  });

  final String target;
  final String maskedCurrent;
  final String maskedTarget;

  /// The target is plain `http`, or on the user's network under a stored address
  /// that is too: the confirmation warns as a pasted address does.
  final bool insecure;
  final bool refused;
}

/// What a response's `new-url` or `new-domain` comes to against [storedUrl], or
/// null when nothing is to be offered: a value the add field would not take, a
/// host the transport would refuse, an address that is the stored one, or a
/// stored address that cannot be read. `new-url` wins when both are named.
///
/// An unreadable value is dropped rather than failing the refresh: the field is
/// a stranger's and optional.
MoveProposal? judgeMove({
  required String storedUrl,
  required PendingMove move,
}) {
  final stored = Uri.tryParse(storedUrl.trim());
  if (stored == null || !_isFetchable(storedUrl.trim())) return null;

  final target = switch ((move.newUrl, move.newDomain)) {
    (final String url, _) => _fullAddress(url),
    (_, final String domain) => _withHost(stored, domain),
    _ => null,
  };
  if (target == null || target.toString() == stored.toString()) return null;

  final local = isLocalHost(target.host);
  return MoveProposal(
    target: target.toString(),
    maskedCurrent: maskedAddressOf(stored),
    maskedTarget: maskedAddressOf(target),
    insecure: target.scheme == 'http' || local,
    refused: local && !isLocalHost(stored.host),
  );
}

const _maximumAddressLength = 4096;

bool _isFetchable(String address) =>
    address.length <= _maximumAddressLength && isFetchableUrl(address);

Uri? _fullAddress(String value) {
  final address = value.trim();
  if (!_isFetchable(address)) return null;

  final uri = Uri.tryParse(address);
  return uri != null && isAsciiHost(uri.host) ? uri : null;
}

/// The stored address with its host replaced: what a bare host names, and
/// nothing a host cannot carry — no scheme, port, path, query or user.
Uri? _withHost(Uri stored, String domain) {
  final host = domain.trim();
  if (host.isEmpty || host.contains(':')) return null;

  final named = Uri.tryParse('${stored.scheme}://$host');
  if (named == null ||
      named.host != host.toLowerCase() ||
      named.hasPort ||
      named.userInfo.isNotEmpty ||
      named.hasQuery ||
      named.hasFragment ||
      (named.path.isNotEmpty && named.path != '/')) {
    return null;
  }

  try {
    return _fullAddress(stored.replace(host: named.host).toString());
  } on Object {
    return null;
  }
}

class MoveOffer {
  const MoveOffer({required this.providerId, required this.proposal});

  final int providerId;
  final MoveProposal proposal;
}

/// The moves the user has not answered, held in memory: a refresh offers one
/// when its response names a new address, the user's Keep is remembered for
/// that target, and a provider naming another target is offered again. A
/// restart forgets a Keep, which asks once more rather than persisting an
/// address the user turned down.
class MoveOffers {
  final Map<int, MoveProposal> _pending = {};
  final Map<int, String> _kept = {};
  final StreamController<void> _changes = StreamController<void>.broadcast(
    sync: true,
  );

  MoveOffer? get next =>
      _pending.entries.isEmpty
          ? null
          : MoveOffer(
            providerId: _pending.keys.first,
            proposal: _pending.values.first,
          );

  /// [next] now and after every change.
  Stream<MoveOffer?> watch() {
    late final StreamController<MoveOffer?> controller;
    StreamSubscription<void>? changes;
    controller = StreamController<MoveOffer?>(
      onListen: () {
        controller.add(next);
        changes = _changes.stream.listen((_) => controller.add(next));
      },
      onCancel: () => changes?.cancel(),
    );
    return controller.stream;
  }

  /// Reads what a response named. No move, or one that is not to be offered,
  /// withdraws an offer still waiting; the same target the user kept is not
  /// offered again.
  void consider(int providerId, String storedUrl, PendingMove? move) {
    final proposal =
        move == null ? null : judgeMove(storedUrl: storedUrl, move: move);
    final withheld =
        proposal == null || _kept[providerId] == proposal.target
            ? null
            : proposal;

    final before = _pending[providerId];
    if (withheld == null) {
      if (_pending.remove(providerId) != null) _changes.add(null);
      return;
    }
    if (before?.target == withheld.target) return;
    _pending[providerId] = withheld;
    _changes.add(null);
  }

  /// The user kept the current address: this target is not asked about again.
  void keep(int providerId) {
    final proposal = _pending.remove(providerId);
    if (proposal == null) return;
    _kept[providerId] = proposal.target;
    _changes.add(null);
  }

  /// The offer is answered some other way, such as a move applied.
  void resolve(int providerId) {
    _kept.remove(providerId);
    if (_pending.remove(providerId) != null) _changes.add(null);
  }

  void dispose() => unawaited(_changes.close());
}
