// This Source Code Form is subject to the terms of the Mozilla Public
// License, v. 2.0. If a copy of the MPL was not distributed with this
// file, You can obtain one at https://mozilla.org/MPL/2.0/.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/launcher_identity.dart';
import '../../../core/layout/shell_mode.dart';
import '../../../core/theme/glitch_tokens.dart';
import '../../../core/ui/glitch_loader.dart';
import '../../../core/ui/store_failure_card.dart';
import '../../../data/data_providers.dart';
import 'desktop_settings.dart';
import 'phone_settings.dart';
import 'tv/tv_settings_main.dart';

/// Settings: K13's tabs and columns on the desktop shells, its home of F19
/// blocks on the phone, and K35's rows for a remote on the television, whose
/// sections stand in the shell's lead column.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    this.readLauncherIdentity,
    this.selectLauncherIdentity,
    this.onCollectDiagnostics,
    super.key,
  });

  final Future<LauncherIdentity> Function()? readLauncherIdentity;
  final Future<LauncherIdentity> Function(LauncherIdentity)?
  selectLauncherIdentity;

  /// Opens the diagnostics wizard, which the app shell supplies since a feature
  /// never imports another. Without it About has no Support row.
  final VoidCallback? onCollectDiagnostics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preferences = ref.watch(preferencesProvider);

    final body = switch (preferences) {
      // A stream that fails before its first value leaves the provider loading
      // with the error attached, which reads here as the error case.
      AsyncValue(:final error?) => Padding(
        padding: EdgeInsets.all(context.tokens.metrics.spacingMd),
        child: StoreFailureCard(error: error),
      ),
      AsyncValue(:final value?) when context.shellMode.isTelevision =>
        TvSettingsMain(
          preferences: value,
          onCollectDiagnostics: onCollectDiagnostics,
        ),
      AsyncValue(:final value?) =>
        context.shellMode == ShellMode.mobile
            ? PhoneSettings(
              preferences: value,
              readLauncherIdentity: readLauncherIdentity,
              selectLauncherIdentity: selectLauncherIdentity,
              onCollectDiagnostics: onCollectDiagnostics,
            )
            : DesktopSettings(
              preferences: value,
              onCollectDiagnostics: onCollectDiagnostics,
            ),
      _ => const Center(child: GlitchLoader()),
    };

    return Material(type: MaterialType.transparency, child: body);
  }
}
