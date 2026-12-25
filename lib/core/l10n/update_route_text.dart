// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import '../../data/db/tables.dart' show UpdateRouteChoice;
import '../../data/repositories/settings_repository.dart' show AppPreferences;
import '../../i18n/translations.g.dart';

/// The route in force, as Download updates names it.
String updateRouteLabel(Translations t, AppPreferences preferences) =>
    _routeLabel(t, preferences.updateRoute);

String _routeLabel(Translations t, UpdateRouteChoice choice) {
  final labels = t.settings.updates;
  return switch (choice) {
    UpdateRouteChoice.directly => labels.direct,
    UpdateRouteChoice.proxy => labels.proxy,
    UpdateRouteChoice.server => labels.server,
  };
}

/// Only an explicit choice can be named in a failed download.
String? chosenUpdateRouteLabel(Translations t, UpdateRouteChoice? choice) =>
    choice == null || choice == UpdateRouteChoice.directly
        ? null
        : _routeLabel(t, choice);
