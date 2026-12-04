// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/app_database.dart';

/// Which saved servers a running tunnel is carrying, which is all a refresh
/// asks of the connection: a server it carries is kept when the provider's list
/// no longer holds it. It is read-only, so a refresh that runs without the
/// core, as the background one does, never starts or resets it.
abstract interface class CarriedServers {
  /// Completes once what the core was carrying before this process started has
  /// been read back.
  Future<void> get restored;

  bool carries(SavedServer server);
}
