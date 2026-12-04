// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../db/app_database.dart';
import 'settings_repository.dart';

/// Which saved servers a running tunnel is carrying, which is all a refresh
/// asks of the connection: a server it carries is kept when the provider's list
/// no longer holds it. It is read-only, so a refresh that runs without the
/// core, as the background one does, never starts or resets it.
abstract interface class CarriedServers {
  /// Completes once what the core was carrying before this process started has
  /// been read back.
  Future<void> get restored;

  bool carries(SavedServer server);

  /// Whether a session is up or being started, so what the store holds may
  /// change but the pool the engine was given may not.
  bool get isLive;
}

/// What a process with no core reads from the record the connect left in the
/// store. A record outliving its tunnel only over-claims, which refuses a
/// delete and never loses a server a tunnel carries.
class StoredCarriedServers implements CarriedServers {
  StoredCarriedServers(this._settings);

  final SettingsRepository _settings;
  List<int> _ids = const [];

  /// Read again at every ask, so a session the interface starts during a
  /// background run is seen by the refresh that comes after it.
  @override
  Future<void> get restored async {
    _ids = await _settings.readConnectedServerIds() ?? const [];
  }

  @override
  bool carries(SavedServer server) => _ids.contains(server.id);

  @override
  bool get isLive => _ids.isNotEmpty;
}
