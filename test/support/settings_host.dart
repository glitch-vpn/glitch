// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch_vpn/data/data_providers.dart' hide preferences;
import 'package:glitch_vpn/data/db/app_database.dart';
import 'package:glitch_vpn/data/repositories/settings_repository.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import 'fixtures.dart';

/// What the settings screen reads, over the in-memory [db].
List<Override> settingsOverrides(AppDatabase db, {required bool advanced}) => [
  subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(preferences(desktopAdvanced: advanced)),
  ),
  appDatabaseProvider.overrideWithValue(db),
  settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
  availableEnginesProvider.overrideWith(
    (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
  ),
];
