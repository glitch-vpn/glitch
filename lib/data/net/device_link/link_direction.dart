// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// Which way the one payload of a link travels. It is part of CPace's channel
/// identifier, so a peer that expects the other direction derives another
/// generator and never agrees on a key: a listener that was opened to receive
/// cannot be made to send, and the reverse.
enum LinkDirection {
  /// The client sends and the listener receives: a config to the TV.
  toListener('to-listener'),

  /// The listener sends and the client receives: a TV's report, logs or rows.
  fromListener('from-listener');

  const LinkDirection(this.label);

  /// The direction as the wire and the QR spell it.
  final String label;
}
