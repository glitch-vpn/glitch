// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';

import '../../../core/launcher_identity.dart';
import '../../../core/layout/shell_mode.dart';
import 'desktop_settings.dart';
import 'phone_settings.dart';
import 'preferences_scope.dart';

/// Settings: K13's tabs and columns on the desktop shells and its home of F19
/// blocks on the phone.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    this.readLauncherIdentity,
    this.selectLauncherIdentity,
    this.onCollectDiagnostics,
    this.onReceiveFromTv,
    super.key,
  });

  final Future<LauncherIdentity> Function()? readLauncherIdentity;
  final Future<LauncherIdentity> Function(LauncherIdentity)?
  selectLauncherIdentity;

  /// Opens the diagnostics wizard, which the app shell supplies since a feature
  /// never imports another. Without it About has no Support row.
  final VoidCallback? onCollectDiagnostics;

  /// Opens Receive from TV, supplied by the app shell like the wizard. Without
  /// it About has no such row.
  final VoidCallback? onReceiveFromTv;

  @override
  Widget build(BuildContext context) => PreferencesScope(
    builder:
        (preferences) =>
            context.shellMode == ShellMode.mobile
                ? PhoneSettings(
                  preferences: preferences,
                  readLauncherIdentity: readLauncherIdentity,
                  selectLauncherIdentity: selectLauncherIdentity,
                  onCollectDiagnostics: onCollectDiagnostics,
                  onReceiveFromTv: onReceiveFromTv,
                )
                : DesktopSettings(
                  preferences: preferences,
                  onCollectDiagnostics: onCollectDiagnostics,
                  onReceiveFromTv: onReceiveFromTv,
                ),
  );
}
