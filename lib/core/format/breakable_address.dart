// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

/// [address] with break opportunities between its characters, so a line that
/// cannot hold it continues on the next line instead of cutting it. An address
/// is one token, so it breaks only when it is wider than the line.
String breakableAddress(String address) => address.split('').join('\u200B');
