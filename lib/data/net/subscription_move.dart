// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import '../../core/utils/untrusted_input.dart';
import '../sources/incoming_link.dart';
import '../sources/link_parser.dart';
import '../sources/link_syntax.dart';
import 'address_policy.dart';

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

/// A [PendingMove] judged against the address stored today and the fetch that
/// named it: the full address it would move to, what the user is told about it,
/// and whether every hop was on the user's network, which the same judgement is
/// made from again when it is applied. [target] is a credential like the stored
/// address, so only [maskedCurrent] and [maskedTarget] may be drawn, and there
/// is no `toString`.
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
    required this.warning,
    required this.refused,
    required this.arrivedOverHttp,
    required this.everyHopOnUsersNetwork,
  });

  final String target;
  final String maskedCurrent;
  final String maskedTarget;

  /// What a pasted address would earn a warning for: the confirmation warns as
  /// the add field does.
  final SubscriptionAddressWarning? warning;
  final bool refused;

  /// The stored address or the host that answered is `http`, so whoever could
  /// write on that path could have named the move. It only decides what the
  /// confirmation says; nothing that judges a move reads it.
  final bool arrivedOverHttp;
  final bool everyHopOnUsersNetwork;
}

/// What a response's `new-url` or `new-domain` comes to against [storedUrl] and
/// the fetch that carried it ([source]: the host that answered and its hops),
/// or null when nothing is to be offered.
///
/// A move that arrived over `http` — the stored address or the host that
/// answered is `http` — is offered like any other and comes back
/// [MoveProposal.arrivedOverHttp], so the confirmation says so. That is the
/// only thing the scheme of either decides here: every other rule below holds
/// for it as for `https`, and a cleartext first hop that chooses a later
/// `https` one is held by the same `allowsAddress`. A redirect from `https` to
/// `http` is refused by the transport. Nothing is offered for a value the add
/// field would not take, a host the engines would read differently, a scheme
/// the fetch's own security would not follow, an address that is the stored
/// one, or a stored address that cannot be read. `new-url` wins when both are
/// named.
///
/// A target on the user's own network that the stored address and the fetch are
/// not on comes back [MoveProposal.refused], to be shown and never stored.
///
/// An unreadable value is dropped rather than failing the refresh: the field is
/// a stranger's and optional.
MoveProposal? judgeMove({
  required String storedUrl,
  required PendingMove move,
  required NamingSource source,
}) {
  final stored = Uri.tryParse(storedUrl.trim());
  if (stored == null || !_isFetchable(storedUrl.trim())) return null;

  // The address that is replaced counts as much as the host that answered, and
  // a fetch answered by a fallback host is judged against both.
  final held = NamingSource(
    stored,
    everyHopOnUsersNetwork: source.everyHopOnUsersNetwork,
    anyHopHttps: false,
  );

  final target = switch ((move.newUrl, move.newDomain)) {
    (final String url, _) => _fullAddress(url),
    (_, final String domain) => _withHost(stored, domain),
    _ => null,
  };
  if (target == null || target.toString() == stored.toString()) return null;

  final refused =
      isLocalHost(target.host) &&
      !(source.onUsersNetwork && held.onUsersNetwork);
  if (!refused &&
      !(source.allowsAddress(target) && held.allowsAddress(target))) {
    return null;
  }

  return MoveProposal(
    target: target.toString(),
    maskedCurrent: maskedAddressOf(stored),
    maskedTarget: maskedAddressOf(target),
    warning: SubscriptionAddressWarning.of(target),
    refused: refused,
    arrivedOverHttp:
        stored.scheme != 'https' || source.origin.scheme != 'https',
    everyHopOnUsersNetwork: source.everyHopOnUsersNetwork,
  );
}

bool _isFetchable(String address) =>
    address.length <= maximumLinkLength && isFetchableUrl(address);

/// An address the add field takes, whose host the engines read as it is
/// written: the link host grammar's, with no escape in the host and no trailing
/// dots that a resolver would trim.
Uri? _fullAddress(String value) {
  final address = value.trim();
  if (!_isFetchable(address) || !hasWellFormedAuthority(address)) return null;

  final uri = Uri.tryParse(address);
  if (uri == null || !isAsciiHost(uri.host)) return null;

  final hostText = _hostText(address);
  if (hostText.contains('%') || hostText.endsWith('..')) return null;
  return uri;
}

/// The host as written, with no userinfo and no port.
String _hostText(String address) {
  final rest = address.substring(address.indexOf('://') + 3);
  final end = rest.indexOf(RegExp(r'[/?#]'));
  final authority = end < 0 ? rest : rest.substring(0, end);
  final hostPart = authority.substring(authority.lastIndexOf('@') + 1);
  if (hostPart.startsWith('[')) return hostPart;
  final colon = hostPart.lastIndexOf(':');
  return colon < 0 ? hostPart : hostPart.substring(0, colon);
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
/// when its response names a new address. A Keep ends the offers for that
/// subscription until the app restarts, which asks once more rather than
/// persisting an address the user turned down.
class MoveOffers {
  final Map<int, MoveProposal> _pending = {};
  final Set<int> _kept = {};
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

  /// What is waiting for [providerId] now, which is not what a panel opened
  /// earlier was shown if a later response named another address.
  MoveProposal? pendingFor(int providerId) => _pending[providerId];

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

  /// Reads what a response named over the fetch [source]. No move, or one that
  /// is not to be offered, withdraws an offer still waiting; a subscription the
  /// user kept is offered nothing more.
  void consider(
    int providerId,
    String storedUrl,
    PendingMove? move,
    NamingSource source,
  ) {
    final proposal =
        move == null || _kept.contains(providerId)
            ? null
            : judgeMove(storedUrl: storedUrl, move: move, source: source);

    final before = _pending[providerId];
    if (proposal == null) {
      if (_pending.remove(providerId) != null) _changes.add(null);
      return;
    }
    if (before?.target == proposal.target) return;
    _pending[providerId] = proposal;
    _changes.add(null);
  }

  /// The user kept the current address: nothing more is offered for it.
  void keep(int providerId) {
    _kept.add(providerId);
    if (_pending.remove(providerId) != null) _changes.add(null);
  }

  /// The offer is answered some other way, such as a move applied.
  void resolve(int providerId) {
    _kept.remove(providerId);
    if (_pending.remove(providerId) != null) _changes.add(null);
  }

  void dispose() => unawaited(_changes.close());
}
