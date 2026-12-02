// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'dart:async';

import 'package:glitch_vpn/core/result.dart';
import 'package:glitch_vpn/data/db/tables.dart';
import 'package:glitch_vpn/data/repositories/repository_failure.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';

import 'fixtures.dart';

/// Takes the choice of a switch row and answers it the way the store does, by
/// putting it into the preferences the row watches. [writes] lists every value
/// taken, of either switch.
class StoredToggleSettings extends SettingsRepository {
  StoredToggleSettings(super.db, this._preferences);

  final StreamController<AppPreferences> _preferences;
  final writes = <bool>[];

  @override
  Future<Result<void, RepositoryFailure>> setHomeStyle(HomeStyle style) async {
    writes.add(style == HomeStyle.list);
    _preferences.add(preferences(homeStyle: style));
    return const Ok(null);
  }

  @override
  Future<Result<void, RepositoryFailure>> setReduceMotion(bool on) async {
    writes.add(on);
    _preferences.add(preferences(reduceMotion: on));
    return const Ok(null);
  }
}
