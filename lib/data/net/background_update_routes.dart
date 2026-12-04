// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../core/result.dart';
import '../db/tables.dart' show UpdateRouteChoice;
import '../repositories/settings_repository.dart';
import '../repositories/store_failure.dart';
import 'update_route.dart';
import 'update_routes.dart';

/// The routes of a download made where the core is not running. The stored
/// choice still decides: `directly` is the device's own network with no server
/// behind it, `proxy` is the user's proxy, which needs no core. `server` has no
/// route, so that download fails and the foreground makes it: an explicit choice
/// never falls back to a direct download.
class BackgroundUpdateRoutes implements UpdateRoutes {
  BackgroundUpdateRoutes(this._settings);

  final SettingsRepository _settings;

  @override
  Stream<UpdateRoute> attempts(UpdateOwner owner, Uri url) async* {
    final AppPreferences preferences;
    try {
      preferences = await _settings.read();
    } on StoreFailure {
      yield const UnusableUpdateRoute();
      return;
    }
    yield switch (preferences.updateRoute) {
      UpdateRouteChoice.directly => const DirectUpdates(),
      UpdateRouteChoice.proxy => switch (ProxyAddress.parse(
        preferences.updateProxy ?? '',
      )) {
        Ok(:final value) => ProxiedUpdates(value),
        Err() => const UnusableUpdateRoute(),
      },
      UpdateRouteChoice.server => const UnusableUpdateRoute(),
    };
  }
}
