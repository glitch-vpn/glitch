// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:glitch/app/shell/shell_mode_provider.dart';
import 'package:glitch/core/layout/shell_mode.dart';
import 'package:glitch/data/data_providers.dart' hide preferences;
import 'package:glitch/data/db/app_database.dart';
import 'package:glitch/data/db/tables.dart';
import 'package:glitch/data/repositories/settings_repository.dart';
import 'package:glitch_vpn_core/glitch_vpn_core.dart' show VpnEngine;

import 'fixtures.dart';

/// What the settings screen reads besides the preferences and the provider
/// groups, over the in-memory [db], for a test whose own overrides already hold
/// those two.
List<Override> settingsStoreOverrides(
  AppDatabase db, {
  SettingsRepository? repository,
}) => [
  // A drift stream outlives the tree, and the database then never closes.
  subscriptionsProvider.overrideWith((ref) => Stream.value(const {})),
  appDatabaseProvider.overrideWithValue(db),
  settingsRepositoryProvider.overrideWithValue(
    repository ?? SettingsRepository(db),
  ),
  availableEnginesProvider.overrideWith(
    (ref) async => {VpnEngine.xray, VpnEngine.mihomo},
  ),
];

/// What the settings screen reads, over the in-memory [db]. [repository] stands
/// in for the store, to record what it is given.
List<Override> settingsOverrides(
  AppDatabase db, {
  required bool advanced,
  ShellMode? mode,
  HomeStyle homeStyle = HomeStyle.button,
  ConnectLookChoice? connectLook,
  SettingsRepository? repository,
}) => [
  if (mode != null) shellModeProvider.overrideWithValue(mode),
  configGroupsProvider.overrideWith((ref) => Stream.value(const [])),
  preferencesProvider.overrideWith(
    (ref) => Stream.value(
      preferences(
        desktopAdvanced: advanced,
        homeStyle: homeStyle,
        connectLook: connectLook,
      ),
    ),
  ),
  ...settingsStoreOverrides(db, repository: repository),
];
