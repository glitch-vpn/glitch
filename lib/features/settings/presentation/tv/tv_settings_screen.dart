// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../preferences_scope.dart';
import 'tv_settings_main.dart';

/// Settings on the television (K35): the section's rows, in the body slot
/// beside the lead column's sections.
class TvSettingsScreen extends StatelessWidget {
  const TvSettingsScreen({
    this.onCollectDiagnostics,
    this.notificationCentre,
    super.key,
  });

  /// Opens the diagnostics wizard; without it About has no Support row.
  final VoidCallback? onCollectDiagnostics;
  final Widget? notificationCentre;

  @override
  Widget build(BuildContext context) => PreferencesScope(
    builder:
        (preferences) => TvSettingsMain(
          preferences: preferences,
          onCollectDiagnostics: onCollectDiagnostics,
          notificationCentre: notificationCentre,
        ),
  );
}
