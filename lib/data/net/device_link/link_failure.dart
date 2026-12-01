// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// Why a device link ended without its payload. Structured fields only; the
/// words are the screens'.
///
/// Inside this folder a step that cannot go on throws the failure itself, and
/// each public entry point catches `LinkFailure` and returns it as an `Err`.
///
/// Which end yields which:
/// - opening a listener yields [LinkCannotListen];
/// - the client yields [LinkPeerNotReached] when nothing answers, the address
///   is not a LAN address, the connection is refused (a mistyped port is
///   refused too, so a refusal cannot say the code expired), or the listener
///   drops the connection before it answers; [LinkWrongCode] when the code
///   is refused; [LinkClosed] when the link is lost or this end closed it: a
///   socket error, a deadline, an answer that did not verify; and
///   [LinkPayloadTooLarge] for a payload it will not send or the peer
///   announces. [LinkCodeExpired] reaches a client only as a clean end of the
///   stream before a transfer begins (`LinkConnection.endedBeforeTransfer`);
/// - the listener's outcome is [LinkCodeExpired] when its time runs out,
///   [LinkAttemptsExhausted] when it refuses its limit, [LinkPayloadTooLarge]
///   for a payload over the ceiling either way, and [LinkClosed] when it is
///   closed.
sealed class LinkFailure implements Exception {
  const LinkFailure();
}

/// The listener did not accept the code. [triesLeft] is what it says remains
/// (zero once it has closed); it is a hint from the peer, never a proof.
final class LinkWrongCode extends LinkFailure {
  const LinkWrongCode({required this.triesLeft});

  final int triesLeft;
}

/// The listener's code is spent: its time ran out, or its device closed the
/// link. A client reports this only for a link whose stream the listener
/// ended cleanly before a transfer began. On the listener's end, the time ran
/// out before a transfer completed.
final class LinkCodeExpired extends LinkFailure {
  const LinkCodeExpired();
}

/// The listener refused its limit of handshakes and closed itself.
final class LinkAttemptsExhausted extends LinkFailure {
  const LinkAttemptsExhausted();
}

/// Nothing answered at the address: no route, no reply in time, or an address
/// that is not on a LAN.
final class LinkPeerNotReached extends LinkFailure {
  const LinkPeerNotReached();
}

/// This device could not open a listener at its address.
final class LinkCannotListen extends LinkFailure {
  const LinkCannotListen();
}

/// A payload is over `maximumPayloadBytes`: this end's own, or announced by
/// the peer on its length prefix.
final class LinkPayloadTooLarge extends LinkFailure {
  const LinkPayloadTooLarge();
}

/// The link ended before the payload moved. On the client's end, this end
/// closed it. On the listener's end, the peer hung up, was silent past a
/// deadline or spoke out of turn.
final class LinkClosed extends LinkFailure {
  const LinkClosed();
}
