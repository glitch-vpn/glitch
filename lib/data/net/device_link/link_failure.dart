// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// Why a device link ended without its payload. Structured fields only; the
/// words are the screens'.
sealed class LinkFailure {
  const LinkFailure();
}

/// The listener did not accept the code. [triesLeft] is what it says remains
/// (zero once it has closed); it is a hint from the peer, never a proof.
final class LinkWrongCode extends LinkFailure {
  const LinkWrongCode({required this.triesLeft});

  final int triesLeft;
}

/// The listener's time ran out before a transfer completed.
final class LinkCodeExpired extends LinkFailure {
  const LinkCodeExpired();
}

/// The listener refused its limit of handshakes and closed itself.
final class LinkAttemptsExhausted extends LinkFailure {
  const LinkAttemptsExhausted();
}

/// No listener answered at the address, or the connection was refused.
final class LinkPeerNotReached extends LinkFailure {
  const LinkPeerNotReached();
}

/// A payload is over `maximumPayloadBytes`: refused to send, or announced by
/// the peer on its length prefix.
final class LinkPayloadTooLarge extends LinkFailure {
  const LinkPayloadTooLarge();
}

/// The link ended before the payload arrived: the peer hung up, was silent
/// past the deadline, spoke out of turn, or was closed on this side.
final class LinkClosed extends LinkFailure {
  const LinkClosed();
}
