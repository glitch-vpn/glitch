// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:io';

/// The tests reach their listener on loopback, which production refuses.
bool anyLinkAddress(InternetAddress address) => true;

/// A device with no interface, for tests whose client reaches a listener on
/// this machine's loopback.
Future<Iterable<InternetAddress>> noOwnAddresses() async => const [];
