// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../core/utils/untrusted_input.dart';
import 'db/app_database.dart';
import 'sources/link_syntax.dart';

/// A server's name as it is drawn; a name that is nothing once clamped is
/// called by its address, as a link with no name is (`hostAndPort`).
String serverDisplayName(SavedServer server) {
  final name = displayedText(server.name);
  return name.isEmpty
      ? displayedText(hostAndPort(server.host, server.port))
      : name;
}
